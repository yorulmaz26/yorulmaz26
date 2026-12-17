# Bugün Ne Oldu? — Gizlilik Politikası (taslak, 2.0.0)

Son güncelleme: 17 Aralık 2026 · Veri sorumlusu: Magic Lumos Software · İletişim: [sizde — destek e-postası]

> **Hukuki not:** Bu metin, uygulamanın gerçek davranışına göre hazırlanmış bir taslaktır. KVKK (6698 sayılı Kanun) ve
> GDPR kapsamında aydınlatma yükümlülüğünü tam karşıladığı garanti edilmez; yayından önce bir hukuk uzmanınca incelenmelidir.
> Köşeli parantezli alanlar yayıncı tarafından doldurulmalıdır.

## Özet

- Uygulamayı **hesap açmadan** kullanabilirsiniz. Bu durumda günlükleriniz, fotoğraf, video ve ses kayıtlarınız yalnızca cihazınızda kalır.
- **Bulut yedekleme**, **Premium** ve **AI özellikleri** isteğe bağlıdır ve varsayılan olarak kapalıdır. Yalnızca siz açarsanız veri cihazdan çıkar.
- Reklam yoktur, reklam kimliği kullanılmaz. Kullanım istatistikleri ve çökme raporları varsayılan olarak kapalıdır.

## 1. Yalnızca cihazda işlenen veriler

Günlük metinleri, başlıklar, ruh hâli seçimleri, tarihler, fotoğraf/video kopyaları, ses kayıtları, zaman kapsülleri ve yaşam olayları
cihazınızdaki uygulama alanında saklanır. Android'in otomatik yedeğine dahil edilmez. Fotoğraf ve videolar Android fotoğraf seçicisiyle,
yalnızca sizin seçtiğiniz dosyalar için alınır. Mikrofon yalnızca siz kayıt başlattığınızda kullanılır.

## 2. Bulut yedekleme (isteğe bağlı)

- **Ne zaman:** Yalnızca Bulut yedekleme ekranında açık onay verip Google hesabınızla giriş yaptığınızda.
- **Hangi veriler:** Google hesap kimliği ve e-posta adresi (oturum için); taslaklar dışındaki günlük kayıtlarınız, medya dosyalarınız,
  zaman kapsülleri, yaşam olayları ve kategorileri.
- **Nerede:** Google Firebase (Cloud Firestore ve Cloud Storage), AB bölgesi (europe-west1). Aktarım TLS ile şifrelenir; sunucuda
  Google yönetimli şifreleme kullanılır. **Uçtan uca şifreleme yoktur**; hizmet sağlayıcı teknik olarak veriye erişebilir.
- **Erişim:** Güvenlik kuralları gereği yalnızca sizin hesabınız kendi verisine erişebilir.
- **Amaç ve hukuki sebep:** Yedekleme ve cihazlar arası senkron; açık rızanız (KVKK m.5/1, GDPR m.6/1-a) ve sözleşmenin ifası.
- **Saklama:** Hesabınız var olduğu sürece. Bulutu kapatmak veya çıkış yapmak buluttaki veriyi silmez.
- **Silme:** Uygulama içinde Bulut yedekleme › Hesabı sil ya da [sizde — hesap silme web sayfası URL'si]. Silme, Firestore ve Storage
  verinizi ve hesabınızı kaldırır; hizmet sağlayıcının yedeklerinden en geç [30] gün içinde düşer. Cihazınızdaki veriler silinmez.

## 3. Premium abonelik

Ödemeler Google Play tarafından işlenir; kart bilgileriniz bize ulaşmaz. Aboneliğinizin hesabınıza bağlanması için Google Play'e
hesap kimliğiniz değil, ondan türetilen tek yönlü bir özet gönderilir. Sunucumuz Google Play'den abonelik durumunu (etkin, iptal,
askıda, iade) alır ve hesabınızda saklar. Satın alma belirteci yalnızca özet (hash) olarak saklanır.

## 4. AI özellikleri (isteğe bağlı, Premium)

- **Ne zaman:** Yalnızca AI asistanında veri türlerine ayrı ayrı izin verdiğinizde ve bir özelliği siz çalıştırdığınızda.
- **Hangi veriler:** Seçtiğiniz dönemdeki kayıtların yalnızca izin verdiğiniz alanları (başlık, metin, ruh hâli). Fotoğraf, video
  ve ses **gönderilmez**.
- **Kime:** Sunucumuz (Google Cloud Functions, AB) üzerinden yapay zekâ sağlayıcısı **Anthropic PBC**'ye (ABD) iletilir. Bu,
  KVKK m.9 ve GDPR kapsamında yurt dışına aktarımdır; açık rızanıza dayanır. [sizde — sağlayıcının veri işleme koşulları ve
  saklama süresi buraya eklenmeli.]
- **Sonuçlar:** "AI tarafından oluşturuldu" olarak etiketlenir, otomatik kaydedilmez, tanı koymaz ve tıbbi/psikolojik değerlendirme yapmaz.
  İstek ve yanıt içerikleri sunucu loglarına yazılmaz.
- **İzni geri alma:** AI asistanı › İzni geri al.

## 5. Kullanım istatistikleri ve çökme raporları (isteğe bağlı)

Varsayılan olarak kapalıdır; Gizlilik ekranından ayrı ayrı açılıp kapatılır. Açılırsa Google Firebase Analytics'e yalnızca
sabit olay adları (ör. "yedek dışa aktarıldı", "AI kullanıldı: özet") ve Firebase Crashlytics'e çökme anındaki teknik iz ile
cihaz/sürüm bilgisi gönderilir. Günlük içeriği, başlık, tarih veya medya gönderilmez. Reklam kimliği toplanmaz.
Kapatıldığında cihazda bekleyen raporlar silinir.

## 6. Uygulama kilidi

PIN düz metin saklanmaz; cihaz anahtarıyla korunan tek yönlü özeti tutulur. Biyometrik doğrulamayı Android yapar.

## 7. Haklarınız

KVKK m.11 ve GDPR kapsamında verilerinize erişme, düzeltme, silme, işlemeyi kısıtlama, itiraz ve veri taşınabilirliği
haklarına sahipsiniz. Taşınabilirlik için uygulama içinden yedek (ZIP) dışa aktarabilirsiniz. Başvuru: [sizde — iletişim adresi].

## 8. Çocuklar

Uygulama 13 yaşından küçük çocuklara yönelik değildir. [sizde — Play'deki hedef yaş grubuyla uyumlu hâle getirin.]

## 9. Değişiklikler

Bu politika değişirse uygulama içinde ve bu sayfada duyurulur; AI onay metni değişirse onayınız yeniden istenir.
