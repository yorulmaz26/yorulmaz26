#!/usr/bin/env python3
"""Miscolor güncelleme kılavuzu (Word). Kullanım: python3 tools/docs/make_update_guide.py <çıktı.docx>"""
import sys
from docx import Document
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Pt, RGBColor, Cm

NAVY = RGBColor(0x25, 0x38, 0x58)
doc = Document()
for s in doc.sections:
    s.left_margin = s.right_margin = Cm(2.2); s.top_margin = s.bottom_margin = Cm(2)
st = doc.styles["Normal"]; st.font.name = "Calibri"; st.font.size = Pt(11)
for lvl, size in ((1, 17), (2, 14), (3, 12)):
    h = doc.styles[f"Heading {lvl}"]; h.font.color.rgb = NAVY; h.font.size = Pt(size); h.font.name = "Calibri"


def shade(cell, hexcolor):
    tcPr = cell._tc.get_or_add_tcPr(); sh = OxmlElement("w:shd")
    sh.set(qn("w:val"), "clear"); sh.set(qn("w:color"), "auto"); sh.set(qn("w:fill"), hexcolor); tcPr.append(sh)


def table(rows, widths=None, header=True):
    t = doc.add_table(rows=len(rows), cols=len(rows[0])); t.style = "Table Grid"; t.alignment = WD_TABLE_ALIGNMENT.CENTER
    for i, r in enumerate(rows):
        for j, v in enumerate(r):
            c = t.cell(i, j); c.text = ""
            p = c.paragraphs[0]; run = p.add_run(str(v)); run.font.size = Pt(10)
            if header and i == 0: run.bold = True; shade(c, "DCE8FA")
            if widths: c.width = Cm(widths[j])
    doc.add_paragraph()
    return t


def code(text):
    for line in text.strip("\n").split("\n"):
        p = doc.add_paragraph(); p.paragraph_format.space_after = Pt(0); p.paragraph_format.left_indent = Cm(0.6)
        r = p.add_run(line); r.font.name = "Consolas"; r.font.size = Pt(9.5)
        r._element.rPr.rFonts.set(qn("w:eastAsia"), "Consolas")
    doc.add_paragraph()


def bullets(items, style="List Bullet"):
    for it in items: doc.add_paragraph(it, style=style)


def steps(items):
    """Her bölümde 1'den başlayan numaralı adımlar."""
    for i, it in enumerate(items, 1):
        p = doc.add_paragraph(); p.paragraph_format.left_indent = Cm(0.9); p.paragraph_format.first_line_indent = Cm(-0.6)
        p.paragraph_format.space_after = Pt(3)
        r = p.add_run(f"{i}. "); r.bold = True
        p.add_run(it)


def note(text, color="FFF4D6"):
    t = doc.add_table(rows=1, cols=1); t.style = "Table Grid"; c = t.cell(0, 0); c.text = ""; shade(c, color)
    r = c.paragraphs[0].add_run(text); r.font.size = Pt(10)
    doc.add_paragraph()


# ---------------- kapak ----------------
p = doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run("Miscolor · Yanlış Renk"); r.bold = True; r.font.size = Pt(26); r.font.color.rgb = NAVY
p = doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run("Güncelleme ve Yayın Kılavuzu — Sürüm 1.5.0"); r.font.size = Pt(15)
p = doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.add_run("Magic Lumos Software · 23 Aralık 2026").italic = True
doc.add_paragraph()
note("Bu belge, 1.5.0 güncellemesini (uygulama içi satın alma) Google Play'e göndermek ve sonraki tüm güncellemeleri "
     "yapmak için gereken her şeyi içerir. Şifreler bu belgede YOKTUR: yükleme anahtarı şifresi size ayrıca gönderilen "
     "YUKLEME_ANAHTARI_BILGILERI.txt dosyasındadır.", "E8F4FF")

# ---------------- 1 ----------------
doc.add_heading("1. Bu sürümde neler var (1.5.0)", 1)
bullets([
    "Reklamsız Sürüm (kalıcı satın alma): menülerdeki banner ve bölüm arası tam ekran reklamlar kapanır. Ödüllü reklamlar (ör. +1 can) yalnızca oyuncu isterse izlenir.",
    "Can paketleri (tüketilen satın alma): 'Tam Can' (canları hemen doldurur; canlar doluysa envantere 1 Tam Can eklenir) ve '5 Tam Can Paketi' (envantere 5 Tam Can).",
    "Satın Alımları Geri Yükle düğmesi (aynı Google hesabıyla yeni cihazda reklamsız sürüm geri gelir).",
    "Satın alma düğmeleri: Market'in üstünde 'Reklamsız & Canlar' ekranı, Canlar ekranı, 'Canların bitti!' penceresi ve Ayarlar.",
    "Tüm yeni metinler 6 dilde (TR, EN, DE, IT, FR, ES).",
    "Gizlilik politikası, veri güvenliği notları ve 6 dildeki mağaza metinleri satın almaya göre güncellendi.",
    "Teknik: Google Play Billing Library 8.3.0; sürüm kodu 16, sürüm adı 1.5.0.",
])

# ---------------- 2 ----------------
doc.add_heading("2. Önemli bilgiler (saklayın)", 1)
table([
    ["Bilgi", "Değer"],
    ["Uygulama paket adı (değişmez)", "com.magiclumos.miscolor"],
    ["Bu sürüm", "versionCode 16 · versionName 1.5.0"],
    ["Önceki sürüm", "versionCode 15 · 1.4.0"],
    ["Yükleme anahtarı dosyası", "upload-keystore.jks (PKCS12, RSA 4096)"],
    ["Anahtar takma adı (alias)", "upload"],
    ["Anahtar sertifikası SHA-256", "59:80:6F:8D:05:29:A4:96:FE:D3:10:FB:FA:94:F1:41:0A:F6:21:A3:F7:8F:61:C7:59:4C:B3:CA:83:9F:C4:61"],
    ["Anahtar şifresi", "YUKLEME_ANAHTARI_BILGILERI.txt dosyasında (bu belgede yok)"],
    ["Gizlilik politikası", "https://yorulmaz26.github.io/yorulmaz26/miscolor/privacy/"],
    ["Destek e-postası", "magiclumossoftware@gmail.com"],
    ["Kaynak kod", "github.com/yorulmaz26/yorulmaz26 · dal: ccr-70efe5ff-ogx44l · klasör: yanlis-renk/"],
    ["Satın alma ürün kimlikleri", "miscolor_remove_ads · miscolor_lives_refill · miscolor_lives_pack5"],
], widths=[5.2, 11.5])

# ---------------- 3 ----------------
doc.add_heading("3. Play Console'da ödeme profili ve ürünler", 1)
doc.add_heading("3.1 Ödeme profili (bir kez)", 2)
steps([
    "Play Console → Para kazanma kurulumu (veya Ayarlar → Ödeme profili) bölümüne gidin.",
    "Ödeme profili (satıcı hesabı) oluşturun: ad/soyad veya şirket, adres, banka hesabı (IBAN) ve vergi bilgileri.",
    "Profil onaylanmadan uygulama içi ürünler etkinleştirilemez; onay birkaç gün sürebilir.",
])
doc.add_heading("3.2 Uygulama içi ürünleri oluşturma", 2)
note("ÖNEMLİ: Ürün kimlikleri aşağıdakiyle BİREBİR aynı olmalıdır (küçük harf, alt çizgi). Kimlik sonradan değiştirilemez. "
     "Google, ürün oluşturma sayfasını görmek için uygulamanın Billing izni içeren bir AAB'sinin (1.5.0) en az bir test "
     "kanalına yüklenmiş olmasını isteyebilir; bu durumda önce Bölüm 5'i yapın, sonra buraya dönün.")
steps([
    "Para kazan → Ürünler → Uygulama içi ürünler → Ürün oluştur.",
    "Aşağıdaki tablodaki her ürün için: Ürün kimliği, ad, açıklama ve varsayılan fiyatı girin. 'Fiyatları diğer ülkelere uygula' ile yerel fiyatlar otomatik oluşur.",
    "Her ürün için Türkçe dışındaki diller için de ad/açıklama ekleyin (tablodaki İngilizceyi kullanabilirsiniz).",
    "Kaydedin ve ürünü 'Etkin' yapın.",
])
table([
    ["Ürün kimliği", "Tür", "Ad (TR / EN)", "Açıklama (TR)", "Türkiye fiyatı*"],
    ["miscolor_remove_ads", "Tek seferlik, tüketilmez", "Reklamsız Sürüm / Ad-Free Version", "Banner ve bölüm arası reklamları kalıcı olarak kaldırır.", "₺89,99 (varsayılan $2,99)"],
    ["miscolor_lives_refill", "Tek seferlik, tüketilir", "Tam Can / Full Lives", "Tüm canlarını hemen doldurur.", "₺14,99 (varsayılan $0,99)"],
    ["miscolor_lives_pack5", "Tek seferlik, tüketilir", "5 Tam Can Paketi / 5× Full Lives Pack", "Envanterine 5 Tam Can ekler.", "₺49,99 (varsayılan $2,99)"],
], widths=[3.6, 2.6, 3.6, 4.4, 2.0])
doc.add_paragraph("* Kararlaştırılan Türkiye fiyatları (KDV dahil). Ürünü oluştururken varsayılan fiyatı ABD doları olarak girin, 'Fiyatları diğer ülkelere uygula' deyin, sonra Türkiye satırını elle bu tutarlara ayarlayın. 5'li paket, tek tek almaya göre (5 × ₺14,99 = ₺74,95) yaklaşık %33 avantajlıdır. Fiyatlar Play Console'dan istediğiniz zaman değiştirilebilir; oyun fiyatı Google Play'den okuduğu için kod değişikliği veya güncelleme gerekmez.")
doc.add_paragraph("Not: Google Play'in yeni 'tek seferlik ürün' ekranında tüketilen/tüketilmeyen ayrımı ürün türünde değil, uygulama kodunda yapılır. "
                  "Oyunun kodu can paketlerini tüketir (consume), reklamsız sürümü onaylar (acknowledge); Console'da ikisini de tek seferlik ürün olarak oluşturmanız yeterlidir.")

doc.add_heading("3.2.1 Ürün adları ve açıklamaları (6 dil)", 3)
doc.add_paragraph("Her ürünü açıp 'Dil ekle' ile dilleri ekleyin ve aşağıdaki metinleri yapıştırın. Metinler oyun içindeki satın alma ekranıyla aynıdır.")
PRODUCTS = [
    ("miscolor_remove_ads — Reklamsız Sürüm", [
        ("Türkçe (tr-TR)", "Reklamsız Sürüm", "Banner ve bölüm arası reklamları kalıcı olarak kaldırır. Ödüllü reklamlar isteğe bağlı kalır."),
        ("İngilizce (en-US)", "Ad-Free Version", "Permanently removes banner ads and ads between levels. Rewarded ads stay optional."),
        ("Almanca (de-DE)", "Werbefreie Version", "Entfernt Banner und Werbung zwischen den Levels dauerhaft. Belohnungsvideos bleiben freiwillig."),
        ("İtalyanca (it-IT)", "Versione senza pubblicità", "Rimuove per sempre i banner e la pubblicità tra i livelli. I video con premio restano facoltativi."),
        ("Fransızca (fr-FR)", "Version sans pub", "Supprime définitivement les bannières et les pubs entre les niveaux. Les vidéos récompensées restent facultatives."),
        ("İspanyolca (es-ES)", "Versión sin anuncios", "Elimina para siempre los banners y los anuncios entre niveles. Los vídeos con recompensa siguen siendo opcionales."),
    ]),
    ("miscolor_lives_refill — Tam Can", [
        ("Türkçe (tr-TR)", "Tam Can", "Tüm canlarını hemen doldurur. Canlar doluysa envanterine 1 Tam Can eklenir."),
        ("İngilizce (en-US)", "Full Lives", "Instantly refills all your lives. If they are already full, 1 Full Lives item is added to your inventory."),
        ("Almanca (de-DE)", "Alle Leben", "Füllt sofort alle Leben auf. Sind sie schon voll, kommt 1× „Alle Leben“ in dein Inventar."),
        ("İtalyanca (it-IT)", "Vite piene", "Ricarica subito tutte le vite. Se sono già piene, 1 «Vite piene» viene aggiunto al tuo inventario."),
        ("Fransızca (fr-FR)", "Vies pleines", "Recharge immédiatement toutes tes vies. Si elles sont déjà pleines, 1 « Vies pleines » est ajouté à ton inventaire."),
        ("İspanyolca (es-ES)", "Vidas llenas", "Recarga al instante todas tus vidas. Si ya están llenas, se añade 1 «Vidas llenas» a tu inventario."),
    ]),
    ("miscolor_lives_pack5 — 5 Tam Can Paketi", [
        ("Türkçe (tr-TR)", "5 Tam Can Paketi", "Envanterine 5 Tam Can ekler; dilediğin zaman kullan."),
        ("İngilizce (en-US)", "5× Full Lives Pack", "Adds 5 Full Lives items to your inventory to use whenever you like."),
        ("Almanca (de-DE)", "5× Alle-Leben-Paket", "Legt 5× „Alle Leben“ in dein Inventar – nutze sie, wann du willst."),
        ("İtalyanca (it-IT)", "Pacchetto 5 Vite piene", "Aggiunge 5 «Vite piene» al tuo inventario da usare quando vuoi."),
        ("Fransızca (fr-FR)", "Pack 5 Vies pleines", "Ajoute 5 « Vies pleines » à ton inventaire, à utiliser quand tu veux."),
        ("İspanyolca (es-ES)", "Pack de 5 Vidas llenas", "Añade 5 «Vidas llenas» a tu inventario para usarlas cuando quieras."),
    ]),
]
for title, rows in PRODUCTS:
    p = doc.add_paragraph(); r = p.add_run(title); r.bold = True; r.font.color.rgb = NAVY
    table([["Dil", "Ad", "Açıklama"]] + [list(x) for x in rows], widths=[3.2, 4.0, 9.5])
doc.add_paragraph("Play Console bir metni karakter sınırı nedeniyle kabul etmezse kısaltın; anlam korunmalıdır.")

doc.add_heading("3.3 Lisans test kullanıcıları (gerçek para harcamadan test)", 2)
steps([
    "Play Console ana sayfası → Ayarlar → Lisans testi.",
    "Test edecek kişilerin Gmail adreslerini ekleyin ve 'Lisans yanıtı: RESPOND_NORMALLY' bırakın.",
    "Bu hesaplar satın alma ekranında 'Test kartı, her zaman onaylanır' seçeneğini görür; ücret alınmaz.",
    "Test satın alımları birkaç dakika sonra otomatik iade edilir; reklamsız sürümü yeniden test etmek için Play Console → Sipariş yönetimi'nden iade edebilirsiniz.",
])

# ---------------- 4 ----------------
doc.add_heading("4. AAB dosyasını imzalama", 1)
doc.add_paragraph("Size gönderilen Miscolor-1.5.0-UNSIGNED.aab imzasızdır (yükleme anahtarı bu çalışma ortamında bulunmadığı için). "
                  "Google Play imzasız dosyayı kabul etmez. Aşağıdaki üç yoldan birini seçin:")
doc.add_heading("Yol A — Bilgisayarınızda tek komut (önerilen)", 2)
steps([
    "Bilgisayarınızda Java (JDK 17 veya üstü) kurulu olmalı. Yoksa adoptium.net adresinden 'Temurin JDK' indirip kurun.",
    "upload-keystore.jks ve Miscolor-1.5.0-UNSIGNED.aab dosyalarını aynı klasöre koyun.",
    "O klasörde bir komut penceresi açın (Windows: klasörde adres çubuğuna cmd yazıp Enter; Mac: Terminal'de cd ile klasöre gidin).",
    "Aşağıdaki komutu çalıştırın ve şifre sorulduğunda YUKLEME_ANAHTARI_BILGILERI.txt içindeki şifreyi yazın (iki kez sorabilir, aynı şifre):",
])
code("jarsigner -keystore upload-keystore.jks -sigalg SHA256withRSA -digestalg SHA-256 Miscolor-1.5.0-UNSIGNED.aab upload")
doc.add_paragraph("İmzanın doğru olduğunu kontrol etmek için:")
code("jarsigner -verify Miscolor-1.5.0-UNSIGNED.aab\nkeytool -printcert -jarfile Miscolor-1.5.0-UNSIGNED.aab")
doc.add_paragraph("Çıktıda 'jar verified.' ve 'Owner: CN=Magic Lumos Software' görmelisiniz. Dosyayı isterseniz Miscolor-1.5.0.aab olarak yeniden adlandırın; artık yüklenmeye hazırdır.")
note("Bu komut, yazılımı geliştirirken bir deneme anahtarıyla doğrulandı ('jar verified').", "E8F7E8")
doc.add_heading("Yol B — Anahtarı bana gönderin", 2)
doc.add_paragraph("upload-keystore.jks ve keystore.properties dosyalarını sohbete eklerseniz, AAB'yi ben imzalayıp size imzalı hâlini gönderirim.")
doc.add_heading("Yol C — Kaynak koddan imzalı derleme", 2)
doc.add_paragraph("Proje klasörüne (yanlis-renk/) upload-keystore.jks ve keystore.properties dosyalarını koyup şu komutla imzalı AAB üretilir "
                  "(Android SDK ve JDK 21 gerekir):")
code("./gradlew :android:bundleRelease\n# çıktı: android/build/outputs/bundle/release/android-release.aab")
doc.add_paragraph("keystore.properties içeriği:")
code("storeFile=upload-keystore.jks\nstorePassword=<şifre>\nkeyAlias=upload\nkeyPassword=<şifre>")

# ---------------- 5 ----------------
doc.add_heading("5. Güncellemeyi Google Play'e yükleme", 1)
steps([
    "Play Console → Miscolor → Test ve yayınlama → Test → Dahili test (veya kullandığınız kanal) → Yeni sürüm oluştur.",
    "İmzalı AAB'yi (Bölüm 4) yükleyin. Sürüm otomatik olarak '16 (1.5.0)' görünür.",
    "Sürüm notları: 06_Store_Descriptions/<DİL>/release_notes.txt dosyalarındaki metinleri ilgili dillere yapıştırın.",
    "Sonraki → uyarıları okuyun → Kaydet ve yayınla.",
    "Test kullanıcıları güncellemeyi Play Store'dan alır (Play Store → Profil → Uygulamaları yönet → Güncellemeler).",
])
note("Satın alma düğmeleri yalnızca uygulama Google Play'den (test kanalı dahil) yüklendiğinde ve ürünler Etkin olduğunda görünür. "
     "Telefona elle yüklenen test APK'sında (Miscolor-1.5.0-test-debugkey.apk) satın alma düğmeleri görünmez; bu normaldir.")

# ---------------- 6 ----------------
doc.add_heading("6. Play Console formlarında yapılacak değişiklikler", 1)
table([
    ["Bölüm", "Ne değişecek"],
    ["Uygulama içeriği → İçerik derecelendirmesi", "Anketi yeniden açın: 'Dijital ürün satın alma imkânı' sorusunu EVET olarak güncelleyip yeniden gönderin."],
    ["Uygulama içeriği → Veri güvenliği", "Önerilen (temkinli) beyan: Finansal bilgiler → Satın alma geçmişi: Toplanıyor Evet, Paylaşılıyor Hayır, Amaç: Uygulama işlevselliği, Zorunlu. Reklam (AdMob) ile ilgili önceki beyanlar aynen kalır. Ayrıntı: 09_Privacy_And_Legal/DATA_SAFETY_NOTES.md."],
    ["Uygulama içeriği → Gizlilik politikası", "Adres aynı; içerik güncellendi (satın alma bölümü eklendi). Değişiklik gerekmez."],
    ["Uygulama içeriği → Reklamlar", "Değişmez: 'Evet, reklam içeriyor' (reklamsız sürüm satın almayanlar reklam görür)."],
    ["Mağaza kaydı", "6 dilde uzun açıklamalar güncellendi (06_Store_Descriptions/<DİL>/full_description.txt). 'Uygulama içi satın alma içerir' etiketini Google otomatik ekler."],
    ["Hedef kitle", "13 yaş altını seçerseniz Aileler politikası nedeniyle satın alma ve reklam ayarlarında ek kod değişikliği gerekir; önce bana danışın."],
], widths=[5.0, 11.7])

# ---------------- 7 ----------------
doc.add_heading("7. Satın almayı test etme kontrol listesi", 1)
bullets([
    "Lisans test hesabıyla oyunu Play'den (dahili test) yükleyin.",
    "Market → 'Reklamsız & Canlar' ekranında üç ürünün fiyatları görünüyor mu?",
    "Reklamsız Sürüm'ü test kartıyla satın alın → banner kaybolmalı, bölüm aralarında reklam çıkmamalı; ödüllü reklam düğmesi kalmalı.",
    "Oyunu silip yeniden yükleyin → Ayarlar → 'Reklamsız & Canlar' → Satın Alımları Geri Yükle → reklamsız sürüm geri gelmeli.",
    "Canları azaltın (bölümde kaybedin) → Tam Can satın alın → canlar 4/4 olmalı.",
    "5 Tam Can Paketi → Canlar ekranında 'Kazandığın destekler' bölümünde Tam Can sayısı 5 artmalı.",
    "Satın alma ekranında vazgeçin → hiçbir şey verilmemeli, hata mesajı çıkmamalı.",
    "Uçak modunda satın almayı deneyin → 'Satın alma şu an yapılamadı' mesajı çıkmalı.",
])

# ---------------- 8 ----------------
doc.add_heading("8. Gerçek AdMob reklam kimlikleri (herkese açık yayından önce)", 1)
doc.add_paragraph("Şu an Google'ın test reklam kimlikleri kullanılıyor. AdMob'da com.magiclumos.miscolor için uygulama ve üç reklam birimi "
                  "(Banner, Geçiş, Ödüllü) oluşturun ve kimlikleri bana gönderin; ya da kaynaktan şu komutla derleyin:")
code("./gradlew :android:bundleRelease \\\n  -PadmobAppId=ca-app-pub-XXXX~YYYY \\\n  -PadmobBanner=ca-app-pub-XXXX/1111 \\\n"
     "  -PadmobInterstitial=ca-app-pub-XXXX/2222 \\\n  -PadmobRewarded=ca-app-pub-XXXX/3333 \\\n  -PplayLicenseKey=<Play lisans anahtarı (isteğe bağlı)>")
doc.add_paragraph("playLicenseKey: Play Console → Para kazanma kurulumu → Lisanslama bölümündeki Base64 genel anahtar. Verilirse oyun her satın almanın "
                  "Google imzasını cihazda doğrular (sahte satın almaya karşı ek koruma). Verilmezse doğrulama atlanır.")

# ---------------- 9 ----------------
doc.add_heading("9. Sonraki her güncelleme için genel adımlar", 1)
steps([
    "Kodda android/build.gradle.kts içindeki versionCode'u 1 artırın (17, 18, …) ve versionName'i güncelleyin (1.5.1, 1.6.0, …). Google aynı versionCode'u ikinci kez kabul etmez.",
    "Testleri çalıştırın: ./gradlew :logic:test",
    "AAB üretin: ./gradlew :android:bundleRelease (keystore.properties varsa otomatik imzalanır; yoksa Bölüm 4).",
    "Sürüm notlarını 6 dilde hazırlayın (en fazla 500 karakter).",
    "Önce dahili teste yükleyin, birkaç gün deneyin; sonra kapalı/üretim kanalına 'Sürümü tanıt' ile taşıyın.",
    "Yeni veri toplama, yeni SDK veya yeni satın alma eklendiyse gizlilik politikasını ve Veri güvenliği formunu güncelleyin.",
    "Google'ın yıllık hedef API (targetSdk) zorunluluğunu takip edin (her yıl Ağustos); Billing kütüphanesinin desteklenen sürümde kaldığından emin olun (8.x şu an destekleniyor; 9.x yayımlandı).",
])

# ---------------- 10 ----------------
doc.add_heading("10. Kaynak koddan derleme (geliştirici için)", 1)
table([
    ["Gereksinim", "Sürüm"],
    ["JDK", "21"],
    ["Android SDK", "platforms;android-36, build-tools;36.0.0"],
    ["Gradle", "8.14.3 (sarmalayıcı ile otomatik)"],
    ["Android Gradle Plugin / Kotlin", "8.13.2 / 2.2.21"],
    ["libGDX", "1.13.1"],
    ["Google Mobile Ads / UMP / Billing", "25.5.0 / 4.0.0 / 8.3.0"],
], widths=[6, 10.7])
code("cd yanlis-renk\n./gradlew :logic:test              # birim testleri (51 test)\n./gradlew :android:assembleRelease  # APK\n./gradlew :android:bundleRelease    # AAB (Play)\n"
     "xvfb-run ./gradlew :desktop:screenshots -Plang=tr   # masaüstü ekran görüntüleri\nbash tools/trailer/make_highlight.sh                 # tanıtım videosu")
doc.add_paragraph("Önemli kod dosyaları: logic/.../iap/IapCatalog.kt (ürün kimlikleri), logic/.../GameSession.kt (grantPurchase), "
                  "android/.../PlayBillingService.kt (Google Play bağlantısı), core/.../screens/PremiumScreen.kt (satın alma ekranı), "
                  "logic/.../config/GameConfig.kt (can süresi vb. ayarlar), android/assets/localization/*.json (çeviriler).")

# ---------------- 11 ----------------
doc.add_heading("11. Sorun giderme", 1)
table([
    ["Sorun", "Çözüm"],
    ["Play: 'APK/AAB imzalanmamış'", "Bölüm 4'teki jarsigner adımını yapın."],
    ["Play: 'Yanlış anahtarla imzalanmış'", "upload-keystore.jks ile imzaladığınızdan emin olun (SHA-256 Bölüm 2'deki ile aynı olmalı). Anahtar kaybolduysa Play Console → Uygulama bütünlüğü → Yükleme anahtarı sıfırlama isteği."],
    ["Play: 'versionCode zaten kullanılmış'", "versionCode'u artırıp yeniden derleyin."],
    ["Oyunda satın alma düğmeleri yok", "Uygulama Play'den mi yüklendi? Ürünler Etkin mi? Ödeme profili onaylı mı? Ürün kimlikleri birebir aynı mı? Cihazdaki Google hesabı test kullanıcısı mı?"],
    ["'Satın alma şu an yapılamadı'", "İnternet bağlantısı, Play Store güncelliği ve Google hesabı kontrol edilmeli."],
    ["Reklamsız sürüm yeni cihazda yok", "Aynı Google hesabıyla giriş yapıp 'Satın Alımları Geri Yükle'ye basın."],
], widths=[5.2, 11.5])

# ---------------- 12 ----------------
doc.add_heading("12. Gönderilen dosyalar", 1)
table([
    ["Dosya", "Açıklama"],
    ["Miscolor-1.5.0-UNSIGNED.aab", "Play'e yüklenecek paket — önce imzalanmalı (Bölüm 4)"],
    ["Miscolor-1.5.0-test-debugkey.apk", "Telefonda hızlı deneme (satın alma düğmeleri bu sürümde görünmez)"],
    ["Miscolor_Guncelleme_Kilavuzu_1.5.0.docx", "Bu belge"],
    ["upload-keystore.jks + YUKLEME_ANAHTARI_BILGILERI.txt", "Daha önce gönderildi; güvenli yerde saklayın, kimseyle paylaşmayın"],
], widths=[6.5, 10.2])
note("Güvenlik: Yükleme anahtarını ve şifresini e-postayla göndermeyin, herkese açık yerlere yüklemeyin. Şifre yöneticisinde ve ayrı bir yedekte saklayın.", "FDE8E8")

doc.save(sys.argv[1] if len(sys.argv) > 1 else "Miscolor_Guncelleme_Kilavuzu_1.5.0.docx")
print("docx tamam")
