// =====================================================================================
//  SesYoneticisi.cs
//  ---------------------------------------------------------------------------------
//  Oyundaki iki tür sesi yönetir:
//
//  1) EFEKT SESLERİ (kılıç şakırtısı, top, davul, mühür, doğru/yanlış ...)
//     Bunlar için ses DOSYASI YOKTUR. Sesler oyun açılırken matematikle "sentezlenir":
//       * Ton     : belli frekansta titreşen dalga (sinüs, üçgen, kare, testere).
//                   Ör. 440 Hz = La notası. Frekans zamanla kayarsa "vuuu" gibi iner/çıkar.
//       * Gürültü : rastgele sayılardan oluşan "hışırtı". Bir süzgeçten (filtre) geçirilince
//                   rüzgâr, ok vızıltısı, patlama gibi seslere dönüşür.
//       * Zarf    : sesin yüksekliğinin zamanla değişimi (hızlı başla, yavaşça sön).
//     Üretilen sayılar Unity'nin AudioClip nesnesine yazılır ve AudioSource ile çalınır.
//     Web sürümünde aynı sesler Web Audio API ile üretiliyordu (js/audio.js); tarifler aynıdır.
//
//  2) MÜZİK (Resources/Sesler/muzik_menu, muzik_sefer, muzik_zafer)
//     Ekran değişince eski parça yavaşça kısılır, yenisi yavaşça açılır (fade).
//
//  Kullanım:   SesYoneticisi.Cal("clash");      SesYoneticisi.Muzik("sefer");
// =====================================================================================
using System;
using System.Collections.Generic;
using UnityEngine;

namespace KurulustanFethe
{
    public class SesYoneticisi : MonoBehaviour
    {
        static SesYoneticisi ornek;

        const int ORNEKLEME = 44100;       // saniyedeki örnek (sample) sayısı – CD kalitesi
        readonly Dictionary<string, AudioClip> efektler = new Dictionary<string, AudioClip>();
        readonly List<AudioSource> kaynaklar = new List<AudioSource>(); // aynı anda birden çok efekt çalabilsin
        int siradakiKaynak;

        // ---- müzik ----
        class Parca { public AudioSource kaynak; public float hedef; public float hiz; public bool durdur; public float carpan; }
        readonly Dictionary<string, Parca> parcalar = new Dictionary<string, Parca>();
        string istenenMuzik;

        public static bool Sessiz { get; private set; }     // efekt + müzik kapalı mı
        public static bool MuzikAcik = true;                 // ayarlardaki "Müzik" seçeneği
        public static float EfektSesi = 0.25f;               // efektlerin genel düzeyi (oyun_verisi.json → volume)
        public static float MuzikSesi = 0.5f;
        public static event Action SesDegisti;               // ses açılıp kapanınca menüdeki düğmeler güncellensin

        /// <summary>Oyun başlarken bir kez çağrılır: sesleri üretir ve ses kaynaklarını kurar.</summary>
        public static void Kur(Transform ebeveyn)
        {
            if (ornek != null) return;
            var go = new GameObject("SesYoneticisi");
            go.transform.SetParent(ebeveyn, false);
            ornek = go.AddComponent<SesYoneticisi>();
            Sessiz = Depo.Ayar().muted;
            MuzikAcik = Depo.Ayar().music;
            if (Veri.Ayar != null) EfektSesi = Veri.Ayar.volume;
            for (int i = 0; i < 10; i++)
            {
                var k = go.AddComponent<AudioSource>();
                k.playOnAwake = false;
                ornek.kaynaklar.Add(k);
            }
            ornek.HepsiniUret();
        }

        /// <summary>Adı verilen efekti çalar. Ses kapalıysa hiçbir şey yapmaz.</summary>
        public static void Cal(string ad)
        {
            if (ornek == null || Sessiz) return;
            AudioClip c;
            if (!ornek.efektler.TryGetValue(ad, out c)) return;
            // Sıradaki boş ses kaynağını kullan (dairesel sıra)
            var k = ornek.kaynaklar[ornek.siradakiKaynak];
            ornek.siradakiKaynak = (ornek.siradakiKaynak + 1) % ornek.kaynaklar.Count;
            k.PlayOneShot(c, EfektSesi * 3.2f);
        }

        /// <summary>Sesi aç/kapat. Ayar kalıcı olarak kaydedilir.</summary>
        public static void SessizYap(bool sessiz)
        {
            Sessiz = sessiz;
            var a = Depo.Ayar(); a.muted = sessiz; Depo.AyarKaydet(a);
            if (ornek != null) ornek.MuzikTazele();
            if (SesDegisti != null) SesDegisti();
        }
        public static void SesAcKapa() { SessizYap(!Sessiz); if (!Sessiz) Cal("click"); }

        // =============================================================== MÜZİK
        /// <summary>Çalacak müziği seçer: "menu", "sefer", "zafer" ya da null (sessizlik).</summary>
        public static void Muzik(string ad)
        {
            if (ornek == null) return;
            ornek.istenenMuzik = ad;
            ornek.MuzikTazele();
        }

        void MuzikTazele()
        {
            string ad = (MuzikAcik && !Sessiz) ? istenenMuzik : null;
            // İstenmeyen bütün parçaları yavaşça kıs
            foreach (var kv in parcalar)
                if (kv.Key != ad) { kv.Value.hedef = 0; kv.Value.hiz = 1.1f; kv.Value.durdur = true; }
            if (ad == null) return;

            Parca p;
            if (!parcalar.TryGetValue(ad, out p))
            {
                var klip = Resources.Load<AudioClip>("Sesler/muzik_" + ad);
                if (klip == null) return;
                p = new Parca();
                p.kaynak = gameObject.AddComponent<AudioSource>();
                p.kaynak.clip = klip;
                p.kaynak.loop = ad != "zafer";   // zafer müziği bir kez çalar, sonra menü müziğine geçer
                p.kaynak.volume = 0;
                p.carpan = ad == "menu" ? 0.55f : ad == "sefer" ? 0.7f : 0.9f;
                parcalar[ad] = p;
            }
            if (!p.kaynak.isPlaying || p.durdur)
            {
                if (ad == "zafer" || !p.kaynak.isPlaying) { if (ad == "zafer") p.kaynak.time = 0; p.kaynak.Play(); }
            }
            p.durdur = false;
            p.hedef = MuzikSesi * p.carpan;
            p.hiz = 0.8f; // saniyede ne kadar açılsın (1.2 sn'de tam ses)
        }

        void Update()
        {
            // Her karede müzik seslerini hedef değere doğru yavaşça yaklaştır (fade)
            foreach (var kv in parcalar)
            {
                var p = kv.Value;
                p.kaynak.volume = Mathf.MoveTowards(p.kaynak.volume, p.hedef, p.hiz * Time.unscaledDeltaTime);
                if (p.durdur && p.kaynak.volume <= 0.001f && p.kaynak.isPlaying) p.kaynak.Pause();
            }
            // Zafer müziği bitince menü müziğine geç
            Parca z;
            if (istenenMuzik == "zafer" && parcalar.TryGetValue("zafer", out z) && !z.kaynak.isPlaying && !z.durdur && z.kaynak.time == 0)
                Muzik("menu");
        }

        // =============================================================== SENTEZ
        // Her efekt bir "tarif"tir: tampona (float dizisi) ton ve gürültü ekler.
        void HepsiniUret()
        {
            Ekle("click", 0.1f, b => Ton(b, 0, 0.05f, Dalga.Ucgen, 0.12f));
            Ekle("clash", 0.7f, b =>
            {
                Gurultu(b, 0, 0.25f, 3800, 2, 0.7f, Suzgec.Yuksek);
                float[] f = { 1210, 1780, 2630, 3410 };
                for (int i = 0; i < 4; i++) Ton(b, 0, 0.6f - i * 0.1f, Dalga.Ucgen, 0.18f, f[i]);
            });
            Ekle("break", 0.7f, b => { Gurultu(b, 0, 0.4f, 2500, 1, 0.8f, Suzgec.Yuksek); Ton(b, 0, 0.5f, Dalga.Testere, 0.15f, 900, 120); Ton(b, 0, 0.6f, Dalga.Sinus, 0.7f, 70, 35); });
            Ekle("drum", 0.8f, b =>
            {
                float[] d = { 0, 0.18f, 0.36f };
                for (int i = 0; i < 3; i++) { Ton(b, d[i], 0.35f, Dalga.Sinus, 0.8f, i == 2 ? 70 : 95, 40); Gurultu(b, d[i], 0.08f, 900, 1, 0.25f, Suzgec.Bant); }
            });
            Ekle("seal", 0.4f, b => { Ton(b, 0, 0.3f, Dalga.Sinus, 0.9f, 110, 50); Gurultu(b, 0, 0.12f, 600, 1, 0.5f, Suzgec.Alcak); });
            Ekle("correct", 0.8f, b => { Ton(b, 0, 0.22f, Dalga.Ucgen, 0.4f, 659); Ton(b, 0.12f, 0.35f, Dalga.Ucgen, 0.4f, 880); Ton(b, 0.24f, 0.5f, Dalga.Sinus, 0.25f, 1319); });
            Ekle("wrong", 0.7f, b => { Ton(b, 0, 0.25f, Dalga.Kare, 0.18f, 220, 180); Ton(b, 0.18f, 0.45f, Dalga.Kare, 0.18f, 160, 110); });
            Ekle("unroll", 0.5f, b => Gurultu(b, 0, 0.45f, 1400, 0.7f, 0.18f, Suzgec.Bant));
            Ekle("march", 0.65f, b => { Ton(b, 0, 0.25f, Dalga.Sinus, 0.5f, 90, 45); Ton(b, 0.35f, 0.25f, Dalga.Sinus, 0.4f, 90, 45); });
            Ekle("fanfare", 2.2f, b =>
            {
                float[,] n = { { 523, 0 }, { 659, 0.18f }, { 784, 0.36f }, { 1047, 0.6f } };
                for (int i = 0; i < 4; i++) { Ton(b, n[i, 1], 0.5f, Dalga.Testere, 0.12f, n[i, 0]); Ton(b, n[i, 1], 0.5f, Dalga.Ucgen, 0.2f, n[i, 0] / 2); }
                Ton(b, 0.9f, 1.2f, Dalga.Ucgen, 0.25f, 1047); Ton(b, 0.9f, 1.2f, Dalga.Ucgen, 0.18f, 784);
                for (int i = 0; i < 4; i++) Ton(b, i * 0.3f, 0.3f, Dalga.Sinus, 0.7f, 80, 40);
            });
            Ekle("boom", 1.3f, b => { Ton(b, 0, 1.1f, Dalga.Sinus, 1f, 58, 28); Ton(b, 0, 0.35f, Dalga.Ucgen, 0.4f, 110, 40); Gurultu(b, 0, 0.6f, 180, 0.7f, 0.9f, Suzgec.Alcak); Gurultu(b, 0, 0.12f, 2400, 1, 0.3f, Suzgec.Yuksek); });
            Ekle("whoosh", 0.65f, b => GurultuKayan(b, 0, 0.45f, 350, 3200, 2.5f, 0.55f, 0.2f));
            Ekle("arrows", 0.9f, b =>
            {
                var r = new System.Random(7);
                for (int i = 0; i < 6; i++) GurultuKayan(b, i * 0.07f + (float)r.NextDouble() * 0.04f, 0.3f, 2400 + (float)r.NextDouble() * 800, 900, 6, 0.22f, 0.03f);
            });
            Ekle("cannon", 1.5f, b => { Gurultu(b, 0, 0.08f, 3000, 0.8f, 0.8f, Suzgec.Yuksek); Ton(b, 0, 1.3f, Dalga.Sinus, 1f, 48, 24); Gurultu(b, 0, 1.2f, 140, 0.6f, 1f, Suzgec.Alcak); });
            Ekle("stamp", 0.5f, b => { Ton(b, 0, 0.35f, Dalga.Sinus, 1f, 80, 40); Gurultu(b, 0, 0.15f, 400, 1, 0.7f, Suzgec.Alcak); Ton(b, 0.02f, 0.15f, Dalga.Ucgen, 0.08f, 1500); });
            Ekle("firework", 1.0f, b =>
            {
                Gurultu(b, 0, 0.6f, 900, 0.5f, 0.5f, Suzgec.Alcak); Ton(b, 0, 0.4f, Dalga.Sinus, 0.5f, 70, 40);
                var r = new System.Random(3);
                for (int i = 0; i < 9; i++) Gurultu(b, 0.15f + (float)r.NextDouble() * 0.5f, 0.03f, 5000, 1, 0.25f, Suzgec.Yuksek); // çıtırtı
            });
            Ekle("rocket", 0.75f, b => GurultuKayan(b, 0, 0.6f, 800, 4000, 4, 0.18f, 0.05f));
            Ekle("wind", 6.2f, b => Ruzgar(b));
            Ekle("horn", 2.0f, b => { Boru(b, 0, 0.55f, 293.7f); Boru(b, 0.5f, 1.4f, 440f); });
            Ekle("mehter", 5.2f, b =>
            {
                // Kös/davul ritmi: DÜM . tek DÜM tek – 4 ölçü + zil
                float vurus = 0.3f;
                for (int olcu = 0; olcu < 4; olcu++)
                {
                    float t = olcu * vurus * 4;
                    Ton(b, t, 0.45f, Dalga.Sinus, 0.95f, 62, 34); Gurultu(b, t, 0.1f, 500, 1, 0.35f, Suzgec.Alcak);
                    Ton(b, t + vurus * 2, 0.12f, Dalga.Ucgen, 0.25f, 180, 120); Gurultu(b, t + vurus * 2, 0.07f, 1800, 1.5f, 0.35f, Suzgec.Bant);
                    Ton(b, t + vurus * 3, 0.4f, Dalga.Sinus, 0.8f, 62, 34);
                    Ton(b, t + vurus * 3.5f, 0.1f, Dalga.Ucgen, 0.2f, 180, 120); Gurultu(b, t + vurus * 3.5f, 0.06f, 1800, 1.5f, 0.3f, Suzgec.Bant);
                    Gurultu(b, t, 0.9f, 6000, 0.7f, olcu % 2 == 1 ? 0.07f : 0.12f, Suzgec.Yuksek); // zil
                }
            });
        }

        /// <summary>Tarifi çalıştırıp sonucu AudioClip olarak saklar.</summary>
        void Ekle(string ad, float saniye, Action<float[]> tarif)
        {
            var tampon = new float[Mathf.CeilToInt(saniye * ORNEKLEME)];
            tarif(tampon);
            // Çok yüksek tepe değerleri cızırtı yapmasın diye yumuşak sınırlama (tanh)
            for (int i = 0; i < tampon.Length; i++) tampon[i] = (float)Math.Tanh(tampon[i]);
            var klip = AudioClip.Create(ad, tampon.Length, 1, ORNEKLEME, false);
            klip.SetData(tampon, 0);
            efektler[ad] = klip;
        }

        enum Dalga { Sinus, Ucgen, Kare, Testere }
        enum Suzgec { Alcak, Yuksek, Bant }

        /// <summary>Üstel zarf: 5 ms'de tepeye çıkar, sure boyunca 0.0001'e iner (Web Audio'daki env()).</summary>
        static float Zarf(float x, float sure, float tepe, float atak = 0.005f)
        {
            if (x < 0) return 0;
            if (x < atak) return tepe * Mathf.Pow(0.0001f / tepe, 1 - x / atak);
            float y = (x - atak) / sure;
            if (y >= 1) return 0;
            return tepe * Mathf.Pow(0.0001f / tepe, y);
        }

        static float DalgaDegeri(Dalga d, double faz)
        {
            double f = faz - Math.Floor(faz); // 0..1 arası
            switch (d)
            {
                case Dalga.Sinus: return (float)Math.Sin(f * 2 * Math.PI);
                case Dalga.Ucgen: return (float)(f < 0.5 ? 4 * f - 1 : 3 - 4 * f);
                case Dalga.Kare: return f < 0.5 ? 1f : -1f;
                default: return (float)(2 * f - 1); // testere
            }
        }

        /// <summary>Tampona bir ton ekler. frekans → frekansSon arasında üstel kayma yapılabilir.</summary>
        static void Ton(float[] b, float bas, float sure, Dalga d, float tepe, float frekans = 440, float frekansSon = 0)
        {
            int i0 = (int)(bas * ORNEKLEME), n = (int)((sure + 0.05f) * ORNEKLEME);
            double faz = 0;
            for (int i = 0; i < n && i0 + i < b.Length; i++)
            {
                float x = (float)i / ORNEKLEME;
                float fr = frekansSon > 0 ? frekans * Mathf.Pow(frekansSon / frekans, Mathf.Min(1, x / sure)) : frekans;
                faz += fr / ORNEKLEME;
                b[i0 + i] += DalgaDegeri(d, faz) * Zarf(x, sure, tepe);
            }
        }

        static readonly System.Random zar = new System.Random(1299);
        static float Rastgele() { return (float)(zar.NextDouble() * 2 - 1); }

        /// <summary>"Durum değişkenli süzgeç" (State Variable Filter): gürültüden alçak, yüksek
        /// ya da bant geçiren ses üretir. Her örnekte üç değer güncellenir.</summary>
        class SVF
        {
            float alcak, bant;
            public float Isle(float giris, float frekans, float q, Suzgec tur)
            {
                float f = Mathf.Min(1.2f, 2f * Mathf.Sin(Mathf.PI * frekans / ORNEKLEME));
                float sonum = 1f / Mathf.Max(0.5f, q);
                alcak += f * bant;
                float yuksek = giris - alcak - sonum * bant;
                bant += f * yuksek;
                return tur == Suzgec.Alcak ? alcak : tur == Suzgec.Yuksek ? yuksek : bant;
            }
        }

        static void Gurultu(float[] b, float bas, float sure, float frekans, float q, float tepe, Suzgec tur)
        {
            int i0 = (int)(bas * ORNEKLEME), n = (int)((sure + 0.05f) * ORNEKLEME);
            var s = new SVF();
            float kazanc = tur == Suzgec.Bant ? 1.6f : 1f; // bant süzgeci sesi kıstığı için biraz yükselt
            for (int i = 0; i < n && i0 + i < b.Length; i++)
            {
                float x = (float)i / ORNEKLEME;
                b[i0 + i] += s.Isle(Rastgele(), frekans, q, tur) * Zarf(x, sure, tepe, 0.002f) * kazanc;
            }
        }

        /// <summary>Frekansı zamanla kayan bant gürültüsü (vızıltı, roket, hışırtı).</summary>
        static void GurultuKayan(float[] b, float bas, float sure, float f1, float f2, float q, float tepe, float atak)
        {
            int i0 = (int)(bas * ORNEKLEME), n = (int)((sure + 0.1f) * ORNEKLEME);
            var s = new SVF();
            for (int i = 0; i < n && i0 + i < b.Length; i++)
            {
                float x = (float)i / ORNEKLEME;
                float fr = f1 * Mathf.Pow(f2 / f1, Mathf.Min(1, x / Mathf.Max(0.01f, sure * 0.75f)));
                b[i0 + i] += s.Isle(Rastgele(), fr, q, Suzgec.Bant) * Zarf(x, sure, tepe, atak) * 1.6f;
            }
        }

        /// <summary>Uzun rüzgâr uğultusu (giriş animasyonu).</summary>
        static void Ruzgar(float[] b)
        {
            var s = new SVF();
            for (int i = 0; i < b.Length; i++)
            {
                float x = (float)i / ORNEKLEME;
                float fr = x < 2.5f ? Mathf.Lerp(300, 700, x / 2.5f) : Mathf.Lerp(700, 350, (x - 2.5f) / 3f);
                float ses = x < 1.5f ? 0.28f * x / 1.5f : Mathf.Max(0, 0.28f * (1 - (x - 1.5f) / 4.5f));
                b[i] += s.Isle(Rastgele(), fr, 0.8f, Suzgec.Bant) * ses * 1.6f;
            }
        }

        /// <summary>Boru / zurna sesi: titreşimli (vibrato) iki testere dalgası + alçak geçiren süzgeç.</summary>
        static void Boru(float[] b, float bas, float sure, float frekans)
        {
            int i0 = (int)(bas * ORNEKLEME), n = (int)(sure * ORNEKLEME);
            double f1 = 0, f2 = 0;
            var s = new SVF();
            for (int i = 0; i < n && i0 + i < b.Length; i++)
            {
                float x = (float)i / ORNEKLEME;
                float titresim = Mathf.Sin(x * 5.5f * 2 * Mathf.PI) * frekans * 0.012f; // saniyede 5,5 kez dalgalan
                f1 += (frekans + titresim) / ORNEKLEME;
                f2 += (frekans * 1.004f + titresim) / ORNEKLEME;
                float ham = DalgaDegeri(Dalga.Testere, f1) + DalgaDegeri(Dalga.Kare, f2);
                float kesim = x < 0.15f ? Mathf.Lerp(700, 2200, x / 0.15f) : 2200;
                float ses = x < 0.08f ? 0.11f * x / 0.08f : x > sure - 0.2f ? 0.11f * (sure - x) / 0.2f : 0.11f;
                b[i0 + i] += s.Isle(ham, kesim, 3, Suzgec.Alcak) * ses;
            }
        }
    }
}
