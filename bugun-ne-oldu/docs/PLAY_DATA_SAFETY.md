# Play Console — Veri güvenliği formu taslağı (1.0.0)

| Soru | Yanıt | Gerekçe |
|---|---|---|
| Uygulama gerekli kullanıcı veri türlerinden herhangi birini topluyor veya paylaşıyor mu? | **Hayır** | Veri cihazdan çıkmaz; INTERNET izni yok, SDK/analiz yok. Play tanımına göre yalnızca cihazda işlenen veri "toplanan" sayılmaz. |
| Veriler aktarım sırasında şifreleniyor mu? | Uygulanamaz | Aktarım yok. |
| Kullanıcı veri silinmesini isteyebilir mi? | Evet (uygulama içinden) | Profilim › Veri yönetimi › Bütün verileri sil. |

İzinler: `POST_NOTIFICATIONS` (isteğe bağlı hatırlatma), `USE_BIOMETRIC`/`USE_FINGERPRINT` (isteğe bağlı kilit),
`RECEIVE_BOOT_COMPLETED` ve `WAKE_LOCK` (WorkManager — yeniden başlatmadan sonra hatırlatmanın sürmesi).
Kullanılmayan `ACCESS_NETWORK_STATE` ve `FOREGROUND_SERVICE` manifestten kaldırıldı. Fotoğraf erişimi Photo Picker ile, izinsiz.
