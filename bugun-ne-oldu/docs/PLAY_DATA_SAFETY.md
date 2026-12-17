# Play Console — Veri güvenliği formu taslağı (2.0.0)

> 2.0.0'da isteğe bağlı bulut, Premium, AI ve telemetri eklendiği için 1.x yanıtı ("veri toplanmıyor") **artık geçerli değildir**.
> Aşağıdaki yanıtlar uygulamanın gerçek davranışına göre hazırlanmış bir taslaktır; Play'in güncel tanımlarıyla son kontrol sizdedir.

## Genel

| Soru | Yanıt | Gerekçe |
|---|---|---|
| Gerekli veri türlerinden herhangi birini topluyor/paylaşıyor mu? | **Evet** | İsteğe bağlı özellikler açıldığında. |
| Toplanan tüm veriler aktarımda şifreleniyor mu? | **Evet** | Firebase ve Functions yalnızca TLS. |
| Kullanıcı veri silinmesini isteyebilir mi? | **Evet** | Uygulama içi "Hesabı sil" + web silme sayfası (`backend/hosting/public/delete-account.html`, URL sizde). |
| Toplama isteğe bağlı mı? | Her tür için **isteğe bağlı** | Hesap, bulut, AI ve telemetri varsayılan kapalı; uygulama onlarsız çalışır. |

## Veri türleri

| Play kategorisi › tür | Toplanır | Paylaşılır | Amaç | Not |
|---|---|---|---|---|
| Kişisel bilgiler › E-posta adresi | Evet (isteğe bağlı) | Hayır | Hesap yönetimi | Google ile giriş |
| Kişisel bilgiler › Kullanıcı kimlikleri | Evet (isteğe bağlı) | Hayır | Hesap yönetimi, uygulama işlevi | Firebase uid |
| Finansal bilgiler › Satın alma geçmişi | Evet (isteğe bağlı) | Hayır | Uygulama işlevi (Premium yetkisi) | Abonelik durumu; ödeme bilgisi Play'de |
| Fotoğraflar ve videolar | Evet (isteğe bağlı) | Hayır | Uygulama işlevi (yedekleme) | Yalnızca bulut açıkken |
| Ses dosyaları › Ses kayıtları | Evet (isteğe bağlı) | Hayır | Uygulama işlevi (yedekleme) | Yalnızca bulut açıkken; AI'ya gönderilmez |
| Uygulama etkinliği › Kullanıcı tarafından oluşturulan diğer içerik | Evet (isteğe bağlı) | Hayır* | Uygulama işlevi (yedekleme, AI özeti) | Günlük metinleri |
| Uygulama etkinliği › Uygulama etkileşimleri | Evet (isteğe bağlı) | Hayır | Analiz | Sabit olay adları; varsayılan kapalı |
| Uygulama bilgileri ve performansı › Kilitlenme günlükleri, Teşhis | Evet (isteğe bağlı) | Hayır | Uygulama performansı | Crashlytics; varsayılan kapalı |
| Cihaz veya diğer kimlikler | **Hayır** | Hayır | — | AD_ID izni kaldırıldı; Firebase kurulum kimliği analitik açıkken oluşur — Play tanımına göre beyanı sizde kontrol edin |
| Konum, kişiler, sağlık, mesajlar, web geçmişi | Hayır | Hayır | — | — |

\* AI için kayıtlar Anthropic'e **hizmet sağlayıcı** olarak, bizim adımıza işlenmek üzere iletilir. Play tanımında hizmet sağlayıcıya
aktarım "paylaşım" sayılmaz; yine de gizlilik politikasında açıkça yazılıdır.

## İzinler (birleşik release manifesti, 2.0.0)

`INTERNET`, `ACCESS_NETWORK_STATE` (isteğe bağlı bulut/Premium/AI; senkron yalnızca ağ varken), `com.android.vending.BILLING`,
`POST_NOTIFICATIONS`, `RECORD_AUDIO` (yalnızca kayıt başlatılınca), `USE_BIOMETRIC`/`USE_FINGERPRINT`, `RECEIVE_BOOT_COMPLETED`,
`WAKE_LOCK`, `READ_GSERVICES` (Firebase). Kaldırılanlar: `AD_ID`, `ACCESS_ADSERVICES_*`, install referrer, `c2dm.RECEIVE`,
`FOREGROUND_SERVICE`.

---

# Önceki sürüm (1.1.0) yanıtı — arşiv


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
