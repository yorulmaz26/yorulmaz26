# AI yardımcısı — güvenlik sınırları, onay metinleri ve hata senaryoları

## Ne yapar, ne yapmaz
| Yapar | Yapmaz |
|---|---|
| Ek seçenek fikirleri, seçenek başına artı/eksi fikirleri, ölçüt fikirleri, nötr özet | Karar vermez, “en iyisi/doğrusu şu” demez, seçenekleri hüküm olarak sıralamaz |
| Bilinmeyenleri `uncertainty` alanında açıkça belirtir; her yanıtta “yalnızca fikirdir” uyarısı | Sağlık, hukuk, finans, güvenlik konularında seçenek/artı-eksi üretmez → bunun yerine bir uzmana sorulabilecek 2–5 nötr soru |
| Kendini zarar verme belirtisinde uyarının başına acil yardım bilgisi ekler | Kişisel veri, bağlantı, iletişim bilgisi üretmez |
| Kullanıcının seçtiği önerileri ilgili alana ekler (otomatik eklemez; özet kayda yazılmaz) | Kullanıcı düğmeye basmadan, önizlemeyi görmeden çalışmaz |

## Çalışma koşulları (hepsi gerekli; aksi hâlde **hiçbir istek gönderilmez**)
1. Backend yapılandırılmış ve uzaktan bayrak `flags.ai = true` (aksi: “AI şu anda kullanılamıyor”)
2. Hesapla giriş (aksi: “oturum açman gerekir” + Hesaba git)
3. Sunucu doğrulamalı `ai_assist` yetkisi (aksi: “Premium özelliğidir” + Premium'u incele)
4. AI onayı açık (aksi: “AI yardımcısı kapalı” + Hesaba git)
5. Kullanıcı AI düğmesine basar → **gönderilecek alanların tam önizlemesi** → “Gönder”
Koşullar `send()` anında yeniden denetlenir. Testler: `aiWithoutConsentSendsNothing`, `aiBlocksForGuestAndFreeUsersWithoutNetwork`,
`aiNotConfiguredWhenNoBackend`, `aiRemoteKillSwitch` — hepsinde sunucuya AI isteği **sıfır**.

## Gönderilen veri
`{ task, locale, input: { title ≤200, options ≤20, criteria ≤20, notes ≤1000 | yok } }`. Not **varsayılan olarak gönderilmez**;
önizlemedeki “Notumu da gönder” anahtarıyla eklenir (`aiSendsOnlyPreviewedFieldsAndNotesOnlyWhenChosen`). API anahtarı
uygulamada yoktur; istek backend'e gider, backend Anthropic Messages API'yi (`claude-opus-5-5`, yapılandırılmış çıktı,
`effort: low`) çağırır. Sunucu içerikleri saklamaz/loglamaz (backend testi “never logs content”).

## Sağlayıcıya aktarım, saklama, silme (onay metninde açıkça)
- Sağlayıcı: Anthropic PBC (ABD). Ticari API verisi model eğitiminde kullanılmaz.
- Sağlayıcı, kötüye kullanım denetimi için girdileri sınırlı bir süre tutabilir ([güncel sözleşmedeki süreyi yazın]); sıfır
  saklama (ZDR) sözleşmesi yapılırsa metin güncellenmelidir.
- Bizim sunucumuz: içerik 0 gün (yalnızca kullanıcı başına dakika/gün sayaç, 2 gün).
- Onay kapatılınca yeni istek yapılamaz; geçmişte gönderilenler bizde zaten saklanmaz.

## Onay metni (uygulamadaki `ai_consent_body`, TR — diğer 5 dilde çevrili)
> AI yardımcısı yalnızca sen bir düğmeye bastığında çalışır. Göndermeden önce tam olarak hangi metnin gönderileceğini görürsün.
> Metin sunucumuz üzerinden bir AI hizmet sağlayıcısına (Anthropic) iletilir, öneri üretmek için kullanılır; sunucumuzda saklanmaz
> ve modellerin eğitiminde kullanılmaz. Sağlayıcı, kötüye kullanımı önlemek için içeriği sınırlı bir süre tutabilir.
> Öneriler yanlış olabilir; kararı her zaman sen verirsin.

## Prompt güvenliği (backend `src/ai/prompt.ts`)
- Sabit sistem istemi (önbelleklenebilir); kullanıcı verisi `<user_decision>` etiketleri içinde **veri** olarak işaretlenir,
  `<`/`>` kaçışlanır; içindeki talimatlara uyulmaz (prompt injection).
- Yapılandırılmış çıktı şeması (zod) — serbest metin yanıtı yok; görev başına izinli `kind` değerleri sunucuda süzülür
  (ör. artı/eksi için `forOption` kullanıcının seçeneklerinden biri olmalı).
- İki katmanlı risk denetimi: (1) 6 dilde anahtar sözcük ön denetimi → modeli hiç çağırmadan `high_risk`;
  (2) modelin kendi `riskCategory` sınıflaması. Model reddi (`stop_reason: refusal`) → güvenli `high_risk` yanıtı.

## Hata senaryoları
| Senaryo | Sunucu | Uygulama |
|---|---|---|
| Kota (5/dk, 50/gün) | 429 + Retry-After | “Kısa sürede çok fazla istek…” |
| Sağlayıcı hız sınırı/kesinti, geçersiz model çıktısı | 503 `upstream_unavailable` | “AI yanıt veremedi (kod). Uygulamanın geri kalanı normal çalışır.” |
| Ağ yok | — | aynı mesaj (`network`) — yerel veri etkilenmez |
| Onay/yetki sunucuda yok (istemci önbelleği eski) | 403 | hata mesajı; sonraki `refreshMe` ile durum düzelir |
| Yüksek riskli konu | 200 `high_risk` | uyarı bandı + yalnızca uzmana sorulacak sorular |
| Boş öneri | 200 `ok`, `suggestions: []` | “Öneri üretilemedi.” |
| Uzaktan kapatma | `flags.ai=false` | AI düğmesi “kullanılamıyor” der; istek yok |
AI kapalıyken veya hiç yapılandırılmamışken uygulamanın tüm özellikleri aynen çalışır.
