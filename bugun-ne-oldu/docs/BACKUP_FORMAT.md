# Yedek dosyası biçimi (formatVersion 1)

Dosya: `bugun-ne-oldu-yedek-YYYY-AA-GG.zip` — konumu kullanıcı Android dosya seçicisiyle belirler.

```
manifest.json   {"format":"bugun-ne-oldu-backup","formatVersion":1,"appVersion":"1.0.0",
                 "exportedAt":"2026-12-17T18:00:00Z","entryCount":2,"mediaCount":3}
entries.json    [ { "id": "<uuid>", "title": "", "content": "", "highlight": "",
                    "entryDate": "2026-12-17", "createdAt": 0, "updatedAt": 0,
                    "mood": "grateful" | null, "isFavorite": false, "isDraft": false,
                    "media": [ { "id": "<uuid>", "file": "media/<ad>.jpg", "displayOrder": 0, "createdAt": 0 } ] } ]
media/<ad>.<uzantı>   fotoğrafların orijinal baytları
```

- Ayarlar ve PIN **dahil edilmez**. Dosya şifrelenmez (kullanıcıya belirtilir).
- İçe aktarma önce geçici klasöre açar ve doğrular: `../`/mutlak yol reddi, en çok 50.000 dosya, boş alan sınırı,
  `format` kimliği, `formatVersion` ≤ desteklenen, JSON yapısı, tarihler, yinelenen kimlik, her medya referansının varlığı.
  Doğrulama başarısızsa mevcut veriye dokunulmaz.
- Kullanıcıya sorulur: **Birleştir** (aynı kimlikli kayıtlar atlanır, cihazdaki korunur) veya **Değiştir** (ikinci onayla
  cihazdaki tüm günlükler silinir). Veritabanı yazımı tek işlemde; hata olursa kopyalanan dosyalar geri silinir.
- Uyumluluk: bilinmeyen alanlar yok sayılır (ileri uyumluluk). Yeni sürümler `formatVersion`'ı artırır ve eski sürümleri okumaya devam eder.
