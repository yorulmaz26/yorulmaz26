# Tehdit modeli (STRIDE) — 3. aşama

Varlıklar: günlük metinleri, medya, kapsül mesajları, satın alma token'ları, AI anahtarı, Play servis hesabı.
Güven sınırları: cihaz ↔ Firebase (TLS), Functions ↔ Claude/Play API, Play ↔ RTDN.

| # | Tehdit | Senaryo | Önlem | Doğrulama |
|---|---|---|---|---|
| S1 | Kimlik sahteciliği | Sahte ID token ile çağrı | Firebase Auth ID token'ı Functions/kurallar tarafından doğrulanır; Google girişinde nonce | kural testleri (kimliksiz erişim reddi) |
| S2 | Oturum çalma | Çalınan cihazda açık oturum | Uygulama kilidi bulut ekranlarını da korur; "Çıkış yap" token'ları siler; hesap silmede `revokeRefreshTokens` | birim testi (çıkışta yerel bulut durumu temizlenir) |
| T1 | Veri kurcalama / IDOR | `users/{baskaUid}/entries` okuma/yazma | Kurallar: `request.auth.uid == uid`; alan şeması doğrulaması | `rules.test.ts` IDOR senaryoları |
| T2 | Yetki yükseltme | İstemcinin `entitlement`'ı `premium:true` yazması | `private/*` yalnızca Admin SDK; istemci yazamaz | kural testi |
| T3 | Satın alma tekrar kullanımı | Aynı token ile ikinci hesapta Premium | `purchaseTokens/{hash}` tek hesaba bağlar; `obfuscatedAccountId = sha256(uid)` karşılaştırılır | fonksiyon birim testi |
| T4 | Sahte satın alma | İstemci "satın aldım" der | Premium yalnızca sunucu Play API doğrulamasından sonra; istemci boolean'ına güvenilmez | fonksiyon birim testi |
| R1 | İnkâr | "Hesabımı silmedim" | Silme işlemi `deletionRequests/{uid}` kaydıyla zaman damgalı (içeriksiz) | — |
| I1 | Bilgi sızıntısı (log) | Günlük metninin/URL'nin loglanması | Functions'ta yalnızca uid karması ve hata kodu loglanır; AI istek/yanıt gövdesi loglanmaz | kod incelemesi + birim testi (`safeLog`) |
| I2 | Medya URL'si sızıntısı | Kalıcı indirme URL'si paylaşımı | `getDownloadUrl` kullanılmaz; SDK kimlikli indirme; kurallar sahip kontrolü | kural testi |
| I3 | AI'ya izinsiz veri | Onaysız içerik gönderimi | İstemci onay sürümü yoksa çağrı yapmaz; sunucu `consentVersion` ister; yalnızca seçilen kayıtlar | birim testleri (her iki tarafta) |
| I4 | AI uydurması | Olmayan tarih/kişi | Çıktı JSON; her madde kaynak kimliği içermeli, bilinmeyen kimlik/tarih içeren madde atılır; "AI tarafından oluşturuldu" etiketi; otomatik kayıt yok | fonksiyon birim testi |
| D1 | Hizmet engelleme / maliyet | AI çağrı yağmuru | Aylık kota, istek başına karakter sınırı, 30 sn zaman aşımı, eşzamanlılık sınırı, App Check (önerilir) | birim testi (kota) |
| D2 | Depolama kötüye kullanımı | Dev dosya / yanlış tür | Storage kuralı: tür (image/video/audio), ≤ 1 GB, kota | kural testi |
| E1 | Anahtar sızıntısı | APK'dan AI anahtarı çıkarma | Anahtar yalnızca Secret Manager'da; APK'da yok | `grep` kontrolü CI'da |

Kalan riskler (açıkça kabul): Google yönetimli şifreleme, servis işletmecisinin teknik olarak veriye erişebilmesi demektir
(uçtan uca şifreleme bu sürümde yok; IAM ve denetim loglarıyla sınırlanır). Bu durum gizlilik politikasında yazılıdır.
KVKK m.9 (yurt dışına aktarım) için açık rıza metni eklendi; hukuki uygunluk için uzman incelemesi gerekir — garanti verilmez.
