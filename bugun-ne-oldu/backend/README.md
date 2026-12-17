# Bugün Ne Oldu? — bulut arka ucu (isteğe bağlı)

Uygulama bulut olmadan tam çalışır. Bu klasör yalnızca kullanıcı **açıkça** bulut yedeklemeyi, Premium'u veya AI'ı seçtiğinde
kullanılan Firebase arka ucunu içerir. Mimari: `../docs/stage3/ARCHITECTURE.md`, tehdit modeli: `../docs/stage3/THREAT_MODEL.md`.

| Klasör / dosya | İçerik |
|---|---|
| `firestore.rules`, `storage.rules` | Kullanıcı başına erişim, `rev` sürüm denetimi, tombstone, tür/boyut/kota |
| `functions/src` | `verifyPurchase`, `playRtdn`, `aiGenerate`, `deleteAccount`, medya kullanım tetikleyicileri |
| `functions/test` | Birim testleri (Jest) — Play durumları, token sahipliği, AI kotası/onayı/kaynak denetimi, güvenli log |
| `functions/integration` | Emülatörde hesap silme ve eşzamanlı kota/token testleri (Node test koşucusu) |
| `rules-tests` | Emülatörde güvenlik kuralı testleri (IDOR, private/*, kota) |
| `hosting/public/delete-account.html` | Play'in istediği web üzerinden hesap silme sayfası |

## Yerel test

```bash
cd functions && npm ci && npm test                 # birim testleri
cd ../rules-tests && npm ci && npm run emulators:test  # kural testleri (Java 21+)
cd ../functions && PATH="../rules-tests/node_modules/.bin:$PATH" npm run test:integration
```

## Dağıtım — **[sizde, henüz yapılmadı]**

Kodda proje kimliği, anahtar veya fiyat yoktur. Dağıtım için:

1. Firebase'de `bugun-ne-oldu-staging` ve `bugun-ne-oldu-prod` projeleri (Blaze planı, bölge `europe-west1`).
   `.firebaserc.example` dosyasını `.firebaserc` olarak kopyalayın.
2. Authentication › Google sağlayıcısı; Android uygulaması (`com.magiclumos.bugunneoldu`) + SHA-1/SHA-256 parmak izleri.
   İndirilen `google-services.json` dosyasını `app/` altına koyun (depoya eklemeyin).
3. App Check (Play Integrity) ve fonksiyonlarda `APP_CHECK_ENFORCE=true`.
4. `firebase functions:secrets:set ANTHROPIC_API_KEY` — anahtar yalnızca Secret Manager'da durur.
5. Play Console: abonelik `premium`, temel planlar `monthly` ve `yearly`; RTDN için Pub/Sub konusu `play-rtdn`;
   Functions servis hesabına Play Console'da "finansal verileri görüntüleme / siparişleri yönetme" izni.
6. Önce staging: `firebase deploy -P staging --only firestore:rules,storage,functions:bugun-ne-oldu,hosting`.
7. Geri alma: `../docs/stage3/ARCHITECTURE.md` § 9.

> Uyarı: Bu depodaki testler emülatör ve sahte Play/Claude istemcileriyle çalışır. Gerçek Play satın alma, RTDN ve
> Claude çağrısı ancak yukarıdaki yapılandırmadan sonra staging'de uçtan uca doğrulanabilir.
