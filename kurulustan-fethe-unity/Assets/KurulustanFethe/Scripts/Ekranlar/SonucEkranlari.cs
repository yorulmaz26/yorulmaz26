// =====================================================================================
//  SonucEkranlari.cs
//  ---------------------------------------------------------------------------------
//  Oyun bitince açılan ekranlar:
//    ZaferEkrani      : İstanbul fethedildi! Puan, doğru oranı, süre, Şeref Defteri sırası, yeni rozetler.
//    YenilgiEkrani    : Haklar tükendi. Kaldığı durak, puan; "Bu duraktan devam" / "Baştan başla".
//    OgrendiklerEkrani: Yanlış cevaplanan her soru, doğru cevabı ve kısa açıklamasıyla.
//    RaporEkrani      : Öğretmen için özet rapor (dönemlere göre başarı, tekrar edilecek konular).
// =====================================================================================
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace KurulustanFethe
{
    /// <summary>Bitmiş bir oyunun özeti (rapor ve sonuç ekranları için).</summary>
    public class OyunOzeti
    {
        public bool bitti;
        public int puan, dogru, cevaplanan, sira;
        public float saniye;
        public string zorluk;
        public System.DateTime tarih;
        public OyunIstatistigi ist;
        public List<GozdenGecir> yanlislar = new List<GozdenGecir>();
        public List<string> yeniRozetler = new List<string>();
        public int durakYili; public string durakYeri;
    }

    // ---------------------------------------------------------------------------------
    public class ZaferEkrani : Ekran
    {
        public override string Ad { get { return "zafer"; } }
        Text puan, oran, sure, sira; RectTransform rozetler; Dugme ogrendiklerin;

        protected override void Kur()
        {
            ArkaPlan("zafer_arka_plan");
            var kart = Arayuz.Resim(kok, Varliklar.Gorsel("parsomen"), Color.white, "Kart");
            Arayuz.Yerlestir(kart.rectTransform, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(640, 0));
            Arayuz.Kontur(kart, new Color(0.36f, 0.21f, 0.09f, 0.85f), 3); Arayuz.Golge(kart, 10, 0.55f);
            Arayuz.DikeyDuzen(kart.gameObject, 8, new RectOffset(36, 36, 20, 22));
            Arayuz.IcerigeSigdir(kart.gameObject);
            var g = kart.transform;

            var sancak = Arayuz.Resim(g, Varliklar.Gorsel("sancak"), Color.white, "Sancak");
            sancak.preserveAspect = true; Arayuz.Boyut(sancak.gameObject, -1, 70);
            Arayuz.Yazi(g, "İSTANBUL FETHEDİLDİ!", 38, Varliklar.Bordo, TextAnchor.MiddleCenter, true);
            Arayuz.Yazi(g, "29 Mayıs 1453 – Sultan II. Mehmed şehre girdi. Ona artık <b>Fatih</b> deniyor.", 19, Varliklar.Murekkep, TextAnchor.MiddleCenter, false, true);
            puan = Satir(g, "Puan"); oran = Satir(g, "Doğru oranı"); sure = Satir(g, "Süre");
            sira = Arayuz.Yazi(g, "", 20, Varliklar.Yesil, TextAnchor.MiddleCenter, true);
            rozetler = Arayuz.Kutu("YeniRozetler", g); Arayuz.YatayDuzen(rozetler.gameObject, 12);

            var s1 = DugmeSatiri((RectTransform)g);
            ogrendiklerin = Arayuz.Dugme(s1, "Öğrendiklerin", DugmeTuru.Yesil, () => oyun.Ogrendiklerin("zafer"), 220, 62, 18);
            Arayuz.Dugme(s1, "Rapor", DugmeTuru.Yesil, () => oyun.Rapor("zafer"), 160, 62, 18);
            var s2 = DugmeSatiri((RectTransform)g);
            Arayuz.Dugme(s2, "Yeniden Oyna", DugmeTuru.Kirmizi, () => oyun.OyunuBaslat(0, false), 220, 62, 18);
            Arayuz.Dugme(s2, "Ana Menü", DugmeTuru.Kirmizi, () => oyun.AnaMenuyeDon(), 200, 62, 18);
        }

        Text Satir(Transform g, string ad)
        {
            var s = Arayuz.Kutu(ad, g);
            Arayuz.YatayDuzen(s.gameObject, 12);
            var a = Arayuz.Yazi(s, ad + ":", 21, Varliklar.MurekkepAcik, TextAnchor.MiddleRight);
            Arayuz.Boyut(a.gameObject, 200, 32);
            var v = Arayuz.Yazi(s, "", 24, Varliklar.Bordo, TextAnchor.MiddleLeft, true);
            Arayuz.Boyut(v.gameObject, 260, 32);
            return v;
        }

        public override void Ac()
        {
            var o = oyun.SonOyun;
            if (o == null) return;
            puan.text = o.puan.ToString();
            int yuzde = o.cevaplanan > 0 ? Mathf.RoundToInt(o.dogru * 100f / o.cevaplanan) : 100;
            oran.text = "%" + yuzde + " (" + o.dogru + "/" + o.cevaplanan + ")";
            sure.text = SureYaz(o.saniye);
            sira.text = o.sira > 0 ? "Şeref Defteri'nde " + o.sira + ". sıradasın!" : "";
            sira.gameObject.SetActive(o.sira > 0);
            ogrendiklerin.Yazi = "Öğrendiklerin" + (o.yanlislar.Count > 0 ? " (" + o.yanlislar.Count + ")" : "");
            YeniRozetler(rozetler, o.yeniRozetler);
        }

        public override bool Geri() { oyun.AnaMenuyeDon(); return true; }
    }

    // ---------------------------------------------------------------------------------
    public class YenilgiEkrani : Ekran
    {
        public override string Ad { get { return "yenilgi"; } }
        Text durak, puan; RectTransform rozetler; Dugme ogrendiklerin;

        protected override void Kur()
        {
            ArkaPlan("yenilgi_arka_plan");
            var kart = Arayuz.Resim(kok, Varliklar.Gorsel("parsomen"), Color.white, "Kart");
            Arayuz.Yerlestir(kart.rectTransform, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(640, 0));
            Arayuz.Kontur(kart, new Color(0.36f, 0.21f, 0.09f, 0.85f), 3); Arayuz.Golge(kart, 10, 0.55f);
            Arayuz.DikeyDuzen(kart.gameObject, 8, new RectOffset(36, 36, 22, 22));
            Arayuz.IcerigeSigdir(kart.gameObject);
            var g = kart.transform;

            Arayuz.Yazi(g, "SEFER YARIM KALDI", 38, Varliklar.Kirmizi, TextAnchor.MiddleCenter, true);
            Arayuz.Yazi(g, "Bu duraktaki hakların tükendi. Ordu geri çekiliyor…", 19, Varliklar.Murekkep, TextAnchor.MiddleCenter, false, true);
            durak = Arayuz.Yazi(g, "", 24, Varliklar.Bordo, TextAnchor.MiddleCenter, true);
            puan = Arayuz.Yazi(g, "", 21, Varliklar.Murekkep, TextAnchor.MiddleCenter);
            rozetler = Arayuz.Kutu("YeniRozetler", g); Arayuz.YatayDuzen(rozetler.gameObject, 12);

            var s1 = DugmeSatiri((RectTransform)g);
            Arayuz.Dugme(s1, "Bu Duraktan Devam", DugmeTuru.Yesil, () => oyun.DuraktanDevam(), 250, 64, 19);
            Arayuz.Dugme(s1, "Baştan Başla", DugmeTuru.Kirmizi, () => oyun.OyunuBaslat(0, false), 210, 64, 19);
            var s2 = DugmeSatiri((RectTransform)g);
            ogrendiklerin = Arayuz.Dugme(s2, "Öğrendiklerin", DugmeTuru.Yesil, () => oyun.Ogrendiklerin("yenilgi"), 210, 60, 18);
            Arayuz.Dugme(s2, "Rapor", DugmeTuru.Yesil, () => oyun.Rapor("yenilgi"), 150, 60, 18);
            Arayuz.Dugme(s2, "Ana Menü", DugmeTuru.Kirmizi, () => oyun.AnaMenuyeDon(), 180, 60, 18);
        }

        public override void Ac()
        {
            var o = oyun.SonOyun;
            if (o == null) return;
            durak.text = o.durakYili + " – " + o.durakYeri;
            puan.text = "Puan: <b>" + o.puan + "</b>";
            ogrendiklerin.Yazi = "Öğrendiklerin" + (o.yanlislar.Count > 0 ? " (" + o.yanlislar.Count + ")" : "");
            YeniRozetler(rozetler, o.yeniRozetler);
        }

        public override bool Geri() { oyun.AnaMenuyeDon(); return true; }
    }

    // ---------------------------------------------------------------------------------
    public class OgrendiklerEkrani : Ekran
    {
        public override string Ad { get { return "ogrendiklerin"; } }
        RectTransform govde; Dugme tekrarDugmesi;
        public string Donus = "zafer";

        protected override void Kur()
        {
            ArkaPlan(null);
            RectTransform alt;
            KartKur("Öğrendiklerin", out govde, out alt, 940);
            tekrarDugmesi = Arayuz.Dugme(alt, "Yanlışlarımı Tekrar Et", DugmeTuru.Yesil, () => oyun.EkranGoster("tekrar", "yanlislar"), 280, 64, 18);
            Arayuz.Dugme(alt, "Geri", DugmeTuru.Kirmizi, () => oyun.EkranGoster(Donus), 180, 64, 20);
        }

        public override void Ac()
        {
            Arayuz.Temizle(govde);
            var list = oyun.SonOyun != null ? oyun.SonOyun.yanlislar : new List<GozdenGecir>();
            if (list.Count == 0) Paragraf(govde, "Bu seferde hiç yanlış cevabın yok. Tebrikler!", 22, TextAnchor.MiddleCenter, false, true);
            int i = 0;
            foreach (var r in list)
            {
                i++;
                string m = "<b><color=" + Arayuz.RenkKodu(Varliklar.Bordo) + ">" + i + ". " + r.year + "</color> " + Arayuz.Kacis(r.place) + "</b>\n" +
                           Arayuz.Kacis(r.q) + "\n" +
                           "Doğru cevap: <b>" + Arayuz.Kacis(r.a) + "</b>  <i><size=" + Mathf.RoundToInt(16 * Arayuz.YaziCarpani) + ">(senin cevabın: " + Arayuz.Kacis(r.your) + ")</size></i>\n" +
                           "<i>" + Arayuz.Kacis(r.why) + "</i>";
                var t = Paragraf(govde, m, 19);
                var ayrac = Arayuz.Renkli(govde, new Color(0.36f, 0.21f, 0.09f, 0.2f), "Ayrac");
                Arayuz.Boyut(ayrac.gameObject, -1, 1);
            }
            tekrarDugmesi.gameObject.SetActive(TekrarEkrani.YanlisSayisi() > 0);
        }

        public override bool Geri() { oyun.EkranGoster(Donus); return true; }
    }

    // ---------------------------------------------------------------------------------
    public class RaporEkrani : Ekran
    {
        public override string Ad { get { return "rapor"; } }
        RectTransform govde;
        public string Donus = "zafer";
        string sonMetin = "";

        protected override void Kur()
        {
            ArkaPlan(null);
            RectTransform alt;
            KartKur("Oyun Raporu", out govde, out alt, 960);
            Arayuz.Dugme(alt, "Dosyaya Kaydet", DugmeTuru.Yesil, Kaydet, 230, 64, 19);
            Arayuz.Dugme(alt, "Geri", DugmeTuru.Kirmizi, () => oyun.EkranGoster(Donus), 180, 64, 20);
        }

        static readonly object[][] DONEMLER = {
            new object[] { "Kuruluş (1326–1354)", 1326, 1354 }, new object[] { "Rumeli'de ilerleme (1362–1389)", 1362, 1389 },
            new object[] { "Yıldırım ve Ankara (1397–1402)", 1397, 1402 }, new object[] { "Fetret ve toparlanma (1403–1416)", 1403, 1416 },
            new object[] { "II. Murad ve fetih (1425–1453)", 1425, 1453 } };

        public override void Ac()
        {
            Arayuz.Temizle(govde);
            var o = oyun.SonOyun;
            if (o == null) return;
            var p = Depo.Profil();
            var dz = new System.Text.StringBuilder(); // dosyaya yazılacak düz metin
            int yuzde = o.cevaplanan > 0 ? Mathf.RoundToInt(o.dogru * 100f / o.cevaplanan) : 0;
            var on = Depo.SonSonuc("on"); var son = Depo.SonSonuc("son");

            Paragraf(govde, "Kuruluştan Fethe · " + o.tarih.ToString("dd.MM.yyyy HH:mm"), 17, TextAnchor.MiddleCenter, false, true, Varliklar.MurekkepAcik);
            var bilgiler = new List<string[]> {
                new[] { "Öğrenci", p.name.Length > 0 ? p.name : "Misafir", "Sınıf", p.cls.Length > 0 ? p.cls : "—" },
                new[] { "Zorluk", o.zorluk == "zor" ? "Zor (yazılı cevap)" : "Kolay (şıklı)", "Sonuç", o.bitti ? "İstanbul fethedildi" : "Sefer yarım kaldı (" + o.ist.reached + ")" },
                new[] { "Puan", o.puan.ToString(), "Doğru oranı", "%" + yuzde + " (" + o.dogru + "/" + o.cevaplanan + ")" },
                new[] { "Süre", SureYaz(o.saniye), "Şık ipucu", o.ist.hints + " kez" },
                new[] { "Harita soruları", o.ist.mapOk + " / " + o.ist.mapAsked, "Sıralama soruları", o.ist.orderOk + " / " + o.ist.orderAsked } };
            if (on != null || son != null)
                bilgiler.Add(new[] { "Ön test", on != null ? on.correct + " / " + on.total : "—", "Son test", son != null ? son.correct + " / " + son.total : "—" });
            dz.AppendLine("KURULUŞTAN FETHE – OYUN RAPORU (" + o.tarih.ToString("dd.MM.yyyy HH:mm") + ")");
            foreach (var b in bilgiler)
            {
                TabloSatiri(govde, new[] { "<b>" + b[0] + "</b>", b[1], "<b>" + b[2] + "</b>", b[3] }, new[] { 1.1f, 1.4f, 1.1f, 1.4f }, false, new Color(1, 1, 1, 0.25f));
                dz.AppendLine(b[0] + ": " + b[1] + "    " + b[2] + ": " + b[3]);
            }

            Paragraf(govde, "Dönemlere göre ilk denemede doğru", 22, TextAnchor.MiddleLeft, true, false, Varliklar.Bordo);
            dz.AppendLine().AppendLine("Dönemlere göre ilk denemede doğru:");
            foreach (var d in DONEMLER)
            {
                int a = (int)d[1], z = (int)d[2], goruldu = 0, tamam = 0;
                foreach (var s in Veri.Duraklar)
                {
                    if (s.year < a || s.year > z || s.questions.Length == 0) continue;
                    bool ok = o.ist.ilkDenemeDogru.Contains(s.year), yanlis = o.ist.ilkDenemeYanlis.Contains(s.year);
                    if (ok || yanlis) goruldu++;
                    if (ok) tamam++;
                }
                string deger = goruldu > 0 ? tamam + " / " + goruldu : "ulaşılmadı";
                var satir = TabloSatiri(govde, new[] { (string)d[0], deger, "" }, new[] { 2.2f, 0.8f, 1.6f });
                if (goruldu > 0) Cubuk(satir.GetChild(2), tamam / (float)goruldu);
                dz.AppendLine("  " + d[0] + ": " + deger);
            }

            Paragraf(govde, "Tekrar edilmesi gereken konular", 22, TextAnchor.MiddleLeft, true, false, Varliklar.Bordo);
            dz.AppendLine().AppendLine("Tekrar edilmesi gereken konular:");
            if (o.yanlislar.Count == 0) { Paragraf(govde, "Hiç yanlış cevap yok.", 19); dz.AppendLine("  Hiç yanlış cevap yok."); }
            int n = 0;
            foreach (var r in o.yanlislar)
            {
                n++;
                Paragraf(govde, n + ". <b>" + r.year + " " + Arayuz.Kacis(r.place) + ":</b> " + Arayuz.Kacis(r.q) + "  <i>Doğru cevap: <b>" + Arayuz.Kacis(r.a) + "</b></i>", 18);
                dz.AppendLine("  " + n + ". " + r.year + " " + r.place + ": " + r.q + " (Doğru cevap: " + r.a + ")");
            }

            var rz = Depo.KazanilanRozetler();
            if (rz.Count > 0)
            {
                var adlar = new List<string>();
                foreach (var id in rz) { var t = Depo.RozetBul(id); if (t != null) adlar.Add(t.name); }
                Paragraf(govde, "Rozetler", 22, TextAnchor.MiddleLeft, true, false, Varliklar.Bordo);
                Paragraf(govde, string.Join(" · ", adlar.ToArray()), 19);
                dz.AppendLine().AppendLine("Rozetler: " + string.Join(", ", adlar.ToArray()));
            }
            Paragraf(govde, "\nÖğretmen imzası: ____________________", 19);
            dz.AppendLine().AppendLine("Öğretmen imzası: ____________________");
            sonMetin = dz.ToString();
        }

        /// <summary>Başarı oranını gösteren yatay çubuk.</summary>
        static void Cubuk(Transform hucre, float oran)
        {
            var arka = Arayuz.Renkli(hucre, new Color(0.36f, 0.21f, 0.09f, 0.15f), "Cubuk");
            var rt = arka.rectTransform;
            rt.anchorMin = new Vector2(0, 0.5f); rt.anchorMax = new Vector2(1, 0.5f); rt.sizeDelta = new Vector2(0, 14);
            var dolgu = Arayuz.Renkli(rt, Varliklar.YesilAcik, "Dolgu");
            dolgu.rectTransform.anchorMin = Vector2.zero; dolgu.rectTransform.anchorMax = new Vector2(oran, 1);
            dolgu.rectTransform.offsetMin = dolgu.rectTransform.offsetMax = Vector2.zero;
        }

        void Kaydet()
        {
            try
            {
                string ad = "kurulustan-fethe-rapor-" + System.DateTime.Now.ToString("yyyy-MM-dd-HHmm") + ".txt";
                string klasor = Application.persistentDataPath;
                string belgeler = System.Environment.GetFolderPath(System.Environment.SpecialFolder.MyDocuments);
                if (Application.platform != RuntimePlatform.Android && !string.IsNullOrEmpty(belgeler) && System.IO.Directory.Exists(belgeler)) klasor = belgeler;
                string yol = System.IO.Path.Combine(klasor, ad);
                System.IO.File.WriteAllText(yol, sonMetin, new System.Text.UTF8Encoding(true));
                Pencere.Bildir("Rapor kaydedildi:\n" + yol, 6);
            }
            catch (System.Exception e) { Pencere.Bildir("Rapor kaydedilemedi: " + e.Message); }
        }

        public override bool Geri() { oyun.EkranGoster(Donus); return true; }
    }
}
