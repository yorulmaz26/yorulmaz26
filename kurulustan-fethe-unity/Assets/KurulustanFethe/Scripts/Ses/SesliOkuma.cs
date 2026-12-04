// =====================================================================================
//  SesliOkuma.cs
//  ---------------------------------------------------------------------------------
//  Ayarlardan "Soruları sesli oku" açılırsa soru ve şıklar sesli okunur (okuma güçlüğü
//  çeken öğrenciler için). Unity'nin kendi metin-okuma (TTS) özelliği yoktur; bu yüzden
//  ANDROID'de telefonun kendi "TextToSpeech" servisini Java köprüsüyle kullanırız:
//
//     AndroidJavaObject  : C#'tan bir Java nesnesi oluşturur ve fonksiyonlarını çağırır.
//     AndroidJavaProxy   : Java'nın bize "hazırım" diye haber vermesi için C# tarafında
//                          bir Java arayüzü (interface) uygular.
//
//  Bilgisayarda (Windows/Mac) bu özellik kapalıdır; Destekleniyor false döner ve ayarlar
//  ekranında açıklama gösterilir.
// =====================================================================================
using UnityEngine;

namespace KurulustanFethe
{
    public static class SesliOkuma
    {
        public static bool Acik;   // ayarlardaki seçenek

#if UNITY_ANDROID && !UNITY_EDITOR
        static AndroidJavaObject tts;
        static bool hazir, turkceVar;

        /// <summary>TextToSpeech hazır olunca Java bu sınıfın onInit fonksiyonunu çağırır.</summary>
        class HazirDinleyici : AndroidJavaProxy
        {
            public HazirDinleyici() : base("android.speech.tts.TextToSpeech$OnInitListener") { }
            void onInit(int durum)
            {
                if (durum != 0) return; // 0 = TextToSpeech.SUCCESS
                hazir = true;
                using (var dil = new AndroidJavaObject("java.util.Locale", "tr", "TR"))
                {
                    int sonuc = tts.Call<int>("setLanguage", dil);
                    turkceVar = sonuc >= 0; // negatif: dil yok ya da desteklenmiyor
                }
            }
        }

        static void Kur()
        {
            if (tts != null) return;
            using (var oyuncu = new AndroidJavaClass("com.unity3d.player.UnityPlayer"))
            {
                var etkinlik = oyuncu.GetStatic<AndroidJavaObject>("currentActivity");
                tts = new AndroidJavaObject("android.speech.tts.TextToSpeech", etkinlik, new HazirDinleyici());
            }
        }

        public static bool Destekleniyor { get { return true; } }
        public static bool TurkceVar { get { Kur(); return turkceVar; } }

        /// <summary>Metni okur. zorla=true ise ayar kapalı olsa da okur (🔊 düğmesi).</summary>
        public static void Oku(string metin, bool zorla = false)
        {
            if (!Acik && !zorla) return;
            Kur();
            if (!hazir || string.IsNullOrEmpty(metin)) return;
            // speak(metin, QUEUE_FLUSH = 0 → önceki okumayı kes, parametre yok, kimlik)
            tts.Call<int>("speak", metin, 0, null, "kf");
        }

        public static void Durdur()
        {
            if (tts != null && hazir) tts.Call<int>("stop");
        }
#else
        public static bool Destekleniyor { get { return false; } }
        public static bool TurkceVar { get { return false; } }
        public static void Oku(string metin, bool zorla = false) { }
        public static void Durdur() { }
#endif

        /// <summary>Zengin metin kodlarını (&lt;b&gt; vb.) okumadan önce temizler.</summary>
        public static string Temiz(string s)
        {
            return string.IsNullOrEmpty(s) ? "" : System.Text.RegularExpressions.Regex.Replace(s, "<[^>]+>", "");
        }
    }
}
