/*
 * Kuruluştan Fethe – durak verileri
 * ---------------------------------
 * Bütün koordinatlar 1536×1024 harita uzayındadır.
 * Rumeli savaşları (Çirmen, Kosova, Çamurlu) haritanın sol kenarındaki "Rumeli" işaretinde ({x:36, y:132}) yapılır.
 * Koordinatları düzeltmek için oyunda "D" tuşuyla geliştirici modunu açın,
 * haritaya tıklayın; tıklanan nokta ekranda ve konsolda {x, y} olarak yazar.
 *
 * Alanlar:
 *   year, place, type ("battle" | "peace" | "defeat" | "interlude"), ruler,
 *   target {x,y}, path [{x,y}, {x,y, sea:true} ...], map, info, questions
 *   march  (isteğe bağlı) : yürüyüş sırasında üst şeritte görünen yazı
 *   lost   (isteğe bağlı) : bu durakta kaybedilen eski durakların yılları (sancakları kaldırılır)
 *   questions[].a (isteğe bağlı) : ekranda gösterilecek doğru cevap yazımı
 *   questions[].answers : kabul edilen bütün yazımlar (büyük/küçük harf, Türkçe harf,
 *                         "bey/gazi/paşa/savaşı..." gibi ekler otomatik olarak yok sayılır)
 */

window.CONFIG = {
  questionsPerStage: 3,
  mode: "perStage",        // "perStage": her durakta 3 hak | "global": oyun boyunca toplam 3 can
  marchSpeed: 180,         // piyon hızı (harita pikseli / saniye)
  battleMs: 1500,          // kılıç / mühür animasyonu süresi
  transitionMs: 1800,      // harita geçişi (dairesel maske) süresi
  infoCardMs: 6000,        // bilgi kartının kendiliğinden kapanma süresi
  bannerMs: 900,           // yürüyüşten önce üst şeridin görünme süresi
  wrongDelayMs: 0,         // 0: yanlış cevaptan sonra "Sıradaki Soru" düğmesi beklenir; >0: bu kadar ms sonra kendiliğinden geçer
  volume: 0.25             // varsayılan ses düzeyi (0–1)
};

window.START = { year: 1299, map: "assets/maps/osmanli_1299.png", pos: {x: 775, y: 444},
  ruler: "Osman Bey",
  place: "Söğüt",
  intro: "1299: Söğüt ve Domaniç çevresinde kurulan Osmanlı Beyliği, Bizans sınırında genişlemeye hazırlanıyor." };

window.STAGES = [
 { year: 1326, place: "Bursa", type: "battle", ruler: "Orhan Bey", target: {x: 522, y: 308},
   march: "Bursa'ya sefer",
   path: [{x: 700, y: 380}, {x: 600, y: 330}], map: "assets/maps/osmanli_1326.png",
   info: "Bursa uzun bir kuşatmadan sonra 1326'da alındı ve Osmanlı'nın başkenti oldu.",
   questions: [
    { q: "Bursa'yı fetheden ve aynı yıl beyliğin başına geçen Osmanlı hükümdarı kimdir?", a: "Orhan Bey (Orhan Gazi)", answers: ["orhan", "orhan bey", "orhan gazi"] },
    { q: "Bursa hangi yıl fethedildi?", a: "1326", answers: ["1326"] },
    { q: "Bursa'nın fethinden sonra Osmanlı'nın yeni başkenti hangi şehir oldu?", a: "Bursa", answers: ["bursa"] } ] },

 { year: 1337, place: "İznik ve İzmit", type: "battle", ruler: "Orhan Bey", target: {x: 652, y: 244},
   march: "İznik ve İzmit'e sefer",
   path: [{x: 626, y: 285}], map: "assets/maps/osmanli_1337.png",
   info: "1329 Palekanon (Maltepe) zaferinin ardından İznik 1331'de, İzmit 1337'de alındı.",
   questions: [
    { q: "Orhan Bey'in 1329'da Bizans ordusunu yendiği savaşın adı nedir?", a: "Palekanon (Maltepe) Savaşı", answers: ["palekanon", "maltepe", "pelekanon"] },
    { q: "İlk Osmanlı medresesi hangi şehirde açıldı?", a: "İznik", answers: ["iznik"] },
    { q: "İzmit'in fethiyle Osmanlı'ya katılan bölgenin adı nedir?", a: "Kocaeli", answers: ["kocaeli"] } ] },

 { year: 1345, place: "Karesi", type: "battle", ruler: "Orhan Bey", target: {x: 285, y: 378},
   march: "Karesi'ye sefer",
   path: [{x: 420, y: 330}], map: "assets/maps/osmanli_1345.png",
   info: "Karesi, Osmanlı topraklarına katılan ilk Türk beyliğidir. Böylece Osmanlı Çanakkale Boğazı'na ulaştı.",
   questions: [
    { q: "Osmanlı topraklarına katılan ilk Türk beyliği hangisidir?", a: "Karesioğulları", answers: ["karesi", "karesiogullari"] },
    { q: "Karesi Beyliği'nin merkezi hangi şehirdi?", a: "Balıkesir", answers: ["balikesir"] },
    { q: "Karesi'nin alınmasıyla Osmanlı hangi boğazın kıyısına ulaştı?", a: "Çanakkale Boğazı", answers: ["canakkale", "canakkale bogazi"] } ] },

 { year: 1354, place: "Gelibolu", type: "battle", ruler: "Orhan Bey", target: {x: 45, y: 238},
   march: "Gelibolu'ya geçiş",
   path: [{x: 120, y: 300}, {x: 45, y: 273, sea: true}], map: "assets/maps/osmanli_1354.png",
   info: "1352'de Çimpe Kalesi alındı. 1354 depreminde surları yıkılan Gelibolu ele geçirildi ve Rumeli'ye geçiş başladı.",
   questions: [
    { q: "Osmanlı'nın Rumeli'de aldığı ilk kale hangisidir?", a: "Çimpe Kalesi", answers: ["cimpe", "cimpe kalesi"] },
    { q: "Rumeli'ye geçişe öncülük eden Orhan Bey'in oğlu kimdir?", a: "Süleyman Paşa", answers: ["suleyman", "suleyman pasa"] },
    { q: "1354'te depremle surları yıkılınca alınan şehir hangisidir?", a: "Gelibolu", answers: ["gelibolu"] } ] },

 { year: 1362, place: "Edirne", type: "battle", ruler: "I. Murad", target: {x: 110, y: 88},
   march: "Edirne'ye sefer",
   path: [{x: 90, y: 165}], map: "assets/maps/osmanli_1362.png",
   info: "Edirne Lala Şahin Paşa komutasında alındı (tarihi tartışmalı: 1361-1369) ve sonra başkent oldu.",
   questions: [
    { q: "Edirne'yi fetheden Osmanlı komutanı kimdir?", a: "Lala Şahin Paşa", answers: ["lala sahin", "lala sahin pasa"] },
    { q: "1362'de tahta çıkan Osmanlı hükümdarı kimdir?", a: "I. Murad (Hüdavendigâr)", answers: ["1 murad", "murad", "murat", "1 murat", "murad hudavendigar", "1 murad hudavendigar", "hudavendigar"] },
    { q: "Rumeli'deki toprakları yönetmek için kurulan ilk beylerbeyliğin adı nedir?", a: "Rumeli Beylerbeyliği", answers: ["rumeli", "rumeli beylerbeyligi"] } ] },

 { year: 1371, place: "Çirmen", type: "battle", ruler: "I. Murad", target: {x: 36, y: 132},
   march: "Rumeli'ye sefer: Çirmen",
   path: [{x: 70, y: 110}], map: "assets/maps/osmanli_1371.png",
   info: "Meriç kıyısındaki Çirmen Savaşı'nda Sırp ordusu yenildi ve Balkanlar'ın yolu açıldı.",
   questions: [
    { q: "1371'de Sırp ordusunun yenildiği savaşın adı nedir?", a: "Çirmen (Sırpsındığı II) Savaşı", answers: ["cirmen"] },
    { q: "Çirmen Savaşı hangi nehrin kıyısında yapıldı?", a: "Meriç Nehri", answers: ["meric", "meric nehri"] },
    { q: "Sırpsındığı Savaşı'nda Osmanlı ordusunu yöneten komutan kimdir?", a: "Hacı İlbey", answers: ["haci ilbey", "haci il bey"] } ] },

 { year: 1381, place: "Kütahya", type: "peace", ruler: "I. Murad", target: {x: 512, y: 470},
   march: "Kütahya'ya yolculuk",
   path: [{x: 80, y: 165}, {x: 50, y: 235}, {x: 190, y: 320, sea: true}, {x: 400, y: 340}], map: "assets/maps/osmanli_1381.png",
   info: "Germiyan topraklarının bir kısmı Yıldırım Bayezid'in Devlet Hatun ile evliliğinde çeyiz olarak, Hamid'in şehirleri ise satın alınarak Osmanlı'ya katıldı.",
   questions: [
    { q: "Germiyan topraklarının bir kısmı Osmanlı'ya hangi yolla geçti?", a: "Çeyiz (evlilik) yoluyla", answers: ["ceyiz", "evlilik", "ceyiz yoluyla", "evlilik yoluyla"] },
    { q: "Germiyanoğulları Beyliği'nin merkezi hangi şehirdi?", a: "Kütahya", answers: ["kutahya"] },
    { q: "Hamidoğulları'nın şehirleri Osmanlı'ya hangi yolla geçti?", a: "Satın alma yoluyla", answers: ["satin alma", "satin alinarak", "satin alma yoluyla", "para", "satis"] } ] },

 { year: 1389, place: "Kosova", type: "battle", ruler: "I. Murad → Yıldırım Bayezid", target: {x: 36, y: 132},
   march: "Rumeli'ye sefer: Kosova",
   path: [{x: 300, y: 330}, {x: 190, y: 320}, {x: 50, y: 235, sea: true}, {x: 80, y: 165}], map: "assets/maps/osmanli_1389.png",
   info: "I. Kosova Savaşı kazanıldı ama Sultan I. Murad savaş alanında şehit edildi. Yerine Yıldırım Bayezid geçti.",
   questions: [
    { q: "1389'da Balkan ittifakının yenildiği savaşın adı nedir?", a: "I. Kosova Savaşı", answers: ["kosova", "1 kosova"] },
    { q: "Kosova Savaşı'nda şehit olan Osmanlı hükümdarı kimdir?", a: "I. Murad (Hüdavendigâr)", answers: ["1 murad", "murad", "murat", "1 murat", "murad hudavendigar", "1 murad hudavendigar", "hudavendigar"] },
    { q: "Kosova Savaşı'ndan sonra tahta çıkan hükümdar kimdir?", a: "Yıldırım Bayezid", answers: ["yildirim bayezid", "bayezid", "1 bayezid", "yildirim beyazit", "beyazit", "yildirim"] } ] },

 { year: 1397, place: "Konya (Karaman)", type: "battle", ruler: "Yıldırım Bayezid", target: {x: 866, y: 538},
   march: "Karaman'a sefer",
   path: [{x: 80, y: 165}, {x: 50, y: 235}, {x: 190, y: 320, sea: true}, {x: 520, y: 470}, {x: 700, y: 520}], map: "assets/maps/osmanli_1397.png",
   info: "Yıldırım Bayezid batı Anadolu beyliklerini ve Karaman'ı topraklarına katarak Anadolu'da siyasi birliği büyük ölçüde sağladı.",
   questions: [
    { q: "1396'da Haçlı ordusunun Osmanlı'ya yenildiği savaşın adı nedir?", a: "Niğbolu Savaşı", answers: ["nigbolu"] },
    { q: "Anadolu Türk birliğini ilk kez büyük ölçüde sağlayan Osmanlı hükümdarı kimdir?", a: "Yıldırım Bayezid", answers: ["yildirim bayezid", "bayezid", "1 bayezid", "yildirim beyazit", "beyazit", "yildirim"] },
    { q: "Yıldırım Bayezid'in İstanbul kuşatması için Boğaz'ın Anadolu yakasında yaptırdığı hisar hangisidir?", a: "Anadolu Hisarı (Güzelcehisar)", answers: ["anadolu hisari", "guzelcehisar", "guzelce hisar"] } ] },

 { year: 1400, place: "Sivas", type: "battle", ruler: "Yıldırım Bayezid", target: {x: 1090, y: 421},
   march: "Sivas'a sefer",
   path: [{x: 980, y: 470}], map: "assets/maps/osmanli_1400.png",
   info: "Kadı Burhaneddin'in ölümünden sonra Sivas Osmanlı'ya geçti, ancak 1400'de Timur şehri yağmaladı.",
   questions: [
    { q: "Sivas merkezli devleti yöneten, 1398'de ölen şair hükümdar kimdir?", a: "Kadı Burhaneddin", answers: ["kadi burhaneddin", "burhaneddin"] },
    { q: "1400'de Sivas'ı yağmalayan hükümdar kimdir?", a: "Timur", answers: ["timur", "aksak timur"] },
    { q: "Timur'un kurduğu devletin adı nedir?", a: "Timurlular (Timur İmparatorluğu)", answers: ["timurlular", "timur imparatorlugu", "timurlu", "timur devleti"] } ] },

 { year: 1402, place: "Ankara", type: "defeat", ruler: "Yıldırım Bayezid", target: {x: 930, y: 393},
   march: "Ankara: Timur'a karşı",
   lost: [1397, 1400],
   path: [{x: 1000, y: 420}], map: "assets/maps/osmanli_1402.png",
   info: "28 Temmuz 1402'de Çubuk Ovası'nda Timur'a yenildik. Bayezid esir düştü, Anadolu beylikleri yeniden kuruldu.",
   questions: [
    { q: "1402'de Osmanlı'nın Timur'a yenildiği savaşın adı nedir?", a: "Ankara (Çubuk Ovası) Savaşı", answers: ["ankara", "cubuk"] },
    { q: "Ankara Savaşı'nda esir düşen Osmanlı hükümdarı kimdir?", a: "Yıldırım Bayezid", answers: ["yildirim bayezid", "bayezid", "1 bayezid", "yildirim beyazit", "beyazit", "yildirim"] },
    { q: "Ankara Savaşı'ndan sonra şehzadelerin taht kavgasıyla geçen döneme ne ad verilir?", a: "Fetret Devri", answers: ["fetret", "fetret devri", "fetret donemi"] } ] },

 { year: 1403, place: "Ulubat", type: "battle", ruler: "Fetret: Mehmed Çelebi", target: {x: 470, y: 330},
   march: "Ulubat'a sefer",
   path: [{x: 700, y: 380}], map: "assets/maps/osmanli_1403.png",
   info: "Mehmed Çelebi, kardeşi İsa Çelebi'yi Ulubat'ta yenerek Bursa'yı aldı.",
   questions: [
    { q: "Fetret Devri'nde Amasya-Tokat bölgesinde güçlenen şehzade kimdir?", a: "Mehmed Çelebi", answers: ["mehmed celebi", "mehmet celebi", "celebi mehmed", "celebi mehmet"] },
    { q: "Fetret Devri'nde Rumeli'yi yöneten şehzade kimdir?", a: "Süleyman Çelebi (Emir Süleyman)", answers: ["suleyman celebi", "suleyman", "emir suleyman"] },
    { q: "Mehmed Çelebi'nin İsa Çelebi'yi yendiği savaşın adı nedir?", a: "Ulubat Savaşı", answers: ["ulubat"] } ] },

 { year: 1406, place: "Fetret Devri", type: "interlude", ruler: "Süleyman ve Mehmed Çelebi", target: {x: 1050, y: 375},
   march: "Fetret Devri: taht kavgası",
   path: [{x: 800, y: 380}], map: "assets/maps/osmanli_1406.png",
   info: "Süleyman Çelebi Bursa'yı ve Ankara'yı aldı. Mehmed Çelebi Amasya-Tokat'a çekilip güç topladı.", questions: [] },

 { year: 1413, place: "Çamurlu", type: "battle", ruler: "I. Mehmed (Çelebi)", target: {x: 36, y: 132},
   march: "Rumeli'ye sefer: Çamurlu",
   path: [{x: 800, y: 400}, {x: 520, y: 320}, {x: 300, y: 330}, {x: 190, y: 320}, {x: 50, y: 235, sea: true}, {x: 80, y: 165}], map: "assets/maps/osmanli_1413.png",
   info: "Mehmed Çelebi Çamurlu'da Musa Çelebi'yi yendi. Fetret Devri bitti, devlet yeniden birleşti.",
   questions: [
    { q: "Fetret Devri'ni sona erdiren savaşın adı nedir?", a: "Çamurlu Savaşı", answers: ["camurlu"] },
    { q: "Çamurlu Savaşı'nda yenilen şehzade kimdir?", a: "Musa Çelebi", answers: ["musa celebi", "musa"] },
    { q: "Osmanlı Devleti'ni yeniden birleştirdiği için ikinci kurucu sayılan hükümdar kimdir?", a: "I. Mehmed (Çelebi Mehmed)", answers: ["1 mehmed", "celebi mehmed", "mehmed celebi", "mehmet celebi", "1 mehmet", "celebi mehmet"] } ] },

 { year: 1416, place: "Saruhan ve İzmir", type: "battle", ruler: "I. Mehmed (Çelebi)", target: {x: 292, y: 472},
   march: "Saruhan ve İzmir'e sefer",
   path: [{x: 80, y: 165}, {x: 50, y: 235}, {x: 190, y: 320, sea: true}, {x: 285, y: 378}], map: "assets/maps/osmanli_1416.png",
   info: "Saruhan ili ve İzmir alındı. 1416'da Şeyh Bedreddin ayaklanması bastırıldı.",
   questions: [
    { q: "1416'da ayaklanma çıkaran ve görüşleriyle tanınan din bilgini kimdir?", a: "Şeyh Bedreddin", answers: ["seyh bedreddin", "bedreddin", "simavna kadisioglu seyh bedreddin"] },
    { q: "Saruhanoğulları Beyliği'nin merkezi hangi şehirdi?", a: "Manisa", answers: ["manisa"] },
    { q: "Osmanlı'nın Venedik'e karşı ilk büyük deniz savaşı (1416) hangi şehrin açıklarında yapıldı?", a: "Gelibolu", answers: ["gelibolu"] } ] },

 { year: 1425, place: "Aydın", type: "battle", ruler: "II. Murad", target: {x: 290, y: 588},
   march: "Aydın'a sefer",
   path: [{x: 330, y: 530}], map: "assets/maps/osmanli_1425.png",
   info: "Teke (1423), Menteşe (1424) ve Aydın (1425) toprakları Osmanlı'ya katıldı.",
   questions: [
    { q: "1421'de tahta çıkan Osmanlı hükümdarı kimdir?", a: "II. Murad", answers: ["2 murad", "murad", "murat", "2 murat"] },
    { q: "Aydınoğulları'nın Osmanlı'ya karşı direnen son beyi kimdir?", a: "Cüneyd Bey (İzmiroğlu Cüneyd)", answers: ["cuneyd", "cuneyt", "cuneyd bey", "izmiroglu cuneyd"] },
    { q: "1422'de taht iddiasıyla ayaklanan Mustafa Çelebi tarihte hangi lakapla bilinir?", a: "Düzmece Mustafa", answers: ["duzmece", "duzmece mustafa"] } ] },

 { year: 1429, place: "Germiyan", type: "peace", ruler: "II. Murad", target: {x: 512, y: 470},
   march: "Germiyan'a yolculuk",
   path: [{x: 420, y: 520}], map: "assets/maps/osmanli_1429.png",
   info: "Germiyanlı II. Yakub Bey ülkesini vasiyetle Osmanlı'ya bıraktı. 1430'da Selanik fethedildi.",
   questions: [
    { q: "Ülkesini vasiyetle Osmanlı'ya bırakan Germiyan beyi kimdir?", a: "II. Yakub Bey", answers: ["2 yakub", "yakub", "yakup", "2 yakup"] },
    { q: "Osmanlı'ya vasiyet yoluyla katılan beylik hangisidir?", a: "Germiyanoğulları", answers: ["germiyan", "germiyanogullari"] },
    { q: "1430'da fethedilen önemli Rumeli liman şehri hangisidir?", a: "Selanik", answers: ["selanik"] } ] },

 { year: 1453, place: "İstanbul", type: "battle", ruler: "II. Mehmed (Fatih)", target: {x: 450, y: 110},
   march: "İstanbul'a sefer",
   path: [{x: 300, y: 330}, {x: 190, y: 320}, {x: 50, y: 235, sea: true}, {x: 120, y: 150}, {x: 300, y: 120}], map: "assets/maps/osmanli_1453.png",
   info: "29 Mayıs 1453'te İstanbul fethedildi. Orta Çağ kapandı, Osmanlı'da Yükselme Dönemi başladı.",
   questions: [
    { q: "İstanbul'u fetheden Osmanlı padişahı kimdir?", a: "Fatih Sultan Mehmed (II. Mehmed)", answers: ["fatih", "fatih sultan mehmed", "2 mehmed", "fatih sultan mehmet", "2 mehmet", "fatih mehmed"] },
    { q: "İstanbul'un fethinden önce Boğaz'ı denetlemek için yaptırılan hisar hangisidir?", a: "Rumeli Hisarı (Boğazkesen)", answers: ["rumeli hisari", "bogazkesen"] },
    { q: "İstanbul hangi yıl fethedildi?", a: "1453", answers: ["1453"] } ] }
];
