// =====================================================================================
//  AnaMenu.cs
//  ---------------------------------------------------------------------------------
//  Oyunun açılış ekranı. İki sütundan oluşur:
//    SOL : tuğra, oyun adı, öğrenci adı ve sınıfı, zorluk seçimi (Kolay/Zor),
//          büyük "Oyna" düğmesi ve (yarım kalmış oyun varsa) "Devam Et".
//    SAĞ : diğer bölümler – Ön/Son Test, Tekrar, Ansiklopedi, Şeref Defteri,
//          Nasıl Oynanır, Ayarlar, Hakkında, Öğretmen.
//  Arka planda korlar süzülür.
//
//  Öğrenci adı ve sınıfı yazıldıkça kaydedilir (Depo.ProfilKaydet). Rozetler, yanlışlar ve
//  test sonuçları bu ada göre tutulur; aynı bilgisayarı birden çok öğrenci kullanabilir.
// =====================================================================================
using UnityEngine;
using UnityEngine.UI;

namespace KurulustanFethe
{
    public class AnaMenu : Ekran
    {
        public override string Ad { get { return "menu"; } }

        InputField adKutusu, sinifKutusu;
        Dugme kolay, zor, devam, tekrar, sesDugmesi;
        Text devamBilgi;
        Korlar korlar;

        protected override void Kur()
        {
            ArkaPlan("menu_arka_plan");
            // Arka plan resminin üstüne hafif karartma: yazılar okunaklı olsun
            var karart = Arayuz.Renkli(kok, new Color(0.05f, 0.02f, 0.01f, 0.35f), "Karartma");
            Arayuz.Doldur(karart.rectTransform);
            korlar = Korlar.Olustur(kok, 45, 0.8f);

            var sutunlar = Arayuz.Kutu("Sutunlar", kok);
            Arayuz.Doldur(sutunlar, 16);
            var h = Arayuz.YatayDuzen(sutunlar.gameObject, 40);
            h.childForceExpandHeight = false;

            // ---------------- SOL SÜTUN ----------------
            var sol = Arayuz.Kutu("Sol", sutunlar);
            Arayuz.DikeyDuzen(sol.gameObject, 10, null, TextAnchor.MiddleCenter, false);
            Arayuz.Boyut(sol.gameObject, 470);

            var tugra = Arayuz.Resim(sol, Varliklar.Gorsel("tugra"), new Color(1, 0.95f, 0.85f, 0.95f), "Tugra");
            tugra.preserveAspect = true;
            Arayuz.Boyut(tugra.gameObject, 150, 86);
            var baslik = Arayuz.Yazi(sol, "Kuruluştan Fethe", 54, Varliklar.AltinAcik, TextAnchor.MiddleCenter, true);
            Arayuz.Boyut(baslik.gameObject, 470, 64);
            Arayuz.Kontur(baslik, Varliklar.Renk("#3a1f05"), 2); Arayuz.Golge(baslik, 4, 0.9f);
            var alt = Arayuz.Yazi(sol, "1299 – 1453 · Söğüt'ten İstanbul'a", 20, Varliklar.Renk("#e9c98a"), TextAnchor.MiddleCenter, false, true);
            Arayuz.Boyut(alt.gameObject, 470, 28); Arayuz.Golge(alt, 2, 0.9f);

            // Öğrenci adı + sınıf
            var kim = Arayuz.Kutu("Ogrenci", sol);
            Arayuz.YatayDuzen(kim.gameObject, 10);
            adKutusu = Arayuz.Giris(kim, "Adın Soyadın", 20, 300, 50);
            sinifKutusu = Arayuz.Giris(kim, "Sınıf", 20, 110, 50);
            adKutusu.characterLimit = 40; sinifKutusu.characterLimit = 20;
            adKutusu.onValueChanged.AddListener(_ => ProfilKaydet());
            sinifKutusu.onValueChanged.AddListener(_ => ProfilKaydet());

            // Zorluk seçimi
            var zorluk = Arayuz.Kutu("Zorluk", sol);
            Arayuz.YatayDuzen(zorluk.gameObject, 10);
            kolay = Arayuz.Dugme(zorluk, "Kolay · şıklı", DugmeTuru.Duz, () => oyun.ZorlukSec("kolay"), 205, 46, 18);
            zor = Arayuz.Dugme(zorluk, "Zor · yazılı", DugmeTuru.Duz, () => oyun.ZorlukSec("zor"), 205, 46, 18);

            var oyna = Arayuz.Dugme(sol, "Oyna", DugmeTuru.Yesil, () => { ProfilKaydet(); oyun.OyunuBaslat(0, false); }, 290, 100, 28);
            devam = Arayuz.Dugme(sol, "Devam Et", DugmeTuru.Kirmizi, () => { ProfilKaydet(); oyun.KayittanDevam(); }, 250, 70, 21);
            devamBilgi = Arayuz.Yazi(sol, "", 16, Varliklar.Renk("#e9c98a"), TextAnchor.MiddleCenter, false, true);
            Arayuz.Boyut(devamBilgi.gameObject, 470, 22); Arayuz.Golge(devamBilgi, 2, 0.9f);

            // ---------------- SAĞ SÜTUN ----------------
            var sag = Arayuz.Kutu("Sag", sutunlar);
            var izgara = sag.gameObject.AddComponent<GridLayoutGroup>();
            izgara.cellSize = new Vector2(230, 66);
            izgara.spacing = new Vector2(14, 12);
            izgara.constraint = GridLayoutGroup.Constraint.FixedColumnCount;
            izgara.constraintCount = 2;
            izgara.childAlignment = TextAnchor.MiddleCenter;
            Arayuz.Boyut(sag.gameObject, 474, 4 * 66 + 3 * 12);

            Arayuz.Dugme(sag, "Ön / Son Test", DugmeTuru.Yesil, () => { ProfilKaydet(); oyun.EkranGoster("test"); }, 230, 66, 19);
            tekrar = Arayuz.Dugme(sag, "Tekrar", DugmeTuru.Yesil, () => { ProfilKaydet(); oyun.EkranGoster("tekrar"); }, 230, 66, 19);
            Arayuz.Dugme(sag, "Ansiklopedi", DugmeTuru.Yesil, () => oyun.EkranGoster("ansiklopedi"), 230, 66, 19);
            Arayuz.Dugme(sag, "Şeref Defteri", DugmeTuru.Yesil, () => { ProfilKaydet(); oyun.EkranGoster("seref"); }, 230, 66, 19);
            Arayuz.Dugme(sag, "Nasıl Oynanır", DugmeTuru.Kirmizi, () => oyun.EkranGoster("nasil"), 230, 66, 19);
            Arayuz.Dugme(sag, "Ayarlar", DugmeTuru.Kirmizi, () => oyun.EkranGoster("ayarlar"), 230, 66, 19);
            Arayuz.Dugme(sag, "Hakkında", DugmeTuru.Kirmizi, () => oyun.EkranGoster("hakkinda"), 230, 66, 19);
            Arayuz.Dugme(sag, "Öğretmen", DugmeTuru.Kirmizi, () => oyun.EkranGoster("ogretmen"), 230, 66, 19);

            // Sağ üstte ses düğmesi
            sesDugmesi = Arayuz.Dugme(kok, "Ses", DugmeTuru.Madalyon, SesYoneticisi.SesAcKapa, 56, 56, 13);
            Arayuz.Yerlestir((RectTransform)sesDugmesi.transform, new Vector2(1, 1), new Vector2(-14, -14), new Vector2(56, 56));
            SesYoneticisi.SesDegisti += SesGuncelle;
            SesGuncelle();

            var p = Depo.Profil();
            adKutusu.text = p.name; sinifKutusu.text = p.cls;
        }

        void OnDestroy() { SesYoneticisi.SesDegisti -= SesGuncelle; }

        void SesGuncelle()
        {
            sesDugmesi.Arka.sprite = Varliklar.Gorsel(SesYoneticisi.Sessiz ? "madalyon_kirmizi" : "madalyon_yesil");
            sesDugmesi.Yazi = SesYoneticisi.Sessiz ? "Kapalı" : "Ses";
        }

        void ProfilKaydet()
        {
            Depo.ProfilKaydet(adKutusu.text, sinifKutusu.text);
            DevamGuncelle();
        }

        public override void Ac()
        {
            korlar.Baslat();
            ZorlukGoster(oyun.Zorluk);
            DevamGuncelle();
            int n = TekrarEkrani.YanlisSayisi();
            tekrar.Yazi = n > 0 ? "Tekrar (" + n + ")" : "Tekrar";
        }

        void OnDisable() { if (korlar != null) korlar.Durdur(); }

        /// <summary>Seçili zorluğun düğmesini vurgular.</summary>
        public void ZorlukGoster(string z)
        {
            kolay.Arka.color = z == "kolay" ? new Color(0.95f, 0.84f, 0.49f, 1f) : new Color(1f, 0.97f, 0.88f, 0.6f);
            zor.Arka.color = z == "zor" ? new Color(0.95f, 0.84f, 0.49f, 1f) : new Color(1f, 0.97f, 0.88f, 0.6f);
        }

        void DevamGuncelle()
        {
            var k = Depo.KayitliOyun();
            bool var_ = k != null && k.stage > 0 && k.stage < Veri.Duraklar.Length && k.who == Depo.ProfilAnahtari();
            devam.gameObject.SetActive(var_);
            devamBilgi.gameObject.SetActive(var_);
            if (var_) devamBilgi.text = "Kaldığın yer: " + Veri.Duraklar[k.stage].year + " · " + Veri.Duraklar[k.stage].place;
        }

        public override bool Geri() { return false; } // ana menüde geri: uygulamadan çıkış sorulur
    }
}
