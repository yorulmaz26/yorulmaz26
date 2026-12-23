import json, sys
from docx import Document
from docx.shared import Pt, RGBColor, Cm
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT

OUT = sys.argv[1]; STORE = sys.argv[2]
d = Document()
st = d.styles['Normal']; st.font.name = 'Calibri'; st.font.size = Pt(11)
for s in d.sections:
    s.left_margin = s.right_margin = Cm(2.2); s.top_margin = s.bottom_margin = Cm(2)
NAVY = RGBColor(0x1A, 0x1F, 0x55); ORANGE = RGBColor(0xE8, 0x74, 0x2A)

def h(text, lvl=1):
    p = d.add_heading(text, level=lvl)
    for r in p.runs: r.font.color.rgb = NAVY if lvl > 1 else ORANGE
def para(text, bold=False, italic=False):
    p = d.add_paragraph(); r = p.add_run(text); r.bold = bold; r.italic = italic; return p
def bullets(items, style='List Bullet'):
    for it in items:
        p = d.add_paragraph(style=style)
        if isinstance(it, tuple):
            r = p.add_run(it[0]); r.bold = True; p.add_run(it[1])
        else: p.add_run(it)
def steps(items):
    for n, it in enumerate(items, 1):
        p = d.add_paragraph()
        p.paragraph_format.left_indent = Cm(0.9); p.paragraph_format.first_line_indent = Cm(-0.6)
        p.paragraph_format.space_after = Pt(3)
        r = p.add_run(f'{n}. '); r.bold = True; r.font.color.rgb = ORANGE
        p.add_run(it)
def code(text):
    p = d.add_paragraph(); r = p.add_run(text); r.font.name = 'Consolas'; r.font.size = Pt(9.5)
    p.paragraph_format.left_indent = Cm(0.6)
def table(rows, header=True, widths=None):
    t = d.add_table(rows=len(rows), cols=len(rows[0])); t.style = 'Light Grid Accent 1'; t.alignment = WD_TABLE_ALIGNMENT.CENTER
    for i, row in enumerate(rows):
        for j, val in enumerate(row):
            c = t.cell(i, j); c.text = ''
            r = c.paragraphs[0].add_run(str(val)); r.font.size = Pt(9.5)
            if header and i == 0: r.bold = True
            if widths: c.width = Cm(widths[j])
    d.add_paragraph()
def note(text, label='Önemli: '):
    p = d.add_paragraph(); r = p.add_run(label); r.bold = True; r.font.color.rgb = ORANGE; p.add_run(text)

# --- Kapak
t = d.add_paragraph(); t.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = t.add_run('Gezegen Kaçışı – Planet Gap'); r.bold = True; r.font.size = Pt(26); r.font.color.rgb = NAVY
t = d.add_paragraph(); t.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = t.add_run('Google Play Güncelleme Rehberi'); r.font.size = Pt(18); r.font.color.rgb = ORANGE
t = d.add_paragraph(); t.alignment = WD_ALIGN_PARAGRAPH.CENTER
t.add_run('Sürüm 3.1 (sürüm kodu 14) · Magic Lumos Software · 23 Aralık 2026').italic = True
d.add_paragraph()
para('Bu belge, oyunun 3.1 güncellemesini ve sonraki tüm güncellemeleri Google Play\'e göndermek için gereken her şeyi adım adım anlatır: uygulama içi satın alma ürünlerinin oluşturulması, imzalı paket (AAB) üretimi, Play Console\'a yükleme, gizlilik ve veri güvenliği beyanları, mağaza metinleri ve test.')

h('Hızlı özet: 3.1 güncellemesini göndermek için sıra', 2)
steps([
    'Play Console › Para kazanma › Ürünler › Uygulama içi ürünler: "remove_ads" ve "lives_refill" ürünlerini oluşturup etkinleştirin (bölüm 3).',
    'Lisans test kullanıcılarını ekleyin (bölüm 6) — test satın almaları ücret almaz.',
    'İmzalı AAB hazır: PlanetGap_3.1_14_signed.aab (sonraki güncellemelerde imzalama: bölüm 4).',
    'Kapalı test kanalına yeni sürüm oluşturun, AAB\'yi yükleyin, 6 dildeki sürüm notlarını yapıştırın (bölüm 5 ve 9).',
    'Uygulama içeriği › Veri güvenliği formunu satın alma bilgisiyle güncelleyin (bölüm 7).',
    'Test cihazında satın almaları deneyin, sonra sürümü incelemeye gönderin.',
])

# 1
h('1. Bu güncellemede neler değişti (3.0 → 3.1)')
bullets([
    ('Reklamsız sürüm: ', 'Ayarlar › Satın alımlar › "REKLAMLARI KALDIR". Tek seferlik ödeme; banner ve tam ekran (geçiş) reklamlar kalıcı olarak kapanır. İsteğe bağlı ödüllü videolar (+1 can, 2 kat ödül) kalır; kullanıcı isterse izler.'),
    ('Canları doldur: ', 'Canlar bitince açılan pencerede "CANLARI DOLDUR · fiyat" düğmesi. Tüketilebilir ürün: her alındığında canlar en fazlaya (4) çıkar; varsa saat hilesi cezası da silinir.'),
    ('Satın alımları geri yükle: ', 'Ayarlar\'da düğme. Oyun yeniden kurulunca ya da yeni telefona geçilince reklamsız sürüm Google Play\'den okunup geri gelir. Oyun her açılışta da kendiliğinden kontrol eder.'),
    ('Güvenli işleyiş: ', 'Reklamsız sürüm satın alınınca Google Play\'e onaylanır (onaylanmayan satın alım 3 gün içinde Google tarafından iade edilir). Can doldurma önce tüketilir, tüketim başarılı olunca canlar verilir; böylece aynı ödeme iki kez sayılmaz, uygulama kapanırsa bir sonraki açılışta tamamlanır. Bekleyen ödemelerde (ör. nakit ödeme) ürün ödeme tamamlanınca verilir. İade edilen reklamsız sürüm bir sonraki açılışta kalkar.'),
    ('Teknik: ', 'Google Play Faturalandırma Kitaplığı 8.3.0; com.android.vending.BILLING izni kitaplıkla gelir. Sürüm kodu 14, sürüm adı 3.1. Yeni metinler 6 dile çevrildi (çeviri denetimi: 186 anahtar, eksik 0). 25 birim testi geçti; lint hatası yok.'),
    ('Değişmeyenler: ', 'Paket adı com.magiclumos.planetgap, oyun içi para ve araçlar (gerçek parayla satılmaz), oyun kayıtları. 3.0\'dan güncelleyen oyuncuların ilerlemesi korunur.'),
])

# 2
h('2. Gerekli dosyalar ve bilgiler')
table([
    ['Ne', 'Nerede', 'Not'],
    ['Kaynak kod', 'GitHub: yorulmaz26/yorulmaz26, dal ccr-71559862-t6h57c, klasör GezegenKacisi/', 'Tüm değişiklikler bu dalda'],
    ['Yükleme anahtarı', 'upload-keystore-planetgap.jks (sizde)', 'Depoda ve pakette YOK. Kaybetmeyin.'],
    ['Anahtar şifresi', 'ANAHTAR_BILGISI.txt (sizde)', 'Takma ad: upload'],
    ['Anahtar parmak izi (SHA-256)', '15:E0:5E:92:95:3E:D0:4A:2F:C7:65:3C:F6:83:F3:EC:FD:8A:DA:C6:8F:0D:C5:48:C4:76:42:5A:9F:11:7D:87', 'Play Console › Uygulama bütünlüğü\'nde görünen yükleme sertifikasıyla aynı olmalı'],
    ['Gizlilik politikası', 'https://yorulmaz26.github.io/yorulmaz26/planetgap/privacy/', 'Satın alma bölümü eklendi (yayında)'],
    ['İletişim e-postası', 'magiclumossoftware@gmail.com', 'Play Console geliştirici iletişimiyle aynı olmalı'],
    ['Mağaza metinleri (6 dil)', 'RELEASE_PACKAGE/06_Store_Descriptions', '3.1 sürüm notları dahil'],
    ['Görseller ve fragmanlar', 'RELEASE_PACKAGE/03_Logos, 04_PlayStore, 05_Trailers', 'Değişmedi'],
], widths=[4, 7.5, 5])

# 3
h('3. Play Console\'da uygulama içi ürünleri oluşturma')
para('Ürün kimlikleri koddakiyle birebir aynı olmalıdır; sonradan değiştirilemez. Ürünler, uygulamanın en az bir sürümü (BILLING izniyle) bir test kanalına yüklendikten sonra oluşturulabilir. Gerekirse önce 3.1 AAB\'yi kapalı teste yükleyin, sonra ürünleri oluşturun.')
table([
    ['Ürün kimliği', 'Tür', 'Ad', 'Fiyat (TR / ABD) — onaylandı', 'Açıklama'],
    ['remove_ads', 'Tek seferlik ürün, tüketilmez', 'Reklamsız Sürüm / Ad-free version', '₺149,99 / 2,99 $', 'Banner ve tam ekran reklamları kalıcı olarak kaldırır.'],
    ['lives_refill', 'Tek seferlik ürün, tüketilebilir', 'Canları Doldur / Refill lives', '₺29,99 / 0,99 $', 'Canları hemen en fazlaya doldurur.'],
], widths=[2.6, 3.2, 3.6, 3.2, 4.4])
steps([
    'Play Console › uygulamanız › Para kazanma › Ürünler › Tek seferlik ürünler (eski adı: Uygulama içi ürünler) › Ürün oluştur.',
    'Ürün kimliğine tam olarak remove_ads yazın. Adı ve açıklamayı girin (isterseniz her dil için çeviri ekleyin).',
    'Satın alma seçeneği / fiyat: Türkiye için ₺149,99 (remove_ads) ve ₺29,99 (lives_refill); ABD için 2,99 $ ve 0,99 $ girin. Play diğer ülkeler için yerel fiyatları önerir; onaylayın.',
    'Ürünü Kaydedin ve Etkinleştirin (Active). Etkin olmayan ürün oyunda görünmez.',
    'Aynısını lives_refill için yapın. Play Console bu ürünü "tüketilebilir" diye ayrıca sormaz; tüketme işini oyun yapar.',
    'Birkaç dakika (bazen birkaç saat) sonra ürünler oyunda fiyatlarıyla görünür. Fiyat görünmüyorsa: ürün etkin mi, test hesabı lisans testçisi mi, uygulama Play\'den mi kuruldu kontrol edin.',
])
note('Oyun fiyatı Google Play\'den alır; fiyatı değiştirmek için uygulamayı güncellemeniz gerekmez, Play Console\'dan değiştirmeniz yeterlidir.')

# 4
h('4. İmzalı AAB (sürüm paketi) üretme')
para('Google Play yalnızca yükleme anahtarınızla imzalanmış AAB kabul eder. 3.1 için imzalı AAB hazırdır: PlanetGap_3.1_14_signed.aab (parmak izi 15:E0:5E…7D:87 doğrulandı); doğrudan yükleyebilirsiniz. Sonraki güncellemelerde aşağıdaki iki yoldan biriyle kendiniz imzalayabilirsiniz.')
h('Yol A — Android Studio (en kolay)', 2)
steps([
    'Android Studio › File › Open › projedeki GezegenKacisi klasörünü açın; Gradle eşitlemesinin bitmesini bekleyin.',
    'Build › Generate Signed App Bundle / APK › Android App Bundle › Next.',
    'Key store path: upload-keystore-planetgap.jks · Key store password ve Key password: ANAHTAR_BILGISI.txt\'deki şifre · Key alias: upload.',
    'Build variant: release › Create. Dosya: GezegenKacisi/app/release/app-release.aab (veya app/build/outputs/bundle/release/).',
])
h('Yol B — Komut satırı', 2)
para('GezegenKacisi klasörüne keystore.properties adlı bir dosya oluşturun (depoya eklenmez, .gitignore\'da):')
code('storeFile=/tam/yol/upload-keystore-planetgap.jks\nstorePassword=ŞİFRE\nkeyAlias=upload\nkeyPassword=ŞİFRE')
para('Sonra:')
code('cd GezegenKacisi\n./gradlew :app:testDebugUnitTest :app:bundleRelease\n# çıktı: app/build/outputs/bundle/release/app-release.aab')
para('İmzayı doğrulamak için (parmak izi bölüm 2\'deki ile aynı olmalı):')
code('keytool -printcert -jarfile app/build/outputs/bundle/release/app-release.aab')
h('Hazır imzasız AAB\'yi imzalamak (alternatif)', 2)
code('jarsigner -keystore upload-keystore-planetgap.jks -signedjar PlanetGap_3.1_14_signed.aab \\\n  PlanetGap_3.1_14_UNSIGNED.aab upload')
note('Anahtarı kaybederseniz: Play App Signing açıksa Play Console › Kurulum › Uygulama bütünlüğü › "Yükleme anahtarının sıfırlanmasını iste" ile yeni yükleme anahtarı alabilirsiniz (birkaç gün sürer). Yine de anahtarı ve şifreyi en az iki güvenli yerde saklayın.', 'Uyarı: ')

# 5
h('5. Play Console\'a güncelleme yükleme')
steps([
    'Test ve yayınla › Test › Kapalı test (veya Dahili test) › Yeni sürüm oluştur.',
    'App Bundle\'ı sürükleyip bırakın (PlanetGap_3.1_14 imzalı AAB). Play sürüm kodunu (14) ve hedef API\'yi (36) kontrol eder.',
    'Sürüm adı: 3.1 (14). Sürüm notlarını bölüm 9\'daki tablodan her dil için yapıştırın (<tr-TR>, <en-US> … etiketleriyle ya da dil dil).',
    'Sürümü incele › Kapalı teste yayınla. İnceleme genelde birkaç saat–birkaç gün sürer.',
    'Testler sorunsuzsa: Üretim › Yeni sürüm oluştur › "Kitaplıktan ekle" ile aynı AAB\'yi seçin; isterseniz kademeli yayın (%10 → %50 → %100) kullanın.',
])
h('Sonraki her güncellemede', 2)
bullets([
    ('Sürüm kodunu artırın: ', 'GezegenKacisi/app/build.gradle.kts › versionCode (her yüklemede +1, ör. 15) ve versionName (ör. "3.2"). Aynı sürüm koduyla ikinci kez yükleme yapılamaz.'),
    ('Testleri çalıştırın: ', './gradlew :app:testDebugUnitTest :app:lintDebug — çeviri denetimi her derlemede otomatik çalışır; eksik çeviri varsa derleme durur.'),
    ('Hedef API: ', 'Google her yıl ağustos sonunda yeni hedef API ister (2026: API 36). Yıllık olarak developer.android.com/google/play/requirements/target-sdk sayfasını kontrol edin.'),
    ('Faturalandırma kitaplığı: ', 'Google eski Play Billing sürümlerini belirli tarihlerden sonra kabul etmez. Play Console uyarı verirse com.android.billingclient:billing sürümünü yükseltin.'),
    ('Gizlilik/veri güvenliği: ', 'Yeni bir SDK, izin ya da veri kullanımı eklenirse gizlilik sayfasını ve veri güvenliği formunu güncelleyin.'),
])

# 6
h('6. Satın almaları test etme (ücretsiz)')
steps([
    'Play Console (ana sayfa, uygulama seçmeden) › Ayarlar › Lisans testi: test edecek Gmail hesaplarını ekleyin, "Lisans yanıtı: RESPOND_NORMALLY" kalsın.',
    'Aynı hesapları kapalı test kanalının test kullanıcısı listesine ekleyin ve test bağlantısıyla oyunu Play Store\'dan kurun (APK\'yı elle kurunca satın alma çalışmaz).',
    'Satın alma penceresinde "Test kartı, her zaman onaylanır" seçeneği görünür; ücret alınmaz. "Yavaş test kartı" ile bekleyen ödemeyi de deneyin.',
    'Deneyin: Reklamları kaldır → banner ve geçiş reklamı kaybolmalı. Oyunu silip yeniden kurun → Ayarlar › Satın alımları geri yükle → "REKLAMSIZ SÜRÜM ✓" geri gelmeli.',
    'Can doldurma: Canları harcayın → pencerede "CANLARI DOLDUR" → canlar 4/4 olmalı; tekrar satın alınabilmeli.',
    'İade testi: Play Console › Siparişler › test siparişini iade edin → oyun yeniden açılınca reklamsız sürüm kalkmalı.',
])

# 7
h('7. Uygulama içeriği beyanlarında değişiklikler')
table([
    ['Bölüm', 'Ne yapılmalı'],
    ['Gizlilik politikası', 'Adres aynı: https://yorulmaz26.github.io/yorulmaz26/planetgap/privacy/ — satın alma bölümü eklendi, ek işlem gerekmez.'],
    ['Reklamlar', '"Evet, uygulamam reklam içeriyor" kalır (reklamsız sürüm almayan herkes reklam görür).'],
    ['Veri güvenliği', 'Oyun ödeme ya da satın alma bilgisini kendisi toplamaz veya bir sunucuya göndermez; ödeme Google Play\'de yapılır, oyun yalnızca sahip olunan ürünleri Play\'den okur ve "reklamsız" bilgisini cihazda tutar. Google\'ın Play Faturalandırma için güncel yönlendirmesini Play Console yardım sayfasından kontrol edin; formda değişiklik gerekiyorsa "Finansal bilgi › Satın alma geçmişi" maddesini buna göre yanıtlayın. AdMob ile ilgili önceki yanıtlar aynı kalır.'],
    ['Uygulama içi satın almalar', 'Mağaza sayfasında "Uygulama içi satın alma içerir" etiketi Play tarafından otomatik eklenir.'],
    ['İçerik derecelendirmesi', 'Anketi yeniden açın: "Dijital ürün satın alımı var mı?" sorusuna Evet deyin; derecelendirme genelde değişmez.'],
    ['Hedef kitle', '13+ önerisi aynı kalır. 13 yaş altını seçerseniz Aileler politikası, satın alma ve reklam kuralları sıkılaşır.'],
], widths=[4, 12.5])

# 8
h('8. Mağaza metinlerinde yapılan değişiklikler')
para('6 dilde "uygulama içi satın alma yok" ifadeleri kaldırıldı; yerine isteğe bağlı reklamsız sürüm ve can doldurma anlatıldı. Uzun açıklamalar 4000 karakter sınırının altında. Güncel metinleri RELEASE_PACKAGE/06_Store_Descriptions/<DİL>/store_listing_<dil>.md dosyalarından kopyalayıp Play Console › Mağaza varlığı › Ana mağaza girişi bölümüne, her dil için yapıştırın.')

# 9
h('9. 3.1 sürüm notları (Play Console\'a yapıştırın)')
langs = [('tr', 'tr-TR', 'Türkçe'), ('en', 'en-US', 'English'), ('de', 'de-DE', 'Deutsch'), ('it', 'it-IT', 'Italiano'), ('fr', 'fr-FR', 'Français'), ('es', 'es-ES', 'Español')]
rows = [['Dil', 'Kod', 'Sürüm notu (≤500 karakter)']]
blob = []
for l, codey, name in langs:
    dd = json.load(open(f'{STORE}/{l.upper()}/store_listing_{l}.json', encoding='utf-8'))
    rows.append([name, codey, dd['releaseNotes_3_1']]); blob.append(f'<{codey}>\n{dd["releaseNotes_3_1"]}\n</{codey}>')
table(rows, widths=[2.4, 1.8, 12.3])
para('Tek seferde yapıştırmak için (Play Console "Sürüm notları" kutusu):', bold=True)
code('\n'.join(blob))

# 10
h('10. Reklamlar: yayından önce gerçek AdMob kimlikleri')
para('Kod şu an Google\'ın TEST reklam kimliklerini kullanıyor (reklamlarda "Test Ad" yazar, gelir getirmez). Herkese açık yayından önce:')
steps([
    'AdMob\'da uygulamayı ekleyin (Android, Play\'deki com.magiclumos.planetgap), üç reklam birimi oluşturun: Banner (uyarlanabilir), Geçiş, Ödüllü.',
    'GezegenKacisi/app/build.gradle.kts dosyasının başındaki admobAppId, adBannerId, adInterstitialId, adRewardedId değerlerini değiştirin.',
    'Sürüm kodunu artırıp yeni imzalı AAB üretin.',
    'AdMob › Uygulamalar › app-ads.txt satırını kopyalayıp geliştirici web sitenizin kökünde yayınlayın; site adresini Play Console › Mağaza ayarları › İletişim bilgileri\'ne yazın.',
])
note('Kendi reklamlarınıza asla tıklamayın; test için test kimliklerini veya AdMob\'da test cihazı tanımını kullanın.')

# 11
h('11. Her güncellemede kontrol listesi')
table([
    ['✓', 'Madde'],
    ['☐', 'versionCode artırıldı, versionName güncellendi'],
    ['☐', 'Testler ve lint geçti (./gradlew :app:testDebugUnitTest :app:lintDebug)'],
    ['☐', 'Yeni metinler 6 dile eklendi (çeviri denetimi geçti)'],
    ['☐', 'Yükleme anahtarıyla imzalı AAB üretildi, parmak izi doğrulandı'],
    ['☐', 'Kapalı testte gerçek cihazda denendi (satın alma, reklam, canlar, çok oyunculu)'],
    ['☐', 'Sürüm notları 6 dilde yazıldı'],
    ['☐', 'Gizlilik politikası ve veri güvenliği formu güncel'],
    ['☐', 'Hedef API ve Play Billing sürümü Google\'ın güncel şartlarına uygun'],
    ['☐', 'Üretime kademeli yayınla başlandı, Android vitals ve yorumlar izlendi'],
], widths=[1, 15.5])

# 12
h('12. Sorun giderme')
table([
    ['Belirti', 'Olası neden ve çözüm'],
    ['Satın alma düğmesinde fiyat yok / "Mağazaya şu an ulaşılamıyor"', 'Ürün Play Console\'da etkin değil, ürün kimliği farklı yazılmış, uygulama Play\'den kurulmamış (elle APK) ya da hesap test kullanıcısı değil.'],
    ['"Bu ürün zaten sende"', 'remove_ads daha önce alınmış: Ayarlar › Satın alımları geri yükle.'],
    ['Yükleme: "APK/AAB yanlış anahtarla imzalanmış"', 'Yükleme anahtarı farklı. Parmak izini bölüm 2 ile karşılaştırın.'],
    ['Yükleme: "Sürüm kodu zaten kullanılmış"', 'versionCode\'u artırın.'],
    ['Reklamlar hâlâ görünüyor', 'Satın alma beklemede olabilir ya da iade edilmiş; Ayarlar\'da "REKLAMSIZ SÜRÜM ✓" yazıyor mu bakın. Ödüllü videolar bilerek kalır.'],
    ['Derleme "Çeviri denetimi başarısız" ile duruyor', 'Yeni bir metin İngilizce dosyaya eklenmiş ama bir dilde eksik. Hata mesajındaki dil ve anahtarı tamamlayın.'],
], widths=[5.5, 11])

h('Ekler', 2)
bullets([
    'İmzalı 3.1 AAB, sürüm APK\'sı ve test APK\'sı: RELEASE_PACKAGE/01_Game_Build (bu belgeyle birlikte gönderildi).',
    'Güncel son rapor ve kontrol listesi: RELEASE_PACKAGE/FINAL_RELEASE_REPORT.md, 10_Release_Checklist.',
    'Ürün mantığı ve testleri: app/src/main/java/.../Store.kt, BillingManager.kt; app/src/test/.../PurchaseRulesTest.kt.',
])
d.save(OUT)
print('saved', OUT)
