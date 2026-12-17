# Sürüm notları

## 2.0.0 (versionCode 3) — Hesap, bulut, Premium, AI ve 6 dil

**Yeni (hepsi isteğe bağlı; hesapsız kullanım aynen devam eder)**
- Google ile isteğe bağlı hesap; e-posta adresi saklanmaz.
- Onaylı, şifreli bulut yedekleme ve cihazlar arası eşitleme. Çakışmada iki sürüm de saklanır (“çakışma kopyası”);
  silme ile düzenleme çakışırsa düzenleme korunur.
- Karar Ver Premium aboneliği: sınırsız kendi şablonu, geçmişi CSV olarak dışa aktarma, Orman ve Lavanta çark temaları,
  otomatik arka plan eşitleme, AI yardımcısı. Satın alma sunucuda doğrulanır; geri yükleme ve abonelik yönetimi bağlantısı.
- AI yardımcısı: seçenek, artı/eksi ve ölçüt fikirleri, karar özeti. Yalnızca sen istediğinde ve neyin gönderileceğini
  gördükten sonra çalışır; karar vermez, belirsizliği belirtir; sağlık/hukuk/finans/güvenlik konularında yalnızca uzmana
  sorulacak sorular önerir.
- Diller: Türkçe, English, Deutsch, Français, Español, Italiano (Android 13+ uygulama dili ayarı).
- Hesap ekranı: sunucudaki verileri indirme (JSON), hesabı kalıcı silme, oturumu kapatma.
- İsteğe bağlı anonim kullanım istatistikleri (varsayılan kapalı; içerik gönderilmez).

**Değişenler**
- Yeni izinler: `INTERNET`, `ACCESS_NETWORK_STATE` (yalnızca hesap özellikleri için kullanılır).
- Ücretsiz sürümde yeni kendi şablonu sınırı 10 (yalnızca Premium sunulan derlemelerde; mevcut şablonlar etkilenmez).
- Veritabanı v3: kayıtlara eşitleme kimliği eklendi; tüm veriler korunur.

**Düzeltilenler**
- (Geliştirme sırasında bulundu) Senkronizasyonda silinen kaydın eski sürümüyle geri gelmesi engellendi.

**Play “Yenilikler” (≤ 500):** 6 dilde metinler: `docs/store/MAGAZA_METINLERI.md`.

## 1.1.0 (versionCode 2) — Gelişmiş karar araçları

**Yeni**
- Kendi şablonlarını oluştur, düzenle, çoğalt ve sil; kategoriye göre düzenle.
- Karşılaştırmada ölçüt grupları, “neden önemli?” notları, grafik, tablo ve hassasiyet analizi.
- Artı/Eksi analizi: önem dereceli maddeler, yan yana karşılaştırma.
- Karar günlüğü: durum, sonradan değerlendirme notu ve isteğe bağlı hatırlatma.
- Geçmişte tür, kategori, durum ve tarih filtreleri; basit istatistikler.
- Kararlarını önizlemeyle paylaş; özel notlar varsayılan olarak paylaşılmaz.
- Çark renk temaları ve seçeneklere emoji.

**Uyumluluk**: Önceki sürümdeki tüm kararlar otomatik ve kayıpsız taşınır. Uygulama hâlâ tamamen çevrimdışıdır;
hesap, reklam veya analitik yoktur. Yeni izin: bildirim (yalnızca hatırlatma kurarsan, isteğe bağlı).

## Play Store güncelleme metni (“Bu sürümdeki yenilikler”, ≤ 500 karakter)

```
• Kendi şablonlarını oluştur ve çoğalt
• Karşılaştırmada grafik, tablo ve hassasiyet analizi
• Yeni: Artı/Eksi analizi
• Karar günlüğü ve isteğe bağlı değerlendirme hatırlatması
• Geçmişte filtreler ve basit istatistikler
• Önizlemeli paylaşım (özel notlar varsayılan olarak paylaşılmaz)
• Çark renk temaları ve emoji
Eski kararların olduğu gibi korunur. Hâlâ çevrimdışı, hesapsız ve reklamsız.
```

## 1.0.0 (versionCode 1) — MVP
Hızlı Seçim (çark / anında), Evet/Hayır, Kararını Karşılaştır, Geçmiş, Ayarlar, çevrimdışı.
