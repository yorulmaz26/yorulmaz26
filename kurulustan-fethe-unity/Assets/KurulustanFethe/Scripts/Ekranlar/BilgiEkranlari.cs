// =====================================================================================
//  BilgiEkranlari.cs
//  ---------------------------------------------------------------------------------
//  AnsiklopediEkrani : kişiler, savaşlar, devletler ve şehirler için kısa bilgi kartları.
//                      Üstte arama kutusu ve kategori sekmeleri vardır. Arama Türkçe
//                      harflere duyarsızdır ("kosovo" yazınca "Kosova" da bulunur).
//  SerefDefteri      : en yüksek 10 puan + öğrencinin rozetleri.
//  OgretmenEkrani    : bu cihazda çözülen bütün test ve oyun sonuçları, ön/son test
//                      ortalaması, CSV (Excel) dosyasına aktarma ve kayıtları silme.
// =====================================================================================
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace KurulustanFethe
{
    public class AnsiklopediEkrani : Ekran
    {
        public override string Ad { get { return "ansiklopedi"; } }
        static readonly string[] KATEGORI = { "", "kisi", "savas", "devlet", "sehir" };
        static readonly string[] KATEGORI_ADI = { "Hepsi", "Kişiler", "Savaşlar", "Devletler", "Şehirler" };
        static readonly Dictionary<string, string> TEK_AD = new Dictionary<string, string> { { "kisi", "Kişi" }, { "savas", "Savaş" }, { "devlet", "Devlet / Beylik" }, { "sehir", "Şehir" } };

        RectTransform liste;
        InputField arama;
        readonly List<Dugme> sekmeler = new List<Dugme>();
        string kategori = "";
        ScrollRect kaydirma;

        protected override void Kur()
        {
            ArkaPlan(null);
            RectTransform govde, alt;
            KartKur("Ansiklopedi", out govde, out alt, 980);
            Arayuz.Dugme(alt, "Geri", DugmeTuru.Kirmizi, () => oyun.EkranGoster("menu"), 200, 64, 20);
            kaydirma = govde.GetComponentInParent<ScrollRect>();

            // Arama + sekmeler gövdenin başında
            var ust = Arayuz.Kutu("Ust", govde);
            Arayuz.YatayDuzen(ust.gameObject, 8, TextAnchor.MiddleLeft);
            arama = Arayuz.Giris(ust, "Ara: ör. Orhan, Kosova, Bursa…", 19, 300, 46);
            Arayuz.Boyut(arama.gameObject, 300, 46, 1);
            arama.onValueChanged.AddListener(_ => Listele());
            for (int i = 0; i < KATEGORI.Length; i++)
            {
                string k = KATEGORI[i];
                var d = Arayuz.Dugme(ust, KATEGORI_ADI[i], DugmeTuru.Duz, () => { kategori = k; Listele(); }, 104, 46, 16);
                sekmeler.Add(d);
            }
            liste = Arayuz.Kutu("Liste", govde);
            Arayuz.DikeyDuzen(liste.gameObject, 10);
        }

        public override void Ac() { Ac(null); }
        public void Ac(string sorgu)
        {
            arama.text = sorgu ?? "";
            Listele();
            kaydirma.verticalNormalizedPosition = 1;
        }

        void Listele()
        {
            for (int i = 0; i < sekmeler.Count; i++)
                sekmeler[i].Arka.color = KATEGORI[i] == kategori ? new Color(0.95f, 0.84f, 0.49f, 1f) : new Color(1f, 0.97f, 0.88f, 0.55f);
            Arayuz.Temizle(liste);
            string q = CevapKontrol.Normallestir((arama.text ?? "").Trim());
            var maddeler = new List<AnsiklopediMaddesi>();
            foreach (var m in Veri.Ansiklopedi)
            {
                if (kategori.Length > 0 && m.cat != kategori) continue;
                if (q.Length > 0 && CevapKontrol.Normallestir(m.name + " " + m.text + " " + m.years).IndexOf(q) < 0) continue;
                maddeler.Add(m);
            }
            // Önce oyundaki durak sırasına, sonra ada göre sırala
            maddeler.Sort((a, b) => a.stage != b.stage ? a.stage.CompareTo(b.stage) : string.Compare(a.name, b.name, System.StringComparison.CurrentCulture));
            if (maddeler.Count == 0) Paragraf(liste, "Sonuç bulunamadı.", 20, TextAnchor.MiddleCenter, false, true);
            foreach (var m in maddeler)
            {
                var kart = Arayuz.Kutu("Madde_" + m.id, liste);
                var zemin = kart.gameObject.AddComponent<Image>();
                zemin.color = new Color(1f, 0.98f, 0.9f, 0.45f);
                Arayuz.DikeyDuzen(kart.gameObject, 4, new RectOffset(14, 14, 10, 10));
                string tur; TEK_AD.TryGetValue(m.cat, out tur);
                Arayuz.Yazi(kart, "<b><color=" + Arayuz.RenkKodu(Varliklar.Bordo) + ">" + Arayuz.Kacis(m.name) + "</color></b>" +
                    (string.IsNullOrEmpty(m.years) ? "" : "   <i>" + m.years + "</i>") + "   <size=" + Mathf.RoundToInt(14 * Arayuz.YaziCarpani) + ">" + (tur ?? "") + "</size>",
                    21, Varliklar.Murekkep, TextAnchor.MiddleLeft);
                Arayuz.Yazi(kart, Arayuz.Kacis(m.text), 18, Varliklar.Murekkep, TextAnchor.UpperLeft);
                string alt = (m.stage > 0 ? "Oyundaki durak: <b>" + m.stage + "</b>" : "") + (string.IsNullOrEmpty(m.src) ? "" : (m.stage > 0 ? "   ·   " : "") + "Kaynak: TDV İslâm Ansiklopedisi");
                if (alt.Length > 0)
                {
                    var a = Arayuz.Yazi(kart, alt, 15, Varliklar.MurekkepAcik, TextAnchor.MiddleLeft, false, true);
                    if (!string.IsNullOrEmpty(m.src))
                    {
                        // Kaynağa dokununca tarayıcıda açılsın
                        a.raycastTarget = true;
                        var b = a.gameObject.AddComponent<Button>();
                        string url = m.src;
                        b.onClick.AddListener(() => Application.OpenURL(url));
                    }
                }
            }
        }
    }

    // =================================================================================
    public class SerefDefteri : Ekran
    {
        public override string Ad { get { return "seref"; } }
        RectTransform govde;

        protected override void Kur()
        {
            ArkaPlan(null);
            RectTransform alt;
            KartKur("Şeref Defteri", out govde, out alt, 940);
            Arayuz.Dugme(alt, "Geri", DugmeTuru.Kirmizi, () => oyun.EkranGoster("menu"), 200, 64, 20);
        }

        public override void Ac()
        {
            Arayuz.Temizle(govde);
            float[] o = { 0.4f, 2.2f, 0.9f, 0.9f, 0.9f, 1.3f };
            TabloSatiri(govde, new[] { "#", "Öğrenci", "Puan", "Zorluk", "Durak", "Tarih" }, o, true);
            var list = Depo.Skorlar();
            if (list.Count == 0) Paragraf(govde, "Henüz kayıt yok. İlk sen ol!", 20, TextAnchor.MiddleCenter, false, true);
            for (int i = 0; i < list.Count; i++)
            {
                var r = list[i];
                Color? zemin = i == 0 ? new Color(0.95f, 0.84f, 0.49f, 0.55f) : i == 1 ? new Color(0.8f, 0.8f, 0.8f, 0.45f) : i == 2 ? new Color(0.8f, 0.55f, 0.3f, 0.35f) : (Color?)null;
                TabloSatiri(govde, new[] { (i + 1).ToString(), Arayuz.Kacis(r.name), "<b>" + r.score + "</b>", r.diff == "zor" ? "Zor" : "Kolay",
                    r.done ? "1453 ★" : r.reached.ToString(), Depo.TarihYaz(r.date).Split(' ')[0] }, o, false, zemin);
            }

            Paragraf(govde, "Rozetlerin · " + Arayuz.Kacis(Depo.ProfilEtiketi()), 22, TextAnchor.MiddleLeft, true, false, Varliklar.Bordo);
            var izgara = Arayuz.Kutu("Rozetler", govde);
            var g = izgara.gameObject.AddComponent<GridLayoutGroup>();
            g.cellSize = new Vector2(420, 62); g.spacing = new Vector2(12, 10);
            g.constraint = GridLayoutGroup.Constraint.FixedColumnCount; g.constraintCount = 2;
            var kazanilan = Depo.KazanilanRozetler();
            foreach (var r in Depo.ROZETLER) RozetKarti(izgara, r, kazanilan.Contains(r.id), true);
        }
    }

    // =================================================================================
    public class OgretmenEkrani : Ekran
    {
        public override string Ad { get { return "ogretmen"; } }
        RectTransform govde;

        protected override void Kur()
        {
            ArkaPlan(null);
            RectTransform alt;
            KartKur("Öğretmen · Sonuçlar", out govde, out alt, 1100);
            Arayuz.Dugme(alt, "CSV'ye Aktar", DugmeTuru.Yesil, Aktar, 210, 62, 18);
            Arayuz.Dugme(alt, "Kayıtları Sil", DugmeTuru.Kirmizi, () => Pencere.Onay(
                "Bu cihazdaki bütün test ve oyun sonuçları, şeref defteri ve rozetler silinsin mi? Bu işlem geri alınamaz.", "Sil",
                () => { Depo.SonuclariSil(); Ac(); }), 200, 62, 18);
            Arayuz.Dugme(alt, "Geri", DugmeTuru.Kirmizi, () => oyun.EkranGoster("menu"), 160, 62, 18);
        }

        public override void Ac()
        {
            Arayuz.Temizle(govde);
            var hepsi = Depo.Sonuclar();

            // --- Özet: hem ön hem son testi olan öğrencilerin ortalamaları ---
            var ogrenci = new Dictionary<string, SonucKaydi[]>();
            foreach (var r in hepsi)
            {
                if (r.type != "on" && r.type != "son") continue;
                string k = CevapKontrol.TurkceKucuk(r.name) + "|" + CevapKontrol.TurkceKucuk(r.cls);
                if (!ogrenci.ContainsKey(k)) ogrenci[k] = new SonucKaydi[2];
                ogrenci[k][r.type == "on" ? 0 : 1] = r; // en son kayıt öncekini ezer
            }
            float onT = 0, sonT = 0; int cift = 0;
            foreach (var c in ogrenci.Values)
                if (c[0] != null && c[1] != null && c[0].total > 0 && c[1].total > 0) { cift++; onT += c[0].correct * 100f / c[0].total; sonT += c[1].correct * 100f / c[1].total; }
            string ozet = "<b>" + hepsi.Count + "</b> kayıt";
            if (cift > 0)
            {
                float a1 = onT / cift, a2 = sonT / cift;
                ozet += " · Ön ve son testi olan <b>" + cift + "</b> öğrenci: ön test ortalaması <b>%" + Mathf.RoundToInt(a1) + "</b>, son test ortalaması <b>%" +
                        Mathf.RoundToInt(a2) + "</b> (" + (a2 >= a1 ? "+" : "") + Mathf.RoundToInt(a2 - a1) + " puan)";
            }
            Paragraf(govde, ozet, 19, TextAnchor.MiddleLeft);

            // --- Tablo: en yeni kayıt en üstte ---
            float[] o = { 1.3f, 1.6f, 0.6f, 0.8f, 1.2f, 1.5f };
            TabloSatiri(govde, new[] { "Tarih", "Öğrenci", "Sınıf", "Tür", "Sonuç", "Ayrıntı" }, o, true, null, 17);
            if (hepsi.Count == 0) Paragraf(govde, "Henüz kayıt yok.", 19, TextAnchor.MiddleCenter, false, true);
            int sinir = 300; // çok uzun listelerde ekran yavaşlamasın
            for (int i = hepsi.Count - 1; i >= 0 && sinir-- > 0; i--)
            {
                var r = hepsi[i];
                string tur; Depo.TUR_ADLARI.TryGetValue(r.type, out tur);
                string sonuc = r.type == "oyun" ? r.score + " puan · %" + (r.total > 0 ? Mathf.RoundToInt(r.correct * 100f / r.total) : 0) : r.correct + " / " + r.total;
                string ayrinti = r.type == "oyun" ? (r.done ? "Bitirdi" : "Yarım: " + r.reached) + " · " + (r.diff == "zor" ? "Zor" : "Kolay") : "";
                TabloSatiri(govde, new[] { Depo.TarihYaz(r.date), Arayuz.Kacis(r.name), Arayuz.Kacis(r.cls), tur ?? r.type, sonuc, ayrinti }, o, false,
                    i % 2 == 0 ? new Color(1, 1, 1, 0.22f) : (Color?)null, 16);
            }
        }

        void Aktar()
        {
            try
            {
                string yol = Depo.CSVKaydet();
                Pencere.Bildir("Sonuçlar kaydedildi (Excel ile açılabilir):\n" + yol, 7);
            }
            catch (System.Exception e) { Pencere.Bildir("Dosya kaydedilemedi: " + e.Message); }
        }
    }
}
