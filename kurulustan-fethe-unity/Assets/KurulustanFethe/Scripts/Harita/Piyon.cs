// =====================================================================================
//  Piyon.cs
//  ---------------------------------------------------------------------------------
//  Haritada yürüyen komutan figürü. Karada piyon (asker), denizde kadırga (gemi) görünür.
//
//  YÜRÜME NASIL HESAPLANIR?
//    Durağın "path" listesindeki noktalar sırayla birleştirilir; her parça (segment)
//    düz bir çizgidir. Toplam yol uzunluğu bulunur ve piyon SABİT HIZLA ilerler:
//        geçen süre × hız = alınan yol
//    Alınan yol hangi parçaya düşüyorsa, o parçanın başı ile sonu arasında doğrusal
//    ara değer (Lerp) alınarak konum bulunur.
//    Bir noktada "sea": true yazıyorsa, O NOKTAYA GİDEN parça deniz yoludur.
//
//  Yürürken figür hafifçe zıplar/sallanır ve arkasında toz (denizde dalga) izi bırakır.
// =====================================================================================
using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace KurulustanFethe
{
    public class Piyon : MonoBehaviour
    {
        RectTransform kok, figur, izKatmani;
        Image kara, deniz, golge;
        Vector2 konum;

        public Vector2 Konum { get { return konum; } }

        public static Piyon Olustur(HaritaGorunumu harita)
        {
            var iz = harita.KatmanEkle("PiyonIzi");       // toz bulutları piyonun ALTINDA kalsın
            var katman = harita.KatmanEkle("Piyon");
            var p = katman.gameObject.AddComponent<Piyon>();
            p.izKatmani = iz;
            p.Kur(katman);
            return p;
        }

        void Kur(RectTransform katman)
        {
            kok = Arayuz.Kutu("Komutan", katman);
            kok.anchorMin = kok.anchorMax = new Vector2(0, 1);
            kok.sizeDelta = Vector2.zero;

            // Ayak altındaki yumuşak gölge
            golge = Arayuz.Resim(kok, Varliklar.YumusakDaire, new Color(0, 0, 0, 0.45f), "Golge");
            Arayuz.Yerlestir(golge.rectTransform, new Vector2(0.5f, 0.5f), new Vector2(0, -2), new Vector2(68, 22));

            // Figür: dönme noktası ayakların hizası (alt orta)
            figur = Arayuz.Kutu("Figur", kok);
            figur.anchorMin = figur.anchorMax = new Vector2(0.5f, 0.5f);
            figur.pivot = new Vector2(0.5f, 0.05f);
            figur.sizeDelta = new Vector2(64, 110);
            figur.anchoredPosition = new Vector2(0, -6);

            kara = Arayuz.Resim(figur, Varliklar.Gorsel("piyon"), Color.white, "Piyon");
            Arayuz.Doldur(kara.rectTransform);
            Arayuz.Golge(kara, 2, 0.45f);

            deniz = Arayuz.Resim(figur, Varliklar.Gorsel("kadirga"), Color.white, "Kadirga");
            Arayuz.Yerlestir(deniz.rectTransform, new Vector2(0.5f, 0), new Vector2(0, -8), new Vector2(116, 75));
            deniz.gameObject.SetActive(false);
        }

        public void Goster(bool acik) { kok.gameObject.SetActive(acik); }

        /// <summary>Yürüyüş yarıda kesilirse figürü düz duruşa getirir.</summary>
        public void Sifirla()
        {
            figur.anchoredPosition = new Vector2(0, -6);
            figur.localRotation = Quaternion.identity;
            figur.localScale = Vector3.one;
            DenizMi(false);
            Arayuz.Temizle(izKatmani);
        }

        public void KonumAyarla(Vector2 p)
        {
            konum = p;
            HaritaGorunumu.Yerlestir(kok, p);
        }

        void DenizMi(bool acik)
        {
            kara.gameObject.SetActive(!acik);
            deniz.gameObject.SetActive(acik);
            golge.color = acik ? new Color(0.08f, 0.24f, 0.35f, 0.45f) : new Color(0, 0, 0, 0.45f);
            golge.rectTransform.sizeDelta = acik ? new Vector2(100, 22) : new Vector2(68, 22);
        }

        // Görselin yönü: sola yürürken figürü aynada çevir
        void Yon(float dx)
        {
            if (Mathf.Abs(dx) <= 1) return;
            figur.localScale = new Vector3(dx < 0 ? -1 : 1, 1, 1);
        }

        class Parca { public Vector2 a, b; public float uzunluk, baslangic; public bool deniz; }

        /// <summary>Piyonu noktalar boyunca yürütür. ilerleme(t): 0..1 toplam ilerleme her karede bildirilir.
        /// Coroutine'dir: oyun yöneticisi "yield return piyon.Yuru(...)" ile bitmesini bekler.</summary>
        public IEnumerator Yuru(IList<Nokta> noktalar, float hiz, Action<float> ilerleme)
        {
            // 1) Yolu parçalara böl ve uzunlukları topla
            var parcalar = new List<Parca>();
            float toplam = 0;
            Vector2 onceki = konum;
            foreach (var n in noktalar)
            {
                var p = n.V2;
                float u = Vector2.Distance(onceki, p);
                if (u > 0.5f) { parcalar.Add(new Parca { a = onceki, b = p, uzunluk = u, baslangic = toplam, deniz = n.sea }); toplam += u; }
                onceki = p;
            }
            if (parcalar.Count == 0) { if (ilerleme != null) ilerleme(1); yield break; }

            float sure = toplam / hiz;       // saniye
            float t0 = Time.time, sonToz = -1;
            try
            {
                while (true)
                {
                    float gecen = Time.time - t0;
                    float yol = Mathf.Min(toplam, gecen * hiz);

                    // 2) Alınan yol hangi parçada?
                    var parca = parcalar[parcalar.Count - 1];
                    foreach (var pr in parcalar) if (yol <= pr.baslangic + pr.uzunluk) { parca = pr; break; }
                    float u = Mathf.Clamp01((yol - parca.baslangic) / parca.uzunluk);
                    KonumAyarla(Vector2.Lerp(parca.a, parca.b, u));
                    Yon(parca.b.x - parca.a.x);
                    DenizMi(parca.deniz);

                    // 3) İz bırak: karada sık toz, denizde seyrek dalga
                    if (gecen - sonToz > (parca.deniz ? 0.17f : 0.11f)) { sonToz = gecen; Toz(parca.deniz); }

                    // 4) Zıplama ve sallanma (sinüs dalgasıyla)
                    float ziplama = parca.deniz ? Mathf.Sin(gecen * 1000 / 260f) * 3 : Mathf.Abs(Mathf.Sin(gecen * 1000 / 150f)) * 7;
                    float egim = parca.deniz ? Mathf.Sin(gecen * 1000 / 400f) * 4 : Mathf.Sin(gecen * 1000 / 150f) * 3;
                    figur.anchoredPosition = new Vector2(0, -6 + ziplama);
                    figur.localRotation = Quaternion.Euler(0, 0, -egim);

                    if (ilerleme != null) ilerleme(Mathf.Min(1, gecen / sure));
                    if (yol >= toplam) break;
                    yield return null; // bir sonraki kareyi bekle
                }
            }
            finally
            {
                figur.anchoredPosition = new Vector2(0, -6);
                figur.localRotation = Quaternion.identity;
                DenizMi(false);
            }
        }

        /// <summary>Yürürken arkada kalan toz bulutu ya da dalga halkası.</summary>
        void Toz(bool denizde)
        {
            var img = Arayuz.Resim(izKatmani, denizde ? Varliklar.Halka : Varliklar.Duman,
                denizde ? new Color(0.85f, 0.95f, 1f, 0.7f) : new Color(0.62f, 0.5f, 0.32f, 0.55f), "Toz");
            var rt = img.rectTransform;
            rt.anchorMin = rt.anchorMax = new Vector2(0, 1);
            rt.anchoredPosition = HaritaGorunumu.Konum(konum + new Vector2(UnityEngine.Random.Range(-5f, 5f), (denizde ? 0 : 4) + UnityEngine.Random.Range(-3f, 3f)));
            rt.sizeDelta = denizde ? new Vector2(40, 16) : new Vector2(22, 16);
            var renk = img.color;
            Animasyon.Baslat(Animasyon.Gecis(1.1f, t =>
            {
                if (rt == null) return;
                rt.localScale = Vector3.one * (1 + t * (denizde ? 1.8f : 1.4f));
                rt.anchoredPosition += new Vector2(0, denizde ? 0 : 0.15f);
                img.color = new Color(renk.r, renk.g, renk.b, renk.a * (1 - t));
            }));
            Destroy(img.gameObject, 1.15f);
        }
    }
}
