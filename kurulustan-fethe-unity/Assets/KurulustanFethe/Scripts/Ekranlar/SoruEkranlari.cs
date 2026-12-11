// =====================================================================================
//  SoruEkranlari.cs
//  ---------------------------------------------------------------------------------
//  Harita ve savaş olmadan, art arda şıklı soru soran Tekrar ekranı.
//  (Önceki sürümdeki Ön Test / Son Test ekranı kaldırıldı.)
//
//  TekrarEkrani
//    Öğrencinin oyunda yanlış yaptığı sorular (ya da seçilen dönemden karışık sorular).
//    Her sorudan sonra doğru cevap ve açıklama gösterilir. Doğru bilinen soru listeden çıkar.
//
//  Ekran, "SikliSoru" parçasını kullanır: soru metni + 4 şık düğmesi.
// =====================================================================================
using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace KurulustanFethe
{
    /// <summary>Bir durak + o durağın sorusu.</summary>
    public class DurakSorusu { public Durak durak; public Soru soru; }

    /// <summary>Soru metni ve şık düğmelerinden oluşan yeniden kullanılabilir parça.</summary>
    public class SikliSoru
    {
        static readonly string[] HARF = { "A", "B", "C", "D" };
        public Text No, Ust, Metin;
        public RectTransform Siklar;
        readonly List<Dugme> dugmeler = new List<Dugme>();
        List<string> siklar;
        Action<int> secildi;
        public bool Kilitli;

        public SikliSoru(RectTransform govde)
        {
            No = Arayuz.Yazi(govde, "", 17, Varliklar.MurekkepAcik, TextAnchor.MiddleCenter, false, true, "No");
            Ust = Arayuz.Yazi(govde, "", 17, Varliklar.Bordo, TextAnchor.MiddleCenter, true, false, "Ust");
            Metin = Arayuz.Yazi(govde, "", 24, Varliklar.Murekkep, TextAnchor.MiddleCenter, false, false, "Soru");
            Siklar = Arayuz.Kutu("Siklar", govde);
            Arayuz.DikeyDuzen(Siklar.gameObject, 8);
        }

        public void Goster(string soru, List<string> karisikSiklar, Action<int> secilince)
        {
            Metin.text = Arayuz.Kacis(soru);
            siklar = karisikSiklar; secildi = secilince; Kilitli = false;
            Arayuz.Temizle(Siklar); dugmeler.Clear();
            for (int i = 0; i < siklar.Count; i++)
            {
                int k = i;
                var d = Arayuz.Dugme(Siklar, HARF[i] + "   " + Arayuz.Kacis(siklar[i]), DugmeTuru.Duz, () => Sec(k), 600, 52, 20);
                d.Etiket.alignment = TextAnchor.MiddleLeft;
                Arayuz.Boyut(d.gameObject, -1, 52, 1);
                dugmeler.Add(d);
            }
        }

        public void Sec(int i)
        {
            if (Kilitli || siklar == null || i < 0 || i >= siklar.Count) return;
            Kilitli = true;
            secildi(i);
        }

        /// <summary>Doğru şıkkı yeşil, seçilen yanlış şıkkı kırmızı yapar.</summary>
        public void Isaretle(int secilen, string dogru)
        {
            for (int k = 0; k < dugmeler.Count; k++)
            {
                dugmeler[k].Etkin = false;
                if (siklar[k] == dogru) dugmeler[k].Arka.color = Renk(Varliklar.DogruRengi, 0.35f);
                else if (k == secilen) dugmeler[k].Arka.color = Renk(Varliklar.YanlisRengi, 0.3f);
            }
        }
        static Color Renk(Color c, float a) { return new Color(c.r, c.g, c.b, a); }

        /// <summary>Sesli okuma metni: soru + "A: ..., B: ..."</summary>
        public string Konusma()
        {
            string t = SesliOkuma.Temiz(Metin.text);
            for (int i = 0; i < siklar.Count; i++) t += ". " + HARF[i] + ": " + siklar[i];
            return t;
        }

        /// <summary>Doğru şık + 3 yanlış şık, karışık sırada.</summary>
        public static List<string> SiklariKaristir(Soru q)
        {
            var l = new List<string> { q.GosterilenCevap };
            for (int i = 0; i < q.choices.Length && i < 3; i++) l.Add(q.choices[i]);
            return OyunYoneticisi.Karistir(l);
        }
    }

    // =================================================================================
    public class TekrarEkrani : Ekran
    {
        public override string Ad { get { return "tekrar"; } }

        RectTransform giris, calisma, bitis;
        Text sayi, bitisIstatistik, bitisMesaj, baslik, gbYazi;
        Dugme yanlislarim, sonraki;
        RectTransform donemler;
        Image ilerleme, gbArka;
        SikliSoru soru;
        List<DurakSorusu> sorular; int sira, dogruSayisi, cikan; bool yanlisModu, cevaplandi;
        List<string> siklar;
        int[] secilenDonem = { 1299, 1453 };

        static readonly object[][] DONEMLER = {
            new object[] { "Bütün dönemler", 1299, 1453 }, new object[] { "Kuruluş (1326–1354)", 1326, 1354 },
            new object[] { "Rumeli (1362–1389)", 1362, 1389 }, new object[] { "Yıldırım ve Ankara (1390–1402)", 1390, 1402 },
            new object[] { "Toparlanma ve fetih (1416–1453)", 1416, 1453 } };

        /// <summary>Yanlışlar listesindeki soruları veri dosyasında bulur.</summary>
        static List<DurakSorusu> YanlisSorular()
        {
            var l = new List<DurakSorusu>();
            foreach (var m in Depo.Yanlislar())
            {
                int i = Veri.DurakIndeksi(m.year);
                if (i < 0) continue;
                foreach (var q in Veri.Duraklar[i].questions)
                    if (q.q == m.q && q.choices.Length >= 3) { l.Add(new DurakSorusu { durak = Veri.Duraklar[i], soru = q }); break; }
            }
            return l;
        }
        public static int YanlisSayisi() { return YanlisSorular().Count; }

        protected override void Kur()
        {
            ArkaPlan(null);
            RectTransform govde, alt;
            baslik = KartKur("Tekrar", out govde, out alt, 900);
            Arayuz.Dugme(alt, "Ana Menü", DugmeTuru.Kirmizi, () => { SesliOkuma.Durdur(); oyun.EkranGoster("menu"); }, 200, 64, 20);

            giris = Bolum(govde, "Giris");
            Paragraf(giris, "Oyunda yanlış yaptığın sorular burada birikir. Doğru bildiğin soru listeden çıkar. Puan verilmez; her sorudan sonra doğru cevabı ve kısa açıklamasını görürsün.", 20);
            sayi = Paragraf(giris, "", 20, TextAnchor.MiddleLeft);
            var s1 = DugmeSatiri(giris);
            yanlislarim = Arayuz.Dugme(s1, "Yanlışlarımı Tekrar Et", DugmeTuru.Yesil, () => Baslat(true), 300, 66, 19);
            Paragraf(giris, "Ya da bir dönem seç, o dönemden 10 karışık soru gelsin:", 19, TextAnchor.MiddleLeft, true);
            donemler = Arayuz.Kutu("Donemler", giris);
            var gr = donemler.gameObject.AddComponent<GridLayoutGroup>();
            gr.cellSize = new Vector2(270, 44); gr.spacing = new Vector2(8, 8);
            gr.constraint = GridLayoutGroup.Constraint.FixedColumnCount; gr.constraintCount = 3;
            gr.childAlignment = TextAnchor.MiddleCenter;
            foreach (var d in DONEMLER)
            {
                int a = (int)d[1], z = (int)d[2];
                Arayuz.Dugme(donemler, (string)d[0], DugmeTuru.Duz, () => { secilenDonem = new[] { a, z }; DonemGoster(); }, 270, 44, 16);
            }
            var s2 = DugmeSatiri(giris);
            Arayuz.Dugme(s2, "Karışık Tekrar", DugmeTuru.Yesil, () => Baslat(false), 250, 66, 19);

            calisma = Bolum(govde, "Calisma");
            var cubuk = Arayuz.Renkli(calisma, new Color(0.36f, 0.21f, 0.09f, 0.15f), "Ilerleme");
            Arayuz.Boyut(cubuk.gameObject, -1, 8);
            ilerleme = Arayuz.Renkli(cubuk.transform, Varliklar.Altin, "Dolgu");
            ilerleme.rectTransform.anchorMin = Vector2.zero; ilerleme.rectTransform.anchorMax = new Vector2(0, 1);
            ilerleme.rectTransform.offsetMin = ilerleme.rectTransform.offsetMax = Vector2.zero;
            soru = new SikliSoru(calisma);
            var gb = Arayuz.Kutu("GeriBildirim", calisma);
            gbArka = gb.gameObject.AddComponent<Image>();
            Arayuz.DikeyDuzen(gb.gameObject, 6, new RectOffset(14, 14, 10, 10));
            gbYazi = Arayuz.Yazi(gb, "", 20, Varliklar.Murekkep, TextAnchor.MiddleCenter);
            var s3 = DugmeSatiri(calisma);
            sonraki = Arayuz.Dugme(s3, "Sonraki Soru", DugmeTuru.Yesil, Sonraki, 220, 62, 19);
            Arayuz.Dugme(s3, "Sesli oku", DugmeTuru.Duz, () => SesliOkuma.Oku(soru.Konusma(), true), 150, 40, 16).gameObject.SetActive(SesliOkuma.Destekleniyor);
            Arayuz.Dugme(s3, "Bırak", DugmeTuru.Duz, () => { SesliOkuma.Durdur(); Ac(); }, 120, 40, 16);

            bitis = Bolum(govde, "Bitis");
            Paragraf(bitis, "Tekrar tamamlandı", 30, TextAnchor.MiddleCenter, true, false, Varliklar.Bordo);
            bitisIstatistik = Paragraf(bitis, "", 22, TextAnchor.MiddleCenter);
            bitisMesaj = Paragraf(bitis, "", 20, TextAnchor.MiddleCenter, false, true);
            var s4 = DugmeSatiri(bitis);
            Arayuz.Dugme(s4, "Yeniden", DugmeTuru.Yesil, Ac, 200, 62, 19);
        }

        RectTransform Bolum(RectTransform govde, string ad)
        {
            var b = Arayuz.Kutu(ad, govde);
            Arayuz.DikeyDuzen(b.gameObject, 10);
            return b;
        }
        void Gorunum(RectTransform acik) { giris.gameObject.SetActive(acik == giris); calisma.gameObject.SetActive(acik == calisma); bitis.gameObject.SetActive(acik == bitis); }

        void DonemGoster()
        {
            for (int i = 0; i < donemler.childCount; i++)
            {
                var d = donemler.GetChild(i).GetComponent<Dugme>();
                bool secili = (int)DONEMLER[i][1] == secilenDonem[0] && (int)DONEMLER[i][2] == secilenDonem[1];
                d.Arka.color = secili ? new Color(0.95f, 0.84f, 0.49f, 1f) : new Color(1f, 0.97f, 0.88f, 0.55f);
            }
        }

        /// <summary>ek = "yanlislar" verilirse doğrudan yanlışlar tekrarı başlar.</summary>
        public void AcVeBaslat(string ek)
        {
            Ac();
            if (ek == "yanlislar" && YanlisSayisi() > 0) Baslat(true);
        }

        public override void Ac()
        {
            baslik.text = "Tekrar";
            int n = YanlisSayisi();
            sayi.text = n > 0 ? "Tekrar edilecek yanlışın: <b>" + n + "</b>" : "Şu an tekrar edilecek yanlışın yok. Oyunda yanlış yaptığın sorular buraya eklenir.";
            yanlislarim.Etkin = n > 0;
            DonemGoster();
            Gorunum(giris);
        }

        void Baslat(bool yanlislar)
        {
            yanlisModu = yanlislar;
            if (yanlislar) sorular = OyunYoneticisi.Karistir(YanlisSorular());
            else
            {
                var havuz = new List<DurakSorusu>();
                foreach (var s in Veri.Duraklar)
                {
                    if (s.year < secilenDonem[0] || s.year > secilenDonem[1]) continue;
                    foreach (var q in s.questions) if (q.YaziSorusu && q.choices.Length >= 3) havuz.Add(new DurakSorusu { durak = s, soru = q });
                }
                sorular = OyunYoneticisi.Karistir(havuz);
                if (sorular.Count > 10) sorular.RemoveRange(10, sorular.Count - 10);
            }
            if (sorular.Count == 0) return;
            sira = 0; dogruSayisi = 0; cikan = 0;
            baslik.text = yanlislar ? "Yanlışlarımı Tekrar" : "Karışık Tekrar";
            Gorunum(calisma);
            Goster();
        }

        void Goster()
        {
            var it = sorular[sira];
            cevaplandi = false;
            soru.No.text = (sira + 1) + " / " + sorular.Count;
            soru.Ust.text = it.durak.year + " · " + Arayuz.Kacis(it.durak.place);
            ilerleme.rectTransform.anchorMax = new Vector2((float)sira / sorular.Count, 1);
            siklar = SikliSoru.SiklariKaristir(it.soru);
            soru.Goster(it.soru.q, siklar, Secildi);
            gbArka.transform.gameObject.SetActive(false);
            sonraki.gameObject.SetActive(false);
            SesliOkuma.Oku(soru.Konusma());
        }

        void Secildi(int i)
        {
            if (cevaplandi) return;
            cevaplandi = true;
            var it = sorular[sira];
            string dogru = it.soru.GosterilenCevap;
            bool ok = siklar[i] == dogru;
            soru.Isaretle(i, dogru);
            string neden = string.IsNullOrEmpty(it.soru.why) ? it.durak.info : it.soru.why;
            if (ok)
            {
                dogruSayisi++;
                if (yanlisModu) { Depo.YanlisSil(it.durak.year, it.soru.q); cikan++; }
                SesYoneticisi.Cal("correct");
            }
            else
            {
                if (!yanlisModu) Depo.YanlisEkle(it.durak.year, it.soru.q);
                SesYoneticisi.Cal("wrong");
            }
            var c = ok ? Varliklar.DogruRengi : Varliklar.YanlisRengi;
            gbArka.color = new Color(c.r, c.g, c.b, 0.12f);
            gbYazi.text = "<b><color=" + Arayuz.RenkKodu(c) + ">" + (ok ? "DOĞRU!" : "YANLIŞ") + "</color></b>\nDoğru cevap: <b>" + Arayuz.Kacis(dogru) + "</b>\n<i>" + Arayuz.Kacis(neden) + "</i>";
            gbArka.gameObject.SetActive(true);
            sonraki.Yazi = sira + 1 < sorular.Count ? "Sonraki Soru" : "Bitir";
            sonraki.gameObject.SetActive(true);
            SesliOkuma.Oku((ok ? "Doğru! " : "Yanlış. Doğru cevap: " + dogru + ". ") + neden);
        }

        void Sonraki()
        {
            sira++;
            if (sira < sorular.Count) { Goster(); return; }
            SesliOkuma.Durdur();
            int kalan = YanlisSayisi();
            bitisIstatistik.text = "Doğru: <b>" + dogruSayisi + " / " + sorular.Count + "</b>" + (yanlisModu ? "     Listeden çıkan: <b>" + cikan + "</b>" : "") + "     Kalan yanlış: <b>" + kalan + "</b>";
            bitisMesaj.text = dogruSayisi == sorular.Count ? "Hepsini bildin, tebrikler!" : kalan > 0 ? "Bilemediğin sorular listende kaldı. Biraz sonra tekrar dene." : "Güzel çalıştın!";
            Gorunum(bitis);
            SesYoneticisi.Cal("seal");
        }

        void Update()
        {
            if (calisma == null || !calisma.gameObject.activeInHierarchy || Girdi.YaziYaziliyor()) return;
            int n = Girdi.RakamTusu();
            if (n >= 0 && !cevaplandi) soru.Sec(n);
            else if (cevaplandi && Girdi.Basildi(Tus.Enter)) Sonraki();
        }

        public override bool Geri()
        {
            if (calisma.gameObject.activeSelf) { SesliOkuma.Durdur(); Ac(); return true; }
            return base.Geri();
        }
    }
}
