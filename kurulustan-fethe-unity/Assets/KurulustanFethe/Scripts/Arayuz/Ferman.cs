// =====================================================================================
//  Ferman.cs
//  ---------------------------------------------------------------------------------
//  Soruların sorulduğu parşömen penceresi. Rulo gibi yukarıdan aşağı açılır, kapanırken sarılır.
//
//  DÖRT SORU TÜRÜ
//    "choice" : şıklı soru (Kolay mod). 4 şık; tıklanır ya da 1-4 tuşuna basılır.
//    "text"   : yazılı soru (Zor mod). Cevap yazılır; "Şıkları göster" ile şıklar açılabilir
//               ama o zaman puanın yarısı alınır (ipucu).
//    "order"  : sıralama sorusu. Olaylar eskiden yeniye doğru sırayla tıklanır.
//    "map"    : harita sorusu. "Haritada İşaretle" düğmesine basılınca ferman kenara çekilir
//               ve öğrenci haritada doğru yere dokunur.
//
//  OYUN YÖNETİCİSİ İLE KONUŞMA (coroutine)
//      yield return ferman.Ac("FERMAN – 1326 Bursa");
//      ferman.SoruKoy(...);
//      yield return ferman.Sor();          // öğrenci cevaplayana kadar bekler
//      string cevap = ferman.Cevap;        // sonuç burada
//      ferman.SonucGoster(true, "...");
//      yield return ferman.Eylem("Fethet");  // düğmeye basılana kadar bekler
//      yield return ferman.Kapat();
// =====================================================================================
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace KurulustanFethe
{
    public class Ferman : MonoBehaviour
    {
        static readonly string[] HARFLER = { "A", "B", "C", "D", "E" };

        RectTransform pano, govde, icerik;
        CanvasGroup grup;
        Text baslik, soruNo, soruMetni;
        Image tugra;
        Dugme sesDugmesi, cevaplaDugmesi, ipucuDugmesi, haritaDugmesi, siraSifirla;
        InputField giris;
        RectTransform girisSatiri, siklarKutusu, siraKutusu, siraListesi, geriBildirim, eylemKutusu, muhurSatiri;
        Image damga; Text damgaYazisi, gbYazisi; Image gbArka;
        ScrollRect kaydirma;

        float acilma;            // 0 kapalı, 1 tam açık (gövde yüksekliğinin oranı)
        bool acik;
        string mod = "text";
        List<string> siklar;     // ekrandaki şıklar (karışık sırada)
        readonly List<Dugme> sikDugmeleri = new List<Dugme>();
        readonly List<int> siraSecimi = new List<int>();
        readonly List<Dugme> siraDugmeleri = new List<Dugme>();
        readonly List<Image> muhurler = new List<Image>();

        // ---- Sor() bittiğinde dolan sonuçlar ----
        bool bekliyor;
        public string Cevap { get; private set; }               // yazılan ya da seçilen metin
        public List<string> SiraCevabi { get; private set; }    // sıralama sorusunda seçilen sıra
        public bool HaritaIstendi { get; private set; }         // "Haritada İşaretle"ye basıldı
        public bool Atlandi { get; private set; }               // geliştirici modunda N tuşu
        public bool IpucuKullanildi { get; private set; }
        public bool SonCevapSiktan { get; private set; }
        public bool SoruBekliyor { get { return bekliyor; } }
        public bool Acik { get { return acik; } }

        // =============================================================== KURULUM
        public static Ferman Olustur(RectTransform ekran)
        {
            var kok = Arayuz.Kutu("Ferman", ekran);
            Arayuz.Doldur(kok);
            var f = kok.gameObject.AddComponent<Ferman>();
            f.Kur(kok);
            return f;
        }

        void Kur(RectTransform kok)
        {
            grup = Arayuz.Grup(kok.gameObject);

            // Pano: ekranın ortasında, rulolar + gövde
            pano = Arayuz.Kutu("Pano", kok);
            pano.anchorMin = pano.anchorMax = new Vector2(0.5f, 0.5f);
            pano.pivot = new Vector2(0.5f, 0.5f);

            var ustRulo = Arayuz.Resim(pano, Varliklar.Gorsel("rulo"), Color.white, "UstRulo");
            ustRulo.rectTransform.anchorMin = new Vector2(0, 1); ustRulo.rectTransform.anchorMax = new Vector2(1, 1);
            ustRulo.rectTransform.pivot = new Vector2(0.5f, 0.5f);
            ustRulo.rectTransform.sizeDelta = new Vector2(70, 46);  // gövdeden 35'er birim taşsın
            Arayuz.KoseBoyutu(ustRulo, 80);
            ustRuloRt = ustRulo.rectTransform;

            govde = Arayuz.Kutu("Govde", pano);
            govde.anchorMin = new Vector2(0, 1); govde.anchorMax = new Vector2(1, 1);
            govde.pivot = new Vector2(0.5f, 1);
            var zemin = govde.gameObject.AddComponent<Image>();
            zemin.sprite = Varliklar.Gorsel("parsomen");
            zemin.color = new Color(1f, 0.98f, 0.93f);
            govde.gameObject.AddComponent<RectMask2D>();

            var altRulo = Arayuz.Resim(pano, Varliklar.Gorsel("rulo"), Color.white, "AltRulo");
            Arayuz.KoseBoyutu(altRulo, 80);
            altRulo.rectTransform.anchorMin = new Vector2(0, 1); altRulo.rectTransform.anchorMax = new Vector2(1, 1);
            altRulo.rectTransform.pivot = new Vector2(0.5f, 0.5f);
            altRulo.rectTransform.sizeDelta = new Vector2(70, 46);
            altRuloRt = altRulo.rectTransform;

            var mum = Arayuz.Resim(altRulo.transform, Varliklar.Gorsel("muhur"), Color.white, "MumMuhur");
            Arayuz.Yerlestir(mum.rectTransform, new Vector2(1, 0.5f), new Vector2(-110, -18), new Vector2(70, 74));
            mum.rectTransform.localRotation = Quaternion.Euler(0, 0, 12);
            Arayuz.Golge(mum, 4, 0.5f);

            // Gövde içindeki kaydırılabilir içerik
            kaydirma = Arayuz.Kaydirma(govde, out icerik, 8);
            Arayuz.Doldur((RectTransform)kaydirma.transform);
            icerik.GetComponent<VerticalLayoutGroup>().padding = new RectOffset(40, 40, 18, 24);

            tugra = Arayuz.Resim(icerik, Varliklar.Gorsel("tugra"), new Color(1, 1, 1, 0.9f), "Tugra");
            tugra.preserveAspect = true;
            Arayuz.Boyut(tugra.gameObject, -1, 64);

            baslik = Arayuz.Yazi(icerik, "", 30, Varliklar.Bordo, TextAnchor.MiddleCenter, true, false, "Baslik");
            var cizgi = Arayuz.Renkli(icerik, new Color(0.62f, 0.11f, 0.11f, 0.45f), "Cizgi");
            Arayuz.Boyut(cizgi.gameObject, -1, 2);
            soruNo = Arayuz.Yazi(icerik, "", 17, Varliklar.MurekkepAcik, TextAnchor.MiddleCenter, false, true, "SoruNo");
            soruMetni = Arayuz.Yazi(icerik, "", 25, Varliklar.Murekkep, TextAnchor.MiddleCenter, false, false, "SoruMetni");

            // 🔊 sesli okuma düğmesi
            sesDugmesi = Arayuz.Dugme(icerik, "Sesli oku", DugmeTuru.Duz, () => SesliOkuma.Oku(KonusmaMetni(), true), 150, 36, 16);
            SarmalaOrtala(sesDugmesi.gameObject);

            // Yazılı cevap satırı: yazı kutusu + Cevapla düğmesi
            girisSatiri = Arayuz.Kutu("GirisSatiri", icerik);
            Arayuz.YatayDuzen(girisSatiri.gameObject, 12);
            giris = Arayuz.Giris(girisSatiri, "Cevabınızı buraya yazın…", 24, 420, 56);
            Arayuz.Boyut(giris.gameObject, 420, 56, 1);
            giris.onEndEdit.AddListener(v => { if (Girdi.Basildi(Tus.Enter) || ekranKlavyesiBitti) YaziyiGonder(); });
            cevaplaDugmesi = Arayuz.Dugme(girisSatiri, "Cevapla", DugmeTuru.Yesil, YaziyiGonder, 190, 64, 20);

            ipucuDugmesi = Arayuz.Dugme(icerik, "Şıkları göster (yarım puan)", DugmeTuru.Duz, IpucuAc, 300, 38, 16);
            SarmalaOrtala(ipucuDugmesi.gameObject);

            siklarKutusu = Arayuz.Kutu("Siklar", icerik);
            Arayuz.DikeyDuzen(siklarKutusu.gameObject, 8);

            siraKutusu = Arayuz.Kutu("Siralama", icerik);
            Arayuz.DikeyDuzen(siraKutusu.gameObject, 8);
            var siraAciklama = Arayuz.Yazi(siraKutusu, "Olayları <b>eskiden yeniye</b> doğru sırayla tıkla:", 18, Varliklar.MurekkepAcik, TextAnchor.MiddleCenter, false, true);
            siraAciklama.name = "Aciklama";
            siraListesi = Arayuz.Kutu("Liste", siraKutusu);
            Arayuz.DikeyDuzen(siraListesi.gameObject, 8);
            siraSifirla = Arayuz.Dugme(siraKutusu, "Baştan sırala", DugmeTuru.Duz, () => { if (bekliyor) { siraSecimi.Clear(); SiraCiz(); } }, 180, 36, 16);
            SarmalaOrtala(siraSifirla.gameObject);

            haritaDugmesi = Arayuz.Dugme(icerik, "Haritada İşaretle", DugmeTuru.Yesil, HaritayaGec, 250, 70, 21);
            SarmalaOrtala(haritaDugmesi.gameObject);

            // Geri bildirim: damga ("Doğru!" / "Yanlış") + açıklama
            geriBildirim = Arayuz.Kutu("GeriBildirim", icerik);
            gbArka = geriBildirim.gameObject.AddComponent<Image>();
            gbArka.sprite = Varliklar.Beyaz;
            Arayuz.DikeyDuzen(geriBildirim.gameObject, 6, new RectOffset(16, 16, 12, 12));
            var damgaKok = Arayuz.Kutu("DamgaKok", geriBildirim);
            Arayuz.Boyut(damgaKok.gameObject, -1, 70);
            damga = Arayuz.Resim(damgaKok, Varliklar.Gorsel("damga_yesil"), Color.white, "Damga");
            Arayuz.Yerlestir(damga.rectTransform, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(210, 70));
            damgaYazisi = Arayuz.Yazi(damga.transform, "", 34, Varliklar.DogruRengi, TextAnchor.MiddleCenter, true);
            Arayuz.Doldur(damgaYazisi.rectTransform);
            gbYazisi = Arayuz.Yazi(geriBildirim, "", 21, Varliklar.Murekkep, TextAnchor.MiddleCenter, false, false, "Aciklama");

            eylemKutusu = Arayuz.Kutu("Eylem", icerik);
            Arayuz.YatayDuzen(eylemKutusu.gameObject, 10);

            muhurSatiri = Arayuz.Kutu("Muhurler", icerik);
            Arayuz.YatayDuzen(muhurSatiri.gameObject, 8);

            HemenGizle();
        }
        RectTransform altRuloRt, ustRuloRt;
        bool ekranKlavyesiBitti;

        /// <summary>Sabit boyutlu bir düğmeyi düzen içinde ortalamak için yatay bir kutuya koyar.</summary>
        static void SarmalaOrtala(GameObject go)
        {
            var ebeveyn = go.transform.parent;
            var sargi = Arayuz.Kutu(go.name + "_Sargi", ebeveyn);
            sargi.SetSiblingIndex(go.transform.GetSiblingIndex());
            Arayuz.YatayDuzen(sargi.gameObject, 0);
            go.transform.SetParent(sargi, false);
        }
        static void Gorunur(Component c, bool acik)
        {
            // Sarmalanmış düğmelerde sargıyı gizle ki boş yer kalmasın
            var t = c.transform;
            if (t.parent != null && t.parent.name.EndsWith("_Sargi")) t = t.parent;
            t.gameObject.SetActive(acik);
        }

        // =============================================================== AÇ / KAPAT
        public IEnumerator Ac(string baslikMetni)
        {
            Sifirla();
            baslik.text = baslikMetni;
            acik = true;
            gameObject.SetActive(true);
            grup.alpha = 1; grup.blocksRaycasts = true;
            SesYoneticisi.Cal("unroll");
            yield return Animasyon.Gecis(0.68f, t => acilma = t, Animasyon.YumusakCikis);
        }

        public IEnumerator Kapat()
        {
            if (!acik) yield break;
            yield return Animasyon.Gecis(0.56f, t => acilma = 1 - t, Animasyon.YumusakGiris);
            HemenGizle();
        }

        public void HemenGizle()
        {
            acik = false; bekliyor = false; acilma = 0;
            Sifirla();
            gameObject.SetActive(false);
        }

        /// <summary>Harita sorusunda ferman geçici olarak görünmez olur (haritaya dokunulabilsin).</summary>
        public void Gizlen(bool gizli)
        {
            grup.alpha = gizli ? 0 : 1;
            grup.blocksRaycasts = !gizli;
        }

        void Update()
        {
            // Pano genişliği: ekranın %92'si, en fazla 900 birim. Yükseklik: içerik kadar, en fazla ekranın %80'i.
            var ebeveyn = (RectTransform)transform;
            float gen = Mathf.Min(900, ebeveyn.rect.width * 0.92f - 70);
            float enFazla = ebeveyn.rect.height * 0.86f - 92;
            float icerikY = icerik.rect.height;
            float govdeY = Mathf.Min(icerikY, enFazla) * acilma;
            pano.sizeDelta = new Vector2(gen, govdeY + 46);
            pano.anchoredPosition = new Vector2(0, 0);
            govde.anchoredPosition = new Vector2(0, -23);
            govde.sizeDelta = new Vector2(0, govdeY);
            altRuloRt.anchoredPosition = new Vector2(0, -23 - govdeY);
            ustRuloRt.anchoredPosition = new Vector2(0, -23);

            if (!bekliyor) return;
            // Klavye kısayolları: şıklar açıkken 1-4 tuşları
            if (siklarKutusu.gameObject.activeSelf && siklar != null && !Girdi.YaziYaziliyor())
            {
                int n = Girdi.RakamTusu();
                if (n >= 0 && n < siklar.Count) SikSec(n);
            }
            // Dokunmatik klavyede "Tamam"a basılınca da gönder
            if (giris.isFocused && TouchScreenKeyboard.isSupported && giris.touchScreenKeyboard != null &&
                giris.touchScreenKeyboard.status == TouchScreenKeyboard.Status.Done) ekranKlavyesiBitti = true;
        }

        // =============================================================== İÇERİK
        void Sifirla()
        {
            soruNo.text = ""; soruMetni.text = "";
            Gorunur(sesDugmesi, false);
            girisSatiri.gameObject.SetActive(false);
            Gorunur(ipucuDugmesi, false);
            Arayuz.Temizle(siklarKutusu); sikDugmeleri.Clear(); siklarKutusu.gameObject.SetActive(false);
            Arayuz.Temizle(siraListesi); siraDugmeleri.Clear(); siraSecimi.Clear(); siraKutusu.gameObject.SetActive(false);
            Gorunur(haritaDugmesi, false);
            geriBildirim.gameObject.SetActive(false);
            Arayuz.Temizle(eylemKutusu); eylemKutusu.gameObject.SetActive(false);
            Arayuz.Temizle(muhurSatiri); muhurler.Clear(); muhurSatiri.gameObject.SetActive(false);
            siklar = null; bekliyor = false;
            Gizlen(false);
            if (kaydirma != null) kaydirma.verticalNormalizedPosition = 1;
        }

        /// <summary>Soru olmadan yalnızca yazı gösterir (giriş fermanı).</summary>
        public void MetinKoy(string zenginMetin)
        {
            soruMetni.text = zenginMetin;
        }

        /// <summary>Kalan hakları mühür olarak gösterir. kayip: kaybedilmiş hak sayısı.</summary>
        public void MuhurleriGoster(int toplam, int kayip)
        {
            Arayuz.Temizle(muhurSatiri); muhurler.Clear();
            muhurSatiri.gameObject.SetActive(true);
            var et = Arayuz.Yazi(muhurSatiri, "Kalan hak:", 16, Varliklar.MurekkepAcik, TextAnchor.MiddleRight);
            Arayuz.Boyut(et.gameObject, 100, 40);
            for (int i = 0; i < toplam; i++)
            {
                var m = Arayuz.Resim(muhurSatiri, Varliklar.Gorsel("muhur"), Color.white, "Muhur");
                Arayuz.Boyut(m.gameObject, 38, 38);
                if (i >= toplam - kayip) Sondur(m, false);
                muhurler.Add(m);
            }
        }

        /// <summary>Yanlış cevapta son yanan mührü söndürür (parlayıp büyüyerek söner).</summary>
        public void MuhurKaybet()
        {
            for (int i = muhurler.Count - 1; i >= 0; i--)
                if (muhurler[i].color.a > 0.9f) { Sondur(muhurler[i], true); return; }
        }

        void Sondur(Image m, bool animasyonlu)
        {
            if (!animasyonlu) { m.color = new Color(0.8f, 0.8f, 0.8f, 0.3f); m.rectTransform.localScale = Vector3.one * 0.85f; return; }
            Animasyon.Baslat(Animasyon.Gecis(0.7f, t =>
            {
                if (m == null) return;
                float s = t < 0.35f ? Mathf.Lerp(1, 1.35f, t / 0.35f) : Mathf.Lerp(1.35f, 0.85f, (t - 0.35f) / 0.65f);
                m.rectTransform.localScale = Vector3.one * s;
                m.rectTransform.localRotation = Quaternion.Euler(0, 0, t < 0.35f ? -15 * t / 0.35f : -15 * (1 - (t - 0.35f) / 0.65f));
                m.color = t < 0.35f ? Color.white : Color.Lerp(Color.white, new Color(0.8f, 0.8f, 0.8f, 0.3f), (t - 0.35f) / 0.65f);
            }));
        }

        /// <summary>Yeni soru gösterir. mod: "choice" | "text" | "order" | "map".</summary>
        public void SoruKoy(string soru, int no, int toplam, List<string> karisikSiklar, string soruModu)
        {
            soruNo.text = toplam > 1 ? "Soru " + no + " / " + toplam : "";
            soruMetni.text = Arayuz.Kacis(soru);
            geriBildirim.gameObject.SetActive(false);
            Arayuz.Temizle(eylemKutusu); eylemKutusu.gameObject.SetActive(false);
            Arayuz.Temizle(siklarKutusu); sikDugmeleri.Clear(); siklarKutusu.gameObject.SetActive(false);
            Arayuz.Temizle(siraListesi); siraDugmeleri.Clear(); siraSecimi.Clear(); siraKutusu.gameObject.SetActive(false);
            Gorunur(haritaDugmesi, false);
            girisSatiri.gameObject.SetActive(false);
            Gorunur(ipucuDugmesi, false);
            siklar = karisikSiklar != null && karisikSiklar.Count > 1 ? karisikSiklar : null;
            IpucuKullanildi = false; SonCevapSiktan = false;
            mod = soruModu ?? "text";
            Gorunur(sesDugmesi, SesliOkuma.Destekleniyor);
            kaydirma.verticalNormalizedPosition = 1;

            if (mod == "order" && siklar != null) { siraKutusu.gameObject.SetActive(true); SiraCiz(); return; }
            if (mod == "map") { Gorunur(haritaDugmesi, true); haritaDugmesi.Etkin = true; return; }
            if (siklar != null && mod == "choice") { SiklariGoster(); return; }
            // Yazılı cevap
            girisSatiri.gameObject.SetActive(true);
            giris.text = ""; giris.interactable = true; cevaplaDugmesi.Etkin = true;
            Gorunur(ipucuDugmesi, siklar != null);
        }

        /// <summary>Öğrencinin cevabını bekler. Bittiğinde Cevap / SiraCevabi / HaritaIstendi dolar.</summary>
        public IEnumerator Sor()
        {
            Cevap = null; SiraCevabi = null; HaritaIstendi = false; Atlandi = false;
            bekliyor = true; ekranKlavyesiBitti = false;
            if (mod == "text" && girisSatiri.gameObject.activeSelf) { giris.Select(); giris.ActivateInputField(); }
            while (bekliyor) yield return null;
        }

        /// <summary>Geliştirici modu: soruyu doğru sayıp geç.</summary>
        public bool Atla()
        {
            if (!bekliyor) return false;
            Atlandi = true; bekliyor = false; giris.interactable = false;
            return true;
        }

        void YaziyiGonder()
        {
            ekranKlavyesiBitti = false;
            if (!bekliyor || mod == "order" || mod == "map") return;
            string v = (giris.text ?? "").Trim();
            if (v.Length == 0)
            {
                // Boş cevap: kutu sağa sola sallansın
                var rt = (RectTransform)giris.transform;
                Animasyon.Baslat(Animasyon.Gecis(0.35f, t => { if (rt != null) rt.localPosition += new Vector3(Mathf.Sin(t * Mathf.PI * 4) * 3, 0, 0); }));
                giris.ActivateInputField();
                return;
            }
            Cevap = v; bekliyor = false;
            giris.interactable = false; cevaplaDugmesi.Etkin = false;
        }

        void IpucuAc()
        {
            if (siklar == null || !bekliyor) return;
            IpucuKullanildi = true;
            SesYoneticisi.Cal("unroll");
            SiklariGoster();
        }

        void SiklariGoster()
        {
            girisSatiri.gameObject.SetActive(false);
            Gorunur(ipucuDugmesi, false);
            siklarKutusu.gameObject.SetActive(true);
            Arayuz.Temizle(siklarKutusu); sikDugmeleri.Clear();
            for (int i = 0; i < siklar.Count; i++)
            {
                int k = i;
                var d = Arayuz.Dugme(siklarKutusu, HARFLER[i] + "   " + Arayuz.Kacis(siklar[i]), DugmeTuru.Duz, () => SikSec(k), 600, 52, 21);
                d.Etiket.alignment = TextAnchor.MiddleLeft;
                Arayuz.Boyut(d.gameObject, -1, 52, 1);
                sikDugmeleri.Add(d);
            }
        }

        void SikSec(int i)
        {
            if (!bekliyor) return;
            SonCevapSiktan = true;
            for (int k = 0; k < sikDugmeleri.Count; k++)
            {
                sikDugmeleri[k].Etkin = false;
                if (k == i) sikDugmeleri[k].Arka.color = new Color(0.95f, 0.84f, 0.49f, 0.95f); // seçilen şık altın sarısı
            }
            secilenSik = i;
            Cevap = siklar[i]; bekliyor = false;
        }
        int secilenSik = -1;

        void HaritayaGec()
        {
            if (!bekliyor) return;
            haritaDugmesi.Etkin = false;
            HaritaIstendi = true; bekliyor = false;
        }

        // ---- sıralama sorusu ----
        void SiraCiz()
        {
            Arayuz.Temizle(siraListesi); siraDugmeleri.Clear();
            for (int i = 0; i < siklar.Count; i++)
            {
                int k = i, n = siraSecimi.IndexOf(i);
                var d = Arayuz.Dugme(siraListesi, (n >= 0 ? "<b>" + (n + 1) + ".</b>   " : "       ") + Arayuz.Kacis(siklar[i]), DugmeTuru.Duz, () => SiraTikla(k), 600, 50, 20);
                d.Etiket.alignment = TextAnchor.MiddleLeft;
                if (n >= 0) d.Arka.color = new Color(0.95f, 0.84f, 0.49f, 0.95f);
                Arayuz.Boyut(d.gameObject, -1, 50, 1);
                siraDugmeleri.Add(d);
            }
        }

        void SiraTikla(int i)
        {
            if (!bekliyor) return;
            int yer = siraSecimi.IndexOf(i);
            if (yer >= 0) siraSecimi.RemoveAt(yer); else siraSecimi.Add(i);
            SiraCiz();
            if (siraSecimi.Count == siklar.Count)
            {
                foreach (var d in siraDugmeleri) d.Etkin = false;
                var secilen = new List<string>();
                foreach (var k in siraSecimi) secilen.Add(siklar[k]);
                Animasyon.Sonra(0.35f, () => { SiraCevabi = secilen; bekliyor = false; });
            }
        }

        /// <summary>Cevaptan sonra her maddenin doğru olup olmadığını ve doğru sırasını gösterir.</summary>
        public void SiraIsaretle(List<string> dogruSira)
        {
            for (int i = 0; i < siraDugmeleri.Count; i++)
            {
                var d = siraDugmeleri[i];
                int dogruYer = dogruSira.IndexOf(siklar[i]);
                bool tamam = siraSecimi.IndexOf(i) == dogruYer;
                d.Arka.color = tamam ? Renkli(Varliklar.DogruRengi, 0.3f) : Renkli(Varliklar.YanlisRengi, 0.25f);
                if (!tamam) d.Yazi = d.Yazi + "   <i><color=" + Arayuz.RenkKodu(Varliklar.YanlisRengi) + ">(doğrusu " + (dogruYer + 1) + ".)</color></i>";
            }
        }
        static Color Renkli(Color c, float a) { return new Color(c.r, c.g, c.b, a); }

        /// <summary>Doğru/yanlış damgasını ve açıklamayı gösterir. dogruMetin: şıklarda doğru olan yeşil yanar.</summary>
        public void SonucGoster(bool dogru, string zenginMetin, string dogruMetin)
        {
            Gorunur(ipucuDugmesi, false);
            girisSatiri.gameObject.SetActive(false);
            if (siklarKutusu.gameObject.activeSelf && siklar != null)
            {
                for (int k = 0; k < sikDugmeleri.Count; k++)
                {
                    if (siklar[k] == dogruMetin) sikDugmeleri[k].Arka.color = Renkli(Varliklar.DogruRengi, 0.35f);
                    else if (k == secilenSik) sikDugmeleri[k].Arka.color = Renkli(Varliklar.YanlisRengi, 0.3f);
                }
            }
            secilenSik = -1;
            geriBildirim.gameObject.SetActive(true);
            gbArka.color = dogru ? Renkli(Varliklar.DogruRengi, 0.12f) : Renkli(Varliklar.YanlisRengi, 0.1f);
            damga.sprite = Varliklar.Gorsel(dogru ? "damga_yesil" : "damga_kirmizi");
            damgaYazisi.text = dogru ? "DOĞRU!" : "YANLIŞ";
            damgaYazisi.color = dogru ? Varliklar.DogruRengi : Varliklar.YanlisRengi;
            gbYazisi.text = zenginMetin;

            // Damga basılma animasyonu (büyükten küçülerek, dönerek oturur)
            var drt = damga.rectTransform;
            Animasyon.Baslat(Animasyon.Gecis(0.45f, t =>
            {
                if (drt == null) return;
                float z = Animasyon.Ziplama(t);
                drt.localScale = Vector3.one * Mathf.LerpUnclamped(2.6f, 1, z);
                drt.localRotation = Quaternion.Euler(0, 0, Mathf.LerpUnclamped(18, 7, z));
                damga.color = new Color(1, 1, 1, Mathf.Clamp01(t * 3));
            }));
            // Yanlışta pano sağa sola sallanır
            if (!dogru)
            {
                Animasyon.Baslat(Animasyon.Gecis(0.5f, t =>
                {
                    if (pano != null) pano.anchoredPosition = new Vector2(Mathf.Sin(t * Mathf.PI * 5) * 10 * (1 - t), 0);
                }));
            }
            // Açıklama görünsün diye en alta kaydır
            Animasyon.Sonra(0.05f, () => { if (kaydirma != null) kaydirma.verticalNormalizedPosition = 0; });
        }

        /// <summary>Tek bir eylem düğmesi gösterir ve basılana kadar bekler.
        /// otoSaniye &gt; 0 ise o kadar süre sonra kendiliğinden devam eder.</summary>
        public IEnumerator Eylem(string etiket, float otoSaniye = 0, bool kirmizi = false)
        {
            Arayuz.Temizle(eylemKutusu);
            eylemKutusu.gameObject.SetActive(true);
            bool basildi = false;
            var d = Arayuz.Dugme(eylemKutusu, etiket, kirmizi ? DugmeTuru.Kirmizi : DugmeTuru.Yesil, () => basildi = true, 230, 70, 22);
            Animasyon.Sonra(0.05f, () => { if (kaydirma != null) kaydirma.verticalNormalizedPosition = 0; });
            float t0 = Time.time;
            while (!basildi)
            {
                if (otoSaniye > 0 && Time.time - t0 >= otoSaniye) break;
                // Enter tuşu da düğmeye basar (yazı kutusunda değilken)
                if (Girdi.Basildi(Tus.Enter) && !Girdi.YaziYaziliyor() && Time.time - t0 > 0.2f) { SesYoneticisi.Cal("click"); break; }
                yield return null;
            }
            if (d != null) d.Etkin = false;
        }

        /// <summary>Sesli okuma için soru + şıklar tek metin.</summary>
        public string KonusmaMetni()
        {
            string t = SesliOkuma.Temiz(soruMetni.text);
            if (siklar != null && (siklarKutusu.gameObject.activeSelf || mod == "order"))
            {
                for (int i = 0; i < siklar.Count; i++) t += ". " + (mod == "order" ? "" : HARFLER[i] + ": ") + siklar[i];
            }
            return t;
        }
    }
}
