// =====================================================================================
//  Savas.cs
//  ---------------------------------------------------------------------------------
//  Savaş, barış ve fetih anlarındaki görsel efektler:
//    * Çapraz kılıçlar (savaş), kırılan kılıçlar (yenilgi), mühür + belge (barış)
//    * Ok yağmuru, top ateşi ve gülle, duman, kıvılcım parçacıkları
//    * "SAVAŞ!" / "KUŞATMA!" yazısı, "FETHEDİLDİ" mührü, havai fişek
//    * Ekran kenarı ışığı (doğru: altın, yanlış: kırmızı) ve ekran parlaması
//
//  PARÇACIK SİSTEMİ NEDİR?
//    Kıvılcım, havai fişek gibi efektler yüzlerce küçük "parçacık"tan oluşur. Her parçacığın
//    konumu, hızı, ömrü ve rengi vardır. Her adımda:
//        konum += hız;   hız.y += yerçekimi;   hız *= sürtünme;   ömür azalır
//    Ömrü biten parçacık silinir. Parçacıklar hız yönünde uzatılmış çizgi olarak çizilir;
//    böylece hareket ediyormuş gibi "iz" bırakırlar.
//
//  ANAHTAR KARE (keyframe) ANİMASYONU
//    Kılıç sallanması gibi hareketler web sürümündeki CSS @keyframes değerlerinden alındı:
//    "zamanın %14'ünde açı -38°, %33'ünde 36° ..." Aradaki değerler doğrusal hesaplanır.
// =====================================================================================
using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace KurulustanFethe
{
    public class Savas : MonoBehaviour
    {
        RectTransform katman;        // harita üzerindeki efekt katmanı (harita koordinatları)
        RectTransform ekran;         // bütün ekranı kaplayan katman (kenar ışığı, parlama)
        HaritaGorunumu harita;
        Image kenarIsigi, parlama;

        public static readonly Color[] KIVILCIM = { Varliklar.Renk("#fff6c8"), Varliklar.Renk("#ffd34d"), Varliklar.Renk("#ffae2b"), Color.white };
        public static readonly Color[] ALTIN = { Varliklar.Renk("#ffe9a3"), Varliklar.Renk("#e7c35a"), Color.white };
        public static readonly Color[] KAN = { Varliklar.Renk("#ff4d4d"), Varliklar.Renk("#ffb199"), Varliklar.Renk("#ffd34d") };
        static readonly Color[][] FISEK = {
            new[] { Varliklar.Renk("#ffe9a3"), Varliklar.Renk("#e7c35a"), Color.white },
            new[] { Varliklar.Renk("#ff6b5a"), Varliklar.Renk("#ffd0c8"), Color.white },
            new[] { Varliklar.Renk("#6be08a"), Varliklar.Renk("#d9ffd9"), Color.white },
            new[] { Varliklar.Renk("#8fc7ff"), Varliklar.Renk("#e0f0ff"), Color.white } };

        public static Savas Olustur(HaritaGorunumu harita, RectTransform ekranKatmani)
        {
            var k = harita.KatmanEkle("Efektler");
            var s = k.gameObject.AddComponent<Savas>();
            s.katman = k; s.harita = harita; s.ekran = ekranKatmani;

            // Kenar ışığı: ortası saydam, kenarları renkli bir doku (kodla üretilir)
            s.kenarIsigi = Arayuz.Resim(ekranKatmani, KenarDokusu(), new Color(1, 1, 1, 0), "KenarIsigi");
            Arayuz.Doldur(s.kenarIsigi.rectTransform);
            s.parlama = Arayuz.Renkli(ekranKatmani, new Color(1, 0, 0, 0), "Parlama");
            Arayuz.Doldur(s.parlama.rectTransform);
            return s;
        }

        static Sprite KenarDokusu()
        {
            const int N = 128;
            var tex = new Texture2D(N, N, TextureFormat.RGBA32, false);
            tex.wrapMode = TextureWrapMode.Clamp;
            var px = new Color32[N * N];
            for (int y = 0; y < N; y++)
                for (int x = 0; x < N; x++)
                {
                    // kenara en yakın uzaklık (0 kenar, 0.5 merkez)
                    float d = Mathf.Min(Mathf.Min(x, N - 1 - x), Mathf.Min(y, N - 1 - y)) / (float)N;
                    float a = Mathf.Clamp01(1 - d / 0.22f);
                    px[y * N + x] = new Color32(255, 255, 255, (byte)(a * a * 255));
                }
            tex.SetPixels32(px); tex.Apply();
            return Sprite.Create(tex, new Rect(0, 0, N, N), new Vector2(0.5f, 0.5f));
        }

        // =============================================================== PARÇACIKLAR
        class Parcacik { public Vector2 p, v; public float omur, azalma, boyut; public Image img; }
        readonly List<Parcacik> parcaciklar = new List<Parcacik>();
        readonly Stack<Image> havuz = new Stack<Image>(); // yeniden kullanılmak üzere bekleyen görseller
        float birikim;

        /// <summary>p noktasında n tane kıvılcım saçar. guc: ilk hız.</summary>
        public void Patlat(Vector2 p, int n, Color[] renkler, float guc = 7)
        {
            for (int i = 0; i < n; i++)
            {
                float aci = UnityEngine.Random.value * Mathf.PI * 2, hiz = (0.4f + UnityEngine.Random.value) * guc;
                Image img = havuz.Count > 0 ? havuz.Pop() : Arayuz.Resim(katman, Varliklar.Parilti, Color.white, "Kivilcim");
                img.gameObject.SetActive(true);
                img.color = renkler[UnityEngine.Random.Range(0, renkler.Length)];
                img.rectTransform.anchorMin = img.rectTransform.anchorMax = new Vector2(0, 1);
                parcaciklar.Add(new Parcacik
                {
                    p = p, v = new Vector2(Mathf.Cos(aci) * hiz, Mathf.Sin(aci) * hiz - 2),
                    omur = 1, azalma = 0.015f + UnityEngine.Random.value * 0.025f, boyut = 1.5f + UnityEngine.Random.value * 3, img = img
                });
            }
        }

        void Update()
        {
            // Parçacıklar web sürümünde saniyede 60 adım hesaplanıyordu; aynı görünüm için sabit 60 Hz adım.
            birikim += Time.deltaTime;
            int adim = 0;
            while (birikim >= 1f / 60 && adim < 4) { birikim -= 1f / 60; adim++; Adim(); }
            if (adim == 4) birikim = 0;
            // Çizim
            foreach (var q in parcaciklar)
            {
                var rt = q.img.rectTransform;
                rt.anchoredPosition = HaritaGorunumu.Konum(q.p - q.v * 1.1f);
                float uzunluk = q.v.magnitude * 2.2f + q.boyut * 2;
                rt.sizeDelta = new Vector2(uzunluk, q.boyut * 2.4f);
                rt.localRotation = Quaternion.Euler(0, 0, -Mathf.Atan2(q.v.y, q.v.x) * Mathf.Rad2Deg);
                var c = q.img.color; c.a = Mathf.Clamp01(q.omur); q.img.color = c;
            }
        }

        void Adim()
        {
            for (int i = parcaciklar.Count - 1; i >= 0; i--)
            {
                var q = parcaciklar[i];
                q.p += q.v;
                q.v.y += 0.22f;      // yerçekimi (y aşağı doğru artıyor)
                q.v.x *= 0.985f;     // hava sürtünmesi
                q.omur -= q.azalma;
                if (q.omur <= 0)
                {
                    q.img.gameObject.SetActive(false);
                    havuz.Push(q.img);
                    parcaciklar.RemoveAt(i);
                }
            }
        }

        // =============================================================== YARDIMCI: anahtar kare
        /// <summary>Anahtar karelerden (zaman, değer) t anındaki değeri doğrusal ara değerle bulur.</summary>
        static float Kare(float t, float[] zamanlar, float[] degerler)
        {
            if (t <= zamanlar[0]) return degerler[0];
            for (int i = 1; i < zamanlar.Length; i++)
                if (t <= zamanlar[i])
                {
                    float u = (t - zamanlar[i - 1]) / (zamanlar[i] - zamanlar[i - 1]);
                    u = u * u * (3 - 2 * u); // "ease-in-out" yumuşatma
                    return Mathf.Lerp(degerler[i - 1], degerler[i], u);
                }
            return degerler[degerler.Length - 1];
        }

        RectTransform Nesne(string ad, Vector2 haritaNoktasi)
        {
            var rt = Arayuz.Kutu(ad, katman);
            HaritaGorunumu.Yerlestir(rt, haritaNoktasi);
            rt.sizeDelta = Vector2.zero;
            return rt;
        }

        // =============================================================== ANA EFEKT
        /// <summary>Savaş/barış/yenilgi animasyonunu oynatır ve bitmesini bekler (coroutine).
        /// tur: "battle" | "peace" | "defeat". kusatma: 1453'te ok yerine top atılır.</summary>
        public IEnumerator Oynat(string tur, Vector2 hedef, float saniye, bool kusatma)
        {
            // Harita kenarına yakın hedeflerde (Edirne, Rumeli) kılıçlar kesilmesin diye efekti içeri kaydır
            var p = new Vector2(Mathf.Clamp(hedef.x, 95, HaritaGorunumu.W - 95), Mathf.Clamp(hedef.y, 190, HaritaGorunumu.H - 40));
            var kok = Nesne("SavasEfekti", p);
            var zamanlayicilar = new List<Coroutine>();
            Action<float, Action> zamanla = (oran, is_) => zamanlayicilar.Add(Animasyon.Sonra(saniye * oran, () => { if (kok != null) is_(); }));

            var animler = new List<Action<float>>(); // her karede t (0..1) ile çağrılacak animasyonlar

            if (tur == "peace")
            {
                // Barış: belge açılır, mühür basılır, iki halka yayılır
                var belge = Arayuz.Resim(kok, Varliklar.Gorsel("baris_belgesi"), Color.white, "Belge");
                Arayuz.Yerlestir(belge.rectTransform, new Vector2(0.5f, 0.5f), new Vector2(-5, 49), new Vector2(142, 193));
                belge.rectTransform.pivot = new Vector2(0.5f, 0.5f);
                var muhur = Arayuz.Resim(kok, Varliklar.Gorsel("muhur"), Color.white, "Muhur");
                Arayuz.Yerlestir(muhur.rectTransform, new Vector2(0.5f, 0.5f), new Vector2(0, -21), new Vector2(64, 64));
                var h1 = Arayuz.Resim(kok, Varliklar.Halka, new Color(1, 0.84f, 0.43f, 0), "Halka1");
                var h2 = Arayuz.Resim(kok, Varliklar.Halka, new Color(0.78f, 0.16f, 0.16f, 0), "Halka2");
                foreach (var h in new[] { h1, h2 }) Arayuz.Yerlestir(h.rectTransform, new Vector2(0.5f, 0.5f), new Vector2(0, -21), new Vector2(120, 120));
                animler.Add(t =>
                {
                    belge.rectTransform.localScale = new Vector3(1, Mathf.Clamp01(t / 0.22f), 1);
                    belge.color = new Color(1, 1, 1, t < 0.88f ? Mathf.Clamp01(t / 0.22f) : (1 - t) / 0.12f);
                    float s = Kare(t, new[] { 0, 0.38f, 0.46f, 0.54f, 1 }, new[] { 3, 1, 1.1f, 1, 1f });
                    muhur.rectTransform.localScale = Vector3.one * s;
                    muhur.rectTransform.localRotation = Quaternion.Euler(0, 0, Kare(t, new[] { 0, 0.38f, 1 }, new[] { 25f, 0, 0 }));
                    muhur.color = new Color(1, 1, 1, t < 0.3f ? t / 0.3f : t > 0.88f ? (1 - t) / 0.12f : 1);
                    Halka(h1, t, 0); Halka(h2, t, 0.12f / saniye);
                });
                zamanla(0.38f, () => { SesYoneticisi.Cal("seal"); Patlat(p, 26, ALTIN, 5); harita.Sars(6); });
            }
            else if (tur == "defeat")
            {
                // Yenilgi: kılıçlar çarpışır ve KIRILIR; kan kırmızısı kıvılcımlar, karanlık duman
                foreach (int yon in new[] { -1, 1 })
                {
                    var taraf = Taraf(kok, yon);
                    var sap = Kilic(taraf, true, 0.54f);  // alt yarı (kabza)
                    var uc = Kilic(taraf, false, 0.46f);      // üst yarı (uç)
                    animler.Add(t =>
                    {
                        // Kabza: döner ve aşağı düşer
                        float a1 = Kare(t, new[] { 0, 0.14f, 0.30f, 0.42f, 0.55f, 0.70f, 1 }, new[] { -70f, -38, 36, 10, 40, 60, 75 });
                        sap.localRotation = Quaternion.Euler(0, 0, -a1);
                        sap.localScale = Vector3.one * (t < 0.14f ? Mathf.Lerp(0.5f, 1, t / 0.14f) : 1);
                        sap.anchoredPosition = new Vector2(0, -Kare(t, new[] { 0, 0.55f, 0.7f, 1 }, new[] { 0f, 0, 10, 30 }));
                        float s1 = t < 0.14f ? t / 0.14f : t > 0.7f ? 1 - (t - 0.7f) / 0.3f : 1;
                        sap.GetComponent<Image>().color = t > 0.55f ? new Color(1, 0.55f, 0.45f, s1) : new Color(1, 1, 1, s1);
                        // Uç: kırılıp havaya fırlar ve döner
                        float a2 = Kare(t, new[] { 0, 0.14f, 0.30f, 0.42f, 0.55f }, new[] { -70f, -38, 36, 10, 40 });
                        float k = Mathf.Clamp01((t - 0.55f) / 0.45f);
                        uc.localRotation = Quaternion.Euler(0, 0, -(a2 - 320 * k));
                        uc.anchoredPosition = new Vector2(-60 * k, 150 * k);
                        uc.localScale = sap.localScale;
                        uc.GetComponent<Image>().color = new Color(1, 1, 1, t < 0.14f ? t / 0.14f : t > 0.55f ? 1 - k : 1);
                    });
                }
                SavasYazisi(p, "SAVAŞ!");
                OkYagmuru(hedef, false, 12);
                zamanla(0.30f, () => { SesYoneticisi.Cal("clash"); Patlat(p + new Vector2(0, -55), 40, KIVILCIM, 8); harita.Sars(6); Duman(hedef, 4, true); });
                zamanla(0.55f, () => { Duman(hedef, 6, true); SesYoneticisi.Cal("break"); Patlat(p + new Vector2(0, -55), 60, KAN, 9); Parla(new Color(0.78f, 0, 0, 0.55f)); harita.Sars(14); });
            }
            else
            {
                // Savaş: iki kılıç çapraz sallanır
                foreach (int yon in new[] { -1, 1 })
                {
                    var taraf = Taraf(kok, yon);
                    var k = Kilic(taraf, true, 1);
                    var img = k.GetComponent<Image>();
                    animler.Add(t =>
                    {
                        float a = Kare(t, new[] { 0, 0.14f, 0.33f, 0.46f, 0.70f, 0.86f, 1 }, new[] { -70f, -38, 36, 4, 38, 30, 30 });
                        k.localRotation = Quaternion.Euler(0, 0, -a);
                        float s = t < 0.14f ? Mathf.Lerp(0.5f, 1, t / 0.14f) : t > 0.86f ? Mathf.Lerp(1, 1.06f, (t - 0.86f) / 0.14f) : 1;
                        k.localScale = Vector3.one * s;
                        img.color = new Color(1, 1, 1, t < 0.14f ? t / 0.14f : t > 0.86f ? 1 - (t - 0.86f) / 0.14f : 1);
                    });
                }
                SesYoneticisi.Cal("drum");
                SavasYazisi(p, kusatma ? "KUŞATMA!" : "SAVAŞ!");
                if (kusatma) { Top(hedef, saniye * 0.02f, -1); Top(hedef, saniye * 0.2f, 1); }
                else { OkYagmuru(hedef, true, 9); zamanla(0.18f, () => OkYagmuru(hedef, false, 7)); }
                zamanla(0.40f, () => { SesYoneticisi.Cal("clash"); Patlat(p + new Vector2(0, -55), 45, KIVILCIM, 8); harita.Sars(6); Duman(hedef, 3, false); });
                zamanla(0.75f, () => { SesYoneticisi.Cal("clash"); Patlat(p + new Vector2(0, -55), 55, KIVILCIM, 9); harita.Sars(6); Duman(hedef, 4, false); });
            }

            try
            {
                yield return Animasyon.Gecis(saniye, t => { foreach (var a in animler) a(t); });
                yield return new WaitForSeconds(0.12f);
            }
            finally
            {
                // Bitti ya da iptal edildi: zamanlanmış işleri durdur, kılıçları kaldır
                foreach (var z in zamanlayicilar) if (z != null) Zamanlayici.Ornek.StopCoroutine(z);
                if (kok != null) Destroy(kok.gameObject);
            }
        }

        void Halka(Image h, float t, float gecikme)
        {
            float u = Mathf.Clamp01(t - gecikme);
            float s = u < 0.36f ? 0.6f : Mathf.Lerp(0.6f, 2.4f, (u - 0.36f) / 0.64f);
            float a = u < 0.36f ? 0 : u < 0.4f ? (u - 0.36f) / 0.04f : 1 - (u - 0.4f) / 0.6f;
            h.rectTransform.localScale = Vector3.one * s;
            var c = h.color; c.a = a; h.color = c;
        }

        /// <summary>Kılıçların takıldığı sol (-1) ya da sağ (+1) taraf. Sağ taraf aynada çevrilir.</summary>
        RectTransform Taraf(RectTransform kok, int yon)
        {
            var t = Arayuz.Kutu(yon < 0 ? "Sol" : "Sag", kok);
            t.anchorMin = t.anchorMax = new Vector2(0.5f, 0.5f);
            t.sizeDelta = Vector2.zero;
            t.anchoredPosition = new Vector2(46 * yon, -12);
            t.localScale = new Vector3(yon < 0 ? 1 : -1, 1, 1);
            return t;
        }

        /// <summary>Kılıç görseli. Dönme noktası kabzanın biraz üstü (alttan %20).
        /// doluluk &lt; 1 ise görselin yalnızca bir kısmı çizilir (kırık kılıç parçaları):
        /// alttan=true alt kısım (kabza), false üst kısım (uç).</summary>
        RectTransform Kilic(RectTransform taraf, bool alttan, float doluluk)
        {
            var img = Arayuz.Resim(taraf, Varliklar.Gorsel("kilic"), Color.white, "Kilic");
            var rt = img.rectTransform;
            rt.anchorMin = rt.anchorMax = new Vector2(0.5f, 0.5f);
            rt.pivot = new Vector2(0.5f, 0.2f);
            rt.sizeDelta = new Vector2(46, 222);
            if (doluluk < 1)
            {
                img.type = Image.Type.Filled;
                img.fillMethod = Image.FillMethod.Vertical;
                img.fillOrigin = alttan ? (int)Image.OriginVertical.Bottom : (int)Image.OriginVertical.Top;
                img.fillAmount = doluluk;
            }
            Arayuz.Golge(img, 3, 0.5f);
            return rt;
        }

        // =============================================================== KÜÇÜK EFEKTLER
        /// <summary>"SAVAŞ!" yazısı: büyükten küçülerek belirir, yukarı kayarak kaybolur.</summary>
        public void SavasYazisi(Vector2 p, string metin)
        {
            var kok = Nesne("SavasYazisi", new Vector2(p.x, Mathf.Max(60, p.y - 175)));
            var y = Arayuz.Yazi(kok, metin, 54, Varliklar.Renk("#fff0c0"), TextAnchor.MiddleCenter, true);
            Arayuz.Yerlestir(y.rectTransform, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(520, 80));
            y.horizontalOverflow = HorizontalWrapMode.Overflow;
            Arayuz.Kontur(y, Varliklar.Renk("#9e1b1b"), 3);
            Arayuz.Golge(y, 4, 0.9f);
            var rt = y.rectTransform;
            Animasyon.Baslat(Animasyon.Gecis(1.1f, t =>
            {
                if (rt == null) return;
                float s = t < 0.18f ? Mathf.Lerp(2.6f, 1, t / 0.18f) : Mathf.Lerp(1, 1.05f, (t - 0.18f) / 0.82f);
                rt.localScale = Vector3.one * s;
                rt.anchoredPosition = new Vector2(0, t > 0.75f ? (t - 0.75f) / 0.25f * 24 : 0);
                y.color = new Color(1, 0.94f, 0.75f, t < 0.18f ? t / 0.18f : t > 0.75f ? 1 - (t - 0.75f) / 0.25f : 1);
            }));
            Destroy(kok.gameObject, 1.3f);
        }

        /// <summary>Fetih anı: altın şok dalgası + "FETHEDİLDİ" mührü.</summary>
        public void Fetih(Vector2 p, string metin)
        {
            var kok = Nesne("Fetih", p);
            var halka = Arayuz.Resim(kok, Varliklar.Halka, Varliklar.AltinAcik, "SokDalgasi");
            Arayuz.Yerlestir(halka.rectTransform, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(120, 120));

            var muhur = Arayuz.Resim(kok, Varliklar.Beyaz, Varliklar.RenkKoru ? new Color(0.08f, 0.24f, 0.55f, 0.9f) : new Color(0.62f, 0.11f, 0.11f, 0.88f), "Muhur");
            var mrt = muhur.rectTransform;
            var yazi = Arayuz.Yazi(mrt, metin, 34, Varliklar.Renk("#fff3d0"), TextAnchor.MiddleCenter, true);
            yazi.horizontalOverflow = HorizontalWrapMode.Overflow;
            Arayuz.Doldur(yazi.rectTransform);
            float gen = yazi.preferredWidth + 48;
            Arayuz.Yerlestir(mrt, new Vector2(0.5f, 0.5f), new Vector2(0, 70), new Vector2(gen, 56));
            Arayuz.Kontur(muhur, Varliklar.Renk("#fff3d0"), 3);
            Arayuz.Golge(muhur, 6, 0.5f);

            SesYoneticisi.Cal("stamp");
            Patlat(p, 30, ALTIN, 5);
            Animasyon.Baslat(Animasyon.Gecis(2.2f, t =>
            {
                if (kok == null) return;
                float u = Mathf.Clamp01(t / 0.41f); // şok dalgası 0,9 sn
                halka.rectTransform.localScale = Vector3.one * Mathf.Lerp(0.2f, 2.8f, Animasyon.YumusakCikis(u));
                halka.color = new Color(halka.color.r, halka.color.g, halka.color.b, 1 - u);
                float s = t < 0.14f ? Mathf.Lerp(3, 1, t / 0.14f) : 1;
                mrt.localScale = Vector3.one * s;
                mrt.localRotation = Quaternion.Euler(0, 0, t < 0.14f ? Mathf.Lerp(20, 8, t / 0.14f) : 8);
                mrt.anchoredPosition = new Vector2(0, 70 + (t > 0.8f ? (t - 0.8f) / 0.2f * 20 : 0));
                float a = t < 0.14f ? t / 0.14f : t > 0.8f ? 1 - (t - 0.8f) / 0.2f : 1;
                var mg = Arayuz.Grup(mrt.gameObject); mg.alpha = a;
            }));
            Destroy(kok.gameObject, 2.4f);
        }

        /// <summary>a'dan b'ye kavisli yolda uçan nesne (ok, gülle, roket). varinca(b): hedefe varınca.</summary>
        IEnumerator Uc(RectTransform nesne, Vector2 a, Vector2 b, float yukseklik, float sure, float gecikme, Action<Vector2> varinca)
        {
            nesne.gameObject.SetActive(false);
            if (gecikme > 0) yield return new WaitForSeconds(gecikme);
            if (nesne == null) yield break;
            nesne.gameObject.SetActive(true);
            // İkinci derece Bezier eğrisi: başlangıç, tepe (kontrol noktası) ve bitiş
            var c = new Vector2((a.x + b.x) / 2, Mathf.Min(a.y, b.y) - yukseklik);
            Func<float, Vector2> nokta = t => { float u = 1 - t; return u * u * a + 2 * u * t * c + t * t * b; };
            yield return Animasyon.Gecis(sure, t =>
            {
                if (nesne == null) return;
                var q = nokta(t);
                var ileri = nokta(Mathf.Min(1, t + 0.02f)) - nokta(Mathf.Max(0, t - 0.02f));
                nesne.anchoredPosition = HaritaGorunumu.Konum(q);
                nesne.localRotation = Quaternion.Euler(0, 0, -Mathf.Atan2(ileri.y, ileri.x) * Mathf.Rad2Deg); // uçuş yönüne dön
            });
            if (nesne != null) Destroy(nesne.gameObject);
            if (varinca != null) varinca(b);
        }

        RectTransform Ok()
        {
            var kok = Arayuz.Kutu("Ok", katman);
            kok.anchorMin = kok.anchorMax = new Vector2(0, 1);
            kok.sizeDelta = new Vector2(58, 4);
            var govde = Arayuz.Renkli(kok, Varliklar.Renk("#3a2410"), "Govde");
            Arayuz.Doldur(govde.rectTransform);
            Arayuz.Kontur(govde, new Color(1, 0.96f, 0.84f, 0.9f), 1);
            var tuy = Arayuz.Renkli(kok, Varliklar.Altin, "Tuy");
            Arayuz.Yerlestir(tuy.rectTransform, new Vector2(0, 0.5f), Vector2.zero, new Vector2(9, 6));
            var uc = Arayuz.Renkli(kok, Varliklar.Renk("#222222"), "Uc");
            Arayuz.Yerlestir(uc.rectTransform, new Vector2(1, 0.5f), new Vector2(3, 0), new Vector2(9, 9));
            uc.rectTransform.pivot = new Vector2(0.5f, 0.5f);
            uc.rectTransform.localRotation = Quaternion.Euler(0, 0, 45); // döndürülmüş kare = baklava biçimli uç
            return kok;
        }

        /// <summary>Hedefe yan taraftan ok yağmuru.</summary>
        public void OkYagmuru(Vector2 p, bool soldan, int n = 9)
        {
            float yon = soldan ? -1 : 1;
            for (int i = 0; i < n; i++)
            {
                var a = new Vector2(p.x + yon * (380 + UnityEngine.Random.value * 120), p.y + 60 + UnityEngine.Random.value * 80);
                var b = new Vector2(p.x + (UnityEngine.Random.value - 0.5f) * 110, p.y - 20 + (UnityEngine.Random.value - 0.5f) * 60);
                Animasyon.Baslat(Uc(Ok(), a, b, 140 + UnityEngine.Random.value * 60, 0.62f + UnityEngine.Random.value * 0.12f, i * 0.045f, null));
            }
            SesYoneticisi.Cal("arrows");
        }

        /// <summary>Duman bulutları: büyüyerek yükselir ve kaybolur. koyu: yenilgi dumanı.</summary>
        public void Duman(Vector2 p, int n, bool koyu)
        {
            for (int i = 0; i < n; i++)
            {
                var img = Arayuz.Resim(katman, Varliklar.Duman, koyu ? new Color(0.22f, 0.19f, 0.16f, 0.8f) : new Color(0.38f, 0.34f, 0.3f, 0.7f), "Duman");
                var rt = img.rectTransform;
                rt.anchorMin = rt.anchorMax = new Vector2(0, 1);
                rt.sizeDelta = new Vector2(90, 90);
                var bas = HaritaGorunumu.Konum(p + new Vector2((UnityEngine.Random.value - 0.5f) * 90, (UnityEngine.Random.value - 0.5f) * 50));
                float sx = (UnityEngine.Random.value - 0.5f) * 60;
                var renk = img.color;
                rt.anchoredPosition = bas; rt.localScale = Vector3.zero;
                Animasyon.Baslat(DumanIs(rt, img, renk, bas, sx, i * 0.09f));
                Destroy(img.gameObject, 2.5f + i * 0.09f);
            }
        }
        IEnumerator DumanIs(RectTransform rt, Image img, Color renk, Vector2 bas, float sx, float gecikme)
        {
            yield return new WaitForSeconds(gecikme);
            yield return Animasyon.Gecis(2.2f, t =>
            {
                if (rt == null) return;
                float e = Animasyon.YumusakCikis(t);
                rt.localScale = Vector3.one * Mathf.Lerp(0.3f, 2.4f, e);
                rt.anchoredPosition = bas + new Vector2(sx * e, 40 * e);
                img.color = new Color(renk.r, renk.g, renk.b, renk.a * (1 - t));
            });
        }

        /// <summary>Patlama alevi (top ağzı, gülle isabeti).</summary>
        void Alev(Vector2 p)
        {
            var img = Arayuz.Resim(katman, Varliklar.Parilti, Varliklar.Renk("#ffb340"), "Alev");
            var rt = img.rectTransform;
            rt.anchorMin = rt.anchorMax = new Vector2(0, 1);
            rt.anchoredPosition = HaritaGorunumu.Konum(p);
            rt.sizeDelta = new Vector2(70, 70);
            var ic = Arayuz.Resim(rt, Varliklar.Parilti, Varliklar.Renk("#fff7c0"), "Ic");
            Arayuz.Doldur(ic.rectTransform, 18);
            Animasyon.Baslat(Animasyon.Gecis(0.5f, t =>
            {
                if (rt == null) return;
                rt.localScale = Vector3.one * Mathf.Lerp(0.2f, 2, Animasyon.YumusakCikis(t));
                Arayuz.Grup(rt.gameObject).alpha = 1 - t;
            }));
            Destroy(img.gameObject, 0.6f);
        }

        /// <summary>Top atışı: yan taraftan ateşlenir, gülle hedefe düşüp patlar (1453 kuşatması).</summary>
        public void Top(Vector2 p, float gecikme, int taraf)
        {
            Animasyon.Sonra(gecikme, () =>
            {
                if (this == null) return;
                var namlu = new Vector2(p.x + taraf * 330, p.y + 70);
                Alev(namlu); Duman(namlu, 3, false);
                SesYoneticisi.Cal("cannon");
                var gulle = Arayuz.Resim(katman, Varliklar.Daire, Varliklar.Renk("#1a1a1a"), "Gulle").rectTransform;
                gulle.anchorMin = gulle.anchorMax = new Vector2(0, 1);
                gulle.sizeDelta = new Vector2(13, 13);
                var hedef = new Vector2(p.x + (UnityEngine.Random.value - 0.5f) * 60, p.y - 10);
                Animasyon.Baslat(Uc(gulle, namlu, hedef, 120, 0.52f, 0, isabet =>
                {
                    if (this == null) return;
                    Alev(isabet); Patlat(isabet, 50, new[] { Varliklar.Renk("#ffd34d"), Varliklar.Renk("#ff8a2a"), Color.white }, 8);
                    Duman(isabet, 4, true); harita.Sars(14); SesYoneticisi.Cal("boom");
                }));
            });
        }

        /// <summary>Havai fişek: p çevresinde n roket sırayla yükselip patlar (zafer).</summary>
        public void HavaiFisek(Vector2 p, int n, float yayilma = 500)
        {
            for (int i = 0; i < n; i++)
            {
                int k = i;
                Animasyon.Sonra(i * 0.38f, () =>
                {
                    if (this == null) return;
                    var tepe = new Vector2(p.x + (UnityEngine.Random.value - 0.5f) * yayilma, Mathf.Max(90, p.y - 160 - UnityEngine.Random.value * 220));
                    var bas = new Vector2(tepe.x + (UnityEngine.Random.value - 0.5f) * 80, p.y + 120);
                    SesYoneticisi.Cal("rocket");
                    var roket = Arayuz.Resim(katman, Varliklar.Parilti, Varliklar.Renk("#ffcf70"), "Roket").rectTransform;
                    roket.anchorMin = roket.anchorMax = new Vector2(0, 1);
                    roket.sizeDelta = new Vector2(26, 10);
                    Animasyon.Baslat(Uc(roket, bas, tepe, 0, 0.65f, 0, q =>
                    {
                        if (this == null) return;
                        Patlat(q, 70, FISEK[k % FISEK.Length], 7); Patlat(q, 25, FISEK[(k + 1) % FISEK.Length], 3.5f);
                        SesYoneticisi.Cal("firework");
                    }));
                });
            }
        }

        // =============================================================== EKRAN EFEKTLERİ
        /// <summary>Ekran kenarı ışığı: iyi = altın (doğru cevap), kötü = kırmızı (yanlış cevap).</summary>
        public void KenarIsigi(bool iyi)
        {
            Color c = iyi
                ? (Varliklar.RenkKoru ? new Color(0.16f, 0.47f, 0.9f) : new Color(1f, 0.78f, 0.24f))
                : (Varliklar.RenkKoru ? new Color(0.9f, 0.47f, 0f) : new Color(0.78f, 0.08f, 0.08f));
            kenarIsigi.transform.SetAsLastSibling();
            float sure = iyi ? 1.1f : 0.9f;
            Animasyon.Baslat(Animasyon.Gecis(sure, t =>
            {
                float a = t < 0.15f ? t / 0.15f : 1 - (t - 0.15f) / 0.85f;
                kenarIsigi.color = new Color(c.r, c.g, c.b, a * 0.75f);
            }));
        }

        /// <summary>Bütün ekran bir anlığına renkli parlar (yenilgi anı).</summary>
        public void Parla(Color c)
        {
            parlama.transform.SetAsLastSibling();
            Animasyon.Baslat(Animasyon.Gecis(0.6f, t => parlama.color = new Color(c.r, c.g, c.b, c.a * (1 - t))));
        }

        /// <summary>Bütün efektleri hemen temizler (ana menüye dönülünce).</summary>
        public void Temizle()
        {
            foreach (var q in parcaciklar) { q.img.gameObject.SetActive(false); havuz.Push(q.img); }
            parcaciklar.Clear();
            for (int i = katman.childCount - 1; i >= 0; i--)
            {
                var c = katman.GetChild(i).gameObject;
                if (c.activeSelf && c.name != "Kivilcim") Destroy(c);
            }
            kenarIsigi.color = new Color(1, 1, 1, 0);
            parlama.color = new Color(0, 0, 0, 0);
        }
    }
}
