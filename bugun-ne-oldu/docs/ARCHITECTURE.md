# Mimari — 1. aşama

## Katmanlar ve veri akışı

```
Compose ekranı ──► ViewModel (StateFlow) ──► Repository ──► Room DAO / DataStore / dosya deposu
                                         └─► (gerekirse) yöneticiler: BackupManager, AppLockManager, ReminderScheduler
```

UI hiçbir zaman DAO'ya erişmez. Ayrı UseCase sınıfı yalnızca gerektiğinde eklenecek; MVP'de iş kuralları
Repository/yöneticilerde toplanır (tek geliştiriciyle sürdürülebilirlik).

## Paketler (`com.magiclumos.bugunneoldu`)

| Paket | İçerik |
|---|---|
| `core/designsystem` | Renkler, Nunito Sans tipografi, şekiller (16–22 dp), ortak bileşenler |
| `core/time` | `AppClock` (tek zaman kaynağı), tarih biçimleri, hatırlatma zamanlaması |
| `core/text` | Türkçe-duyarsız arama normalleştirmesi |
| `domain` | `JournalEntry`, `Photo`, `Mood`, `EntryFilter`, `DaySummary` |
| `data/db` | Room varlıkları, DAO, veritabanı, migration listesi |
| `data/media` | Fotoğrafların uygulama özel klasörüne kopyalanması/silinmesi |
| `data/repo` | `JournalRepository` |
| `data/settings` | DataStore ayarları (hatırlatma, kilit, PIN türevi, deneme sayacı) |
| `data/backup` | ZIP dışa/içe aktarma |
| `security` | `PinHasher` (PBKDF2 + Keystore HMAC), `AppLockManager` |
| `reminder` | WorkManager işi, bildirim kanalı |
| `ui/*` | Ekranlar: home, editor, calendar, memories, detail (+ foto görüntüleyici), profile (+ veri, gizlilik, hakkında), lock |

## Ekran akışı

Alt menü: **Ana Sayfa · Takvim · Yeni Kayıt · Anılarım · Profilim**. Editör, detay, foto görüntüleyici ve
profil alt sayfaları tam ekran açılır (alt menü gizlenir). Kaydet → kayıt detayı. Bildirime dokunma → yeni kayıt.
Kilit açıkken içerik bileşim ağacında hiç bulunmaz; kilit açılınca gezinme durumu `SaveableStateHolder` ile geri gelir.

## Veri modeli (Room, şema v1 — `app/schemas`)

- `journal_entries`: `id` (UUID), `title`, `content`, `highlight` (günün en güzel anı), `entryDate` (takvim günü,
  epochDay), `createdAt`/`updatedAt` (epoch ms, UTC), `mood` (kalıcı anahtar, ör. `grateful`), `isFavorite`, `isDraft`,
  `searchText` (normalleştirilmiş arama metni). İndeksler: entryDate, isFavorite, mood, updatedAt.
- `media_attachments`: `id` (UUID), `entryId` → FK **ON DELETE CASCADE**, `localPath` (yalnızca dosya adı), `displayOrder`, `createdAt`.
- Ayarlar DataStore'da: `reminderEnabled/Hour/Minute`, `appLockEnabled`, `biometricEnabled`, PIN tuzu/özeti, deneme sayacı.

Kararlar:
- **UUID kimlikler**: yedekten geri yüklemede ve 3. aşamadaki eşitlemede çiftlenmeyi önler.
- **Takvim günü vs. zaman damgası**: `entryDate` saat diliminden bağımsız `LocalDate`; gece yarısı/yaz saati kayması olmaz.
- **Türkçe arama**: SQLite `LIKE` yalnızca ASCII'de harf duyarsız; bu yüzden `searchText` Türkçe küçük harfe çevrilip
  ı/ş/ğ/ü/ö/ç sadeleştirilerek saklanır, sorgu da aynı biçimde normalleştirilir; `%`/`_` kaçışlanır.
- **Fotoğraflar kopyalanır** (`filesDir/media`): URI izni geri alınsa veya galeriden silinse de anı kaybolmaz.
  Silmede önce satır (cascade), sonra dosya silinir; açılışta 1 saatten eski yetim dosyalar temizlenir.
- **Migration stratejisi**: `exportSchema = true`, `fallbackToDestructiveMigration` YOK. Her sürüm için
  `Migrations.ALL`'a migration + `MigrationTest`'e veri koruma testi eklenir.
- **Liste performansı**: Anılarım Paging 3 + Room `PagingSource` (30'luk sayfa), ay başlıkları `insertSeparators` ile.

## Otomatik kayıt (editör)

Yazmada 0,8 sn duraksama sonrası taslak (`isDraft = true`) yazılır; tüm yazma işlemleri tek `Mutex` ile sıralanır
(hızlı yazma + fotoğraf + Kaydet aynı anda çift kayıt oluşturamaz). Uygulama arka plana geçince (ON_STOP) hemen yazılır;
ekran kapanınca bekleyen değişiklik uygulama kapsamında tamamlanır; içi tamamen boşaltılan taslak silinir. Tamamlanmış
bir kayıt boşaltılarak silinmez (silmek için Sil). Süreç ölümünde taslak kimliği `SavedStateHandle`'da korunur.

## Kilit

PIN (4–6 rakam) → PBKDF2-HMAC-SHA256 (120.000 tekrar, 16 bayt tuz) → Android Keystore'daki dışa aktarılamayan anahtarla
HMAC → DataStore. 5 hatalı denemede 30 sn, sonra katlanarak (en çok 30 dk) bekleme. Arka plana geçişte kilitlenir;
uygulamanın kendi açtığı sistem seçicilerinden dönüşte bir kez muaf tutulur. Kilit açıkken `FLAG_SECURE`.
PIN unutulursa kurtarma yoktur: iki aşamalı onayla tüm veriler silinip kilit kaldırılır.

## Hatırlatma

WorkManager tek seferlik iş; her çalışma bir sonrakini yerel saate göre yeniden hesaplar (yaz/kış saati güvenli).
O gün kayıt varsa bildirim gösterilmez. Bildirim metni içerik göstermez. Tam dakika garantisi verilmez (arayüzde belirtilir).

## Gelecek aşamalara hazırlık (kodlanmadı)

UUID kimlikler, `updatedAt`, sürümlü yedek biçimi ve migration altyapısı; medya modeli yeni sütunlarla genişletilebilir.
