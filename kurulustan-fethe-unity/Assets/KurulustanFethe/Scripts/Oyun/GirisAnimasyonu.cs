// =====================================================================================
//  GirisAnimasyonu.cs
//  ---------------------------------------------------------------------------------
//  "Oyna"ya basınca oynayan yaklaşık 10 saniyelik savaş temalı giriş sinematiği.
//  Sağ alttaki "Geç ›" düğmesi, Esc, Enter ya da Boşluk ile atlanabilir.
//
//  ZAMAN ÇİZELGESİ (saniye)                         SES
//    0,05  gökyüzü kızarır, güneş doğar             rüzgâr
//    0,5   "M.S. 1299 – Söğüt" yazısı
//    1,7                                            gürleme
//    2,2   "Küçük bir uç beyliği…" + ordu yürür     mehter
//    4,3                                            boru
//    5,7   iki kılıç iki yandan gelir               hışırtı
//    6,15  kılıçlar çarpışır: beyaz parlama, tuğra, kıvılcım, sarsıntı   şakırtı + gürleme
//    6,9   "KURULUŞTAN FETHE" başlığı iner         gürleme
//    8,3   "SEFER BAŞLIYOR!"                        boru + davul
//    9,7   kapılar iki yana açılır, harita görünür
//
//  Ordu siluetleri (ordu_arka.png, ordu_on.png) ve tepeler (tepeler.png) uzun şeritlerdir;
//  sağa doğru kaydırılarak "yürüyen ordu" etkisi verilir. Arkadaki şerit daha yavaş kayar
//  (uzaktaki nesneler daha yavaş görünür: "paralaks").
// =====================================================================================
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace KurulustanFethe
{
    public class GirisAnimasyonu : MonoBehaviour
    {
        RectTransform kok, kapiSol, kapiSag, gunes, orduArka, orduOn, amblem, tugra, kilicSol, kilicSag, baslikKutu, cagri;
        CanvasGroup sahneGrup, yazi1, yazi2, baslikGrup, cagriGrup, gecGrup, icerikGrup;
        Image beyazParlama;
        Text cagriYazisi;
        Korlar korlar;
        bool atla;
        public bool Oynuyor { get; private set; }

        public static GirisAnimasyonu Olustur(RectTransform ekran)
        {
            var rt = Arayuz.Kutu("GirisAnimasyonu", ekran);
            Arayuz.Doldur(rt);
            var g = rt.gameObject.AddComponent<GirisAnimasyonu>();
            g.kok = rt;
            g.Kur();
            rt.gameObject.SetActive(false);
            return g;
        }

        void Kur()
        {
            // Bütün tıklamaları tutan görünmez arka plan (altta harita hazırlanırken dokunulmasın)
            var tut = kok.gameObject.AddComponent<Image>(); tut.color = new Color(0, 0, 0, 0);

            // ---- Kapılar: başta ekranı kapatan iki koyu panel, sonunda iki yana açılır ----
            kapiSol = Kapi("KapiSol", 0);
            kapiSag = Kapi("KapiSag", 1);

            // İçerik (kapılar açılırken solup kaybolacak her şey)
            var icerik = Arayuz.Kutu("Icerik", kok); Arayuz.Doldur(icerik);
            icerikGrup = Arayuz.Grup(icerik.gameObject);

            // ---- Sahne: gökyüzü, güneş, tepeler, ordular ----
            var sahne = Arayuz.Kutu("Sahne", icerik); Arayuz.Doldur(sahne);
            sahneGrup = Arayuz.Grup(sahne.gameObject);
            var gok = Arayuz.Resim(sahne, GokDokusu(), Color.white, "Gokyuzu"); Arayuz.Doldur(gok.rectTransform);
            var g = Arayuz.Resim(sahne, Varliklar.Parilti, Varliklar.Renk("#ff9a3a"), "Gunes");
            gunes = g.rectTransform;
            gunes.anchorMin = gunes.anchorMax = new Vector2(0.5f, 0.34f);
            var gIc = Arayuz.Resim(gunes, Varliklar.Parilti, Varliklar.Renk("#ffd27a"), "Ic"); Arayuz.Doldur(gIc.rectTransform, 40);

            var tepe = Arayuz.Resim(sahne, Varliklar.Gorsel("tepeler"), Color.white, "Tepeler");
            var trt = tepe.rectTransform;
            trt.anchorMin = Vector2.zero; trt.anchorMax = new Vector2(1, 0.34f); trt.offsetMin = trt.offsetMax = Vector2.zero;

            orduArka = OrduSeridi(sahne, "ordu_arka", 0.15f, 0.18f, new Color(0.45f, 0.3f, 0.25f, 0.95f));
            orduOn = OrduSeridi(sahne, "ordu_on", 0f, 0.30f, Color.white);

            // ---- Korlar ----
            korlar = Korlar.Olustur(icerik, 90, 1);

            // ---- Yazılar ----
            yazi1 = BuyukYazi(icerik, "<size=24><color=#e9c98a>M.S. 1299</color></size>\nSöğüt", 58, 0.70f);
            yazi2 = BuyukYazi(icerik, "Küçük bir uç beyliği…\n<i>büyük bir sefere hazırlanıyor.</i>", 42, 0.74f);

            // ---- Amblem: tuğra ve çarpışan kılıçlar ----
            amblem = Arayuz.Kutu("Amblem", icerik);
            amblem.anchorMin = amblem.anchorMax = new Vector2(0.5f, 0.6f);
            amblem.sizeDelta = Vector2.zero;
            var tg = Arayuz.Resim(amblem, Varliklar.Gorsel("tugra"), new Color(1, 1, 1, 0), "Tugra");
            tugra = tg.rectTransform; tugra.sizeDelta = new Vector2(400, 252);
            kilicSol = BuyukKilic("KilicSol"); kilicSag = BuyukKilic("KilicSag");

            // ---- Başlık ----
            baslikKutu = Arayuz.Kutu("Baslik", icerik);
            baslikKutu.anchorMin = new Vector2(0, 0.39f); baslikKutu.anchorMax = new Vector2(1, 0.39f);
            baslikKutu.sizeDelta = new Vector2(0, 170);
            baslikGrup = Arayuz.Grup(baslikKutu.gameObject);
            var golge = Arayuz.Resim(baslikKutu, Varliklar.YumusakDaire, new Color(0.04f, 0.015f, 0.01f, 0.75f), "Golge");
            Arayuz.Yerlestir(golge.rectTransform, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(1100, 240));
            var b = Arayuz.Yazi(baslikKutu, "KURULUŞTAN FETHE", 92, Varliklar.Renk("#f3d77d"), TextAnchor.MiddleCenter, true);
            Arayuz.Yerlestir(b.rectTransform, new Vector2(0.5f, 0.5f), new Vector2(0, 22), new Vector2(1400, 110));
            b.horizontalOverflow = HorizontalWrapMode.Overflow;
            Arayuz.Golge(b, 5, 1f);
            Arayuz.Kontur(b, Varliklar.Renk("#3a1f05"), 2);
            var alt = Arayuz.Yazi(baslikKutu, "1 2 9 9   –   1 4 5 3", 26, Varliklar.Renk("#e9c98a"), TextAnchor.MiddleCenter);
            Arayuz.Yerlestir(alt.rectTransform, new Vector2(0.5f, 0.5f), new Vector2(0, -50), new Vector2(800, 40));
            Arayuz.Golge(alt, 2, 1f);

            // ---- "SEFER BAŞLIYOR!" ----
            cagriYazisi = Arayuz.Yazi(icerik, "SEFER BAŞLIYOR!", 40, Varliklar.Renk("#fff1c2"), TextAnchor.MiddleCenter, true);
            cagri = cagriYazisi.rectTransform;
            cagri.anchorMin = new Vector2(0, 0.09f); cagri.anchorMax = new Vector2(1, 0.09f); cagri.sizeDelta = new Vector2(0, 60);
            cagriYazisi.horizontalOverflow = HorizontalWrapMode.Overflow;
            Arayuz.Kontur(cagriYazisi, Varliklar.Renk("#c83a0a"), 2);
            Arayuz.Golge(cagriYazisi, 3, 1f);
            cagriGrup = Arayuz.Grup(cagri.gameObject);

            // ---- beyaz parlama ----
            beyazParlama = Arayuz.Renkli(icerik, new Color(1, 1, 1, 0), "Parlama");
            Arayuz.Doldur(beyazParlama.rectTransform);

            // ---- Geç düğmesi ----
            var gec = Arayuz.Dugme(icerik, "Geç ›", DugmeTuru.Duz, () => atla = true, 120, 44, 18);
            gec.Arka.color = new Color(0, 0, 0, 0.45f); gec.Etiket.color = Varliklar.AltinAcik;
            Arayuz.Yerlestir((RectTransform)gec.transform, new Vector2(1, 0), new Vector2(-18, 18), new Vector2(120, 44));
            gecGrup = Arayuz.Grup(gec.gameObject);
        }

        RectTransform Kapi(string ad, float taraf)
        {
            var img = Arayuz.Resim(kok, KapiDokusu(taraf), Color.white, ad);
            var rt = img.rectTransform;
            rt.anchorMin = new Vector2(taraf * 0.495f, 0); rt.anchorMax = new Vector2(0.505f + taraf * 0.495f, 1);
            rt.offsetMin = rt.offsetMax = Vector2.zero;
            // Açılınca görünecek altın kenar çizgisi
            var kenar = Arayuz.Renkli(rt, Varliklar.Altin, "Kenar");
            kenar.rectTransform.anchorMin = new Vector2(1 - taraf, 0); kenar.rectTransform.anchorMax = new Vector2(1 - taraf, 1);
            kenar.rectTransform.sizeDelta = new Vector2(4, 0);
            return rt;
        }

        RectTransform OrduSeridi(RectTransform sahne, string gorsel, float alttan, float yukseklik, Color renk)
        {
            // Şerit, ekran yüksekliğinin belli bir oranı kadar yüksek; genişliği görselin oranından bulunur
            var img = Arayuz.Resim(sahne, Varliklar.Gorsel(gorsel), renk, gorsel);
            var rt = img.rectTransform;
            rt.anchorMin = rt.anchorMax = new Vector2(0, alttan);
            rt.pivot = new Vector2(0, 0);
            img.preserveAspect = true;
            rt.gameObject.AddComponent<OranliYukseklik>().Ayarla(yukseklik, Varliklar.Oran(img.sprite));
            return rt;
        }

        CanvasGroup BuyukYazi(RectTransform ebeveyn, string metin, int boyut, float dikey)
        {
            var t = Arayuz.Yazi(ebeveyn, metin, boyut, Varliklar.AltinAcik, TextAnchor.MiddleCenter, true);
            t.rectTransform.anchorMin = new Vector2(0, dikey); t.rectTransform.anchorMax = new Vector2(1, dikey);
            t.rectTransform.sizeDelta = new Vector2(-40, 180);
            Arayuz.Golge(t, 3, 1f);
            var g = Arayuz.Grup(t.gameObject); g.alpha = 0;
            return g;
        }

        RectTransform BuyukKilic(string ad)
        {
            var img = Arayuz.Resim(amblem, Varliklar.Gorsel("kilic"), Color.white, ad);
            var rt = img.rectTransform;
            rt.pivot = new Vector2(0.5f, 0.45f);
            rt.sizeDelta = new Vector2(70, 330);
            Arayuz.Golge(img, 6, 0.9f);
            return rt;
        }

        static Sprite GokDokusu()
        {
            // Dikey renk geçişi: üstte gece karası, ortada kızıl ufuk, altta koyu toprak
            var duraklar = new[] { 0f, 0.38f, 0.62f, 0.74f, 0.86f, 1f };
            var renkler = new[] { "#050202", "#1a0704", "#5a1607", "#b8430f", "#3a0f05", "#0d0603" };
            var tex = new Texture2D(1, 256, TextureFormat.RGBA32, false);
            tex.wrapMode = TextureWrapMode.Clamp;
            for (int y = 0; y < 256; y++)
            {
                float t = 1 - y / 255f; // doku y=0 alttadır; CSS'teki "yukarıdan aşağı" sıraya çeviriyoruz
                int i = 1; while (i < duraklar.Length - 1 && t > duraklar[i]) i++;
                float u = Mathf.InverseLerp(duraklar[i - 1], duraklar[i], t);
                tex.SetPixel(0, y, Color.Lerp(Varliklar.Renk(renkler[i - 1]), Varliklar.Renk(renkler[i]), u));
            }
            tex.Apply();
            return Sprite.Create(tex, new Rect(0, 0, 1, 256), new Vector2(0.5f, 0.5f));
        }

        static Sprite KapiDokusu(float taraf)
        {
            // Ortaya (kapıların birleştiği yere) doğru hafif aydınlanan koyu kahve
            var tex = new Texture2D(64, 1, TextureFormat.RGBA32, false);
            tex.wrapMode = TextureWrapMode.Clamp;
            for (int x = 0; x < 64; x++)
            {
                float d = taraf < 0.5f ? x / 63f : 1 - x / 63f;
                tex.SetPixel(x, 0, Color.Lerp(Varliklar.Renk("#070302"), Varliklar.Renk("#1d0d05"), d * d));
            }
            tex.Apply();
            return Sprite.Create(tex, new Rect(0, 0, 64, 1), new Vector2(0.5f, 0.5f));
        }

        // =============================================================== OYNAT
        /// <summary>Animasyonu baştan sona oynatır (coroutine). atlanırsa erken biter.
        /// haritaYaklas: kapılar açılırken altta haritanın yaklaşma efekti için çağrılır.</summary>
        public IEnumerator Oynat(System.Action haritaYaklas)
        {
            Oynuyor = true; atla = false;
            gameObject.SetActive(true);
            transform.SetAsLastSibling();
            Hazirla();
            korlar.Baslat();
            float t0 = Time.unscaledTime;
            var yapildi = new bool[10];

            while (!atla)
            {
                float t = Time.unscaledTime - t0;
                if (Girdi.Basildi(Tus.Esc) || Girdi.Basildi(Tus.Enter)) atla = true;
                if (Gec(t, 0.05f, yapildi, 0)) { SesYoneticisi.Cal("wind"); Animasyon.Baslat(Animasyon.Gecis(1.6f, u => sahneGrup.alpha = u)); }
                if (Gec(t, 0.5f, yapildi, 1)) Belir(yazi1, true);
                if (Gec(t, 1.7f, yapildi, 2)) SesYoneticisi.Cal("boom");
                if (Gec(t, 2.2f, yapildi, 3)) { Belir(yazi1, false); Belir(yazi2, true); SesYoneticisi.Cal("mehter"); }
                if (Gec(t, 4.3f, yapildi, 4)) SesYoneticisi.Cal("horn");
                if (Gec(t, 5.3f, yapildi, 5)) Belir(yazi2, false);
                if (Gec(t, 5.7f, yapildi, 6)) { SesYoneticisi.Cal("whoosh"); Animasyon.Baslat(KiliclarGelir()); }
                if (Gec(t, 6.15f, yapildi, 7)) Carpisma();
                if (Gec(t, 6.9f, yapildi, 8)) { SesYoneticisi.Cal("boom"); Animasyon.Baslat(BaslikIner()); }
                if (Gec(t, 8.3f, yapildi, 9)) { SesYoneticisi.Cal("horn"); SesYoneticisi.Cal("drum"); Animasyon.Baslat(Cagri()); }

                // Sürekli hareketler: güneş yükselir, ordular yürür
                float ekranY = kok.rect.height;
                gunes.sizeDelta = Vector2.one * ekranY * 0.5f;
                gunes.anchoredPosition = new Vector2(0, -ekranY * 0.14f * (1 - Animasyon.YumusakCikis(Mathf.Clamp01(t / 6f))));
                if (t >= 2.2f)
                {
                    OrduKaydir(orduArka, (t - 2.2f) / 9f, t);
                    OrduKaydir(orduOn, (t - 2.2f) / 7f, t + 0.3f);
                }
                if (t >= 9.7f) break;
                yield return null;
            }

            // ---- Kapılar açılır ----
            if (!atla) SesYoneticisi.Cal("whoosh");
            if (haritaYaklas != null) haritaYaklas();
            float sure = atla ? 0.5f : 1.3f;
            Animasyon.Baslat(Animasyon.Gecis(0.35f, u => icerikGrup.alpha = 1 - u));
            yield return Animasyon.Gecis(sure, u =>
            {
                float e = Animasyon.YumusakGirisCikis(u);
                kapiSol.anchoredPosition = new Vector2(-kok.rect.width * 0.52f * e, 0);
                kapiSag.anchoredPosition = new Vector2(kok.rect.width * 0.52f * e, 0);
            });
            korlar.Durdur();
            gameObject.SetActive(false);
            Oynuyor = false;
        }

        /// <summary>Animasyon dışarıdan (ör. menüye dönülünce) kesilirse temizlik.</summary>
        public void Kes()
        {
            korlar.Durdur();
            gameObject.SetActive(false);
            Oynuyor = false;
        }

        // t zamanı "an"ı geçtiyse ve bu adım daha önce yapılmadıysa true döner (her adım bir kez çalışır)
        static bool Gec(float t, float an, bool[] yapildi, int i)
        {
            if (yapildi[i] || t < an) return false;
            yapildi[i] = true;
            return true;
        }

        void Hazirla()
        {
            icerikGrup.alpha = 1;
            sahneGrup.alpha = 0;
            yazi1.alpha = yazi2.alpha = 0;
            baslikGrup.alpha = 0; cagriGrup.alpha = 0; gecGrup.alpha = 1;
            kapiSol.anchoredPosition = kapiSag.anchoredPosition = Vector2.zero;
            tugra.GetComponent<Image>().color = new Color(1, 1, 1, 0);
            kilicSol.gameObject.SetActive(false); kilicSag.gameObject.SetActive(false);
            beyazParlama.color = new Color(1, 1, 1, 0);
            OrduKaydir(orduArka, 0, 0); OrduKaydir(orduOn, 0, 0);
        }

        void OrduKaydir(RectTransform rt, float oran, float zaman)
        {
            // CSS: translateX(-62%) → translateX(-8%). Askerler hafifçe aşağı yukarı sallanır.
            float gen = rt.rect.width;
            float x = Mathf.Lerp(-0.62f, -0.08f, Mathf.Clamp01(oran)) * gen;
            rt.anchoredPosition = new Vector2(x, Mathf.Abs(Mathf.Sin(zaman * Mathf.PI / 0.6f)) * 3);
        }

        void Belir(CanvasGroup g, bool acik)
        {
            var rt = (RectTransform)g.transform;
            Animasyon.Baslat(Animasyon.Gecis(0.9f, u =>
            {
                g.alpha = acik ? u : 1 - u;
                rt.anchoredPosition = new Vector2(0, acik ? -20 * (1 - u) : 20 * u);
            }, Animasyon.YumusakCikis));
        }

        IEnumerator KiliclarGelir()
        {
            float y = kok.rect.height;
            kilicSol.sizeDelta = kilicSag.sizeDelta = new Vector2(y * 0.46f * 70 / 330, y * 0.46f);
            kilicSol.gameObject.SetActive(true); kilicSag.gameObject.SetActive(true);
            kilicSag.localScale = new Vector3(-1, 1, 1);
            float w = kok.rect.width;
            // Kılıçlar ekranın iki yanından dönerek ortada çaprazlanır (hızlanarak gelir)
            yield return Animasyon.Gecis(0.45f, u =>
            {
                float e = Animasyon.YumusakGiris(u);
                kilicSol.anchoredPosition = new Vector2(-w * 0.8f * (1 - e), 0);
                kilicSag.anchoredPosition = new Vector2(w * 0.8f * (1 - e), 0);
                kilicSol.localRotation = Quaternion.Euler(0, 0, Mathf.Lerp(120, 38, e));
                kilicSag.localRotation = Quaternion.Euler(0, 0, -Mathf.Lerp(120, 38, e));
            });
        }

        void Carpisma()
        {
            SesYoneticisi.Cal("clash"); SesYoneticisi.Cal("boom");
            korlar.Patla(0.5f, 0.42f, 90);
            var tImg = tugra.GetComponent<Image>();
            tugra.sizeDelta = new Vector2(kok.rect.height * 0.56f, kok.rect.height * 0.56f * 327 / 520);
            Animasyon.Baslat(Animasyon.Gecis(0.7f, u =>
            {
                beyazParlama.color = new Color(1, 1, 1, u < 0.08f ? u / 0.08f * 0.9f : 0.9f * (1 - (u - 0.08f) / 0.92f));
                tImg.color = new Color(1, 1, 1, 0.9f * u);
                tugra.localScale = Vector3.one * Mathf.Lerp(0.6f, 1, Animasyon.YumusakCikis(u));
            }));
            Animasyon.Baslat(Sars());
        }

        IEnumerator Sars()
        {
            var bas = amblem.anchoredPosition;
            yield return Animasyon.Gecis(0.5f, u =>
            {
                float g = 9 * Mathf.Sin(u * Mathf.PI);
                amblem.anchoredPosition = bas + new Vector2(Random.Range(-g, g), Random.Range(-g, g) * 0.35f);
            });
            amblem.anchoredPosition = bas;
        }

        IEnumerator BaslikIner()
        {
            // Başlık büyükten küçülerek "çarpar"
            yield return Animasyon.Gecis(0.38f, u =>
            {
                baslikGrup.alpha = Mathf.Clamp01(u * 2.5f);
                baslikKutu.localScale = Vector3.one * Mathf.Lerp(2.6f, 1, Animasyon.YumusakGiris(u));
            });
            Animasyon.Baslat(Sars());
        }

        IEnumerator Cagri()
        {
            // Harfler arası boşluk daralarak belirir, sonra nabız gibi parlar
            yield return Animasyon.Gecis(1.4f, u =>
            {
                cagriGrup.alpha = u;
                cagriYazisi.text = Seyrek("SEFER BAŞLIYOR!", Mathf.RoundToInt(Mathf.Lerp(4, 1, Animasyon.YumusakCikis(u))));
            });
            while (Oynuyor)
            {
                float p = 0.5f + 0.5f * Mathf.Sin(Time.unscaledTime * Mathf.PI * 2);
                cagri.localScale = Vector3.one * (1 + 0.04f * p);
                yield return null;
            }
        }

        static string Seyrek(string s, int bosluk)
        {
            var b = new System.Text.StringBuilder();
            for (int i = 0; i < s.Length; i++) { b.Append(s[i]); if (i < s.Length - 1) b.Append(' ', bosluk); }
            return b.ToString();
        }
    }

    /// <summary>Bir görseli ebeveyn yüksekliğinin belli oranında tutar, genişliğini görselin oranından hesaplar.</summary>
    public class OranliYukseklik : MonoBehaviour
    {
        float oran, enBoy;
        public void Ayarla(float yukseklikOrani, float genislikBolYukseklik) { oran = yukseklikOrani; enBoy = genislikBolYukseklik; }
        void LateUpdate()
        {
            var p = transform.parent as RectTransform;
            if (p == null) return;
            float h = p.rect.height * oran;
            ((RectTransform)transform).sizeDelta = new Vector2(h * enBoy, h);
        }
    }
}
