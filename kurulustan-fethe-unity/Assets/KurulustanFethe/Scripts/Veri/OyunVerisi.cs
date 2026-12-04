// =====================================================================================
//  OyunVerisi.cs
//  ---------------------------------------------------------------------------------
//  Oyunun bütün "içeriği" (duraklar, sorular, ayarlar, ansiklopedi maddeleri, metinler)
//  kod içine yazılmaz; Resources/Veri klasöründeki JSON dosyalarında durur:
//
//     Resources/Veri/oyun_verisi.json  -> CONFIG (ayarlar), START (başlangıç), STAGES (duraklar), ASSESS (ön/son test)
//     Resources/Veri/ansiklopedi.json  -> ansiklopedi maddeleri
//     Resources/Veri/metinler.json     -> "Nasıl Oynanır" ve "Hakkında" ekranlarının yazıları
//
//  Bu dosyadaki sınıflar JSON'daki alanların birebir C# karşılığıdır.
//  Unity'nin JsonUtility aracı JSON'u bu sınıflara doldurur. JsonUtility'nin kuralı:
//     * Sınıfın başında [Serializable] yazmalıdır.
//     * Alan adları JSON'daki anahtarlarla AYNI olmalıdır (büyük/küçük harf dahil).
//     * Alanlar "public" olmalıdır (property değil, düz alan).
//  Yeni soru eklemek için C# koduna dokunmanız gerekmez; JSON dosyasını düzenlemeniz yeter.
// =====================================================================================
using System;
using System.Collections.Generic;
using UnityEngine;

namespace KurulustanFethe
{
    /// <summary>Haritadaki bir nokta. Harita 1536 x 1024 piksellik bir "dünya" kabul edilir;
    /// x sağa doğru, y AŞAĞIYA doğru artar (resim düzenleyicilerdeki gibi).</summary>
    [Serializable]
    public class Nokta
    {
        public float x;
        public float y;
        public bool sea;   // true ise bu noktaya giden yol denizdir: piyon yerine kadırga görünür

        public Nokta() { }
        public Nokta(float x, float y) { this.x = x; this.y = y; }
        public Vector2 V2 { get { return new Vector2(x, y); } }
    }

    /// <summary>Sıralama sorusundaki bir olay (metin + yılı).</summary>
    [Serializable]
    public class SiraMaddesi
    {
        public string t;   // olayın adı, ör. "Bursa'nın fethi"
        public int y;      // olayın yılı (doğru sıra bu yıla göre bulunur)
    }

    /// <summary>Bir soru. Dört tür vardır:
    ///   "text"  : yazılı/şıklı soru (Kolay modda şıklar, Zor modda yazarak cevap)
    ///   "map"   : haritada doğru yere dokunma sorusu
    ///   "order" : olayları eskiden yeniye sıralama sorusu</summary>
    [Serializable]
    public class Soru
    {
        public string type = "text";
        public string q;                 // soru metni
        public string a;                 // ekranda gösterilecek doğru cevap ("Orhan Bey (Orhan Gazi)")
        public string[] answers;         // Zor modda kabul edilen yazımlar ("orhan", "orhan gazi" ...)
        public string[] choices;         // Kolay mod için 3 YANLIŞ şık (doğru şık "a" alanından eklenir)
        public string why;               // cevaptan sonra gösterilen kısa açıklama
        public string src;               // bilginin kaynağı (TDV İslâm Ansiklopedisi bağlantısı)
        public Nokta at;                 // harita sorusunda doğru yerin merkezi
        public float r;                  // harita sorusunda kabul yarıçapı (piksel)
        public SiraMaddesi[] items;      // sıralama sorusunun maddeleri

        public bool HaritaSorusu { get { return type == "map"; } }
        public bool SiralamaSorusu { get { return type == "order"; } }
        public bool YaziSorusu { get { return !HaritaSorusu && !SiralamaSorusu; } }

        /// <summary>Ekranda gösterilecek doğru cevap metni.</summary>
        public string GosterilenCevap
        {
            get
            {
                if (SiralamaSorusu)
                {
                    // Sıralama sorusunda doğru cevap: maddelerin yıla göre dizilmiş hâli
                    var l = new List<SiraMaddesi>(items);
                    l.Sort((m1, m2) => m1.y.CompareTo(m2.y));
                    return string.Join(" → ", l.ConvertAll(m => m.t).ToArray());
                }
                if (!string.IsNullOrEmpty(a)) return a;
                return answers != null && answers.Length > 0 ? answers[0] : "";
            }
        }
    }

    /// <summary>Haritadaki bir durak (ör. 1326 Bursa).</summary>
    [Serializable]
    public class Durak
    {
        public int year;            // durağın yılı
        public string place;        // yer adı
        public string type;         // "battle" (savaş) | "peace" (barışla katılma) | "defeat" (yenilgi) | "interlude" (ara dönem)
        public bool siege;          // true: kuşatma (1453 İstanbul) – toplar ateşlenir
        public string ruler;        // fetihten sonraki hükümdar
        public Nokta target;        // haritadaki hedef nokta
        public string march;        // yürüyüşte üst şeritte yazan metin ("Bursa'ya sefer")
        public Nokta[] path;        // hedefe giderken geçilen ara noktalar
        public string map;          // fetihten sonra gösterilecek harita (Resources içindeki yol)
        public string info;         // bilgi metni
        public int[] lost;          // (isteğe bağlı) bu durakta kaybedilen eski durakların yılları
        public Soru[] questions;    // bu durağın soru havuzu (her oyunda içinden 3 tanesi seçilir)

        public string YuruyusYazisi { get { return string.IsNullOrEmpty(march) ? place : march; } }
    }

    /// <summary>Oyunun başlangıç noktası (1299 Söğüt).</summary>
    [Serializable]
    public class Baslangic
    {
        public int year;
        public string place;
        public string map;
        public Nokta pos;
        public string ruler;
        public string intro;
    }

    /// <summary>Oyun ayarları (JSON'daki "config" bölümü). Süreler milisaniyedir.</summary>
    [Serializable]
    public class Ayarlar
    {
        public int questionsPerStage = 3;     // her durakta sorulan soru (= hak) sayısı
        public bool shuffleQuestions = true;  // sorular karışık mı gelsin
        public string mode = "perStage";      // "perStage": her durakta 3 hak | "global": bütün oyunda 3 can
        public float marchSpeed = 180;        // piyonun hızı (harita pikseli / saniye)
        public float battleMs = 1900;         // savaş animasyonunun süresi
        public float transitionMs = 1800;     // harita değişim (dairesel açılma) süresi
        public float infoCardMs = 6000;       // bilgi kartının kendiliğinden kapanma süresi
        public float bannerMs = 900;          // yürüyüşten önce üst şeridin görünme süresi
        public float wrongDelayMs = 0;        // >0 ise yanlış cevaptan sonra bu kadar bekleyip kendiliğinden geçer
        public float volume = 0.25f;          // efekt seslerinin düzeyi (0–1)
    }

    /// <summary>Ön/son testte sorulacak bir soru: durak yılı + soru metninin başı.</summary>
    [Serializable]
    public class TestSatiri
    {
        public int year;
        public string prefix;
    }

    /// <summary>oyun_verisi.json dosyasının tamamı.</summary>
    [Serializable]
    public class OyunVerisiDosyasi
    {
        public Ayarlar config;
        public Baslangic start;
        public Durak[] stages;
        public TestSatiri[] assess;
    }

    /// <summary>Bir ansiklopedi maddesi.</summary>
    [Serializable]
    public class AnsiklopediMaddesi
    {
        public string id;
        public string cat;     // "kisi" | "savas" | "devlet" | "sehir"
        public string name;
        public string years;
        public int stage;      // oyundaki ilgili durak yılı (0: yok)
        public string text;
        public string src;
    }

    [Serializable]
    public class AnsiklopediDosyasi { public AnsiklopediMaddesi[] entries; }

    [Serializable]
    public class MetinlerDosyasi { public string howto; public string about; }

    /// <summary>
    /// Bütün verileri bir kez yükleyip saklayan yardımcı sınıf.
    /// "static" olduğu için oyunun her yerinden Veri.Duraklar, Veri.Ayar gibi doğrudan kullanılır.
    /// </summary>
    public static class Veri
    {
        public static Ayarlar Ayar;
        public static Baslangic Baslangic;
        public static Durak[] Duraklar;
        public static TestSatiri[] TestListesi;
        public static AnsiklopediMaddesi[] Ansiklopedi;
        public static MetinlerDosyasi Metinler;

        static bool yuklendi;

        /// <summary>JSON dosyalarını Resources klasöründen okur. Birden fazla çağrılırsa yalnızca ilkinde çalışır.</summary>
        public static void Yukle()
        {
            if (yuklendi) return;
            yuklendi = true;

            // Resources.Load: Assets/.../Resources klasöründeki dosyayı UZANTISIZ adıyla yükler.
            // JSON dosyaları Unity'de "TextAsset" olarak görünür; .text özelliği dosyanın içeriğidir.
            var ana = Resources.Load<TextAsset>("Veri/oyun_verisi");
            if (ana == null)
            {
                Debug.LogError("Resources/Veri/oyun_verisi.json bulunamadı! Klasör yapısını kontrol edin.");
                Duraklar = new Durak[0];
                return;
            }
            var d = JsonUtility.FromJson<OyunVerisiDosyasi>(ana.text);
            Ayar = d.config ?? new Ayarlar();
            Baslangic = d.start;
            Duraklar = d.stages;
            TestListesi = d.assess ?? new TestSatiri[0];

            var ans = Resources.Load<TextAsset>("Veri/ansiklopedi");
            Ansiklopedi = ans != null ? JsonUtility.FromJson<AnsiklopediDosyasi>(ans.text).entries : new AnsiklopediMaddesi[0];

            var met = Resources.Load<TextAsset>("Veri/metinler");
            Metinler = met != null ? JsonUtility.FromJson<MetinlerDosyasi>(met.text) : new MetinlerDosyasi { howto = "", about = "" };

            // JsonUtility, JSON'da olmayan dizileri null bırakabilir; sonradan hata çıkmasın diye boş dizi yapıyoruz.
            foreach (var s in Duraklar)
            {
                if (s.path == null) s.path = new Nokta[0];
                if (s.questions == null) s.questions = new Soru[0];
                if (s.lost == null) s.lost = new int[0];
                foreach (var q in s.questions)
                {
                    if (q.answers == null) q.answers = new string[0];
                    if (q.choices == null) q.choices = new string[0];
                    if (q.items == null) q.items = new SiraMaddesi[0];
                    if (string.IsNullOrEmpty(q.type)) q.type = "text";
                }
            }
        }

        /// <summary>Yılı verilen durağın sıra numarasını bulur (yoksa -1).</summary>
        public static int DurakIndeksi(int yil)
        {
            for (int i = 0; i < Duraklar.Length; i++) if (Duraklar[i].year == yil) return i;
            return -1;
        }
    }
}
