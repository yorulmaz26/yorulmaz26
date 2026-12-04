// =====================================================================================
//  Ekran.cs
//  ---------------------------------------------------------------------------------
//  Bütün menü ekranlarının (Ana Menü, Ayarlar, Ansiklopedi, Zafer ...) ortak temeli.
//
//  "abstract class" (soyut sınıf): kendi başına kullanılmaz; diğer ekranlar ondan TÜRER
//  ("class AyarlarEkrani : Ekran"). Böylece her ekranda tekrar yazılacak işler bir kez
//  burada yazılır:
//     * Kur()        : ekranın nesnelerini oluşturur (bir kez)
//     * Ac()         : ekran her gösterildiğinde içeriği tazeler
//     * KartKur()    : ortada parşömen kart + başlık + kaydırılabilir gövde + alt düğme satırı
//     * TabloSatiri(): tablo görünümlü yan yana yazılar
//
//  Ekranlar arası geçişi OyunYoneticisi.EkranGoster("ayarlar") yapar.
// =====================================================================================
using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace KurulustanFethe
{
    public abstract class Ekran : MonoBehaviour
    {
        protected OyunYoneticisi oyun;
        protected RectTransform kok;
        public abstract string Ad { get; }

        /// <summary>Ekran nesnesini oluşturur. T: ekranın sınıfı (ör. AyarlarEkrani).</summary>
        public static T Olustur<T>(RectTransform ebeveyn, OyunYoneticisi oyun) where T : Ekran
        {
            var rt = Arayuz.Kutu(typeof(T).Name, ebeveyn);
            Arayuz.Doldur(rt);
            var e = rt.gameObject.AddComponent<T>();
            e.oyun = oyun; e.kok = rt;
            e.Kur();
            rt.gameObject.SetActive(false);
            return e;
        }

        protected abstract void Kur();
        /// <summary>Ekran açılırken çağrılır (listeleri yenilemek vb. için).</summary>
        public virtual void Ac() { }
        /// <summary>Esc / Android geri tuşu. true dönerse ekran olayı kendisi işledi.</summary>
        public virtual bool Geri() { oyun.EkranGoster("menu"); return true; }

        // =============================================================== ORTAK PARÇALAR
        /// <summary>Tam ekran arka plan resmi (menü, zafer, yenilgi) ya da koyu perde.</summary>
        protected Image ArkaPlan(string gorsel)
        {
            Image img;
            if (gorsel != null)
            {
                img = Arayuz.Resim(kok, Varliklar.Gorsel(gorsel), Color.white, "ArkaPlan");
                img.gameObject.AddComponent<KaplaOrani>(); // ekranı oranı bozmadan kaplasın
            }
            else
            {
                img = Arayuz.Renkli(kok, new Color(0.06f, 0.035f, 0.015f, 0.82f), "ArkaPlan");
                Arayuz.Doldur(img.rectTransform);
            }
            img.raycastTarget = true; // arkadaki haritaya tıklanmasın
            return img;
        }

        /// <summary>Ortada parşömen kart: başlık, kaydırılabilir gövde ve alt düğme satırı.
        /// govde: içeriğin ekleneceği yer (alt alta dizilir). altSatir: düğmelerin ekleneceği yer.</summary>
        protected Text KartKur(string baslik, out RectTransform govde, out RectTransform altSatir, float enFazlaGenislik = 960)
        {
            var kart = Arayuz.Resim(kok, Varliklar.Gorsel("parsomen"), Color.white, "Kart");
            var krt = kart.rectTransform;
            krt.anchorMin = new Vector2(0.5f, 0); krt.anchorMax = new Vector2(0.5f, 1);
            krt.pivot = new Vector2(0.5f, 0.5f);
            krt.offsetMin = new Vector2(0, 16); krt.offsetMax = new Vector2(0, -16);
            kart.gameObject.AddComponent<SinirliGenislik>().Ayarla(enFazlaGenislik, 0.94f);
            Arayuz.Kontur(kart, new Color(0.36f, 0.21f, 0.09f, 0.85f), 3);
            Arayuz.Golge(kart, 10, 0.55f);
            kart.raycastTarget = true;

            var b = Arayuz.Yazi(krt, baslik, 34, Varliklar.Bordo, TextAnchor.MiddleCenter, true, false, "Baslik");
            var brt = b.rectTransform;
            brt.anchorMin = new Vector2(0, 1); brt.anchorMax = new Vector2(1, 1); brt.pivot = new Vector2(0.5f, 1);
            brt.sizeDelta = new Vector2(-40, 56); brt.anchoredPosition = new Vector2(0, -12);
            var cizgi = Arayuz.Renkli(krt, new Color(0.62f, 0.11f, 0.11f, 0.4f), "Cizgi");
            var crt = cizgi.rectTransform;
            crt.anchorMin = new Vector2(0, 1); crt.anchorMax = new Vector2(1, 1); crt.pivot = new Vector2(0.5f, 1);
            crt.sizeDelta = new Vector2(-80, 2); crt.anchoredPosition = new Vector2(0, -70);

            altSatir = Arayuz.Kutu("AltSatir", krt);
            altSatir.anchorMin = new Vector2(0, 0); altSatir.anchorMax = new Vector2(1, 0); altSatir.pivot = new Vector2(0.5f, 0);
            altSatir.sizeDelta = new Vector2(-40, 78); altSatir.anchoredPosition = new Vector2(0, 12);
            Arayuz.YatayDuzen(altSatir.gameObject, 14);

            var sr = Arayuz.Kaydirma(krt, out govde, 10);
            var srt = (RectTransform)sr.transform;
            srt.anchorMin = Vector2.zero; srt.anchorMax = Vector2.one;
            srt.offsetMin = new Vector2(28, 96); srt.offsetMax = new Vector2(-20, -80);
            return b;
        }

        /// <summary>Gövdeye paragraf ekler.</summary>
        protected Text Paragraf(RectTransform govde, string metin, int boyut = 20, TextAnchor hiza = TextAnchor.UpperLeft, bool kalin = false, bool italik = false, Color? renk = null)
        {
            return Arayuz.Yazi(govde, metin, boyut, renk ?? Varliklar.Murekkep, hiza, kalin, italik);
        }

        /// <summary>Tablo satırı: hücreler yan yana, genislikler oranı belirler (esneme payı).</summary>
        protected RectTransform TabloSatiri(RectTransform govde, string[] hucreler, float[] oranlar, bool baslik = false, Color? zemin = null, int boyut = 18)
        {
            var satir = Arayuz.Kutu("Satir", govde);
            var h = Arayuz.YatayDuzen(satir.gameObject, 8, TextAnchor.MiddleLeft);
            h.childForceExpandWidth = false;
            h.padding = new RectOffset(8, 8, 5, 5);
            if (baslik || zemin.HasValue)
            {
                var z = satir.gameObject.AddComponent<Image>();
                z.color = zemin ?? new Color(0.36f, 0.21f, 0.09f, 0.18f);
                z.raycastTarget = false;
            }
            for (int i = 0; i < hucreler.Length; i++)
            {
                var t = Arayuz.Yazi(satir, hucreler[i] ?? "", boyut, baslik ? Varliklar.Bordo : Varliklar.Murekkep, TextAnchor.MiddleLeft, baslik);
                var le = Arayuz.Boyut(t.gameObject);
                le.flexibleWidth = oranlar[i];
                le.preferredWidth = 1; le.minWidth = 0; // genişliği yalnızca esneme oranı belirlesin
            }
            return satir;
        }

        /// <summary>Gövde içinde ortalanmış bir düğme satırı.</summary>
        protected RectTransform DugmeSatiri(RectTransform ebeveyn, float aralik = 12)
        {
            var s = Arayuz.Kutu("DugmeSatiri", ebeveyn);
            Arayuz.YatayDuzen(s.gameObject, aralik);
            return s;
        }

        /// <summary>Rozet rozetçiği: madalyon + ad (+ açıklama).</summary>
        protected RectTransform RozetKarti(RectTransform ebeveyn, RozetTanimi r, bool kazanildi, bool aciklamali)
        {
            var kart = Arayuz.Kutu("Rozet_" + r.id, ebeveyn);
            Arayuz.YatayDuzen(kart.gameObject, 10, TextAnchor.MiddleLeft);
            var m = Arayuz.Resim(kart, Varliklar.Gorsel(kazanildi ? "madalyon_yesil" : "madalyon_kirmizi"), kazanildi ? Color.white : new Color(1, 1, 1, 0.35f), "Madalyon");
            Arayuz.Boyut(m.gameObject, 46, 46);
            // Rozetin baş harfi madalyonun üstüne (yazı tiplerinde sembol olmayabileceği için harf kullanılır)
            var harf = Arayuz.Yazi(m.transform, r.name.Substring(0, 1), 22, Varliklar.ButonYazisi, TextAnchor.MiddleCenter, true);
            Arayuz.Doldur(harf.rectTransform); Arayuz.Golge(harf, 2, 0.8f);
            string metin = "<b>" + r.name + "</b>" + (aciklamali ? "\n<size=" + Mathf.RoundToInt(15 * Arayuz.YaziCarpani) + "><i>" + r.desc + "</i></size>" : "");
            var t = Arayuz.Yazi(kart, metin, 18, kazanildi ? Varliklar.Murekkep : new Color(0.36f, 0.24f, 0.12f, 0.55f), TextAnchor.MiddleLeft);
            Arayuz.Boyut(t.gameObject, -1, -1, 1);
            return kart;
        }

        /// <summary>Yeni kazanılan rozetleri bir satırda gösterir (yoksa gizler).</summary>
        protected void YeniRozetler(RectTransform kutu, List<string> ids)
        {
            Arayuz.Temizle(kutu);
            kutu.gameObject.SetActive(ids != null && ids.Count > 0);
            if (ids == null || ids.Count == 0) return;
            var bas = Arayuz.Yazi(kutu, ids.Count > 1 ? "Yeni rozetler:" : "Yeni rozet:", 18, Varliklar.Bordo, TextAnchor.MiddleCenter, true);
            foreach (var id in ids) { var r = Depo.RozetBul(id); if (r != null) RozetKarti(kutu, r, true, false); }
        }

        /// <summary>Süreyi "4 dk 05 sn" biçiminde yazar.</summary>
        public static string SureYaz(float saniye)
        {
            int s = Mathf.RoundToInt(saniye), d = s / 60;
            return d + " dk " + (s % 60).ToString("00") + " sn";
        }
    }

    // =================================================================================
    //  Küçük yerleşim yardımcıları
    // =================================================================================

    /// <summary>Genişliği ekranın bir oranı kadar, ama en fazla belli bir değer olan kutu.</summary>
    public class SinirliGenislik : MonoBehaviour
    {
        float enFazla, oran;
        public void Ayarla(float enFazlaGenislik, float ekranOrani) { enFazla = enFazlaGenislik; oran = ekranOrani; }
        void LateUpdate()
        {
            var p = transform.parent as RectTransform; if (p == null) return;
            var rt = (RectTransform)transform;
            rt.sizeDelta = new Vector2(Mathf.Min(enFazla, p.rect.width * oran), rt.sizeDelta.y);
        }
    }

    /// <summary>Görseli, ebeveynini oranı bozulmadan tamamen kaplayacak kadar büyütür (CSS "cover").</summary>
    public class KaplaOrani : MonoBehaviour
    {
        void LateUpdate()
        {
            var p = transform.parent as RectTransform; var img = GetComponent<Image>();
            if (p == null || img == null || img.sprite == null) return;
            float oran = Varliklar.Oran(img.sprite);
            float w = p.rect.width, h = p.rect.height;
            var rt = (RectTransform)transform;
            rt.anchorMin = rt.anchorMax = new Vector2(0.5f, 0.5f);
            rt.sizeDelta = w / h > oran ? new Vector2(w, w / oran) : new Vector2(h * oran, h);
        }
    }

    // =================================================================================
    //  Onay penceresi ve kısa bildirim
    // =================================================================================
    public static class Pencere
    {
        static RectTransform kok;
        public static void Kur(RectTransform ekran) { kok = ekran; }

        /// <summary>"Evet / Vazgeç" soran pencere. evet seçilirse eylem çalışır.</summary>
        public static void Onay(string soru, string evetYazisi, Action evet)
        {
            var perde = Arayuz.Renkli(kok, new Color(0, 0, 0, 0.6f), "OnayPenceresi");
            Arayuz.Doldur(perde.rectTransform);
            perde.raycastTarget = true;
            var kart = Arayuz.Resim(perde.transform, Varliklar.Gorsel("parsomen"), Color.white, "Kart");
            Arayuz.Yerlestir(kart.rectTransform, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(560, 0));
            Arayuz.Kontur(kart, new Color(0.36f, 0.21f, 0.09f, 0.85f), 3);
            Arayuz.DikeyDuzen(kart.gameObject, 18, new RectOffset(32, 32, 28, 24));
            Arayuz.IcerigeSigdir(kart.gameObject);
            Arayuz.Yazi(kart.transform, soru, 22, Varliklar.Murekkep, TextAnchor.MiddleCenter);
            var satir = Arayuz.Kutu("Dugmeler", kart.transform);
            Arayuz.YatayDuzen(satir.gameObject, 16);
            var go = perde.gameObject;
            Arayuz.Dugme(satir, evetYazisi, DugmeTuru.Kirmizi, () => { UnityEngine.Object.Destroy(go); evet(); }, 200, 64, 20);
            Arayuz.Dugme(satir, "Vazgeç", DugmeTuru.Yesil, () => UnityEngine.Object.Destroy(go), 200, 64, 20);
        }

        /// <summary>Ekranın altında birkaç saniye görünen kısa mesaj.</summary>
        public static void Bildir(string mesaj, float saniye = 4)
        {
            var kutu = Arayuz.Renkli(kok, new Color(0.13f, 0.08f, 0.04f, 0.94f), "Bildirim");
            Arayuz.Kontur(kutu, Varliklar.Altin, 2);
            var y = Arayuz.Yazi(kutu.transform, mesaj, 19, Varliklar.Parsomen, TextAnchor.MiddleCenter);
            Arayuz.Doldur(y.rectTransform, 12);
            float gen = Mathf.Min(900, kok.rect.width - 40);
            y.rectTransform.sizeDelta = Vector2.zero;
            float yuk = Mathf.Max(56, y.cachedTextGenerator.GetPreferredHeight(mesaj, y.GetGenerationSettings(new Vector2(gen - 24, 0))) / y.pixelsPerUnit + 28);
            Arayuz.Yerlestir(kutu.rectTransform, new Vector2(0.5f, 0), new Vector2(0, 90), new Vector2(gen, yuk));
            var g = Arayuz.Grup(kutu.gameObject);
            Animasyon.Baslat(Animasyon.Gecis(saniye, t => { if (g != null) g.alpha = t < 0.08f ? t / 0.08f : t > 0.85f ? (1 - t) / 0.15f : 1; }));
            UnityEngine.Object.Destroy(kutu.gameObject, saniye + 0.05f);
        }

        /// <summary>Açık bir onay penceresi varsa kapatır (geri tuşu için).</summary>
        public static bool AcikPencereyiKapat()
        {
            var p = kok != null ? kok.Find("OnayPenceresi") : null;
            if (p == null) return false;
            UnityEngine.Object.Destroy(p.gameObject);
            return true;
        }
    }
}
