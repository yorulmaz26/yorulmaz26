# Play Console — Veri güvenliği formu taslağı (1.1.0)

| Soru | Yanıt | Gerekçe |
|---|---|---|
| Uygulama gerekli kullanıcı veri türlerinden herhangi birini topluyor veya paylaşıyor mu? | **Hayır** | Veri cihazdan çıkmaz; INTERNET izni yok, SDK/analiz yok. Play tanımına göre yalnızca cihazda işlenen veri "toplanan" sayılmaz. |
| Veriler aktarım sırasında şifreleniyor mu? | Uygulanamaz | Aktarım yok. |
| Kullanıcı veri silinmesini isteyebilir mi? | Evet (uygulama içinden) | Profilim › Veri yönetimi › Bütün verileri sil. |

İzinler: `POST_NOTIFICATIONS` (isteğe bağlı hatırlatma ve zaman kapsülü bildirimi), `RECORD_AUDIO` (1.1.0'da eklendi; yalnızca
kullanıcı sesli günlük kaydı başlattığında istenir, kayıt cihazda kalır — Play'in veri tanımına göre "toplanan" sayılmaz;
`uses-feature microphone required=false`, mikrofonsuz cihazlarda da kurulur), `USE_BIOMETRIC`/`USE_FINGERPRINT` (isteğe bağlı kilit),
`RECEIVE_BOOT_COMPLETED` ve `WAKE_LOCK` (WorkManager — yeniden başlatmadan sonra hatırlatmanın sürmesi).
Kullanılmayan `ACCESS_NETWORK_STATE` ve `FOREGROUND_SERVICE` manifestten kaldırıldı. Fotoğraf ve video erişimi Photo Picker ile, izinsiz. PDF paylaşımı yalnızca kullanıcı isteğiyle, dışa kapalı FileProvider
(yalnızca önbellekteki `exports/` klasörü) ve geçici okuma izniyle yapılır.

Play Console'da mikrofon izni için ayrıca beyan gerekmez (hassas izin listesinde değil); mağaza açıklamasında sesli günlüğün
isteğe bağlı olduğunu belirtmek yeterlidir.
