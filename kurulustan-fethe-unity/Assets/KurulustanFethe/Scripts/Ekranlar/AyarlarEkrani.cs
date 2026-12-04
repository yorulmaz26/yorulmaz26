// =====================================================================================
//  AyarlarEkrani.cs
//  ---------------------------------------------------------------------------------
//  Erişilebilirlik ve oyun ayarları. Her ayar bir satırdır: solda adı, sağda seçenek
//  düğmeleri ("segment"). Seçilen düğme altın renkli görünür. Ayarlar hemen uygulanır ve
//  Depo.AyarKaydet ile kalıcı olarak saklanır (oyun kapatılıp açılınca hatırlanır).
//
//    Ses               : Açık / Kapalı (efektler + müzik)
//    Müzik             : Açık / Kapalı
//    Soruları sesli oku: Açık / Kapalı (yalnızca Android)
//    Yazı boyutu       : Normal / Büyük / Çok büyük
//    Renk körü modu    : yeşil-kırmızı yerine mavi-turuncu
//    Hak sistemi       : her durakta 3 hak / bütün oyunda 3 can
//    Giriş animasyonu  : Oyna'ya basınca sinematik gösterilsin mi
// =====================================================================================
using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace KurulustanFethe
{
    public class AyarlarEkrani : Ekran
    {
        public override string Ad { get { return "ayarlar"; } }

        RectTransform govde;
        Text not;
        // Her segment: ayar anahtarı → (değer → düğme)
        readonly Dictionary<string, Dictionary<string, Dugme>> segmentler = new Dictionary<string, Dictionary<string, Dugme>>();

        protected override void Kur()
        {
            ArkaPlan(null);
            RectTransform alt;
            KartKur("Ayarlar", out govde, out alt, 820);
            Arayuz.Dugme(alt, "Geri", DugmeTuru.Kirmizi, () => oyun.EkranGoster("menu"), 200, 64, 20);

            Segment("ses", "Ses", new[] { "1", "0" }, new[] { "Açık", "Kapalı" });
            Segment("muzik", "Müzik", new[] { "1", "0" }, new[] { "Açık", "Kapalı" });
            Segment("tts", "Soruları sesli oku", new[] { "1", "0" }, new[] { "Açık", "Kapalı" });
            Segment("font", "Yazı boyutu", new[] { "1", "2", "3" }, new[] { "Normal", "Büyük", "Çok büyük" });
            Segment("cb", "Renk körü modu", new[] { "1", "0" }, new[] { "Açık", "Kapalı" });
            Segment("mode", "Hak sistemi", new[] { "perStage", "global" }, new[] { "Her durakta 3", "Toplam 3 can" });
            Segment("intro", "Giriş animasyonu", new[] { "1", "0" }, new[] { "Göster", "Gösterme" });
            not = Paragraf(govde, "", 17, TextAnchor.MiddleLeft, false, true, Varliklar.MurekkepAcik);
            Paragraf(govde, "Yazı boyutu değişikliği ekranlar yeniden açıldığında tam olarak uygulanır.", 15, TextAnchor.MiddleLeft, false, true, Varliklar.MurekkepAcik);
        }

        void Segment(string anahtar, string etiket, string[] degerler, string[] yazilar)
        {
            var satir = Arayuz.Kutu("Ayar_" + anahtar, govde);
            Arayuz.YatayDuzen(satir.gameObject, 10, TextAnchor.MiddleLeft);
            var e = Arayuz.Yazi(satir, etiket, 21, Varliklar.Murekkep, TextAnchor.MiddleLeft, true);
            Arayuz.Boyut(e.gameObject, 230, 50);
            var d = new Dictionary<string, Dugme>();
            for (int i = 0; i < degerler.Length; i++)
            {
                string v = degerler[i];
                d[v] = Arayuz.Dugme(satir, yazilar[i], DugmeTuru.Duz, () => Degistir(anahtar, v), 150, 46, 17);
            }
            segmentler[anahtar] = d;
        }

        public override void Ac() { Goster(); }

        /// <summary>Kayıtlı ayarları okuyup düğmelerin seçili hâllerini günceller.</summary>
        void Goster()
        {
            var a = Depo.Ayar();
            var degerler = new Dictionary<string, string>
            {
                { "ses", SesYoneticisi.Sessiz ? "0" : "1" }, { "muzik", a.music ? "1" : "0" }, { "tts", a.tts ? "1" : "0" },
                { "font", a.font.ToString() }, { "cb", a.cb ? "1" : "0" },
                { "mode", Veri.Ayar.mode }, { "intro", a.intro ? "1" : "0" }
            };
            foreach (var s in segmentler)
                foreach (var d in s.Value)
                    d.Value.Arka.color = degerler[s.Key] == d.Key ? new Color(0.95f, 0.84f, 0.49f, 1f) : new Color(1f, 0.97f, 0.88f, 0.55f);

            string n = "";
            if (!SesliOkuma.Destekleniyor) n = "Sesli okuma yalnızca Android sürümünde çalışır.";
            else if (a.tts && !SesliOkuma.TurkceVar) n = "Bu cihazda Türkçe ses bulunamadı. Ayarlar → Sistem → Diller → Metin okuma bölümünden Türkçe ses indirilebilir.";
            not.text = n;
            not.gameObject.SetActive(n.Length > 0);
        }

        void Degistir(string anahtar, string v)
        {
            var a = Depo.Ayar();
            switch (anahtar)
            {
                case "ses": SesYoneticisi.SessizYap(v == "0"); a = Depo.Ayar(); break;
                case "muzik": a.music = v == "1"; break;
                case "tts": a.tts = v == "1"; break;
                case "font": a.font = int.Parse(v); break;
                case "cb": a.cb = v == "1"; break;
                case "mode": a.mode = v; break;
                case "intro": a.intro = v == "1"; break;
            }
            Depo.AyarKaydet(a);
            oyun.AyarlariUygula();
            if (anahtar == "tts" && v == "1") SesliOkuma.Oku("Sorular sesli okunacak.", true);
            Goster();
        }
    }

    // =================================================================================
    //  Nasıl Oynanır / Hakkında: kaydırılabilir düz metin ekranları.
    //  Metinler Resources/Veri/metinler.json dosyasındadır; her satır bir paragraftır.
    // =================================================================================
    public class NasilOynanirEkrani : Ekran
    {
        public override string Ad { get { return "nasil"; } }
        protected override void Kur()
        {
            ArkaPlan(null);
            RectTransform govde, alt;
            KartKur("Nasıl Oynanır?", out govde, out alt, 900);
            Arayuz.Dugme(alt, "Geri", DugmeTuru.Kirmizi, () => oyun.EkranGoster("menu"), 200, 64, 20);
            foreach (var satir in Veri.Metinler.howto.Split('\n'))
                if (satir.Trim().Length > 0) Paragraf(govde, "•  " + satir.Trim(), 20);
        }
    }

    public class HakkindaEkrani : Ekran
    {
        public override string Ad { get { return "hakkinda"; } }
        protected override void Kur()
        {
            ArkaPlan(null);
            RectTransform govde, alt;
            KartKur("Hakkında", out govde, out alt, 900);
            Arayuz.Dugme(alt, "Geri", DugmeTuru.Kirmizi, () => oyun.EkranGoster("menu"), 200, 64, 20);
            foreach (var satir in Veri.Metinler.about.Split('\n'))
                if (satir.Trim().Length > 0) Paragraf(govde, satir.Trim(), 19);
            Paragraf(govde, "Yazı tipi: EB Garamond (SIL Open Font License). Bu sürüm Unity ile geliştirilmiştir.", 16, TextAnchor.UpperLeft, false, true, Varliklar.MurekkepAcik);
        }
    }
}
