#!/usr/bin/env python3
"""Güncelleme rehberi (Word): python3 tools/docs/update_guide.py <çıktı.docx>"""
import sys
from docx import Document
from docx.shared import Pt, RGBColor, Cm
from docx.enum.text import WD_ALIGN_PARAGRAPH

NAVY = RGBColor(0x20, 0x38, 0x58); TEAL = RGBColor(0x1A, 0x9A, 0xA1)
doc = Document()
st = doc.styles["Normal"]; st.font.name = "Calibri"; st.font.size = Pt(11)
for s in doc.sections: s.left_margin = s.right_margin = Cm(2.2)

def h(t, lvl=1):
    p = doc.add_heading(t, lvl)
    for r in p.runs: r.font.color.rgb = NAVY if lvl == 1 else TEAL
def para(t, bold=False):
    p = doc.add_paragraph(); r = p.add_run(t); r.bold = bold; return p
def bullets(items, style="List Bullet"):
    for it in items: doc.add_paragraph(it, style=style)
def steps(items): bullets(items, "List Number")
def table(rows, header=True, widths=None):
    t = doc.add_table(rows=len(rows), cols=len(rows[0])); t.style = "Light Grid Accent 1"
    for i, row in enumerate(rows):
        for j, v in enumerate(row):
            c = t.cell(i, j); c.text = ""; r = c.paragraphs[0].add_run(str(v)); r.font.size = Pt(10)
            if header and i == 0: r.bold = True
    doc.add_paragraph()
def code(t):
    p = doc.add_paragraph(); r = p.add_run(t); r.font.name = "Consolas"; r.font.size = Pt(9.5)
def warn(t):
    p = doc.add_paragraph(); r = p.add_run("⚠ " + t); r.bold = True; r.font.color.rgb = RGBColor(0xC0, 0x39, 0x2B)

t = doc.add_heading("Stopwatch Shuffle / 5 Saniyelik Dünya", 0)
para("Güncelleme ve Yayın Rehberi — Magic Lumos Software", bold=True)
para("Sürüm 1.2.0 (sürüm kodu 3) · 24 Aralık 2026")

h("1. Temel bilgiler (her güncellemede gerekir)")
table([["Bilgi", "Değer"],
       ["Oyun adı", "Stopwatch Shuffle (Türkçe: 5 Saniyelik Dünya)"],
       ["Paket adı (uygulama kimliği)", "com.magiclumos.stopwatchshuffle — Play'e ilk yüklemeden sonra değiştirilemez"],
       ["Geliştirici", "Magic Lumos Software · magiclumossoftware@gmail.com"],
       ["Güncel sürüm", "1.2.0, sürüm kodu (versionCode) 3"],
       ["Yükleme anahtarı", "upload.jks (RSA 4096, 2 Mayıs 2054'e kadar) — takma ad: upload; şifre ANAHTAR_BILGISI.txt dosyasında"],
       ["Anahtar parmak izi (SHA-256)", "6E:26:E7:87:CD:B1:6A:A4:DB:64:A3:C8:F6:3C:E8:D8:17:4A:B5:3C:B6:9E:F0:35:C4:42:BA:38:54:C9:D9:63"],
       ["Gizlilik politikası adresi", "https://yorulmaz26.github.io/yorulmaz26/stopwatch-shuffle/privacy/"],
       ["Kaynak kod", "GitHub: yorulmaz26/yorulmaz26, dal ccr-97855c44-bv208j, klasör bes-saniyelik-dunya"],
       ["Uygulama içi ürünler", "remove_ads (Reklamları Kaldır, 2,99 USD), lives_refill (Canları Doldur, 0,99 USD)"]])
warn("Yükleme anahtarını (upload.jks + şifre) en az iki güvenli yerde saklayın. Anahtar olmadan güncelleme yayımlanamaz; kaybolursa Play Console > Kurulum > Uygulama imzalama bölümünden yükleme anahtarı sıfırlama istenir (günler sürebilir).")

h("İLK YAYIN: Play Console adım adım")
para("Bu bölüm oyunun Play'e ilk kez yüklenmesi içindir. Sonraki güncellemeler için 5. bölüme bakın.")
h("A. Uygulamayı oluşturma", 2)
table([["Alan", "Yazılacak / seçilecek"],
       ["Uygulama adı", "Varsayılan dil İngilizce ise: Stopwatch Shuffle · Türkçe ise: 5 Saniyelik Dünya"],
       ["Varsayılan dil", "Öneri: İngilizce (ABD). Çeviri olmayan dillerdeki kullanıcılar varsayılan dili görür; dünyada İngilizce daha çok anlaşılır."],
       ["Paket adı", "com.magiclumos.stopwatchshuffle"],
       ["Uygulama mı oyun mu", "Oyun"],
       ["Ücretsiz mi ücretli mi", "Ücretsiz (sonradan ücretliye çevrilemez; uygulama içi satın almalar bundan etkilenmez)"],
       ["Beyanlar", "Geliştirici Program Politikaları ve ABD ihracat yasaları kutularını işaretleyin (oyunda yalnızca standart HTTPS şifrelemesi var)"]])
h("B. Uygulama içeriği formları (Politika ve programlar > Uygulama içeriği)", 2)
table([["Form", "Yanıt"],
       ["Gizlilik politikası", "https://yorulmaz26.github.io/yorulmaz26/stopwatch-shuffle/privacy/"],
       ["Uygulama erişimi", "Tüm işlevler özel erişim gerektirmez (hesap, giriş yok)"],
       ["Reklamlar", "Evet, uygulamam reklam içeriyor"],
       ["İçerik derecelendirmesi (IARC)", "Kategori: Oyun. Şiddet: yalnızca gerçekçi olmayan çizgi film tehlikeleri (diken, testere), kan yok. Kullanıcılar arası iletişim yok, konum paylaşımı yok. Dijital ürün satın alma: EVET. Kumar / rastgele ödül kutusu: Hayır."],
       ["Hedef kitle ve içerik", "Oyun ayarı 'audience=child' (çocuklara uygun reklam). 13 yaş altı bir yaş grubu seçerseniz Aileler Politikası geçerli olur; bu ayarla uyumludur. Yalnızca 13+ seçerseniz ads.properties içinde audience=general yapılıp yeniden derlenmeli."],
       ["Veri güvenliği", "Veri toplanıyor ve paylaşılıyor (reklam SDK'sı nedeniyle): yaklaşık konum (IP), uygulama etkileşimleri, tanılama verileri, cihaz ya da diğer kimlikler. Amaç: reklam, analiz, dolandırıcılık önleme. Veriler aktarım sırasında şifreleniyor: Evet. Kullanıcı veri silme isteyebilir mi: oyun hesap tutmaz, veriler cihazdadır (oyun silinince silinir). Satın almalar: ödeme bilgisini Google Play işler, oyun toplamaz. Formu doldururken Google Mobile Ads SDK'nın güncel veri bildirimi sayfasını esas alın."],
       ["Reklam kimliği", "audience=child olduğu için reklam kimliği kullanılmıyor: Hayır"],
       ["Devlet / finans / sağlık / haber uygulaması", "Hayır"]])
h("C. Mağaza girişi (Büyüme > Mağaza varlığı > Ana mağaza girişi)", 2)
bullets(["Ad, kısa ve tam açıklama: 06_Store_Descriptions/<DİL>/store_listing_<dil>.md (6 dil, karakter sınırları kontrol edildi).",
         "Uygulama simgesi 512×512: 04_PlayStore/App_Icon/app_icon_512.png",
         "Özellik grafiği 1024×500: 04_PlayStore/Feature_Graphics/feature_graphic_en.png (Türkçe giriş için feature_graphic_tr.png)",
         "Telefon ekran görüntüleri (8 adet, her dil için ayrı): 04_PlayStore/Phone_Screenshots/<DİL>/",
         "Tablet ekran görüntüleri: 04_PlayStore/Tablet_7_Inch ve Tablet_10_Inch",
         "Tanıtım videosu (isteğe bağlı): videoyu YouTube'a yükleyip bağlantısını girin (05_Trailers).",
         "Kategori: Oyun > Arcade. Etiketler (en fazla 5): Platformer, Runner, Casual, Offline, Single player.",
         "İletişim e-postası: magiclumossoftware@gmail.com"])
h("D. Yayın sırası", 2)
steps(["Dahili test: AAB'yi yükleyin, kendi Gmail adresinizi test listesine ekleyin, oyunu Play'den kurup deneyin.",
       "Uygulama içi ürünleri oluşturun (3. bölüm) ve lisans testiyle satın almaları deneyin (4. bölüm).",
       "Kapalı test: aynı sürümü kapalı teste tanıtın. Kişisel hesap 13 Kasım 2023'ten sonra açıldıysa üretim için en az 12 testçinin 14 gün kesintisiz katılımı gerekir (birkaç fazla kişi ekleyin).",
       "Üretim erişimi başvurusu, ardından üretim sürümü (aşamalı: önce %10–20)."])
warn("Reklam kimlikleri şu an Google'ın DENEME kimlikleridir: reklamlarda 'Test Ad' yazar ve gelir oluşmaz. Test kanalları için sorun değil; üretime çıkmadan önce AdMob'da uygulamayı oluşturup gerçek kimlikleri ads.properties dosyasına yazdırın ve sürüm kodunu artırarak yeniden derleyin (8. bölüm ve REKLAM_REHBERI.md).")

h("2. Bu sürümde (1.2.0) neler değişti?")
bullets(["Reklamları Kaldır (tek seferlik satın alma): menülerdeki banner ve bölüm arası reklamlar kalıcı olarak kalkar. Ödül veren isteğe bağlı reklamlar (ör. +1 can) oyuncu isterse kullanılmaya devam eder.",
         "Canları Doldur (tekrar alınabilir satın alma): canları hemen 3/3 yapar. Canlar penceresinde ve Mağaza > Canlar bölümünde görünür.",
         "Satın Alımları Geri Yükle düğmesi (Mağaza ve Ayarlar): telefon değişince ya da oyun yeniden kurulunca reklamsız sürüm geri gelir.",
         "Fiyatlar oyuna yazılı değildir: Play Console'da belirlediğiniz fiyat oyuncunun para biriminde otomatik görünür.",
         "Güvenlik: reklamsız sürüm her açılışta Google Play'den doğrulanır (iade edilirse kalkar); can paketi önce Play'de tüketilir, sonra verilir; aynı satın alma iki kez işlenmez; bekleyen ödemeler onaylanınca verilir.",
         "6 dilde yeni metinler, güncellenmiş gizlilik politikası (web sayfası da güncellendi) ve mağaza açıklamaları.",
         "Google Play Billing Library 9.2.1 (Google Play'in istediği en düşük sürüm: 8)."])

h("3. Play Console'da uygulama içi ürünleri oluşturma")
para("Ürünler, satın alma kitaplığı içeren bir sürüm (1.2.0) en az bir kanala (dahili test yeterli) yüklendikten sonra oluşturulabilir.")
steps(["Play Console > uygulamanız > Para kazanma > Ürünler > Uygulama içi ürünler (ya da 'Tek seferlik ürünler') bölümünü açın.",
       "Ödeme profili yoksa önce oluşturun (Ayarlar > Ödeme profili): banka hesabı ve vergi bilgileri istenir.",
       "'Ürün oluştur' → Ürün kimliği: remove_ads (birebir bu yazımla). Ad: Reklamları Kaldır / Remove Ads. Açıklama: Menülerdeki ve bölüm arasındaki reklamları kalıcı olarak kaldırır.",
       "Fiyat: varsayılan fiyatı 2,99 USD girin; 'Diğer ülkelerin fiyatlarını otomatik ayarla' (döviz kuru ve yerel vergilerle Play hesaplar) seçeneğini açık bırakın. Türkiye fiyatını Play'in önerdiği TL tutarı olarak bırakabilir ya da yuvarlayabilirsiniz. Kaydedin ve ETKİNLEŞTİRİN.",
       "İkinci ürün: kimlik lives_refill. Ad: Canları Doldur / Refill Lives. Açıklama: Canlarını hemen doldurur. Varsayılan fiyat 0,99 USD (diğer ülkeler otomatik). Kaydedin ve etkinleştirin.",
       "Ürün adlarını diğer dillerde de girebilirsiniz (Çeviri ekle); oyunun içindeki düğme metinleri zaten 6 dilde hazır."])
table([["Ürün kimliği", "Tür (kodda)", "Ne yapar", "Fiyat (onaylandı)"],
       ["remove_ads", "Tek seferlik, tüketilmez", "Banner ve bölüm arası reklamları kalıcı kaldırır", "2,99 USD (diğer ülkeler Play'in otomatik yerel fiyatı)"],
       ["lives_refill", "Tekrar alınabilir, tüketilir", "Canları 3/3 yapar", "0,99 USD (diğer ülkeler otomatik)"]])
warn("Ürün kimlikleri koddakiyle birebir aynı olmalı: remove_ads ve lives_refill. Farklı yazılırsa satın alma düğmeleri 'Mağaza yükleniyor...' olarak kalır.")

h("4. Satın almaları ücretsiz deneme (lisans testi)")
steps(["Play Console > Ayarlar (tüm uygulamalar) > Lisans testi: kendi Gmail adresinizi ve test eden kişileri ekleyin, 'Test yanıtı: RESPOND_NORMALLY' kalsın.",
       "Dahili test kanalına 1.2.0'ı yükleyin, telefonunuzda dahili test bağlantısından güncelleyin.",
       "Mağaza ekranında 'Reklamları Kaldır'a basın: ödeme penceresinde 'Test kartı, her zaman onaylanır' görünür; ücret alınmaz.",
       "Kontrol edin: banner kalkmalı, bölüm sonunda tam ekran reklam çıkmamalı, '+1 can' gibi ödüllü reklam düğmeleri kalmalı.",
       "Canlar bittiğinde 'Hemen doldur' ile can paketini deneyin; ayrıca 'Test kartı, bir süre sonra onaylanır' ile bekleyen ödemeyi deneyin.",
       "Oyunu kaldırıp yeniden kurun ve 'Satın Alımları Geri Yükle'ye basın: reklamsız sürüm geri gelmeli.",
       "Play Console > Siparişler'den test satın almasını iade edin; oyunu yeniden açınca reklamlar geri gelmeli."])

h("5. Güncelleme yayımlama (her yeni sürümde)")
steps(["Kod değişikliklerini yaptırın (ör. Claude'a): 'Oyuna şunu ekle' deyip değişikliklerin bitmesini bekleyin.",
       "Sürüm kodunu artırın: android/build.gradle.kts dosyasında versionCode bir artmalı (3 → 4), versionName yeni sürüm olmalı (1.2.0 → 1.2.1 ya da 1.3.0). Play aynı sürüm kodunu ikinci kez kabul etmez.",
       "İmzalı paket derleyin: proje klasörüne upload.jks dosyasını ve aşağıdaki keystore.properties dosyasını koyup derleme komutunu çalıştırın. Bunu Claude'a da yaptırabilirsiniz: anahtar ZIP'ini sohbete ekleyip 'imzalı AAB derle' demeniz yeterli.",
       "Play Console > Test ve yayın > (Dahili test / Kapalı test / Üretim) > Yeni sürüm oluştur > AAB'yi yükleyin.",
       "Sürüm notlarını girin (aşağıda 6 dilde hazır metin var) ve 'Sürümü incele' → 'Yayınlamaya başla'.",
       "Üretime aşamalı yayın önerilir: önce %10–20, sorun yoksa %100."])
para("keystore.properties dosyasının içeriği (şifreyi ANAHTAR_BILGISI.txt'den alın; bu dosya asla GitHub'a eklenmez):", bold=True)
code("storeFile=upload.jks\nstorePassword=ŞİFRE\nkeyAlias=upload\nkeyPassword=ŞİFRE")
para("Derleme komutu (proje klasöründe):", bold=True)
code("./gradlew :android:bundleRelease\nÇıktı: android/build/outputs/bundle/release/android-release.aab")

h("6. Play Console formlarında bu sürüm için değişenler")
table([["Form", "Ne yapılmalı"],
       ["Uygulama içeriği > Gizlilik politikası", "Adres aynı kalır; sayfa 23 Aralık 2026'da satın alma bilgisiyle güncellendi."],
       ["Uygulama içeriği > Reklamlar", "'Evet, reklam içeriyor' kalır."],
       ["İçerik derecelendirmesi (IARC)", "Anketi yeniden açın: 'Uygulama içi satın alma / dijital ürün satın alma' sorusuna EVET deyin. Mağaza sayfasında 'Uygulama içi satın alma içerir' yazısı çıkar."],
       ["Veri güvenliği", "Ödemeleri Google Play işler; oyun ödeme bilgisi toplamaz ve satın alma bilgisini geliştiriciye göndermez (yalnızca cihazda saklar). Google'ın tanımına göre yalnızca cihazda işlenen veri 'toplanan' sayılmaz. Reklam SDK'sı satırları aynen kalır. Formu doldururken Play Console'daki güncel açıklamayı esas alın."],
       ["Hedef kitle ve içerik", "13 yaş altı seçiliyse Aileler Politikası geçerlidir: satın almalar açıkça etiketli ve isteğe bağlıdır (oyunda öyle); oyuna 'ebeveyn onayı' eklemek gerekmez, Google Play'in kendi satın alma onayı (aile kütüphanesi / satın alma doğrulaması) geçerlidir."],
       ["Mağaza girişi", "6 dildeki açıklamalarda 'gerçek parayla satın alma yoktur' cümlesi 'isteğe bağlı uygulama içi satın almalar' olarak değiştirildi; yeni metinleri RELEASE_PACKAGE/06_Store_Descriptions klasöründen kopyalayın."]])

h("7. Sürüm notları")
para("İlk yayın (1.2.0) için — Play Console'daki sürüm notları kutusuna dil etiketleriyle birlikte yapıştırın:", bold=True)
code("""<tr-TR>
İlk sürüm! 500 bölüm, 10 harita ve her 5 saniyede değişen 10 dünya kuralı. Sonsuz Dünya modu, 20 karakter, görevler ve başarılar. 6 dilde, internetsiz oynanır.
</tr-TR>
<en-US>
First release! 500 levels, 10 maps and 10 world rules that change every 5 seconds. Endless World mode, 20 characters, missions and achievements. Available in 6 languages and playable offline.
</en-US>
<de-DE>
Die erste Version ist da! 500 Level, 10 Karten und 10 Weltregeln, die sich alle 5 Sekunden ändern. Dazu der Modus „Endlose Welt“, 20 Figuren, Aufgaben und Erfolge. In 6 Sprachen verfügbar und offline spielbar.
</de-DE>
<it-IT>
Prima versione! 500 livelli, 10 mappe e 10 regole del mondo che cambiano ogni 5 secondi. Modalità Mondo Infinito, 20 personaggi, missioni e obiettivi. Disponibile in 6 lingue e giocabile offline.
</it-IT>
<fr-FR>
Première version ! 500 niveaux, 10 cartes et 10 règles du monde qui changent toutes les 5 secondes. Mode Monde infini, 20 personnages, missions et succès. Disponible en 6 langues et jouable hors ligne.
</fr-FR>
<es-ES>
¡Primera versión! 500 niveles, 10 mapas y 10 reglas del mundo que cambian cada 5 segundos. Modo Mundo Infinito, 20 personajes, misiones y logros. Disponible en 6 idiomas y se juega sin internet.
</es-ES>""")
para("Play yalnızca mağaza girişine eklenmiş dillerin notlarını kabul eder; eklenmemiş bir dilin bloğunu silin. Sonraki güncellemelerde kısa bir 'yenilikler' metni yazın (her dil en fazla 500 karakter).")

h("8. Gelir için kalan ayarlar")
bullets(["AdMob: hesabınızda uygulamayı com.magiclumos.stopwatchshuffle paket adıyla ekleyin; ödüllü, geçiş ve banner reklam birimlerini oluşturup kimlikleri ads.properties dosyasına yazdırın (şu an Google'ın deneme kimlikleri var, gelir oluşmaz). Ayrıntı: REKLAM_REHBERI.md.",
       "app-ads.txt: AdMob'un verdiği satırı geliştirici web sitenizin köküne koyun (Play'deki web sitesi alanına yazdığınız alan adı).",
       "Ödeme profili: uygulama içi satın alma geliri için Play Console'da ödeme profili ve banka hesabı gerekir."])

h("9. Yayın öncesi kontrol listesi")
bullets(["Sürüm kodu artırıldı mı?", "AAB yükleme anahtarıyla imzalı mı (Play Console yüklemede hata vermezse imza doğrudur)?",
         "remove_ads ve lives_refill ürünleri Play Console'da etkin mi?", "Lisans testiyle satın alma, iptal, bekleyen ödeme ve geri yükleme denendi mi?",
         "IARC anketinde uygulama içi satın alma işaretlendi mi?", "Mağaza açıklamaları yeni metinlerle güncellendi mi?",
         "Gerçek AdMob kimlikleri girildi mi (gelir için)?", "Dahili testte açılış, dokunma, can sayacı, dil değişimi ve yazı boyutları gerçek telefonda kontrol edildi mi?"], "List Bullet")

h("10. Dosyaların yerleri")
table([["Ne", "Nerede"],
       ["Play'e yüklenecek paket", "RELEASE_PACKAGE/01_Game_Build/AAB/stopwatch-shuffle-1.2.0-signed-upload.aab (yükleme anahtarıyla imzalı)"],
       ["Telefona kurulacak test paketi", "RELEASE_PACKAGE/01_Game_Build/APK/stopwatch-shuffle-1.2.0-signed.apk"],
       ["Reklam kimlikleri", "ads.properties (proje ana klasörü)"],
       ["Mağaza metinleri (6 dil)", "RELEASE_PACKAGE/06_Store_Descriptions/<DİL>/"],
       ["Görseller ve videolar", "RELEASE_PACKAGE/04_PlayStore, 05_Trailers, 07_Social_Media"],
       ["Gizlilik politikası metni", "RELEASE_PACKAGE/09_Privacy_And_Legal/ (web: GitHub gh-pages dalı)"],
       ["Yayın ve reklam rehberleri", "docs/play_store/YAYIN_REHBERI.md, REKLAM_REHBERI.md"],
       ["Satın alma kodu", "core/.../billing/Billing.kt (kurallar), android/.../AndroidBilling.kt (Google Play)"],
       ["Ayarlar (can süresi, fiyat dışı değerler)", "core/.../GameConfig.kt"]])

h("11. Sık sorulanlar")
for q, a in [("Ürün fiyatını sonradan değiştirebilir miyim?", "Evet, Play Console'dan istediğiniz an; oyunu güncellemeniz gerekmez."),
             ("Reklamsız sürümü alan oyuncu ödüllü reklam görür mü?", "Yalnızca kendisi 'Reklam izle' düğmesine basarsa. Zorunlu reklam görmez."),
             ("Oyuncu telefon değiştirirse?", "Aynı Google hesabıyla oyunu kurup 'Satın Alımları Geri Yükle'ye basar (oyun açılışta da otomatik kontrol eder)."),
             ("İade edilen satın almalar?", "Reklamsız sürüm iade edilirse oyunun bir sonraki açılışında reklamlar geri gelir. Can paketi kullanıldığı için geri alınmaz."),
             ("Yeni ürün eklemek istersem?", "Önce Play Console'da ürünü oluşturun, sonra kodda Products listesine aynı kimliği ekletip yeni sürüm yayımlayın.")]:
    para(q, bold=True); para(a)

doc.save(sys.argv[1]); print("tamam", sys.argv[1])
