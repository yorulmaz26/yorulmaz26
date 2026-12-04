// =====================================================================================
//  CevapKontrol.cs
//  ---------------------------------------------------------------------------------
//  Zor modda öğrenci cevabı klavyeyle YAZAR. Yazılan cevap doğru cevapla birebir aynı
//  olmayabilir: "Orhan Gazi", "orhan bey", "ORHAN" ... hepsi doğru sayılmalıdır.
//  Bu sınıf iki adımda karşılaştırır:
//
//   1) NORMALLEŞTİRME (Normallestir): metni tek tip hâle getirir
//        - küçük harfe çevirir (Türkçe kurallarıyla: I -> ı, İ -> i)
//        - Türkçe harfleri sadeleştirir: ç->c, ğ->g, ı->i, ö->o, ş->s, ü->u
//        - Roma rakamlarını sayıya çevirir: "II. Murad" -> "2 murad"
//        - sıra sayılarını sayıya çevirir: "ikinci murad" -> "2 murad"
//        - noktalama işaretlerini siler, fazla boşlukları teke indirir
//
//   2) KARŞILAŞTIRMA (Dogru_mu): normal hâller aynıysa doğrudur. Ayrıca
//        - "bey, gazi, paşa, savaşı, kalesi..." gibi ekler iki taraftan da atılıp tekrar bakılır
//        - 5 harften uzun cevaplarda TEK harf hatası kabul edilir (Levenshtein uzaklığı ≤ 1)
//          ama içindeki sayılar aynı olmalıdır (I. Murad ile II. Murad karışmasın diye).
// =====================================================================================
using System.Collections.Generic;
using System.Text;
using System.Text.RegularExpressions;

namespace KurulustanFethe
{
    public static class CevapKontrol
    {
        // Türkçe harflerin sade karşılıkları
        static readonly Dictionary<char, char> HARFLER = new Dictionary<char, char>
        {
            {'ç','c'}, {'ğ','g'}, {'ı','i'}, {'ö','o'}, {'ş','s'}, {'ü','u'}, {'â','a'}, {'î','i'}, {'û','u'}, {'é','e'}
        };

        // Roma rakamları (padişah adlarında kullanılır)
        static readonly Dictionary<string, string> ROMA = new Dictionary<string, string>
        {
            {"i","1"},{"ii","2"},{"iii","3"},{"iv","4"},{"v","5"},{"vi","6"},{"vii","7"},{"viii","8"},{"ix","9"},{"x","10"},{"xi","11"},{"xii","12"}
        };

        // Yazıyla sıra sayıları
        static readonly Dictionary<string, string> SIRA = new Dictionary<string, string>
        {
            {"birinci","1"},{"ikinci","2"},{"ucuncu","3"},{"dorduncu","4"},{"besinci","5"}
        };

        // Karşılaştırmadan önce iki taraftan da çıkarılan "önemsiz" kelimeler
        static readonly HashSet<string> EKLER = new HashSet<string>
        {
            "bey","beyi","gazi","pasa","sultan","han","hazretleri",
            "savasi","savas","muharebesi","muharebe","ovasi","kalesi","nehri","bogazi","sehri"
        };

        /// <summary>Türkçe kurallarına göre küçük harfe çevirir.
        /// (C#'ın ToLower'ı bazı cihazlarda "I" harfini "i" yapar; Türkçede "ı" olmalıdır.)</summary>
        public static string TurkceKucuk(string s)
        {
            if (string.IsNullOrEmpty(s)) return "";
            var sb = new StringBuilder(s.Length);
            foreach (char c in s)
            {
                if (c == 'I') sb.Append('ı');
                else if (c == 'İ') sb.Append('i');
                else sb.Append(char.ToLowerInvariant(c));
            }
            return sb.ToString();
        }

        /// <summary>Metni karşılaştırılabilir tek tip hâle getirir. Ör: "II. Murad Han!" -> "2 murad han"</summary>
        public static string Normallestir(string metin)
        {
            string s = TurkceKucuk(metin ?? "");
            s = s.Replace("i̇", "i"); // bazı klavyeler "İ" yi "i + üst nokta" olarak verir

            // Türkçe harfleri sadeleştir
            var sb = new StringBuilder(s.Length);
            foreach (char c in s) { char d; sb.Append(HARFLER.TryGetValue(c, out d) ? d : c); }
            s = sb.ToString();

            // "ii." gibi noktalı Roma rakamlarını sayıya çevir: "ii. murad" -> "2 murad"
            s = Regex.Replace(s, @"(^|[^a-z0-9])(xii|xi|x|ix|viii|vii|vi|iv|v|i{1,3})\.(?=\s|$|[^a-z0-9])",
                m => m.Groups[1].Value + ROMA[m.Groups[2].Value] + " ");

            // Tire ve eğik çizgiyi boşluk yap, diğer bütün noktalama işaretlerini sil
            s = Regex.Replace(s, @"[-–—/_]+", " ");
            s = Regex.Replace(s, @"[^a-z0-9\s]", "");
            s = Regex.Replace(s, @"\s+", " ").Trim();

            // Tek başına duran Roma rakamları ve sıra sayıları: "ii murad", "ikinci murad"
            var kelimeler = s.Split(' ');
            for (int i = 0; i < kelimeler.Length; i++)
            {
                string r;
                if (ROMA.TryGetValue(kelimeler[i], out r)) kelimeler[i] = r;
                else if (SIRA.TryGetValue(kelimeler[i], out r)) kelimeler[i] = r;
            }
            return string.Join(" ", kelimeler);
        }

        /// <summary>"bey, gazi, savaşı ..." gibi ekleri atar. Hepsi atılırsa metni olduğu gibi bırakır.</summary>
        static string EkleriAt(string norm)
        {
            var kalan = new List<string>();
            foreach (var w in norm.Split(' ')) if (w.Length > 0 && !EKLER.Contains(w)) kalan.Add(w);
            return kalan.Count > 0 ? string.Join(" ", kalan.ToArray()) : norm;
        }

        /// <summary>İki metin arasındaki harf farkı sayısı (Levenshtein uzaklığı).
        /// Ör: "balikesr" ile "balikesir" arasında 1 fark vardır.</summary>
        public static int Uzaklik(string a, string b)
        {
            if (a == b) return 0;
            if (a.Length == 0) return b.Length;
            if (b.Length == 0) return a.Length;
            var onceki = new int[b.Length + 1];
            var simdi = new int[b.Length + 1];
            for (int j = 0; j <= b.Length; j++) onceki[j] = j;
            for (int i = 1; i <= a.Length; i++)
            {
                simdi[0] = i;
                for (int j = 1; j <= b.Length; j++)
                {
                    int bedel = a[i - 1] == b[j - 1] ? 0 : 1;
                    simdi[j] = System.Math.Min(System.Math.Min(onceki[j] + 1, simdi[j - 1] + 1), onceki[j - 1] + bedel);
                }
                var t = onceki; onceki = simdi; simdi = t;
            }
            return onceki[b.Length];
        }

        /// <summary>Metindeki sayıları sırasıyla döndürür: "2 murad 1421" -> "2 1421"</summary>
        static string Sayilar(string s)
        {
            var l = new List<string>();
            foreach (Match m in Regex.Matches(s, "[0-9]+")) l.Add(m.Value);
            return string.Join(" ", l.ToArray());
        }

        /// <summary>Öğrencinin yazdığı cevap, kabul edilen yazımlardan birine uyuyor mu?</summary>
        public static bool Dogru_mu(string girdi, string[] kabulEdilenler)
        {
            string g = Normallestir(girdi);
            if (g.Length == 0) return false;
            string gAnahtar = EkleriAt(g);
            foreach (var cevap in kabulEdilenler)
            {
                string c = Normallestir(cevap);
                string cAnahtar = EkleriAt(c);
                if (g == c || gAnahtar == cAnahtar) return true;
                // bir harf hatası kabul: yalnızca uzun cevaplarda ve sayılar aynıysa
                if (gAnahtar.Length > 5 && Sayilar(gAnahtar) == Sayilar(cAnahtar) && Uzaklik(gAnahtar, cAnahtar) <= 1) return true;
            }
            return false;
        }
    }
}
