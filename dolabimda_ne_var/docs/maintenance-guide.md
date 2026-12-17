# Bakım rehberi (ClosetNexa / Dolabımda Ne Var?)

## Araç sürümleri
Flutter 3.50.x (Dart 3), Node 22 (functions), Firebase CLI (rules-tests
`node_modules` içinden). Paket kimliği `com.magiclumos.dolabimda_ne_var`
(Android) / `com.magiclumos.dolabimdaNeVar` (iOS) **değiştirilmez**.

## Günlük komutlar

| Amaç | Komut (`dolabimda_ne_var/` içinde) |
|---|---|
| Bağımlılıklar | `flutter pub get` |
| Statik analiz | `flutter analyze` |
| Tüm testler | `flutter test` |
| Golden güncelleme (yalnız bilinçli tasarım değişikliğinde) | `flutter test test/goldens --update-goldens` |
| Token ve rota manifestleri | `flutter test test/manifests --dart-define=UPDATE_MANIFESTS=true` |
| Drift kod üretimi | `dart run build_runner build --delete-conflicting-outputs` |
| Şema anlık görüntüsü | `UPDATE_SCHEMA=1 flutter test test/drift` (drift_dev `schema` komutlarını kullanmayın; bu ortamda takılıyor) |
| Performans ölçümü | `docs/v3-performance-report.md` içindeki komut |
| Çeviri ekleme | `python3 tool/add_l10n.py parca.json` (6 dil zorunlu; gen-l10n + anahtar tablosu otomatik) |
| Fonksiyonlar | `cd firebase/functions && npm ci && npm test` |
| Kural testleri | `cd firebase/rules-tests && npm ci && npm test` |
| Uçtan uca emülatör akışı | `cd firebase/functions && npm run test:emulator` |
| Release | CI: `.github/workflows/dolabimda-flutter.yml` (APK + AAB, imza gizli değişkenlerden) |

## Değişiklik kuralları
- **Tasarım sözleşmesi sabit:** beş alt sekme ve sırası, Takvim alt sekmesi,
  rota kimlikleri, kart ölçüleri, tokenlar. Değişiklik yalnızca hata,
  erişilebilirlik, işletim sistemi uyumu veya güvenlik için yapılır ve
  gerekçesi `docs/design-decisions.md`'ye yazılır.
- Yeni özellik `FeatureRegistry`'ye eklenir; kod yoksa Yakında, sunucu
  gerekiyorsa `requires` ile yetenek bağlanır.
- Kullanıcıya görünen her metin 6 ARB dosyasında; CI eşitliği denetler.
  Arama/sıralama için `foldForSearch` / `compareFolded` kullanın.
- Şema değişikliği: `schemaVersion` + adım adım migration + `drift_schemas`
  anlık görüntüsü + eski sürümlerden doğrudan geçiş testi
  (`docs/v3-migration-and-rollback.md`).
- Gizli anahtar, hesap veya kişisel veri repoya ve loglara yazılmaz.

## Sürüm yükseltme
1. `pubspec.yaml` `version: X.Y.Z+N` (N her yüklemede artar).
2. Ürün sürümü değişiyorsa `kCurrentProductVersion`.
3. Mağaza notu `docs/store/` altında 6 dilde.
4. CI yeşil → test APK ön sürümü otomatik (`closetnexa-vX.Y.Z-test`).
5. Play Console'a yükleme **yayıncı onayıyla** ve elle yapılır.

## Sorun giderme
- "Geçici olarak kullanılamıyor": `config/capabilities` ilgili yeteneği
  `true` mu? Fonksiyon logları (içerik loglanmaz, yalnız kod/süre).
- Golden farkı: önce görsel farkı inceleyin; tasarım değişmediyse font/
  sürüm kaynaklı olabilir, sebebi bulunmadan güncellemeyin.
- Migration hatası: `docs/v3-migration-and-rollback.md` geri alma adımları.
