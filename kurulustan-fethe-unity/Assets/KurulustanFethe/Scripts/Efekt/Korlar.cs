// =====================================================================================
//  Korlar.cs
//  ---------------------------------------------------------------------------------
//  Ekranın altından yukarı doğru süzülen KOR / KIVILCIM parçacıkları.
//  Ana menünün arkasında ve giriş animasyonunda kullanılır.
//
//  Her kor:
//    * ekranın altında rastgele bir yerde doğar,
//    * yukarı doğru yavaşça yükselirken sağa-sola hafifçe salınır (sinüs dalgası),
//    * önce belirir, sonra söner; ömrü bitince yeniden doğar.
//  Patla() fonksiyonu ayrıca bir noktadan her yöne kıvılcım saçar (kılıçlar çarpışınca).
// =====================================================================================
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace KurulustanFethe
{
    public class Korlar : MonoBehaviour
    {
        class Kor { public Vector2 p, v; public float r, omur, enFazla, faz; public Image img; }
        class Kivilcim { public Vector2 p, v; public float omur, azalma, boyut; public Image img; }

        readonly List<Kor> korlar = new List<Kor>();
        readonly List<Kivilcim> kivilcimlar = new List<Kivilcim>();
        RectTransform alan;
        int sayi = 70;
        float hiz = 1;
        bool calisiyor;
        float birikim;

        static readonly Color[] KIVILCIM_RENK = { Varliklar.Renk("#fff6c8"), Varliklar.Renk("#ffd34d"), Varliklar.Renk("#ffae2b"), Color.white };

        /// <summary>Verilen kutunun tamamını kaplayan kor katmanı oluşturur.</summary>
        public static Korlar Olustur(Transform ebeveyn, int sayi, float hiz)
        {
            var rt = Arayuz.Kutu("Korlar", ebeveyn);
            Arayuz.Doldur(rt);
            var k = rt.gameObject.AddComponent<Korlar>();
            k.alan = rt; k.sayi = sayi; k.hiz = hiz;
            return k;
        }

        public void Baslat()
        {
            if (calisiyor) return;
            calisiyor = true;
            gameObject.SetActive(true);
            Temizle();
            // İlk açılışta korların çoğu ekranın her yerine dağılmış olsun (boş ekran görünmesin)
            for (int i = 0; i < sayi; i++) korlar.Add(Dogur(i < sayi * 0.8f));
        }

        public void Durdur()
        {
            calisiyor = false;
            Temizle();
            gameObject.SetActive(false);
        }

        void Temizle()
        {
            foreach (var k in korlar) if (k.img != null) Destroy(k.img.gameObject);
            foreach (var k in kivilcimlar) if (k.img != null) Destroy(k.img.gameObject);
            korlar.Clear(); kivilcimlar.Clear();
        }

        Kor Dogur(bool ilk, Kor eski = null)
        {
            var r = alan.rect;
            var k = eski ?? new Kor();
            // Not: burada koordinatlar alanın sol-alt köşesine göre, y YUKARI artar
            k.p = new Vector2(Random.value * r.width, ilk ? Random.value * r.height : -10);
            k.v = new Vector2((Random.value - 0.5f) * 0.4f, (0.4f + Random.value * 1.3f) * hiz);
            k.r = 0.8f + Random.value * 2.2f;
            k.omur = 0; k.enFazla = 200 + Random.value * 260; k.faz = Random.value * 6.28f;
            if (k.img == null)
            {
                k.img = Arayuz.Resim(alan, Varliklar.Parilti, Color.white, "Kor");
                k.img.rectTransform.anchorMin = k.img.rectTransform.anchorMax = Vector2.zero;
            }
            k.img.rectTransform.sizeDelta = Vector2.one * k.r * 7;
            return k;
        }

        /// <summary>fx, fy: alanın oranı (0..1, fy=0 üst). n: kıvılcım sayısı.</summary>
        public void Patla(float fx, float fy, int n)
        {
            var r = alan.rect;
            for (int i = 0; i < n; i++)
            {
                float a = Random.value * 6.283f, v = 2 + Random.value * 9;
                var img = Arayuz.Resim(alan, Varliklar.Parilti, KIVILCIM_RENK[Random.Range(0, 4)], "Kivilcim");
                img.rectTransform.anchorMin = img.rectTransform.anchorMax = Vector2.zero;
                kivilcimlar.Add(new Kivilcim
                {
                    p = new Vector2(fx * r.width, (1 - fy) * r.height),
                    v = new Vector2(Mathf.Cos(a) * v, Mathf.Sin(a) * v + 2),
                    omur = 1, azalma = 0.012f + Random.value * 0.02f, boyut = 1.5f + Random.value * 2.5f, img = img
                });
            }
        }

        void Update()
        {
            if (!calisiyor) return;
            // Sabit 60 adım/saniye: hız değerleri web sürümündeki "kare başına piksel" ile aynı kalsın
            birikim += Time.unscaledDeltaTime;
            int n = 0;
            while (birikim >= 1f / 60 && n < 4) { birikim -= 1f / 60; n++; Adim(); }
            if (n == 4) birikim = 0;
        }

        void Adim()
        {
            var alanR = alan.rect;
            for (int i = 0; i < korlar.Count; i++)
            {
                var k = korlar[i];
                k.omur++; k.faz += 0.05f;
                k.p += new Vector2(k.v.x + Mathf.Sin(k.faz) * 0.35f, k.v.y);
                // Saydamlık: doğunca belirir, ömrünün sonunda söner, bir de hızlıca titrer
                float a = Mathf.Min(1, k.omur / 30) * Mathf.Max(0, 1 - k.omur / k.enFazla) * (0.55f + 0.45f * Mathf.Sin(k.faz * 3));
                if (k.p.y > alanR.height + 10 || k.omur > k.enFazla) { Dogur(false, k); continue; }
                k.img.rectTransform.anchoredPosition = k.p;
                k.img.color = new Color(1f, 0.75f + 0.15f * Mathf.Sin(k.faz), 0.35f, a);
            }
            for (int i = kivilcimlar.Count - 1; i >= 0; i--)
            {
                var q = kivilcimlar[i];
                q.p += q.v; q.v.y -= 0.25f; q.v.x *= 0.97f; q.omur -= q.azalma;
                if (q.omur <= 0) { Destroy(q.img.gameObject); kivilcimlar.RemoveAt(i); continue; }
                var rt = q.img.rectTransform;
                rt.anchoredPosition = q.p - q.v * 1.2f;
                rt.sizeDelta = new Vector2(q.v.magnitude * 2.5f + q.boyut * 2, q.boyut * 2.4f);
                rt.localRotation = Quaternion.Euler(0, 0, Mathf.Atan2(q.v.y, q.v.x) * Mathf.Rad2Deg);
                var c = q.img.color; c.a = q.omur; q.img.color = c;
            }
        }
    }
}
