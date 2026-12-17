# Yedek dosyası biçimi (formatVersion 2)

Dosya: `bugun-ne-oldu-yedek-YYYY-AA-GG.zip` — konumu kullanıcı Android dosya seçicisiyle belirler.

```
manifest.json   {"format":"bugun-ne-oldu-backup","formatVersion":2,"appVersion":"1.1.0",
                 "exportedAt":"2026-12-17T18:00:00Z","entryCount":2,"mediaCount":3,
                 "capsuleCount":1,"eventCount":1}
entries.json    [ { "id": "<uuid>", "title": "", "content": "", "highlight": "",
                    "entryDate": "2026-12-17", "createdAt": 0, "updatedAt": 0,
                    "mood": "grateful" | null, "isFavorite": false, "isDraft": false,
                    "media": [ { "id": "<uuid>", "file": "media/<ad>.jpg", "displayOrder": 0, "createdAt": 0,
                                 "mediaType": "IMAGE" | "VIDEO" | "AUDIO",          // v2
                                 "mimeType": "video/mp4" | null,                     // v2
                                 "durationMs": 12000 | null, "sizeBytes": 123 | null, // v2
                                 "thumbnail": "media/<ad>.jpg" | null } ] } ]         // v2, video küçük resmi
capsules.json   [ { "id", "title", "message", "photo": "media/<ad>.jpg" | null, "openDate": "2027-06-01",
                    "createdAt", "updatedAt", "notifiedAt": null, "openedAt": null } ]          // v2
events.json     { "categories": [ { "id", "name", "createdAt" } ],
                  "events": [ { "id", "title", "description", "eventDate": "2020-03-10",
                                "category": "BIRTHDAY" | "TRAVEL" | ..., "customCategoryId": "<id>" | null,
                                "recurrence": "NONE" | "YEARLY", "cover": "media/<ad>.jpg" | null,
                                "createdAt", "updatedAt" } ],
                  "links": [ { "eventId", "entryId", "createdAt" } ] }                            // v2
media/<ad>.<uzantı>   fotoğraf, video, ses, video küçük resmi, kapsül fotoğrafı ve olay kapağının orijinal baytları
```

- Medya dosyaları sıkıştırmasız (Deflater seviye 0) yazılır: JPEG/MP4/M4A zaten sıkıştırılmıştır, böylece dışa aktarma
  daha hızlı ve az işlemcili olur. JSON dosyaları normal sıkıştırılır.
- Ayarlar ve PIN **dahil edilmez**. Dosya şifrelenmez (kullanıcıya belirtilir). **Henüz açılmamış zaman kapsüllerinin
  mesajları da yedekte düz metindir**; bu, Veri yönetimi ekranında açıkça yazar.
- İçe aktarma önce geçici klasöre açar ve doğrular: `../`/mutlak yol reddi, en çok 50.000 dosya, boş alan sınırı,
  `format` kimliği, `formatVersion` ≤ desteklenen, JSON yapısı, tarihler, yinelenen kimlik, bilinmeyen medya türü reddi,
  her medya/küçük resim/kapsül fotoğrafı/olay kapağı referansının varlığı. Doğrulama başarısızsa mevcut veriye dokunulmaz.
- Kullanıcıya sorulur: **Birleştir** (aynı kimlikli kayıt/kapsül/olay atlanır, cihazdaki korunur; aynı adlı özel
  kategoriler büyük/küçük harf duyarsız birleştirilir) veya **Değiştir** (ikinci onayla cihazdaki tüm günlükler, medya,
  kapsüller ve olaylar silinir). Veritabanı yazımı tek işlemde; hata olursa kopyalanan dosyalar geri silinir.
- Olay↔kayıt bağlantısı yalnızca iki ucu da veritabanında varsa eklenir. Tanınmayan kategori anahtarı `OTHER`'a,
  tanınmayan tekrar değeri `NONE`'a, bulunamayan özel kategori `null`'a çevrilir.
- İçe aktarmadan sonra zaman kapsülü bildirimleri yeniden planlanır.

## Sürüm uyumluluğu

| Yedek | Bu sürüm (1.1.0, formatVersion 2) ile |
|---|---|
| formatVersion 1 (uygulama 1.0.x) | Okunur. `capsules.json`/`events.json` yoktur → boş kabul edilir; medya alanlarında `mediaType` yoktur → `IMAGE`. |
| formatVersion 2 | Okunur. |
| formatVersion ≥ 3 | "Uygulamayı güncelleyin" hatasıyla reddedilir; veri değişmez. |

1.0.x sürümleri formatVersion 2 yedeğini reddeder (daha yeni sürüm uyarısı). Bilinmeyen alanlar yok sayılır (ileri
uyumluluk). Yeni sürümler `formatVersion`'ı artırır ve eski sürümleri okumaya devam eder.
Testler: `BackupManagerTest` (v1 davranışı), `BackupV2Test` (v2 gidiş-dönüş, v1 içe aktarma, birleştirme, doğrulama).
