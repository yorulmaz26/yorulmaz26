// =====================================================================================
//  OyunYoneticisi.cs
//  ---------------------------------------------------------------------------------
//  Oyunun "beyni". Bütün parçaları (harita, piyon, ferman, HUD, ekranlar) kurar ve
//  oyunun akışını yönetir.
//
//  OYUN AKIŞI (durum makinesi)
//     MENÜ → SİNEMATİK → GİRİŞ FERMANI → [her durak için:]
//            YÜRÜYÜŞ → SAVAŞ → SORU → (DOĞRU → FETİH → BİLGİ KARTI)
//                                   → (YANLIŞ → yeni soru | haklar bitti → YENİLGİ)
//     son durak (1453 İstanbul) da geçilince → ZAFER
//
//  COROUTINE NEDİR?
//    Normal bir fonksiyon baştan sona tek seferde çalışır. Oyunda ise "piyon yürüsün,
//    bitince savaş başlasın, öğrenci cevaplayınca harita açılsın" gibi ZAMANA YAYILAN
//    adımlar vardır. Unity'de bunlar IEnumerator döndüren fonksiyonlarla yazılır:
//        yield return piyon.Yuru(...);          // yürüyüş bitene kadar bekle
//        yield return new WaitForSeconds(1);    // 1 saniye bekle
//        yield return ferman.Sor();             // öğrenci cevaplayana kadar bekle
//    Ana menüye dönülünce StopAllCoroutines() ile bütün akış tek seferde durdurulur.
//
//  BAŞLATICI
//    En alttaki [RuntimeInitializeOnLoadMethod] işaretli fonksiyon, Unity'de Play'e
//    basıldığında KENDİLİĞİNDEN çalışır ve bu yöneticiyi oluşturur. Bu yüzden sahneye
//    hiçbir şey eklemek gerekmez: boş bir sahnede Play'e basmak yeter.
// =====================================================================================
using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.UI;

namespace KurulustanFethe
{
    public class OyunYoneticisi : MonoBehaviour
    {
        // Puanlar: 1., 2. ve 3. denemede doğru. Kolay (şıklı) modda ya da ipucu alınınca yarısı.
        static readonly int[] PUANLAR = { 100, 60, 30 };

        // ---- parçalar ----
        Canvas tuval;
        CanvasScaler olcekleyici;
        RectTransform guvenliAlan, oyunAlani, ekranKatmani, efektKatmani, pencereKatmani;
        HaritaGorunumu harita;
        Piyon piyon;
        Savas savas;
        Hud hud;
        Ferman ferman;
        GirisAnimasyonu giris;
        readonly Dictionary<string, Ekran> ekranlar = new Dictionary<string, Ekran>();
        Ekran acikEkran;

        // ---- oyun durumu ----
        public string Durum { get; private set; }
        public string Zorluk { get; private set; }     // "kolay" | "zor"
        int durak, puan, dogru, cevaplanan, can, yil;
        float baslangicZamani;                          // oyunun başladığı an (Time.realtimeSinceStartup)
        List<GozdenGecir> yanlislar = new List<GozdenGecir>();
        OyunIstatistigi ist;
        int[] durakBasi;                                 // durağa girerken puan/doğru/cevaplanan (yeniden deneme için)
        bool gelistirici;                                // D tuşu: geliştirici modu
        bool telefon;
        public OyunOzeti SonOyun { get; private set; }

        bool HerkesTekCan { get { return Veri.Ayar.mode == "global"; } }

        // =============================================================== BAŞLATICI
        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        static void KendiliğindenBaslat()
        {
            if (FindAnyObjectByTypeUyumlu() != null) return; // zaten varsa ikinci kez kurma
            var go = new GameObject("KurulustanFethe");
            go.AddComponent<OyunYoneticisi>();
        }

        static OyunYoneticisi FindAnyObjectByTypeUyumlu()
        {
#if UNITY_2023_1_OR_NEWER
            return FindAnyObjectByType<OyunYoneticisi>();
#else
            return FindObjectOfType<OyunYoneticisi>();
#endif
        }

        void Awake()
        {
            DontDestroyOnLoad(gameObject);
            Application.targetFrameRate = 60;
            Screen.sleepTimeout = SleepTimeout.NeverSleep; // ders sırasında ekran kararmasın
            // Telefonda yalnızca yatay kullanım
            Screen.autorotateToPortrait = false; Screen.autorotateToPortraitUpsideDown = false;
            Screen.autorotateToLandscapeLeft = true; Screen.autorotateToLandscapeRight = true;
            if (Application.isMobilePlatform) Screen.orientation = ScreenOrientation.AutoRotation;

            Veri.Yukle();
            Zorluk = PlayerPrefs.GetString("kf_diff", "kolay") == "zor" ? "zor" : "kolay";
            KameraVeOlaySistemi();
            ArayuzuKur();
            SesYoneticisi.Kur(transform);
            AyarlariUygula();
            AnaMenuyeDon();
        }

        /// <summary>Sahnede kamera ve EventSystem yoksa oluşturur.
        /// EventSystem: tıklama ve dokunmaları arayüz nesnelerine ileten Unity bileşeni.</summary>
        void KameraVeOlaySistemi()
        {
            if (Camera.main == null)
            {
                var k = new GameObject("Kamera").AddComponent<Camera>();
                k.tag = "MainCamera";
                k.clearFlags = CameraClearFlags.SolidColor;
                k.backgroundColor = Color.black;
                k.orthographic = true;
                k.cullingMask = 0; // arayüz "Screen Space - Overlay" olduğu için kameranın çizeceği bir şey yok
                DontDestroyOnLoad(k.gameObject);
            }
            if (EventSystem.current == null)
            {
                var es = new GameObject("EventSystem");
                es.AddComponent<EventSystem>();
                // Yeni Input System paketi varsa onun modülü, yoksa eski modül.
                // Tür adını metinle arıyoruz ki paket kurulu olmasa da kod derlensin.
                var yeniModul = Type.GetType("UnityEngine.InputSystem.UI.InputSystemUIInputModule, Unity.InputSystem");
#if ENABLE_INPUT_SYSTEM
                if (yeniModul != null) es.AddComponent(yeniModul);
                else es.AddComponent<StandaloneInputModule>();
#else
                es.AddComponent<StandaloneInputModule>();
                if (yeniModul == null) { }
#endif
                DontDestroyOnLoad(es);
            }
        }

        void ArayuzuKur()
        {
            // ---- Tuval (Canvas) ----
            var tg = new GameObject("Tuval", typeof(RectTransform));
            tg.layer = 5;
            tg.transform.SetParent(transform, false);
            tuval = tg.AddComponent<Canvas>();
            tuval.renderMode = RenderMode.ScreenSpaceOverlay;
            tuval.pixelPerfect = false;
            olcekleyici = tg.AddComponent<CanvasScaler>();
            // Arayüz 1280x720 ekrana göre tasarlandı; başka ekranlarda orantılı büyür/küçülür
            olcekleyici.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            olcekleyici.referenceResolution = new Vector2(1280, 720);
            olcekleyici.screenMatchMode = CanvasScaler.ScreenMatchMode.MatchWidthOrHeight;
            tg.AddComponent<GraphicRaycaster>();

            // Çentikli telefonlarda ekranın güvenli bölgesi
            guvenliAlan = Arayuz.Kutu("GuvenliAlan", tg.transform);
            Arayuz.Doldur(guvenliAlan);

            // ---- Katmanlar (alttan üste) ----
            oyunAlani = Arayuz.Kutu("OyunAlani", guvenliAlan); Arayuz.Doldur(oyunAlani);
            harita = HaritaGorunumu.Olustur(oyunAlani);
            Arayuz.Doldur((RectTransform)harita.transform);
            piyon = Piyon.Olustur(harita);
            efektKatmani = Arayuz.Kutu("EkranEfektleri", guvenliAlan); Arayuz.Doldur(efektKatmani);
            savas = Savas.Olustur(harita, efektKatmani);
            hud = Hud.Olustur(guvenliAlan);
            hud.MenuIstendi += () => OyundanCikmayiSor();
            ferman = Ferman.Olustur(guvenliAlan);
            ekranKatmani = Arayuz.Kutu("Ekranlar", guvenliAlan); Arayuz.Doldur(ekranKatmani);
            giris = GirisAnimasyonu.Olustur(guvenliAlan);
            pencereKatmani = Arayuz.Kutu("Pencereler", guvenliAlan); Arayuz.Doldur(pencereKatmani);
            Pencere.Kur(pencereKatmani);

            harita.Tiklandi += HaritayaTiklandi;
            EkranlariKur();
        }

        void EkranlariKur()
        {
            Ekle(Ekran.Olustur<AnaMenu>(ekranKatmani, this));
            Ekle(Ekran.Olustur<AyarlarEkrani>(ekranKatmani, this));
            Ekle(Ekran.Olustur<NasilOynanirEkrani>(ekranKatmani, this));
            Ekle(Ekran.Olustur<HakkindaEkrani>(ekranKatmani, this));
            Ekle(Ekran.Olustur<ZaferEkrani>(ekranKatmani, this));
            Ekle(Ekran.Olustur<YenilgiEkrani>(ekranKatmani, this));
            Ekle(Ekran.Olustur<OgrendiklerEkrani>(ekranKatmani, this));
            Ekle(Ekran.Olustur<RaporEkrani>(ekranKatmani, this));
            Ekle(Ekran.Olustur<TestEkrani>(ekranKatmani, this));
            Ekle(Ekran.Olustur<TekrarEkrani>(ekranKatmani, this));
            Ekle(Ekran.Olustur<AnsiklopediEkrani>(ekranKatmani, this));
            Ekle(Ekran.Olustur<SerefDefteri>(ekranKatmani, this));
            Ekle(Ekran.Olustur<OgretmenEkrani>(ekranKatmani, this));
        }
        void Ekle(Ekran e) { ekranlar[e.Ad] = e; }

        // =============================================================== EKRANLAR
        /// <summary>Adı verilen ekranı açar, diğerlerini kapatır. null: hiçbir ekran açık değil (oyun).</summary>
        public void EkranGoster(string ad, string ek = null)
        {
            SesliOkuma.Durdur();
            acikEkran = null;
            foreach (var e in ekranlar)
            {
                bool acik = e.Key == ad;
                e.Value.gameObject.SetActive(acik);
                if (acik) acikEkran = e.Value;
            }
            if (acikEkran != null)
            {
                if (acikEkran is TekrarEkrani && ek != null) ((TekrarEkrani)acikEkran).AcVeBaslat(ek);
                else acikEkran.Ac();
            }
            // Menü ekranlarında oyun göstergeleri gizlenir
            hud.OyunGostergeleri(acikEkran == null);
        }

        public void Ogrendiklerin(string donus) { ((OgrendiklerEkrani)ekranlar["ogrendiklerin"]).Donus = donus; EkranGoster("ogrendiklerin"); }
        public void Rapor(string donus) { ((RaporEkrani)ekranlar["rapor"]).Donus = donus; EkranGoster("rapor"); }

        public void ZorlukSec(string z)
        {
            Zorluk = z == "zor" ? "zor" : "kolay";
            PlayerPrefs.SetString("kf_diff", Zorluk); PlayerPrefs.Save();
            ((AnaMenu)ekranlar["menu"]).ZorlukGoster(Zorluk);
        }

        /// <summary>Kaydedilmiş ayarları oyuna uygular (yazı boyutu, renk körü, müzik, hak sistemi ...).</summary>
        public void AyarlariUygula()
        {
            var a = Depo.Ayar();
            float carpan = a.font >= 3 ? 1.3f : a.font == 2 ? 1.15f : 1f;
            if (!Mathf.Approximately(carpan, Arayuz.YaziCarpani)) Arayuz.YaziCarpaniniUygula(carpan);
            Varliklar.RenkKoru = a.cb;
            SesliOkuma.Acik = a.tts;
            if (a.mode == "global" || a.mode == "perStage") Veri.Ayar.mode = a.mode;
            SesYoneticisi.MuzikAcik = a.music;
            SesYoneticisi.Muzik(MuzikAdi(Durum));
        }

        // =============================================================== DURUM
        static string MuzikAdi(string durum)
        {
            switch (durum)
            {
                case "MENU": case "GAME_OVER": return "menu";
                case "VICTORY": return "zafer";
                case "CINEMATIC": return null;
                case null: return "menu";
                default: return "sefer";
            }
        }

        void DurumDegistir(string d)
        {
            Durum = d;
            SesYoneticisi.Muzik(MuzikAdi(d));
        }

        // =============================================================== EKRAN UYUMU
        void Update()
        {
            EkranaUydur();
            KlavyeKisayollari();
        }

        void EkranaUydur()
        {
            float oran = (float)Screen.width / Mathf.Max(1, Screen.height);
            // Telefon: yatay, uzun-ince ekran. Tablet ve bilgisayar: daha kare ekran.
            bool yeniTelefon = (Application.isMobilePlatform && oran >= 1.7f) || oran > 1.95f;
            // Dar ekranlarda (4:3 tablet) genişliğe, geniş ekranlarda yüksekliğe göre ölçekle
            olcekleyici.matchWidthOrHeight = oran < 1.6f ? 0 : 1;
            olcekleyici.referenceResolution = yeniTelefon ? new Vector2(1067, 600) : new Vector2(1280, 720);
            if (yeniTelefon != telefon)
            {
                telefon = yeniTelefon;
                hud.Boyutlandir(telefon);
                harita.KaplamaModu(telefon);
            }
            // Haritanın altı zaman çizelgesine kadar
            oyunAlani.offsetMin = new Vector2(0, hud.CizelgeYuksekligi);

            // Güvenli alan (çentik, yuvarlak köşe)
            var g = Screen.safeArea;
            if (Screen.width > 0 && Screen.height > 0)
            {
                guvenliAlan.anchorMin = new Vector2(g.xMin / Screen.width, g.yMin / Screen.height);
                guvenliAlan.anchorMax = new Vector2(g.xMax / Screen.width, g.yMax / Screen.height);
                guvenliAlan.offsetMin = guvenliAlan.offsetMax = Vector2.zero;
            }
        }

        void KlavyeKisayollari()
        {
            if (giris.Oynuyor) return; // giriş animasyonu kendi tuşlarını dinler
            if (Girdi.Basildi(Tus.Esc)) { GeriTusu(); return; }
            if (Girdi.YaziYaziliyor()) return;
            if (Girdi.Basildi(Tus.D))
            {
                gelistirici = !gelistirici;
                Pencere.Bildir(gelistirici ? "GELİŞTİRİCİ MODU açık: N = soruyu atla, haritaya dokun = koordinat" : "Geliştirici modu kapalı", 2.5f);
            }
            if (gelistirici && Girdi.Basildi(Tus.N))
            {
                if (ferman.SoruBekliyor) ferman.Atla();
                else if (haritaTiklamasiBekleniyor) haritaSonTiklama = haritaHedefi;
            }
        }

        /// <summary>Esc ya da Android "Geri" tuşu.</summary>
        void GeriTusu()
        {
            if (Pencere.AcikPencereyiKapat()) return;
            if (acikEkran != null)
            {
                if (acikEkran.Geri()) return;
                // Ana menüde geri: uygulamadan çıkış sorulur
                Pencere.Onay("Oyundan çıkılsın mı?", "Çık", Application.Quit);
                return;
            }
            OyundanCikmayiSor();
        }

        void OyundanCikmayiSor()
        {
            if (Durum == "MENU" || Durum == "GAME_OVER" || Durum == "VICTORY") { AnaMenuyeDon(); return; }
            Pencere.Onay("Ana menüye dönülsün mü?\nGeçtiğin duraklar kaydedildi; \"Devam Et\" ile sürdürebilirsin.", "Ana Menü", AnaMenuyeDon);
        }

        // =============================================================== YARDIMCILAR
        /// <summary>Listeyi karıştırır (Fisher–Yates yöntemi): sondan başa, her elemanı rastgele bir öncekiyle değiştir.</summary>
        public static List<T> Karistir<T>(List<T> liste)
        {
            var l = new List<T>(liste);
            for (int i = l.Count - 1; i > 0; i--)
            {
                int j = UnityEngine.Random.Range(0, i + 1);
                var t = l[i]; l[i] = l[j]; l[j] = t;
            }
            return l;
        }

        /// <summary>Bir durağın soru havuzundan bu sefer için soru seçer.
        /// Bir durakta en fazla bir harita sorusu ve bir sıralama sorusu olur.</summary>
        List<Soru> SorulariSec(Durak s)
        {
            var havuz = new List<Soru>(s.questions);
            if (Veri.Ayar.shuffleQuestions) havuz = Karistir(havuz);
            var secilen = new List<Soru>();
            var gorulen = new HashSet<string>();
            foreach (var q in havuz)
            {
                if (secilen.Count >= Veri.Ayar.questionsPerStage) break;
                if (q.type != "text" && gorulen.Contains(q.type)) continue;
                gorulen.Add(q.type);
                secilen.Add(q);
            }
            return secilen;
        }

        /// <summary>Ferman için şık listesi: sıralama sorusunda maddeler, yazılı soruda doğru + 3 yanlış.</summary>
        List<string> Siklar(Soru q)
        {
            if (q.HaritaSorusu) return null;
            if (q.SiralamaSorusu) { var l = new List<string>(); foreach (var m in q.items) l.Add(m.t); return Karistir(l); }
            if (q.choices.Length == 0) return null;
            return SikliSoru.SiklariKaristir(q);
        }

        string SiraliCevap(Soru q)
        {
            var l = new List<SiraMaddesi>(q.items);
            l.Sort((a, b) => a.y.CompareTo(b.y));
            return string.Join(" → ", l.ConvertAll(m => m.y + " " + m.t).ToArray());
        }

        void Yil(int y) { yil = y; hud.Yil(y); }
        float GecenSure { get { return Time.realtimeSinceStartup - baslangicZamani; } }

        // =============================================================== ANA MENÜ
        public void AnaMenuyeDon()
        {
            StopAllCoroutines();        // yürüyen bütün oyun akışını durdur
            Temizle();
            DurumDegistir("MENU");
            EkranGoster("menu");
            harita.HaritaKoy(Veri.Baslangic.map);
            harita.SancaklariTemizle();
            harita.TamaminiGoster(false);
            harita.Odakla(Veri.Baslangic.pos.V2);
            piyon.KonumAyarla(Veri.Baslangic.pos.V2);
            piyon.Goster(false);
            Yil(Veri.Baslangic.year);
            hud.Hukumdar(Veri.Baslangic.ruler);
            hud.Cizelge(-1, -1);
        }

        /// <summary>Yarıda kesilen animasyonların bıraktığı her şeyi temizler.</summary>
        void Temizle()
        {
            giris.Kes();
            ferman.HemenGizle();
            hud.KartiGizle(); hud.SeritGizle(); hud.HaritaSorusu(null);
            harita.HalkaGizle(); harita.AcilimiIptalEt(); harita.IsaretleriTemizle(); harita.Karart(false);
            savas.Temizle();
            piyon.Sifirla();
            haritaTiklamasiBekleniyor = false;
            SesliOkuma.Durdur();
        }

        // =============================================================== OYUNU BAŞLAT
        /// <summary>Oyunu başlatır. baslangicDurak: 0 = baştan; &gt;0 = o duraktan devam.</summary>
        public void OyunuBaslat(int baslangicDurak, bool girisiAtla)
        {
            StopAllCoroutines();
            Temizle();
            EkranGoster(null);
            if (baslangicDurak == 0)
            {
                puan = 0; dogru = 0; cevaplanan = 0; yanlislar = new List<GozdenGecir>(); ist = new OyunIstatistigi();
                ist.reached = ist.passed = Veri.Baslangic.year;
                baslangicZamani = Time.realtimeSinceStartup;
            }
            StartCoroutine(Calistir(baslangicDurak, girisiAtla));
        }

        /// <summary>Ana menüdeki "Devam Et": kayıtlı oyunu yükler.</summary>
        public void KayittanDevam()
        {
            var k = Depo.KayitliOyun();
            if (k == null) return;
            puan = k.score; dogru = k.correct; cevaplanan = k.answered;
            yanlislar = k.review ?? new List<GozdenGecir>();
            ist = k.st ?? new OyunIstatistigi();
            baslangicZamani = Time.realtimeSinceStartup - k.elapsed;
            if (!string.IsNullOrEmpty(k.diff)) ZorlukSec(k.diff);
            OyunuBaslat(k.stage, true);
        }

        /// <summary>Yenilgi ekranındaki "Bu Duraktan Devam": durağa girerken olan puana geri dönülür.</summary>
        public void DuraktanDevam()
        {
            if (durakBasi != null)
            {
                puan = durakBasi[0]; dogru = durakBasi[1]; cevaplanan = durakBasi[2];
                if (yanlislar.Count > durakBasi[3]) yanlislar.RemoveRange(durakBasi[3], yanlislar.Count - durakBasi[3]);
            }
            OyunuBaslat(durak, true);
        }

        IEnumerator Calistir(int baslangicDurak, bool girisiAtla)
        {
            harita.Karart(false);
            bool sinematik = baslangicDurak == 0 && !girisiAtla && Depo.Ayar().intro;
            if (sinematik)
            {
                DurumDegistir("CINEMATIC");
                // Sinematik ekranı kaplarken arkada harita hazırlanır
                HaritayiBaslangicaHazirla();
                yield return giris.Oynat(null);
            }
            piyon.Goster(true);
            can = HerkesTekCan ? 3 : Veri.Ayar.questionsPerStage;

            if (baslangicDurak == 0)
            {
                if (!sinematik) HaritayiBaslangicaHazirla();
                if (!girisiAtla)
                {
                    // ---- GİRİŞ FERMANI ----
                    DurumDegistir("INTRO");
                    harita.HalkaGoster(Veri.Baslangic.pos.V2);
                    yield return ferman.Ac("FERMAN – " + Veri.Baslangic.year + " " + Veri.Baslangic.place);
                    ferman.MetinKoy(Arayuz.Kacis(Veri.Baslangic.intro) + "\n\n<i><size=" + Mathf.RoundToInt(20 * Arayuz.YaziCarpani) + ">Komutan " +
                        Arayuz.Kacis(Veri.Baslangic.ruler) + " sancağı altında sefere çıkıyor. Her durakta fermanın sorusunu doğru cevaplarsan o toprak fethedilir. " +
                        (HerkesTekCan ? "Bütün sefer boyunca <b>3 hakkın</b> var." : "Her durakta <b>" + Veri.Ayar.questionsPerStage + " hakkın</b> var.") + "</size></i>");
                    SesliOkuma.Oku(Veri.Baslangic.intro);
                    yield return ferman.Eylem("Sefere Başla");
                    yield return ferman.Kapat();
                    harita.HalkaGizle();
                }
            }
            else
            {
                // ---- KAYITTAN DEVAM: önceki durağın sonundan başla ----
                var onceki = Veri.Duraklar[baslangicDurak - 1];
                harita.HaritaKoy(onceki.map);
                harita.SancaklariTemizle(); // haritalar fethedilen yerleri zaten gösteriyor
                piyon.KonumAyarla(onceki.target.V2);
                harita.Odakla(onceki.target.V2);
                Yil(onceki.year); hud.Hukumdar(onceki.ruler);
                hud.Puan(puan, true);
                hud.Cizelge(baslangicDurak, baslangicDurak);
            }

            for (int i = baslangicDurak; i < Veri.Duraklar.Length; i++)
            {
                bool basarili = false;
                yield return DurakOyna(i, b => basarili = b);
                if (!basarili)
                {
                    yield return YenilgiEfekti(i);
                    OyunBitti(i);
                    yield break;
                }
            }
            yield return Zafer();
        }

        void HaritayiBaslangicaHazirla()
        {
            harita.SancaklariTemizle();
            harita.HaritaKoy(Veri.Baslangic.map);
            piyon.KonumAyarla(Veri.Baslangic.pos.V2);
            harita.Odakla(Veri.Baslangic.pos.V2);
            Yil(Veri.Baslangic.year); hud.Hukumdar(Veri.Baslangic.ruler);
            hud.Puan(0, true);
            hud.Cizelge(0, 0);
        }

        // =============================================================== BİR DURAK
        IEnumerator DurakOyna(int i, Action<bool> sonuc)
        {
            var s = Veri.Duraklar[i];
            durak = i;
            durakBasi = new[] { puan, dogru, cevaplanan, yanlislar.Count };
            OyunuKaydet(i);
            ist.reached = s.year;

            // ---- YÜRÜYÜŞ ----
            DurumDegistir("MARCH");
            harita.SancaklariSoldur();
            hud.Cizelge(i, i + 1, 0);
            hud.Serit(s.year + " – " + s.YuruyusYazisi);
            SesYoneticisi.Cal("march");
            harita.HalkaGoster(s.target.V2);
            harita.Odakla(piyon.Konum, true);
            yield return new WaitForSeconds(Mathf.Max(Veri.Ayar.bannerMs, harita.Kaplama ? 700 : 0) / 1000f);
            int baslangicYili = yil;
            var yol = new List<Nokta>(s.path) { s.target };
            yield return piyon.Yuru(yol, Veri.Ayar.marchSpeed, t =>
            {
                harita.Odakla(piyon.Konum);
                Yil(Mathf.RoundToInt(Mathf.Lerp(baslangicYili, s.year, t)));
                hud.Cizelge(i, i + 1, t);
            });
            Yil(s.year);
            hud.SeritGizle();
            harita.HalkaGizle();

            // ---- SAVAŞ + SORULAR ----
            if (s.questions.Length > 0)
            {
                if (s.type != "interlude")
                {
                    DurumDegistir("BATTLE");
                    yield return savas.Oynat(s.type, s.target.V2, Veri.Ayar.battleMs / 1000f, s.siege);
                }
                bool kazandi = false;
                yield return SorulariSor(s, i, b => kazandi = b);
                if (!kazandi) { sonuc(false); yield break; }
            }
            else yield return new WaitForSeconds(0.3f);

            // ---- FETİH: yeni harita dairesel açılır ----
            DurumDegistir("CONQUEST_TRANSITION");
            yield return harita.Ac(s.map, s.target.V2, Veri.Ayar.transitionMs / 1000f);
            hud.Hukumdar(s.ruler);
            hud.Cizelge(i + 1, i + 1);
            ist.passed = s.year;
            if (s.lost.Length > 0) harita.SancakDevir(s.lost);
            bool son = i == Veri.Duraklar.Length - 1;
            if ((s.type == "battle" || s.type == "peace") && !son)
            {
                harita.SancakDik(s.target.V2, s.year.ToString());
                savas.Fetih(s.target.V2, s.type == "peace" ? "BARIŞLA KATILDI" : "FETHEDİLDİ");
                yield return new WaitForSeconds(1.1f);
            }
            if (!son)
            {
                // ---- BİLGİ KARTI ----
                DurumDegistir("STAGE_INFO");
                float sure = Veri.Ayar.infoCardMs / 1000f * (s.type == "interlude" ? 1.4f : 1f);
                yield return hud.BilgiKarti(s, Veri.Duraklar[i + 1], sure);
            }
            sonuc(true);
        }

        // ---- harita sorusu için tıklama bekleme ----
        bool haritaTiklamasiBekleniyor;
        Vector2? haritaSonTiklama;
        Vector2 haritaHedefi;
        void HaritayaTiklandi(Vector2 p)
        {
            if (haritaTiklamasiBekleniyor) { haritaSonTiklama = p; return; }
            if (gelistirici) Pencere.Bildir("Harita koordinatı: {\"x\": " + p.x + ", \"y\": " + p.y + "}", 4);
        }

        /// <summary>Haritada işaretleme: ferman gizlenir, öğrenci haritada bir yere dokunur.</summary>
        IEnumerator HaritadaIsaretle(Soru q, Action<bool, Vector2> sonuc)
        {
            hud.HaritaSorusu(q.q);
            harita.TamaminiGoster(true, true);  // telefonda haritanın tamamı görünsün
            ferman.Gizlen(true);
            haritaHedefi = q.at.V2;
            haritaSonTiklama = null;
            haritaTiklamasiBekleniyor = true;
            while (haritaSonTiklama == null) yield return null;
            haritaTiklamasiBekleniyor = false;
            hud.HaritaSorusu(null);
            var p = haritaSonTiklama.Value;
            float r = q.r > 0 ? q.r : 80;
            sonuc((p - q.at.V2).sqrMagnitude <= r * r, p);   // dokunulan yer doğru dairenin içinde mi?
        }

        IEnumerator SorulariSor(Durak s, int i, Action<bool> sonuc)
        {
            var sorular = SorulariSec(s);
            int toplam = sorular.Count, yanlisBurada = 0;
            yield return ferman.Ac("FERMAN – " + s.year + " " + s.place);
            for (int k = 0; ; k++)
            {
                if (k >= toplam)
                {
                    if (HerkesTekCan && can > 0) k = 0; // tek can modunda sorular biterse başa dön
                    else break;
                }
                var q = sorular[k % toplam];
                int deneme = yanlisBurada;  // bu duraktaki kaçıncı deneme (0'dan başlar)
                string gosterilen = q.SiralamaSorusu ? SiraliCevap(q) : q.GosterilenCevap;
                string mod = q.HaritaSorusu ? "map" : q.SiralamaSorusu ? "order" : Zorluk == "kolay" ? "choice" : "text";
                DurumDegistir("QUESTION");
                ferman.SoruKoy(q.q, Mathf.Min(deneme + 1, toplam), toplam, Siklar(q), mod);
                if (HerkesTekCan) ferman.MuhurleriGoster(3, 3 - can); else ferman.MuhurleriGoster(toplam, yanlisBurada);
                SesliOkuma.Oku(ferman.KonusmaMetni());

                yield return ferman.Sor();
                bool atlandi = ferman.Atlandi, dogruMu;
                string seninCevabin = ferman.Cevap;
                if (atlandi) dogruMu = true;
                else if (q.HaritaSorusu)
                {
                    bool ok = false; Vector2 nokta = Vector2.zero;
                    yield return HaritadaIsaretle(q, (b, p) => { ok = b; nokta = p; });
                    dogruMu = ok;
                    harita.Isaretle(nokta, ok ? HaritaGorunumu.IsaretTuru.Dogru : HaritaGorunumu.IsaretTuru.Yanlis);
                    harita.Isaretle(q.at.V2, HaritaGorunumu.IsaretTuru.Cevap, q.r > 0 ? q.r : 80, q.a);
                    SesYoneticisi.Cal("seal");
                    yield return new WaitForSeconds(1.5f);
                    ferman.Gizlen(false);
                    harita.IsaretleriTemizle();
                    harita.TamaminiGoster(false, true);
                    seninCevabin = ok ? q.a : "haritada başka bir yer";
                    ist.mapAsked++; if (ok) ist.mapOk++;
                }
                else if (q.SiralamaSorusu)
                {
                    var istenen = new List<SiraMaddesi>(q.items);
                    istenen.Sort((a, b) => a.y.CompareTo(b.y));
                    var istenenSira = istenen.ConvertAll(m => m.t);
                    dogruMu = string.Join("|", ferman.SiraCevabi.ToArray()) == string.Join("|", istenenSira.ToArray());
                    seninCevabin = string.Join(" → ", ferman.SiraCevabi.ToArray());
                    ferman.SiraIsaretle(istenenSira);
                    ist.orderAsked++; if (dogruMu) ist.orderOk++;
                }
                else
                {
                    // Şıktan seçildiyse birebir karşılaştır; yazıldıysa esnek kontrol (CevapKontrol)
                    dogruMu = ferman.SonCevapSiktan ? seninCevabin == gosterilen : CevapKontrol.Dogru_mu(seninCevabin, q.answers);
                }
                bool yarim = Zorluk == "kolay" || ferman.IpucuKullanildi;
                if (ferman.IpucuKullanildi) ist.hints++;
                string neden = string.IsNullOrEmpty(q.why) ? s.info : q.why;
                if (!atlandi) cevaplanan++;
                // İlk denemenin sonucu (rapor ve rozetler için)
                if (deneme == 0 && !ist.ilkDenemeDogru.Contains(s.year) && !ist.ilkDenemeYanlis.Contains(s.year))
                {
                    if (dogruMu && !atlandi) ist.ilkDenemeDogru.Add(s.year); else ist.ilkDenemeYanlis.Add(s.year);
                }
                // Yazılı sorular Tekrar listesine eklenir / doğru bilinince çıkarılır
                if (!atlandi && q.YaziSorusu) { if (dogruMu) Depo.YanlisSil(s.year, q.q); else Depo.YanlisEkle(s.year, q.q); }

                if (dogruMu)
                {
                    // ---- DOĞRU ----
                    DurumDegistir("CORRECT");
                    int kazanc = atlandi ? 0 : (deneme < PUANLAR.Length ? PUANLAR[deneme] : 10);
                    if (yarim) kazanc = Mathf.RoundToInt(kazanc / 2f);
                    if (!atlandi) dogru++;
                    SesYoneticisi.Cal("correct");
                    savas.KenarIsigi(true);
                    ferman.SonucGoster(true, "Cevap: <b>" + Arayuz.Kacis(gosterilen) + "</b>\n<i>" + Arayuz.Kacis(neden) + "</i>\n<b><color=" +
                        Arayuz.RenkKodu(Varliklar.DogruRengi) + ">" + (atlandi ? "(Atlandı – geliştirici modu)" : "+" + kazanc + " puan") + "</color></b>", gosterilen);
                    SesliOkuma.Oku("Doğru! " + neden);
                    puan += kazanc;
                    hud.Puan(puan);
                    string etiket = s.type == "peace" ? "Topraklara Kat" : (s.type == "defeat" || s.type == "interlude") ? "Devam" : (i == Veri.Duraklar.Length - 1 ? "Fethet!" : "Fethet");
                    yield return ferman.Eylem(etiket);
                    yield return ferman.Kapat();
                    sonuc(true);
                    yield break;
                }

                // ---- YANLIŞ ----
                DurumDegistir("WRONG");
                SesYoneticisi.Cal("wrong");
                savas.KenarIsigi(false); harita.Sars(8);
                yanlisBurada++;
                if (HerkesTekCan) can--;
                ferman.MuhurKaybet();
                yanlislar.Add(new GozdenGecir { year = s.year, place = s.place, q = q.q, a = gosterilen, your = seninCevabin, why = neden });
                bool bitti = HerkesTekCan ? can <= 0 : yanlisBurada >= toplam;
                ferman.SonucGoster(false, "<size=" + Mathf.RoundToInt(18 * Arayuz.YaziCarpani) + ">Senin cevabın: " + Arayuz.Kacis(seninCevabin) + "</size>\nDoğru cevap: <b>" +
                    Arayuz.Kacis(gosterilen) + "</b>\n<i>" + Arayuz.Kacis(neden) + "</i>" + (bitti ? "\n<b>Hakların tükendi.</b>" : ""), gosterilen);
                SesliOkuma.Oku("Yanlış. Doğru cevap: " + gosterilen + ". " + neden);
                if (bitti)
                {
                    yield return ferman.Eylem("Devam", 0, true);
                    yield return ferman.Kapat();
                    sonuc(false);
                    yield break;
                }
                yield return ferman.Eylem("Sıradaki Soru", Veri.Ayar.wrongDelayMs / 1000f, true);
            }
            yield return ferman.Kapat();
            sonuc(false);
        }

        // =============================================================== OYUN SONU
        /// <summary>Haklar bitince: savaş kaybedilir, harita kararır.</summary>
        IEnumerator YenilgiEfekti(int i)
        {
            var s = Veri.Duraklar[i];
            DurumDegistir("CINEMATIC");
            savas.Duman(s.target.V2, 7, true);
            savas.Parla(new Color(0.6f, 0, 0, 0.5f)); harita.Sars(16, 0.6f);
            SesYoneticisi.Cal("break"); SesYoneticisi.Cal("boom");
            harita.Karart(true);
            yield return new WaitForSeconds(1.5f);
        }

        void OyunBitti(int i)
        {
            DurumDegistir("GAME_OVER");
            var s = Veri.Duraklar[i];
            OyunuSonlandir(false);
            SonOyun.durakYili = s.year; SonOyun.durakYeri = s.place;
            EkranGoster("yenilgi");
            SesYoneticisi.Cal("break");
        }

        IEnumerator Zafer()
        {
            DurumDegistir("VICTORY");
            var s = Veri.Duraklar[Veri.Duraklar.Length - 1];
            harita.Odakla(s.target.V2, true);
            harita.SancakDik(s.target.V2 + new Vector2(45, 45), "zafer", true);
            SesYoneticisi.Cal("fanfare");
            savas.Fetih(s.target.V2, "İSTANBUL FETHEDİLDİ");
            savas.HavaiFisek(s.target.V2, 9, 520);
            yield return new WaitForSeconds(3.9f);
            OyunuSonlandir(true);
            Depo.KaydiSil();
            EkranGoster("zafer");
        }

        /// <summary>Yarım kalan oyunu kaydeder (uygulama kapansa da "Devam Et" ile sürer).</summary>
        void OyunuKaydet(int i)
        {
            if (i <= 0) return; // ilk durakta kaydedilecek ilerleme yok
            Depo.OyunuKaydet(new OyunKaydi
            {
                stage = i, score = puan, correct = dogru, answered = cevaplanan, review = new List<GozdenGecir>(yanlislar),
                elapsed = GecenSure, diff = Zorluk, st = ist, who = Depo.ProfilAnahtari(), mode = Veri.Ayar.mode
            });
        }

        /// <summary>Verilen yıllar arasındaki (sorusu olan) durakların hepsi ilk denemede bilindi mi?</summary>
        bool HepsiIlkDenemede(int a, int b)
        {
            foreach (var s in Veri.Duraklar)
                if (s.year >= a && s.year <= b && s.questions.Length > 0 && !ist.ilkDenemeDogru.Contains(s.year)) return false;
            return true;
        }

        /// <summary>Oyun sonu: sonucu kaydeder, Şeref Defteri'ne yazar, rozetleri verir.</summary>
        void OyunuSonlandir(bool bitti)
        {
            int saniye = Mathf.RoundToInt(GecenSure);
            var konular = yanlislar.ConvertAll(r => r.year + " " + r.q);
            Depo.SonucEkle(new SonucKaydi { type = "oyun", diff = Zorluk, score = puan, correct = dogru, total = cevaplanan, reached = ist.reached, secs = saniye, done = bitti, wrong = konular, mode = Veri.Ayar.mode });
            int sira = Depo.SkorEkle(new SkorKaydi { name = Depo.ProfilEtiketi(), score = puan, diff = Zorluk, secs = saniye, done = bitti, reached = ist.reached });

            var rozetler = new List<string>();
            if (HepsiIlkDenemede(1326, 1354)) rozetler.Add("kurulus");
            if (HepsiIlkDenemede(1354, 1389)) rozetler.Add("rumeli");
            if (ist.passed >= 1413) rozetler.Add("fetret");
            if (bitti)
            {
                rozetler.Add("fatih");
                if (yanlislar.Count == 0) rozetler.Add("hatasiz");
                if (Zorluk == "zor") { rozetler.Add("zor"); if (ist.hints == 0) rozetler.Add("ipucusuz"); }
            }
            if (ist.mapAsked >= 3 && ist.mapOk == ist.mapAsked) rozetler.Add("harita");
            if (ist.orderAsked >= 2 && ist.orderOk == ist.orderAsked) rozetler.Add("kronoloji");
            var yeni = Depo.RozetVer(rozetler);

            SonOyun = new OyunOzeti
            {
                bitti = bitti, puan = puan, dogru = dogru, cevaplanan = cevaplanan, sira = sira, saniye = saniye, zorluk = Zorluk,
                tarih = DateTime.Now, ist = ist, yanlislar = new List<GozdenGecir>(yanlislar), yeniRozetler = yeni
            };
        }
    }
}
