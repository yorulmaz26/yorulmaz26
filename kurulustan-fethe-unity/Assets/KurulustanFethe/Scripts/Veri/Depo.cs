// =====================================================================================
//  Depo.cs
//  ---------------------------------------------------------------------------------
//  Oyunun KALICI verilerini saklar: oyun kapatılıp açılınca da kaybolmayan bilgiler.
//    - Öğrenci adı ve sınıfı
//    - Ayarlar (ses, müzik, sesli okuma, yazı boyutu, renk körü modu, oyun modu)
//    - Yarım kalan oyun (Devam Et)
//    - Sonuçlar (ön test, son test, oyun) -> öğretmen ekranı ve CSV dosyası
//    - Şeref Defteri (en yüksek 10 puan)
//    - Rozetler ve yanlış yapılan sorular (öğrenci başına)
//
//  Unity'de küçük verileri saklamanın en kolay yolu PlayerPrefs'tir:
//      PlayerPrefs.SetString("anahtar", "değer");  PlayerPrefs.GetString("anahtar");
//  Windows'ta kayıt defterinde, Android'de uygulamanın kendi klasöründe durur.
//  Karmaşık verileri (listeler) önce JsonUtility ile metne çevirip öyle saklıyoruz.
//  Not: JsonUtility "Dictionary" saklayamaz; bu yüzden öğrenci başına veriler
//  { anahtar, liste } şeklindeki küçük sınıfların listesi olarak tutulur.
// =====================================================================================
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Text;
using UnityEngine;

namespace KurulustanFethe
{
    // ---------------------------------------------------------------- veri sınıfları

    [Serializable]
    public class Profil
    {
        public string name = "";
        public string cls = "";
    }

    [Serializable]
    public class AyarKaydi
    {
        public int font = 1;          // yazı boyutu: 1 normal, 2 büyük, 3 çok büyük
        public bool cb = false;       // renk körü modu (yeşil/kırmızı yerine mavi/turuncu)
        public bool tts = false;      // soruları sesli oku
        public bool music = true;     // müzik
        public bool muted = false;    // efekt sesleri kapalı mı
        public string mode = "";      // "" (veri dosyasındaki) | "perStage" | "global"
        public bool intro = true;     // giriş animasyonu gösterilsin mi
    }

    /// <summary>"Öğrendiklerin" ekranında gösterilen, yanlış cevaplanmış bir soru.</summary>
    [Serializable]
    public class GozdenGecir
    {
        public int year;
        public string place;
        public string q;
        public string a;      // doğru cevap
        public string your;   // öğrencinin cevabı
        public string why;    // açıklama
    }

    /// <summary>Bir oyun boyunca tutulan istatistikler (rozetler ve rapor için).</summary>
    [Serializable]
    public class OyunIstatistigi
    {
        public List<int> ilkDenemeDogru = new List<int>();   // ilk denemede doğru bilinen durak yılları
        public List<int> ilkDenemeYanlis = new List<int>();  // ilk denemede yanlış yapılan durak yılları
        public int mapAsked, mapOk, orderAsked, orderOk, hints;
        public int reached;   // en son ulaşılan (sorusu sorulan) durak yılı
        public int passed;    // en son geçilen durak yılı
    }

    /// <summary>Yarım kalan oyunun kaydı ("Devam Et" düğmesi bunu kullanır).</summary>
    [Serializable]
    public class OyunKaydi
    {
        public int v = 1;              // kayıt biçiminin sürümü
        public int stage;              // kaldığı durak sırası
        public int score, correct, answered;
        public List<GozdenGecir> review = new List<GozdenGecir>();
        public float elapsed;          // o ana kadar geçen süre (saniye)
        public string diff;            // "kolay" | "zor"
        public OyunIstatistigi st = new OyunIstatistigi();
        public string who;             // hangi öğrencinin kaydı
        public string mode;
    }

    /// <summary>Bir test ya da oyun sonucu (öğretmen ekranındaki bir satır).</summary>
    [Serializable]
    public class SonucKaydi
    {
        public string type;      // "on" (ön test) | "son" (son test) | "oyun"
        public string name, cls, date, diff, mode;
        public int score, correct, total, reached;
        public int secs;
        public bool done;        // oyunu bitirdi mi
        public List<string> wrong = new List<string>();  // yanlış yapılan konular
    }

    [Serializable]
    public class SkorKaydi
    {
        public string name, diff, date;
        public int score, secs, reached;
        public bool done;
    }

    /// <summary>Öğrenci başına bir liste (rozetler / yanlışlar) – Dictionary yerine.</summary>
    [Serializable] public class OgrenciRozetleri { public string key; public List<string> ids = new List<string>(); }
    [Serializable] public class YanlisSoru { public int year; public string q; }
    [Serializable] public class OgrenciYanlislari { public string key; public List<YanlisSoru> items = new List<YanlisSoru>(); }

    // JsonUtility en üstte liste kabul etmez; listeleri bu "sarmalayıcı" sınıflarla saklıyoruz.
    [Serializable] class SonucListesi { public List<SonucKaydi> l = new List<SonucKaydi>(); }
    [Serializable] class SkorListesi { public List<SkorKaydi> l = new List<SkorKaydi>(); }
    [Serializable] class RozetListesi { public List<OgrenciRozetleri> l = new List<OgrenciRozetleri>(); }
    [Serializable] class YanlisListesi { public List<OgrenciYanlislari> l = new List<OgrenciYanlislari>(); }

    /// <summary>Bir rozetin tanımı.</summary>
    public class RozetTanimi
    {
        public string id, icon, name, desc;
        public RozetTanimi(string id, string icon, string name, string desc) { this.id = id; this.icon = icon; this.name = name; this.desc = desc; }
    }

    // ---------------------------------------------------------------- depo

    public static class Depo
    {
        // PlayerPrefs anahtarları
        const string K_PROFIL = "kf_profile", K_AYAR = "kf_settings", K_KAYIT = "kf_save",
                     K_SONUC = "kf_results", K_SKOR = "kf_scores", K_ROZET = "kf_badges", K_YANLIS = "kf_mistakes";

        static T Oku<T>(string anahtar) where T : class, new()
        {
            string s = PlayerPrefs.GetString(anahtar, "");
            if (string.IsNullOrEmpty(s)) return new T();
            try { return JsonUtility.FromJson<T>(s) ?? new T(); }
            catch (Exception) { return new T(); } // bozuk kayıt oyunu çökertmesin
        }
        static void Yaz(string anahtar, object o)
        {
            PlayerPrefs.SetString(anahtar, JsonUtility.ToJson(o));
            PlayerPrefs.Save(); // hemen diske yaz (Android'de uygulama aniden kapanabilir)
        }

        // ------------------------------------------------------------ öğrenci
        public static Profil Profil() { return Oku<Profil>(K_PROFIL); }
        public static void ProfilKaydet(string ad, string sinif)
        {
            ad = (ad ?? "").Trim(); sinif = (sinif ?? "").Trim();
            if (ad.Length > 40) ad = ad.Substring(0, 40);
            if (sinif.Length > 20) sinif = sinif.Substring(0, 20);
            Yaz(K_PROFIL, new Profil { name = ad, cls = sinif });
        }
        /// <summary>Ekranda gösterilecek ad: "Ayşe Yılmaz (7-A)" ya da "Misafir"</summary>
        public static string ProfilEtiketi()
        {
            var p = Profil();
            return p.name.Length > 0 ? p.name + (p.cls.Length > 0 ? " (" + p.cls + ")" : "") : "Misafir";
        }
        /// <summary>Öğrenciyi tanıyan anahtar: "ayşe yılmaz|7-a". Rozetler ve yanlışlar bu anahtarla saklanır.</summary>
        public static string ProfilAnahtari()
        {
            var p = Profil();
            return CevapKontrol.TurkceKucuk(p.name.Length > 0 ? p.name : "Misafir") + "|" + CevapKontrol.TurkceKucuk(p.cls);
        }
        static string Anahtar(string ad, string sinif) { return CevapKontrol.TurkceKucuk(ad ?? "") + "|" + CevapKontrol.TurkceKucuk(sinif ?? ""); }

        // ------------------------------------------------------------ ayarlar
        public static AyarKaydi Ayar() { return Oku<AyarKaydi>(K_AYAR); }
        public static void AyarKaydet(AyarKaydi a) { Yaz(K_AYAR, a); }

        // ------------------------------------------------------------ yarım kalan oyun
        public static OyunKaydi KayitliOyun()
        {
            if (!PlayerPrefs.HasKey(K_KAYIT)) return null;
            var k = Oku<OyunKaydi>(K_KAYIT);
            return k.v == 1 && k.stage > 0 ? k : null;
        }
        public static void OyunuKaydet(OyunKaydi k) { Yaz(K_KAYIT, k); }
        public static void KaydiSil() { PlayerPrefs.DeleteKey(K_KAYIT); PlayerPrefs.Save(); }

        // ------------------------------------------------------------ sonuçlar
        public static List<SonucKaydi> Sonuclar() { return Oku<SonucListesi>(K_SONUC).l; }
        public static void SonucEkle(SonucKaydi r)
        {
            var p = Profil();
            if (string.IsNullOrEmpty(r.name)) r.name = p.name.Length > 0 ? p.name : "Misafir";
            if (r.cls == null) r.cls = p.cls;
            if (string.IsNullOrEmpty(r.date)) r.date = DateTime.Now.ToString("o"); // ISO tarih biçimi
            var list = Oku<SonucListesi>(K_SONUC);
            list.l.Add(r);
            if (list.l.Count > 2000) list.l.RemoveRange(0, list.l.Count - 2000); // en eski kayıtları at
            Yaz(K_SONUC, list);
        }
        public static void SonuclariSil() { PlayerPrefs.DeleteKey(K_SONUC); PlayerPrefs.DeleteKey(K_SKOR); PlayerPrefs.DeleteKey(K_ROZET); PlayerPrefs.Save(); }

        /// <summary>Bu öğrencinin verilen türdeki EN SON sonucu (ör. son ön testi).</summary>
        public static SonucKaydi SonSonuc(string tur)
        {
            var list = Sonuclar(); string k = ProfilAnahtari();
            for (int i = list.Count - 1; i >= 0; i--)
                if (list[i].type == tur && Anahtar(list[i].name, list[i].cls) == k) return list[i];
            return null;
        }

        public static readonly Dictionary<string, string> TUR_ADLARI = new Dictionary<string, string>
        { { "on", "Ön test" }, { "son", "Son test" }, { "oyun", "Oyun" } };

        public static string TarihYaz(string iso)
        {
            DateTime d;
            if (!DateTime.TryParse(iso, null, DateTimeStyles.RoundtripKind, out d)) return iso;
            return d.ToLocalTime().ToString("dd.MM.yyyy HH:mm");
        }

        /// <summary>Bütün sonuçları Excel'in açabileceği CSV metnine çevirir.
        /// Türkçe Excel noktalı virgülü (;) ayraç kabul eder. Baştaki görünmez BOM karakteri (﻿)
        /// Excel'in Türkçe harfleri doğru göstermesini sağlar.</summary>
        public static string CSV()
        {
            var sb = new StringBuilder("﻿");
            sb.Append("Tarih;Öğrenci;Sınıf;Tür;Zorluk;Puan;Doğru;Soru;Başarı %;Ulaşılan durak;Süre (sn);Bitirdi;Yanlış yapılan konular\r\n");
            foreach (var r in Sonuclar())
            {
                string tur; TUR_ADLARI.TryGetValue(r.type, out tur);
                var hucreler = new[] {
                    TarihYaz(r.date), r.name, r.cls, tur ?? r.type, r.diff ?? "", r.score.ToString(), r.correct.ToString(), r.total.ToString(),
                    r.total > 0 ? Mathf.RoundToInt(r.correct * 100f / r.total).ToString() : "",
                    r.reached > 0 ? r.reached.ToString() : "", r.secs > 0 ? r.secs.ToString() : "",
                    r.type == "oyun" ? (r.done ? "evet" : "hayır") : "", string.Join(" | ", r.wrong.ToArray())
                };
                for (int i = 0; i < hucreler.Length; i++)
                {
                    string h = hucreler[i] ?? "";
                    // içinde ; " ya da satır sonu olan hücre tırnak içine alınır
                    if (h.IndexOfAny(new[] { ';', '"', '\n', '\r' }) >= 0) h = "\"" + h.Replace("\"", "\"\"") + "\"";
                    sb.Append(h).Append(i < hucreler.Length - 1 ? ";" : "\r\n");
                }
            }
            return sb.ToString();
        }

        /// <summary>CSV dosyasını diske yazar ve yolunu döndürür.
        /// Bilgisayarda: Belgeler klasörü. Android'de: uygulamanın dosya klasörü
        /// (Android/data/…/files – telefonu bilgisayara bağlayınca görünür).</summary>
        public static string CSVKaydet()
        {
            string ad = "kurulustan-fethe-sonuclar-" + DateTime.Now.ToString("yyyy-MM-dd-HHmm") + ".csv";
            string klasor = Application.persistentDataPath;
            if (Application.platform == RuntimePlatform.WindowsPlayer || Application.platform == RuntimePlatform.WindowsEditor ||
                Application.platform == RuntimePlatform.OSXPlayer || Application.platform == RuntimePlatform.OSXEditor)
            {
                string belgeler = Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments);
                if (!string.IsNullOrEmpty(belgeler) && Directory.Exists(belgeler)) klasor = belgeler;
            }
            string yol = Path.Combine(klasor, ad);
            File.WriteAllText(yol, CSV(), new UTF8Encoding(false));
            return yol;
        }

        // ------------------------------------------------------------ şeref defteri
        public static List<SkorKaydi> Skorlar() { return Oku<SkorListesi>(K_SKOR).l; }
        /// <summary>Puanı ekler; ilk 10'a girerse sırasını (1–10), giremezse 0 döndürür.</summary>
        public static int SkorEkle(SkorKaydi r)
        {
            var list = Oku<SkorListesi>(K_SKOR);
            r.date = DateTime.Now.ToString("o");
            list.l.Add(r);
            // büyük puan önce; puan eşitse kısa süre önce
            list.l.Sort((x, y) => y.score != x.score ? y.score.CompareTo(x.score) : x.secs.CompareTo(y.secs));
            int sira = list.l.IndexOf(r) + 1;
            if (list.l.Count > 10) list.l.RemoveRange(10, list.l.Count - 10);
            Yaz(K_SKOR, list);
            return sira <= 10 ? sira : 0;
        }

        // ------------------------------------------------------------ rozetler
        public static readonly RozetTanimi[] ROZETLER = {
            new RozetTanimi("kurulus", "☾", "Kuruluş Beyi", "1326–1354 duraklarını ilk denemede bildin"),
            new RozetTanimi("rumeli", "⚔", "Rumeli Akıncısı", "1354–1389 duraklarını ilk denemede bildin"),
            new RozetTanimi("fetret", "⚑", "Fetret'i Atlattın", "1413 Çamurlu durağını geçtin"),
            new RozetTanimi("fatih", "★", "Fatih", "İstanbul'u fethettin"),
            new RozetTanimi("hatasiz", "✦", "Hatasız Sefer", "Oyunu hiç yanlış yapmadan bitirdin"),
            new RozetTanimi("zor", "✒", "Kalem Ehli", "Oyunu Zor modda bitirdin"),
            new RozetTanimi("ipucusuz", "✎", "Kendi Bilgisiyle", "Zor modda hiç şık ipucu almadan bitirdin"),
            new RozetTanimi("harita", "⌖", "Harita Ustası", "Bir oyunda en az 3 harita sorusunun hepsini bildin"),
            new RozetTanimi("kronoloji", "⌛", "Kronoloji Ustası", "Bir oyunda en az 2 sıralama sorusunun hepsini bildin"),
            new RozetTanimi("gelisim", "▲", "Gelişim", "Son testte ön testten daha yüksek puan aldın")
        };
        public static RozetTanimi RozetBul(string id) { foreach (var r in ROZETLER) if (r.id == id) return r; return null; }

        public static List<string> KazanilanRozetler()
        {
            string k = ProfilAnahtari();
            foreach (var o in Oku<RozetListesi>(K_ROZET).l) if (o.key == k) return o.ids;
            return new List<string>();
        }
        /// <summary>Rozetleri verir; daha önce kazanılmamış olanları (yenileri) döndürür.</summary>
        public static List<string> RozetVer(List<string> ids)
        {
            var list = Oku<RozetListesi>(K_ROZET); string k = ProfilAnahtari();
            var o = list.l.Find(x => x.key == k);
            if (o == null) { o = new OgrenciRozetleri { key = k }; list.l.Add(o); }
            var yeni = new List<string>();
            foreach (var id in ids) if (!o.ids.Contains(id)) { o.ids.Add(id); yeni.Add(id); }
            Yaz(K_ROZET, list);
            return yeni;
        }

        // ------------------------------------------------------------ yanlış yapılan sorular (Tekrar modu)
        public static List<YanlisSoru> Yanlislar()
        {
            string k = ProfilAnahtari();
            foreach (var o in Oku<YanlisListesi>(K_YANLIS).l) if (o.key == k) return o.items;
            return new List<YanlisSoru>();
        }
        public static void YanlisEkle(int yil, string soru)
        {
            var list = Oku<YanlisListesi>(K_YANLIS); string k = ProfilAnahtari();
            var o = list.l.Find(x => x.key == k);
            if (o == null) { o = new OgrenciYanlislari { key = k }; list.l.Add(o); }
            if (!o.items.Exists(m => m.year == yil && m.q == soru)) o.items.Add(new YanlisSoru { year = yil, q = soru });
            if (o.items.Count > 200) o.items.RemoveRange(0, o.items.Count - 200);
            Yaz(K_YANLIS, list);
        }
        public static void YanlisSil(int yil, string soru)
        {
            var list = Oku<YanlisListesi>(K_YANLIS); string k = ProfilAnahtari();
            var o = list.l.Find(x => x.key == k);
            if (o == null) return;
            o.items.RemoveAll(m => m.year == yil && m.q == soru);
            Yaz(K_YANLIS, list);
        }
    }
}
