# Işık Yolu (Prismway) — Gizlilik Politikası

Son güncelleme: 15 Aralık 2026

Bu politika, Magic Lumos Software tarafından geliştirilen Android oyunu **Işık Yolu (Prismway)** için geçerlidir
(paket adı `com.isikyolu.game`). Oyun içinde Ayarlar > Gizlilik Politikası bölümünde bu metnin kısa hâli bulunur.

## Oyunun kendisi

- Hesap açtırmaz; ad, e-posta, telefon numarası gibi kişisel bilgi istemez.
- İlerleme, yıldızlar, ayarlar, dil seçimi, canlar, oyun içi para, oyun içi ürünler ve reklam sıklığı sayaçları (son
  reklamın ne zaman gösterildiği, isteğe bağlı videoların kaç kez izlendiği) cihazında saklanır. Bize gönderilmez;
  bizim bir sunucumuz yoktur.
- Cihazında Android yedeklemesi açıksa bu oyun verileri (kayıt dosyası ve dil seçimi) kendi Google hesabındaki Android
  yedeğine de girebilir ve yeni bir cihaza geri yüklenebilir. Bu yedek Google tarafından, Google'ın koşullarıyla
  yönetilir; bizim erişimimiz yoktur. Yedeklemeyi Android ayarlarından kapatabilirsin.
- Can sisteminin süre hesabı için cihazın kendi saatleri (sistem saati, açılıştan beri geçen süre ve varsa ağ saati)
  ile yeniden başlatma sayacı cihazda okunur. Bu bilgiler bize gönderilmez (yalnızca kayıt dosyasının parçası olarak
  yukarıdaki Android yedeğine girebilir).
- Oyun internet olmadan da tamamen oynanır.
- Uygulama içi satın alma yoktur. Marketteki ürünler yalnızca oyunda kazanılan oyun parasıyla (kristal ve Prizma Taşı)
  alınır; gerçek para kullanılmaz.

## Reklamlar (Google AdMob)

İnternet bağlantısı varken oyun Google AdMob ile reklam gösterir:
- bazı ekranların altında banner,
- bölüm aralarında, sınırlı sıklıkta geçiş reklamı,
- isteğe bağlı ödüllü video.

Google Mobile Ads SDK, Google'ın yayımladığı bilgiye göre şu verileri reklam, analiz ve kötüye kullanımı önleme
amacıyla otomatik olarak toplar ve paylaşır:
- IP adresi (cihazın genel konumunu tahmin etmek için kullanılabilir),
- ürün etkileşimleri (uygulamanın açılması, dokunmalar, video izlemeleri),
- tanılama bilgileri (çökme kayıtları, açılış süresi, donma oranı, enerji kullanımı),
- cihaz ve hesap kimlikleri (Android reklam kimliği, uygulama grubu kimliği ve varsa cihazda oturum açılmış hesaplarla
  ilgili diğer kimlikler).

Bu veriler aktarım sırasında şifrelenir (TLS). Google'ın verileri nasıl kullandığı:
https://policies.google.com/technologies/ads

## İzin ve seçimlerin

- Avrupa Ekonomik Alanı, İngiltere ve İsviçre gibi gereken bölgelerde reklamlardan önce Google'ın izin formu (User
  Messaging Platform) gösterilir.
- Bu bölgelerde seçimini istediğin zaman oyundaki Ayarlar > **Reklam Gizlilik Seçenekleri** ile değiştirebilirsin
  (düğme yalnızca izin gereken bölgelerde görünür).
- Reklam kimliğini Android Ayarlar > Gizlilik > Reklamlar bölümünden sıfırlayabilir ya da silebilirsin.
- Ödüllü videoları izlemek tamamen isteğe bağlıdır.

## Çocuklar

Oyun genel kitleye yöneliktir ve özellikle çocuklara yönelik değildir. Reklam içeriği "PG" (ebeveyn rehberliği; yetişkin içeriği yok) düzeyiyle
sınırlandırılmıştır. Oyun bilerek 13 yaşından küçük çocuklardan kişisel veri toplamaz.

## Verilerin silinmesi

Oyunun kendi verileri yalnızca cihazındadır. Ayarlar > İlerlemeyi Sıfırla; ilerlemeni, oyun parasını ve
ürünlerini siler. Uygulamayı kaldırmak oyunun cihazdaki bütün
verilerini siler; Android yedeğindeki kopya, Google hesabının yedekleme ayarlarından silinebilir.
Google'ın reklamla ilgili verileri için yukarıdaki Google bağlantısını kullanabilirsin.

## Değişiklikler

Bu politika değişirse güncel hâli bu adreste yayımlanır ve "Son güncelleme" tarihi değişir.

## İletişim

Magic Lumos Software — magiclumossoftware@gmail.com

---
*Yayıncı notu:* Bu metin ve diğer 5 dil https://yorulmaz26.github.io/yorulmaz26/prismway/privacy/ adresinde yayında (GitHub Pages, `gh-pages` dalı).
Metin değişirse `RELEASE_PACKAGE/09_Privacy_And_Legal/privacy_policy_<dil>.md` dosyalarını güncelle,
`python3 tools/magaza/privacy_site.py --out <gh-pages çalışma kopyası>` ile sayfaları üret ve `gh-pages` dalına gönder.
Oyun bu adresi varsayılan kullanır ("Web'de Aç" seçili dilin sayfasını açar); başka adres için `privacyPolicyUrl=`.
