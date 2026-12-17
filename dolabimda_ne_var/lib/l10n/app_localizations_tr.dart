// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get accAddToOutfit => 'Kombine ekle';

  @override
  String get accAdded => 'Aksesuar kombine eklendi';

  @override
  String get accColorCheck => 'Renk uyumunu kontrol et';

  @override
  String get accColorOk => 'Renkler uyumlu';

  @override
  String get accIdeaHair => 'Kombine göre sade veya toplu bir saç şekli.';

  @override
  String get accIdeaMakeup =>
      'Kombindeki vurgu rengine yakın bir dudak veya göz tonu.';

  @override
  String get accIdeaNails => 'Vurgu rengini tekrar eden veya nötr bir oje.';

  @override
  String accIdeaWithColor(Object color) {
    return '$color tonunda bir parça kombini tamamlayabilir.';
  }

  @override
  String get accIdeas => 'Öneriler (dolabında yok)';

  @override
  String get accIdeasNote =>
      'Bunlar yalnızca fikirdir; satın alma önerisi değildir.';

  @override
  String get accIntro =>
      'Bir kombin seç; dolabındaki uygun aksesuarları ve dolabında olmayan fikirleri ayrı ayrı gör. Aksesuarlar cinsiyetten bağımsızdır.';

  @override
  String get accKindBag => 'Çanta';

  @override
  String get accKindBelt => 'Kemer';

  @override
  String get accKindHair => 'Saç';

  @override
  String get accKindJewelry => 'Takı';

  @override
  String get accKindMakeup => 'Makyaj';

  @override
  String get accKindNails => 'Oje';

  @override
  String get accKindOther => 'Diğer aksesuar';

  @override
  String get accKindScarf => 'Şal / atkı';

  @override
  String get accKindTie => 'Kravat';

  @override
  String get accKindWatch => 'Saat';

  @override
  String get accOwned => 'Dolabında';

  @override
  String get accOwnedNone => 'Dolabında temiz bir aksesuar yok.';

  @override
  String get accSuggestionBadge => 'Öneri';

  @override
  String get accountDelete => 'Hesabı sil';

  @override
  String get accountDeleteBody =>
      'Hesabın ve kimlik bilgilerin kalıcı olarak silinir. Bu cihazdaki yerel verileri de silmeyi seçebilirsin.';

  @override
  String get accountDeleteConfirm =>
      'Hesabın kalıcı olarak silinecek. Bu işlem geri alınamaz.';

  @override
  String get accountDeleted => 'Hesap silindi';

  @override
  String get accountDeletedLocalQuestion =>
      'Bu hesaba ait, bu cihazdaki yerel veriler de silinsin mi?';

  @override
  String get accountGuestBody =>
      'Misafir olarak kullanıyorsun. Hesap açarsan dolabını güvenle hesabına aktarabilirsin; bu sürümde veriler yine cihazında kalır.';

  @override
  String get accountReauthBody => 'Güvenliğin için parolanı tekrar gir.';

  @override
  String get accountReauthTitle => 'Yeniden doğrulama';

  @override
  String get accountResetPassword => 'Parola sıfırlama bağlantısı gönder';

  @override
  String get accountSignOut => 'Çıkış yap';

  @override
  String get accountSignOutBody =>
      'Çıkış yapınca dolabın bu cihazda hesabına bağlı olarak saklanmaya devam eder ve tekrar giriş yaptığında görünür. Çıkıştan sonra misafir moduna geçersin; başka hesaplar bu verileri göremez.';

  @override
  String get accountSignOutDeleteLocal =>
      'Bu hesabın bu cihazdaki verilerini de sil';

  @override
  String get accountSignedOut => 'Çıkış yapıldı.';

  @override
  String get accountVerified => 'E-posta doğrulandı';

  @override
  String get analyzeAddToList => 'Alışveriş listesine ekle';

  @override
  String get analyzeBudgetLimit => 'Bütçe sınırın';

  @override
  String get analyzeBudgetNoPrice =>
      'Fiyat girilmedi; bütçe hesaplanmadı. Fiyat tahmin edilmez.';

  @override
  String analyzeBudgetOver(Object over, Object total) {
    return 'Bütçe aşımı: listenle birlikte toplam $total; sınırını $over aşıyor.';
  }

  @override
  String analyzeBudgetProjected(Object total) {
    return 'Bununla açık alışveriş listenin toplamı $total olur.';
  }

  @override
  String analyzeBudgetWithin(Object limit, Object total) {
    return 'Listenle birlikte toplam $total; $limit sınırının içinde.';
  }

  @override
  String get analyzeCategory => 'Kategori';

  @override
  String get analyzeColor => 'Renk';

  @override
  String get analyzeColorNothingToCompare =>
      'Karşılaştırılacak, rengi girilmiş temiz tamamlayıcı parça yok.';

  @override
  String analyzeColorResult(Object ok, Object total) {
    return 'Renk kuralına göre tamamlayıcı $total temiz parçanın $ok tanesiyle uyumlu.';
  }

  @override
  String get analyzeColorUnknown => 'Renk seçilmedi; renk uyumu hesaplanmadı.';

  @override
  String analyzeDataUsed(Object count) {
    return 'Kullanılan veri: dolabındaki $count temiz ve aktif parçanın kategori, renk ve mevsim bilgileri ile senin girdiklerin. Kurallar öneri motoruyla aynıdır.';
  }

  @override
  String get analyzeIntro =>
      'Almayı düşündüğün parçayı tarif et; dolabındaki gerçek parçalarla nasıl uyduğunu gösterelim. Tek bir puan üretmeyiz, yalnızca hesabın bileşenlerini gösteririz.';

  @override
  String get analyzeKindNeed => 'İhtiyaç olarak işaretledin.';

  @override
  String get analyzeKindWant =>
      'İstek olarak işaretledin; acele etmene gerek yok.';

  @override
  String get analyzeLink => 'Ürün bağlantısı';

  @override
  String get analyzeLinkInvalid =>
      'Yalnızca https:// ile başlayan geçerli bir bağlantı girebilirsin.';

  @override
  String get analyzeLinkNote =>
      'Bağlantı yalnızca not olarak saklanır. Ürün bilgileri, fiyat veya stok bağlantıdan alınmaz ve doğrulanmaz; bilgileri elle gir.';

  @override
  String get analyzeNameRequired => 'Listeye eklemek için bir ad gir.';

  @override
  String analyzeOutfits(Object count, Object seasons) {
    return '$seasons için bu parçayla $count yeni geçerli kombin oluşabiliyor.';
  }

  @override
  String analyzeOutfitsCapped(Object count, Object seasons) {
    return '$seasons için bu parçayla en az $count yeni geçerli kombin oluşabiliyor (sayım burada durduruldu).';
  }

  @override
  String get analyzePattern => 'Desen';

  @override
  String get analyzePhotoAdd => 'Fotoğraf ekle (isteğe bağlı)';

  @override
  String get analyzePhotoChange => 'Fotoğrafı değiştir';

  @override
  String get analyzePhotoNote =>
      'Fotoğraf yalnızca bu cihazda renk önerisi için kullanılır ve analizden çıkınca silinir. Kategori ve renk otomatik belirlenmez; sen seçersin.';

  @override
  String get analyzePhotoSuggested =>
      'Fotoğraftan önerilen renkler (dokunarak onayla):';

  @override
  String get analyzePickCategory => 'Analiz için önce bir kategori seç.';

  @override
  String get analyzePreview => 'Bu parçayla örnek kombinler';

  @override
  String analyzePreviewItem(Object n) {
    return 'Örnek kombin $n';
  }

  @override
  String get analyzePreviewNone => 'Şu an bu parçayla geçerli kombin çıkmıyor:';

  @override
  String get analyzeResults => 'Gardırop uyumu';

  @override
  String get analyzeSeasons => 'Mevsimler';

  @override
  String analyzeSimilar(Object count) {
    return 'Benzer parçalar ($count)';
  }

  @override
  String get analyzeSimilarNote =>
      'Benzerlik kategori, renk ve desene göre bir öneridir; aynı ürün olduğu anlamına gelmez.';

  @override
  String analyzeSlotCount(Object count, Object slot) {
    return 'Bu mevsimlere uyan $count $slot parçan zaten var.';
  }

  @override
  String analyzeSlotGap(Object slot) {
    return 'Bu mevsimlerde hiç $slot parçan yok; bu parça bir boşluğu doldurur.';
  }

  @override
  String get analyzeUpdateItem => 'Listedeki öğeyi güncelle';

  @override
  String get appCompany => 'Magic Lumos Software';

  @override
  String get appName => 'Dolabımda Ne Var? – ClosetNexa';

  @override
  String get appNameShort => 'Dolabımda Ne Var?';

  @override
  String get appSlogan => 'Senin Dolabın. Senin Tarzın. Senin Dünyan.';

  @override
  String get archiveAdd => 'Arşive kaldır';

  @override
  String archiveDone(Object count) {
    return '$count kıyafet arşive kaldırıldı.';
  }

  @override
  String get archiveEmpty => 'Arşivde kıyafet yok.';

  @override
  String get archiveIntro =>
      'Mevsim dışı veya şimdilik kullanmadığın kıyafetleri arşive kaldır. Arşivdekiler silinmez; geçmiş kombinlerin korunur, öneri ve aktif istatistiklerde kullanılmazlar.';

  @override
  String get archiveNote =>
      'Mevsim girilmemiş kıyafetler her mevsime uygun sayılır ve mevsimsel öneriye girmez.';

  @override
  String get archiveReason => 'Arşiv nedeni';

  @override
  String get archiveReasonDisposal => 'Elden çıkarıldı';

  @override
  String get archiveReasonInactive => 'Pasif (şimdilik kullanılmıyor)';

  @override
  String get archiveReasonOther => 'Diğer';

  @override
  String get archiveReasonSeason => 'Mevsim dışı';

  @override
  String get archiveRestore => 'Geri yükle';

  @override
  String archiveRestored(Object count) {
    return '$count kıyafet dolaba geri döndü.';
  }

  @override
  String archiveSeasonBody(Object count) {
    return '$count kıyafetin bu mevsime işaretli değil. İstersen gözden geçirip arşive kaldırabilirsin.';
  }

  @override
  String get archiveSeasonNone => 'Mevsim dışı işaretli kıyafet yok.';

  @override
  String get archiveSeasonReview => 'Gözden geçir';

  @override
  String archiveSeasonTitle(Object season) {
    return 'Mevsimsel arşiv ($season)';
  }

  @override
  String get authEmail => 'E-posta';

  @override
  String get authErrorAccountExistsWithDifferentCredential =>
      'Bu e-posta başka bir giriş yöntemiyle kayıtlı. O yöntemle giriş yap.';

  @override
  String get authErrorCancelled => 'İşlem iptal edildi.';

  @override
  String get authErrorEmailInUse =>
      'Bu e-posta adresiyle zaten bir hesap var. Giriş yapmayı dene.';

  @override
  String get authErrorGoogleFailed =>
      'Google ile giriş tamamlanamadı. Tekrar dene veya e-posta ile devam et.';

  @override
  String get authErrorInvalidEmail => 'Geçerli bir e-posta adresi gir.';

  @override
  String get authErrorNetwork =>
      'İnternet bağlantısı yok. Bağlantını kontrol edip tekrar dene.';

  @override
  String get authErrorNotConfigured =>
      'Hesap servisi bu derlemede yapılandırılmamış. Uygulamayı misafir olarak kullanabilirsin.';

  @override
  String get authErrorNotVerified =>
      'E-posta adresin henüz doğrulanmamış. Gelen kutunu (ve spam klasörünü) kontrol et.';

  @override
  String get authErrorRequiresRecentLogin =>
      'Güvenliğin için bu işlemden önce yeniden giriş yapman gerekiyor.';

  @override
  String get authErrorTooManyRequests =>
      'Çok fazla deneme yapıldı. Lütfen biraz sonra tekrar dene.';

  @override
  String get authErrorUnknown =>
      'Beklenmeyen bir hata oluştu. Lütfen tekrar dene.';

  @override
  String get authErrorUserDisabled => 'Bu hesap devre dışı bırakılmış.';

  @override
  String get authErrorUserNotFound =>
      'Bu e-posta ile kayıtlı hesap bulunamadı.';

  @override
  String get authErrorWeakPassword =>
      'Parola en az 8 karakter olmalı ve harf ile rakam içermeli.';

  @override
  String get authErrorWrongCredentials => 'E-posta veya parola hatalı.';

  @override
  String get authForgot => 'Parolamı unuttum';

  @override
  String get authGoogle => 'Google ile devam et';

  @override
  String get authHaveAccount => 'Hesabın var mı? Giriş yap';

  @override
  String get authHidePassword => 'Parolayı gizle';

  @override
  String get authMigrateBody =>
      'Bu cihazda misafir olarak kaydettiğin kıyafetler, kombinler ve planlar var. Bu hesaba aktarılsın mı? Aynı fotoğraflar iki kez oluşturulmaz.';

  @override
  String authMigrateDone(Object count) {
    return 'Aktarım tamamlandı ($count kıyafet).';
  }

  @override
  String get authMigrateFailed =>
      'Aktarım tamamlanamadı; hiçbir veri değişmedi.';

  @override
  String get authMigrateKeep => 'Ayrı tut';

  @override
  String get authMigrateTitle => 'Misafir dolabını aktar?';

  @override
  String get authMigrateTransfer => 'Aktar';

  @override
  String get authName => 'Ad';

  @override
  String get authNoAccount => 'Hesabın yok mu? Üye ol';

  @override
  String get authOr => 'veya';

  @override
  String get authPassword => 'Parola';

  @override
  String get authPasswordConfirm => 'Parola (tekrar)';

  @override
  String get authPasswordMismatch => 'Parolalar eşleşmiyor.';

  @override
  String get authPasswordRule =>
      'En az 8 karakter, en az bir harf ve bir rakam.';

  @override
  String get authResetBody =>
      'E-posta adresini yaz; hesabın varsa parola sıfırlama bağlantısı göndereceğiz.';

  @override
  String get authResetSend => 'Bağlantı gönder';

  @override
  String get authResetSent =>
      'Hesap varsa sıfırlama bağlantısı e-posta adresine gönderildi.';

  @override
  String get authShowPassword => 'Parolayı göster';

  @override
  String get authSignUpPrivacyNote =>
      'Hesap yalnızca kimliğini doğrulamak için kullanılır. İlk sürümde dolabın bu cihazda kalır, buluta gönderilmez.';

  @override
  String authVerifyBody(Object email) {
    return '$email adresine bir doğrulama bağlantısı gönderdik. Bağlantıya tıkladıktan sonra aşağıdaki düğmeye dokun.';
  }

  @override
  String get authVerifyCheck => 'Doğruladım';

  @override
  String get authVerifyLater => 'Daha sonra';

  @override
  String get authVerifyLaterNote =>
      'Doğrulamadan da dolabını kullanabilirsin; doğrulamayı Profil\'den tamamlayabilirsin.';

  @override
  String get authVerifyOk => 'E-posta adresin doğrulandı.';

  @override
  String get authVerifyResend => 'Bağlantıyı tekrar gönder';

  @override
  String authVerifyResendWait(Object s) {
    return 'Tekrar göndermek için $s sn';
  }

  @override
  String get authVerifySent => 'Doğrulama e-postası gönderildi.';

  @override
  String get calendarChangeOutfit => 'Kombini değiştir';

  @override
  String get calendarConfirmWorn => 'Giyildi olarak onayla';

  @override
  String get calendarDayEmpty => 'Bu gün için plan yok';

  @override
  String get calendarInvalidDate => 'Tarih geçersiz.';

  @override
  String get calendarMonth => 'Ay';

  @override
  String get calendarMore => 'Diğer takvim araçları';

  @override
  String get calendarNext => 'Sonraki';

  @override
  String get calendarNoPlan => 'Plan yok';

  @override
  String get calendarOpenToday => 'Bugünün planı';

  @override
  String get calendarOutfitRemoved =>
      'Bu kombin silindi; kayıtlı görünümü gösteriliyor.';

  @override
  String get calendarPickOutfit => 'Kayıtlı kombin seç';

  @override
  String calendarPlannedFor(Object date) {
    return '$date için planlandı';
  }

  @override
  String get calendarPrevious => 'Önceki';

  @override
  String get calendarReminder => 'Plan hatırlatması';

  @override
  String calendarReminderAt(Object time) {
    return 'Saat $time için kurulu';
  }

  @override
  String calendarReminderBody(Object name) {
    return 'Planladığın kombin: $name';
  }

  @override
  String get calendarReminderHint =>
      'İsteğe bağlı; açarsan bildirim izni istenir.';

  @override
  String get calendarReminderPast =>
      'Geçmiş bir saat için hatırlatma kurulamaz.';

  @override
  String get calendarReminderPermission =>
      'Hatırlatma için bildirim izni gerekir. İzni cihaz ayarlarından verebilirsin; izin olmadan bildirim gönderilmez.';

  @override
  String get calendarReminderSet => 'Hatırlatma kuruldu';

  @override
  String get calendarReminderTime => 'Hatırlatma saati';

  @override
  String get calendarReminderTitle => 'Bugünün kombini';

  @override
  String get calendarRemovePlan => 'Planı kaldır';

  @override
  String get calendarRemovePlanMessage =>
      'Bu günün planı kaldırılacak. Kombin silinmez.';

  @override
  String get calendarRemovePlanWornMessage =>
      'Plan kaldırılınca bu güne ait giyilme kayıtları da geri alınır.';

  @override
  String get calendarStatusPlanned => 'Planlandı';

  @override
  String get calendarStatusWorn => 'Giyildi';

  @override
  String get calendarUndoWorn => 'Giyildi onayını geri al';

  @override
  String get calendarWeek => 'Hafta';

  @override
  String get calendarWornDone => 'Giyildi; kullanım sayıları güncellendi.';

  @override
  String get calendarWornFuture =>
      'Giyildi onayı, plan günü geldiğinde yapılabilir.';

  @override
  String get calendarWornLocked =>
      'Giyildi onaylı plan değiştirilemez; önce onayı geri al.';

  @override
  String capsuleColors(Object count) {
    return 'Renk ailesi çeşitliliği: $count';
  }

  @override
  String get capsuleDeleteBody =>
      'Kapsül silinir; içindeki kıyafetler dolabında kalır.';

  @override
  String get capsuleEmpty => 'Henüz kapsül yok.';

  @override
  String get capsuleIntro =>
      'Az sayıda parçadan oluşan bir kapsül kur; uygulama bu parçalarla kurulabilen gerçek geçerli kombin sayısını hesaplar.';

  @override
  String capsuleMissing(Object list) {
    return 'Eksik yuva: $list';
  }

  @override
  String get capsuleName => 'Kapsül adı';

  @override
  String get capsuleNameHint => 'ör. Sonbahar ofis';

  @override
  String get capsuleNew => 'Yeni kapsül';

  @override
  String get capsuleNoPieces => 'Henüz parça seçilmedi.';

  @override
  String capsuleOutfits(Object count) {
    return '$count geçerli kombin';
  }

  @override
  String capsuleOutfitsCapped(Object count) {
    return 'En az $count geçerli kombin';
  }

  @override
  String capsulePerPiece(Object value) {
    return 'Parça başına kombin: $value';
  }

  @override
  String get capsulePick => 'Kapsül parçalarını seç';

  @override
  String capsulePieces(Object count) {
    return 'Parçalar ($count)';
  }

  @override
  String get capsuleRuleNote =>
      'Sayım, öneri motoruyla aynı kurala göre yapılır: (üst + alt veya tek parça) + ayakkabı ve uyumlu renkler. Kirli/temiz durumu planlamada dikkate alınmaz.';

  @override
  String capsuleSeasons(Object list) {
    return 'Kombin kurulabilen mevsimler: $list';
  }

  @override
  String capsuleSummary(Object outfits, Object pieces, Object target) {
    return '$pieces parça · $outfits kombin · hedef $target';
  }

  @override
  String get capsuleTarget => 'Hedef kombin sayısı';

  @override
  String capsuleTargetMet(Object target) {
    return '$target kombinlik hedefe ulaşıldı.';
  }

  @override
  String capsuleTargetMissing(Object left, Object target) {
    return 'Hedef $target; $left kombin eksik.';
  }

  @override
  String get care2ActionDone => 'Temizlendi';

  @override
  String get care2ActionDryClean => 'Kuru temizlemeye';

  @override
  String get care2ActionIron => 'Ütülendi';

  @override
  String get care2ActionRepair => 'Tamire gönder';

  @override
  String get care2ActionRepaired => 'Tamirden geldi';

  @override
  String get care2ActionWash => 'Yıkamaya at';

  @override
  String get care2Applied => 'Bakım kaydedildi.';

  @override
  String get care2GroupBleach => 'Ağartma';

  @override
  String get care2GroupDry => 'Kurutma';

  @override
  String get care2GroupIron => 'Ütü';

  @override
  String get care2GroupPro => 'Profesyonel temizleme';

  @override
  String get care2GroupWash => 'Yıkama';

  @override
  String get care2Intro =>
      'Yıkama, kuru temizleme, ütü ve tamir kayıtlarını tut. Durumlar temel bakımla aynı kurallara uyar.';

  @override
  String get care2Label => 'Bakım etiketi';

  @override
  String get care2LabelNote =>
      'Bakım etiketi otomatik okunmaz; sembolleri etiketteki gibi kendin seç. Üreticinin talimatı her zaman önceliklidir.';

  @override
  String get care2NoLabel => 'Bakım etiketi girilmedi';

  @override
  String get care2NotAllowed =>
      'Bu işlem kıyafetin şu anki durumunda yapılamaz.';

  @override
  String get care2Note => 'Bakım notu';

  @override
  String get care2NoteHelp => 'Etikette yazan ek talimatı buraya yazabilirsin.';

  @override
  String get care2SymbolBleachOk => 'Ağartıcı kullanılabilir';

  @override
  String get care2SymbolDryClean => 'Kuru temizleme';

  @override
  String get care2SymbolFlatDry => 'Serip kurut';

  @override
  String get care2SymbolHandWash => 'Elde yıkama';

  @override
  String get care2SymbolIronHigh => 'Yüksek ısıda ütü';

  @override
  String get care2SymbolIronLow => 'Düşük ısıda ütü';

  @override
  String get care2SymbolIronMedium => 'Orta ısıda ütü';

  @override
  String get care2SymbolLineDry => 'Asarak kurut';

  @override
  String get care2SymbolNoBleach => 'Ağartıcı kullanma';

  @override
  String get care2SymbolNoDryClean => 'Kuru temizleme yapılmaz';

  @override
  String get care2SymbolNoIron => 'Ütülenmez';

  @override
  String get care2SymbolNoTumble => 'Makinede kurutma yok';

  @override
  String get care2SymbolNoWash => 'Yıkanmaz';

  @override
  String get care2SymbolTumbleLow => 'Düşük ısıda makinede kurutma';

  @override
  String get care2SymbolTumbleNormal => 'Makinede kurutma';

  @override
  String get care2SymbolWash30 => '30 °C yıkama';

  @override
  String get care2SymbolWash40 => '40 °C yıkama';

  @override
  String get care2SymbolWash60 => '60 °C yıkama';

  @override
  String get catAccessories => 'Diğer aksesuarlar';

  @override
  String get catBags => 'Çantalar';

  @override
  String get catBelts => 'Kemerler';

  @override
  String get catBottoms => 'Altlar';

  @override
  String get catBottomsJeans => 'Kot pantolon';

  @override
  String get catBottomsLeggings => 'Tayt';

  @override
  String get catBottomsShorts => 'Şort';

  @override
  String get catBottomsTrousers => 'Pantolon';

  @override
  String get catDresses => 'Elbiseler';

  @override
  String get catJewelry => 'Takılar';

  @override
  String get catJumpsuits => 'Tulumlar';

  @override
  String get catOuterwear => 'Dış giyim';

  @override
  String get catOuterwearBlazer => 'Blazer';

  @override
  String get catOuterwearCoat => 'Mont / Kaban';

  @override
  String get catOuterwearJacket => 'Ceket / Mont';

  @override
  String get catOuterwearTrench => 'Trençkot';

  @override
  String get catScarves => 'Şal ve eşarplar';

  @override
  String get catShoes => 'Ayakkabılar';

  @override
  String get catShoesBoots => 'Bot / Çizme';

  @override
  String get catShoesFlats => 'Babet';

  @override
  String get catShoesHeels => 'Topuklu';

  @override
  String get catShoesLoafers => 'Loafer';

  @override
  String get catShoesSandals => 'Sandalet';

  @override
  String get catShoesSneakers => 'Spor ayakkabı';

  @override
  String get catSkirts => 'Etekler';

  @override
  String get catSuits => 'Takımlar';

  @override
  String get catTies => 'Kravatlar';

  @override
  String get catTops => 'Üstler';

  @override
  String get catTopsBlouse => 'Bluz';

  @override
  String get catTopsCardigan => 'Hırka';

  @override
  String get catTopsShirt => 'Gömlek';

  @override
  String get catTopsSweater => 'Kazak';

  @override
  String get catTopsTshirt => 'Tişört';

  @override
  String get catWatches => 'Saatler';

  @override
  String get challengeAbandon => 'Bırak';

  @override
  String get challengeActive => 'Devam eden görevler';

  @override
  String get challengeAvailable => 'Görev başlat';

  @override
  String get challengeFewPiecesDesc =>
      '3–10 parça seç; 7 gün içinde 5 gün yalnızca bunlardan giyin.';

  @override
  String get challengeFewPiecesMin => 'En az 3 parça seçmelisin.';

  @override
  String get challengeFewPiecesPick => '3–10 parça seç';

  @override
  String get challengeFewPiecesTitle => 'Az parçayla bir hafta';

  @override
  String get challengeForgottenDesc =>
      '14 gün içinde 90 gündür giymediğin bir parçayı giy.';

  @override
  String get challengeForgottenNone =>
      '90 gündür giyilmeyen parça bulunamadı; bu görev şu an gerekmiyor.';

  @override
  String get challengeForgottenTitle => 'Unutulmuş kıyafet';

  @override
  String get challengeHistory => 'Geçmiş görevler';

  @override
  String get challengeIntro =>
      'İsteğe bağlı keşif görevleri dolabındakileri yeniden keşfetmene yardım eder. İlerleme yalnızca gerçek giyilme kayıtlarından hesaplanır; alışveriş gerektiren görev yoktur.';

  @override
  String get challengeNoShoppingDesc =>
      '7 gün boyunca yeni kıyafet satın alma kaydı olmasın. Alış tarihi girilen kıyafet veya “alındı” işaretli alışveriş kalemi görevi bitirir.';

  @override
  String get challengeNoShoppingTitle => 'Alışverişsiz hafta';

  @override
  String get challengeNote =>
      'İlerleme takvimde “giyildi” onayı veya giyilme kaydı eklediğinde güncellenir.';

  @override
  String challengeProgress(Object progress, Object target) {
    return 'İlerleme: $progress/$target';
  }

  @override
  String get challengeSevenDaysDesc =>
      '14 gün içinde 7 farklı günde birbirinden farklı kombin giy.';

  @override
  String get challengeSevenDaysTitle => '7 farklı gün';

  @override
  String get challengeStart => 'Başlat';

  @override
  String get challengeStarted => 'Görev başladı.';

  @override
  String get challengeStateAbandoned => 'Bırakıldı';

  @override
  String get challengeStateActive => 'Devam ediyor';

  @override
  String get challengeStateCompleted => 'Tamamlandı';

  @override
  String get challengeStateExpired => 'Süre doldu';

  @override
  String get challengeStateFailed => 'Tamamlanamadı';

  @override
  String get chatBubbleLocal => 'Yerel öneri';

  @override
  String get chatClearBody =>
      'Bu cihazdaki tüm sohbet geçmişi kalıcı olarak silinir.';

  @override
  String get chatClearConfirm => 'Sil';

  @override
  String get chatClearTitle => 'Sohbeti sil';

  @override
  String get chatConsentNotSent =>
      'Gönderilmeyenler: fotoğraflar, notlar, fiyatlar, konum.';

  @override
  String get chatConsentSent =>
      'Gönderilenler: isteğin ve kıyafetlerinin kimliği, kategorisi, rengi, mevsimi, deseni ve malzemesi.';

  @override
  String get chatConsentTitle => 'AI stil asistanına izin ver';

  @override
  String get chatConsentTraining =>
      'Verilerin model eğitimi veya analitik için kullanılmaz.';

  @override
  String get chatConsentVoice =>
      'Sesli istekte yalnız metne çevrilen ve senin onayladığın metin gönderilir; ses kaydı gönderilmez.';

  @override
  String chatDropped(Object n) {
    return 'Dolabında bulunmayan $n parça önerisi gösterilmedi.';
  }

  @override
  String get chatFallbackInvalid =>
      'AI geçerli bir yanıt veremedi; hakkın kullanılmadı. Aşağıda cihazındaki öneri motorunun önerileri var.';

  @override
  String get chatFallbackNoConsent =>
      'AI izni kapalı. Cihazındaki öneri motoru kullanıldı; hiçbir veri gönderilmedi.';

  @override
  String get chatFallbackNotConfigured =>
      'AI stil asistanı bu sürümde sunucuda kurulu değil. Cihazındaki öneri motoru kullanıldı.';

  @override
  String get chatFallbackOffline =>
      'Bağlantı yok. Cihazındaki öneri motoru kullanıldı.';

  @override
  String get chatFallbackQuota =>
      'AI hakkın doldu. Yenilenme tarihine kadar cihazındaki öneri motoru kullanılır.';

  @override
  String get chatFallbackRate =>
      'Çok hızlı istek gönderildi; biraz sonra tekrar dene. Şimdilik yerel öneriler:';

  @override
  String get chatFallbackSignedOut =>
      'AI asistanı için hesapla giriş yapman gerekir. Cihazındaki öneri motoru kullanıldı.';

  @override
  String get chatFallbackUnavailable =>
      'AI şu anda geçici olarak kullanılamıyor. Cihazındaki öneri motoru kullanıldı.';

  @override
  String get chatHint => 'Örn. yarın okulda siyah pantolonumla ne giysem?';

  @override
  String get chatListening =>
      'Dinleniyor… Metni göndermeden önce düzenleyebilirsin';

  @override
  String get chatLocalEmpty => 'Öneri için dolabında yeterli temiz parça yok.';

  @override
  String get chatLocalMore => 'Gelişmiş öneride aç';

  @override
  String get chatLocalNote =>
      'AI yalnız dolabındaki gerçek parçaları önerebilir. Dolabında olmayan öneriler ayrıca \"dolabında yok\" olarak gösterilir.';

  @override
  String get chatLocalTitle => 'Cihazındaki öneri motorundan';

  @override
  String get chatMicStart => 'Sesli istek';

  @override
  String get chatMicStop => 'Dinlemeyi durdur';

  @override
  String get chatMicUnavailable =>
      'Mikrofon izni verilmedi veya cihazda konuşma tanıma yok. Yazarak devam edebilirsin.';

  @override
  String get chatMissingBadge => 'Dolabında yok';

  @override
  String get chatMissingNote => 'Bunlar yalnız öneridir; dolabında bulunmuyor.';

  @override
  String get chatMissingTitle => 'Dolabında olmayan öneriler';

  @override
  String chatOutfit(Object n) {
    return 'Kombin $n';
  }

  @override
  String get chatSend => 'Gönder';

  @override
  String get chatSignIn =>
      'AI stil asistanı hesap gerektirir. Giriş yapmadan da cihazındaki öneri motorunu kullanabilirsin.';

  @override
  String get cloudErrorAlreadyMember => 'Bu ailede zaten üyesin.';

  @override
  String get cloudErrorFamilyFull => 'Bu grup dolu; yeni üye eklenemiyor.';

  @override
  String get cloudErrorGeneric =>
      'Bir sorun oluştu. Lütfen daha sonra tekrar dene.';

  @override
  String get cloudErrorInvitationExpired =>
      'Davetin süresi dolmuş. Yeni bir davet iste.';

  @override
  String get cloudErrorInvitationInvalid =>
      'Davet geçersiz veya iptal edilmiş.';

  @override
  String get cloudErrorNotAllowed => 'Bu işlem için yetkin yok.';

  @override
  String get cloudErrorNotConfigured =>
      'Bu bulut hizmeti şu anda kullanılamıyor: sunucu tarafında henüz kurulu değil.';

  @override
  String get cloudErrorOffline =>
      'Bağlantı kurulamadı. İnternetini kontrol edip tekrar dene.';

  @override
  String get cloudErrorQuota =>
      'Kullanım sınırına ulaşıldı. Daha sonra tekrar dene.';

  @override
  String get cloudErrorSignIn => 'Bunun için hesabınla giriş yapmalısın.';

  @override
  String get cloudErrorTooManyFamilies => 'En fazla 3 grup oluşturabilirsin.';

  @override
  String get cloudErrorTransferFirst =>
      'Ayrılmadan önce sahipliği başka bir üyeye devret.';

  @override
  String get cloudNeedAccount =>
      'Bu özellik için hesabınla giriş yapmalısın. Misafir kullanımda verilerin yalnızca bu cihazda kalır.';

  @override
  String get cloudUnavailableTitle => 'Şu anda kullanılamıyor';

  @override
  String get colorBeige => 'Bej';

  @override
  String get colorBlack => 'Siyah';

  @override
  String get colorBlue => 'Mavi';

  @override
  String get colorBrown => 'Kahverengi';

  @override
  String get colorBurgundy => 'Bordo';

  @override
  String get colorCamel => 'Taba';

  @override
  String get colorCharcoal => 'Antrasit';

  @override
  String get colorCobalt => 'Saks mavisi';

  @override
  String get colorCopper => 'Bakır';

  @override
  String get colorCoral => 'Mercan';

  @override
  String get colorCream => 'Krem';

  @override
  String get colorDenim => 'Kot mavisi';

  @override
  String get colorEmerald => 'Zümrüt yeşili';

  @override
  String get colorFuchsia => 'Fuşya';

  @override
  String get colorGold => 'Altın';

  @override
  String get colorGreen => 'Yeşil';

  @override
  String get colorGrey => 'Gri';

  @override
  String get colorIndigo => 'İndigo';

  @override
  String get colorKhaki => 'Haki';

  @override
  String get colorLavender => 'Lavanta';

  @override
  String get colorLightblue => 'Açık mavi';

  @override
  String get colorLightgrey => 'Açık gri';

  @override
  String get colorLilac => 'Lila';

  @override
  String get colorMint => 'Mint yeşili';

  @override
  String get colorMustard => 'Hardal';

  @override
  String get colorNavy => 'Lacivert';

  @override
  String get colorOlive => 'Zeytin yeşili';

  @override
  String get colorOrange => 'Turuncu';

  @override
  String get colorPink => 'Pembe';

  @override
  String get colorPowderpink => 'Pudra';

  @override
  String get colorPurple => 'Mor';

  @override
  String get colorRed => 'Kırmızı';

  @override
  String get colorSalmon => 'Somon';

  @override
  String get colorSilver => 'Gümüş';

  @override
  String get colorTaupe => 'Vizon';

  @override
  String get colorTeal => 'Petrol mavisi';

  @override
  String get colorTerracotta => 'Kiremit';

  @override
  String get colorTurquoise => 'Turkuaz';

  @override
  String get colorWhite => 'Beyaz';

  @override
  String get colorYellow => 'Sarı';

  @override
  String get coloranAddManual => 'Renk seç';

  @override
  String get coloranAdded => 'Palete eklendi.';

  @override
  String get coloranAlready => 'Bu renk zaten paletinde.';

  @override
  String get coloranDecodeFailed => 'Fotoğraf açılamadı.';

  @override
  String get coloranIntro =>
      'Sevdiğin renklerden kişisel bir palet oluştur. Bu palet, favori renkler olarak öneri ve analizlerde kullanılır.';

  @override
  String coloranNearest(Object name) {
    return 'En yakın renk: $name';
  }

  @override
  String get coloranNoInference =>
      'Fotoğraf isteğe bağlıdır ve yalnızca cihazında işlenir, kaydedilmez. Uygulama yüzün, tenin veya kökenin hakkında hiçbir çıkarım yapmaz; paleti sen belirlersin.';

  @override
  String get coloranPalette => 'Paletim';

  @override
  String get coloranPaletteEmpty =>
      'Paletin boş. Aşağıdan renk ekleyebilirsin.';

  @override
  String get coloranPhoto => 'Fotoğraftan renk örnekle (isteğe bağlı)';

  @override
  String get coloranPhotoHelp =>
      'Bir fotoğraf seç ve rengi almak istediğin noktaya dokun; örneğin sevdiğin bir kumaş.';

  @override
  String get coloranPick => 'Fotoğraf seç';

  @override
  String get coloranPickOther => 'Başka fotoğraf seç';

  @override
  String get coloranTapHint => 'Renk almak için fotoğrafa dokun.';

  @override
  String get coloranUncertain =>
      'Örnek tutarsız ya da ışık yetersiz/aşırı olabilir; sonucu kontrol et.';

  @override
  String get coloranUncertainty =>
      'Fotoğraftaki renk; ışık, kamera ve beyaz dengesine göre gerçek renkten farklı görünebilir. Bu yüzden örnek yalnızca bir öneridir.';

  @override
  String get colorfamilyBlue => 'Mavi tonları';

  @override
  String get colorfamilyBrown => 'Kahve tonları';

  @override
  String get colorfamilyGreen => 'Yeşil tonları';

  @override
  String get colorfamilyNeutral => 'Nötr';

  @override
  String get colorfamilyOrange => 'Turuncu tonları';

  @override
  String get colorfamilyPink => 'Pembe tonları';

  @override
  String get colorfamilyPurple => 'Mor tonları';

  @override
  String get colorfamilyRed => 'Kırmızı tonları';

  @override
  String get colorfamilyYellow => 'Sarı tonları';

  @override
  String get comingSoonBody =>
      'Bu özellik gelecek güncellemede kullanıma açılacak.';

  @override
  String get comingSoonInterest => 'İlgileniyorum';

  @override
  String get comingSoonInterestHint =>
      'Bu tercih yalnızca bu cihazda saklanır ve hiçbir yere gönderilmez.';

  @override
  String get comingSoonInterestRemovedSnack => 'İlgi kaydı kaldırıldı.';

  @override
  String get comingSoonInterestSaved => 'İlgin kaydedildi';

  @override
  String get comingSoonInterestSnack => 'İlgin bu cihaza kaydedildi.';

  @override
  String get comingSoonLabel => 'Yakında geliyor';

  @override
  String get commonAdd => 'Ekle';

  @override
  String get commonApply => 'Uygula';

  @override
  String get commonBack => 'Geri dön';

  @override
  String get commonCancel => 'Vazgeç';

  @override
  String get commonClear => 'Temizle';

  @override
  String get commonClose => 'Kapat';

  @override
  String get commonComingSoon => 'Yakında';

  @override
  String get commonContinue => 'Devam';

  @override
  String get commonDelete => 'Sil';

  @override
  String get commonDeleted => 'Silindi';

  @override
  String get commonDone => 'Tamam';

  @override
  String get commonEdit => 'Düzenle';

  @override
  String get commonFavorite => 'Favori';

  @override
  String get commonFavorites => 'Favoriler';

  @override
  String get commonFilter => 'Filtrele';

  @override
  String get commonLoading => 'Yükleniyor';

  @override
  String get commonNo => 'Hayır';

  @override
  String get commonNone => 'Yok';

  @override
  String get commonNotCalculable => 'Henüz hesaplanamaz';

  @override
  String get commonNotifications => 'Bildirimler';

  @override
  String get commonOptional => 'İsteğe bağlı';

  @override
  String get commonPremiumBadge => 'Premium';

  @override
  String get commonRequired => 'Zorunlu alan';

  @override
  String get commonRetry => 'Tekrar dene';

  @override
  String get commonSave => 'Kaydet';

  @override
  String get commonSaved => 'Kaydedildi';

  @override
  String get commonSearch => 'Ara';

  @override
  String get commonSeeAll => 'Tümünü gör';

  @override
  String get commonSkip => 'Atla';

  @override
  String get commonToday => 'Bugün';

  @override
  String get commonUnavailableShort => 'Şu an kapalı';

  @override
  String get commonUndo => 'Geri al';

  @override
  String get commonUnknown => 'Bilinmiyor';

  @override
  String get commonYes => 'Evet';

  @override
  String get consentOff => 'Kapalı — hiçbir veri gönderilmez';

  @override
  String get consentOn => 'Açık';

  @override
  String get consentRevokeNote =>
      'İznini istediğin zaman kapatabilirsin; kapatınca yeni işlem başlatılmaz.';

  @override
  String get consentSignInAction => 'Giriş yap';

  @override
  String get consentSignInTitle => 'Hesap gerekli';

  @override
  String get coupleCreate => 'Çift grubu oluştur';

  @override
  String get coupleCreated =>
      'Çift grubu oluşturuldu. Şimdi partnerini davet et.';

  @override
  String get coupleIntro =>
      'İki yetişkin, kendi seçtikleri parçaları paylaşarak renk ve tarz olarak uyumlu kombinler görebilir. Her ikinizin de ayrı onayı gerekir.';

  @override
  String get coupleInviteAction => 'Partnerini davet et';

  @override
  String get coupleInviteTitle => 'Partner daveti';

  @override
  String get coupleLeave => 'Çift grubundan ayrıl';

  @override
  String get coupleLeaveBody =>
      'Ayrılırsan paylaşımın hemen kapanır ve paylaştığın parçalar silinir.';

  @override
  String get coupleMyConsent => 'Çift paylaşımına onay veriyorum';

  @override
  String get coupleMyConsentHelp =>
      'Onayını geri çekersen paylaşım hemen kapanır ve paylaştığın parçalar silinir.';

  @override
  String get coupleNoteAdults =>
      'Çift paylaşımı yalnızca iki yetişkin içindir.';

  @override
  String get coupleNoteRevoke =>
      'Taraflardan biri onayını geri çekince ya da ayrılınca erişim anında kapanır.';

  @override
  String couplePairMine(Object items) {
    return 'Sen: $items';
  }

  @override
  String couplePairPartner(Object items) {
    return 'Partnerin: $items';
  }

  @override
  String get couplePartnerConsentNo => 'Partnerin henüz onay vermedi.';

  @override
  String get couplePartnerConsentYes => 'Partnerin onay verdi.';

  @override
  String couplePartnerShared(Object n) {
    return 'Partnerinin paylaştığı parça: $n';
  }

  @override
  String get coupleShareEmpty => 'Dolabında paylaşılabilecek parça yok.';

  @override
  String get coupleShareTitle => 'Paylaştığın parçalar';

  @override
  String get coupleShareWhat =>
      'Yalnızca ad, tür, renk, mevsim ve kullanım alanı paylaşılır. Fotoğraf, fiyat, marka ve notlar paylaşılmaz.';

  @override
  String get coupleStatusClosed => 'Paylaşım kapalı: iki onay gerekiyor.';

  @override
  String get coupleStatusOpen => 'Paylaşım açık';

  @override
  String get coupleSuggestAction => 'Uyumlu kombin öner';

  @override
  String get coupleSuggestNone =>
      'Paylaşılan parçalarla şu an uyumlu geçerli kombin çifti bulunamadı.';

  @override
  String get coupleSuggestTitle => 'Birlikte uyumlu kombinler';

  @override
  String get coupleUnnamed => 'Adsız parça';

  @override
  String get coupleWaitingPartner => 'Partnerinin katılması bekleniyor';

  @override
  String get dailyAlternatives => 'Alternatifler';

  @override
  String get dailyAlternativesNote =>
      'Bir alternatifi seçersen mevcut planı değiştirmek için onayın istenir.';

  @override
  String get dailyDirtyMessage =>
      'Seçtiklerin kirli olarak işaretlenir ve temizlenene kadar önerilmez. Hiçbirini seçmeyebilirsin.';

  @override
  String get dailyDirtyTitle => 'Hangi parçalar yıkanacak?';

  @override
  String get dailyNoPlan =>
      'Bu gün için plan yok; aşağıdaki önerilerden birini planlayabilirsin.';

  @override
  String get dailyNotifBody => 'Günün planına ve önerilere göz at.';

  @override
  String get dailyNotifTitle => 'Bugün ne giysem?';

  @override
  String get dailyOpenDay => 'Günü aç';

  @override
  String get dailyPlan => 'Günün planı';

  @override
  String get dailyReminder => 'Sabah bildirimi';

  @override
  String dailyReminderAt(Object time) {
    return 'Saat $time civarında';
  }

  @override
  String get dailyReminderDenied =>
      'Bildirim izni yok; önerileri uygulama içinde görmeye devam edebilirsin.';

  @override
  String get dailyReminderNote =>
      'Bildirim, uygulamayı her açtığında bir sonraki sabah için yeniden kurulur. Cihazın pil ve sistem kısıtları nedeniyle birkaç dakika gecikebilir.';

  @override
  String get dailyReminderOff => 'Kapalı';

  @override
  String get dailyReminderSet => 'Sabah bildirimi kuruldu';

  @override
  String get dailyReminderTime => 'Bildirim saati';

  @override
  String get dailyReminderToggle => 'Her sabah stil önerisi hatırlat';

  @override
  String get dailyShowAlternatives => 'Alternatif göster';

  @override
  String get dailySuggestions => 'Öneriler';

  @override
  String get dailyTomorrow => 'Yarın';

  @override
  String get dailyWeatherConcern =>
      'Girilen havaya göre bu plan ideal olmayabilir. Plan değişmedi; istersen alternatiflere bak.';

  @override
  String get disposalAdd => 'Listeye ekle';

  @override
  String get disposalDoneBody =>
      'Kıyafet “elden çıkarıldı” nedeniyle arşive kaldırılır. Geçmiş kombinlerin ve istatistiklerin korunur.';

  @override
  String get disposalDoneRepairBody =>
      'Kıyafet tamirden döndü olarak işaretlenir ve temiz durumuna geçer.';

  @override
  String get disposalEmpty => 'Listelerin boş.';

  @override
  String get disposalHistory => 'Elden çıkarma geçmişi';

  @override
  String get disposalHistoryEmpty => 'Henüz kayıt yok.';

  @override
  String get disposalKindDiscard => 'Geri dönüşüm / at';

  @override
  String get disposalKindDonate => 'Bağışla';

  @override
  String get disposalKindRepair => 'Tamir ettir';

  @override
  String get disposalKindSell => 'Sat';

  @override
  String get disposalListed => 'Listeye eklendi.';

  @override
  String get disposalLists => 'Bağış / satış / tamir listeleri';

  @override
  String get disposalMarkDone => 'Tamamlandı olarak işaretle';

  @override
  String get disposalNoPlatform =>
      'Satış platformu, ödeme veya kargo bağlantısı yoktur; listeler yalnızca senin takibin içindir.';

  @override
  String get disposalStatusCancelled => 'Vazgeçildi';

  @override
  String get disposalStatusDone => 'Tamamlandı';

  @override
  String get disposalStatusListed => 'Listede';

  @override
  String get eventsAnniversary => 'Yıl dönümü';

  @override
  String get eventsAnniversaryHint =>
      'Şık ve kişisel; sevdiğin parçalar öne çıkar.';

  @override
  String get eventsBirthday => 'Doğum günü';

  @override
  String get eventsBirthdayHint =>
      'Günlük ama özenli; renkli parçalar için iyi bir gün.';

  @override
  String get eventsDressActive => 'Aktif';

  @override
  String get eventsDressCasual => 'Günlük';

  @override
  String get eventsDressFormal => 'Resmi';

  @override
  String get eventsDressSmart => 'Şık';

  @override
  String get eventsEngagement => 'Nişan';

  @override
  String get eventsEngagementHint =>
      'Düğüne benzer resmi bir kural; özenli ve şık parçalar.';

  @override
  String get eventsGraduation => 'Mezuniyet';

  @override
  String get eventsGraduationHint =>
      'Şık ama rahat; uzun süre ayakta kalacağın için ayakkabıya dikkat et.';

  @override
  String get eventsIntro =>
      'Bir özel gün seç; kıyafet kuralına uygun kombinler dolabındaki parçalardan önerilir. Önce günü seçersin.';

  @override
  String get eventsJobInterview => 'İş görüşmesi';

  @override
  String get eventsJobInterviewHint =>
      'Sade ve şık; gömlek, pantolon, blazer gibi parçalar öne çıkar.';

  @override
  String get eventsNote =>
      'Kıyafet kuralları genel ipuçlarıdır; davet sahibinin isteği her zaman önce gelir.';

  @override
  String get eventsPickDate => 'Etkinlik günü';

  @override
  String get eventsSchoolWork => 'Okul / iş';

  @override
  String get eventsSchoolWorkHint =>
      'Düzenli ve rahat; iş/okul için işaretli parçalar öne çıkar.';

  @override
  String get eventsTitle => 'Özel gün';

  @override
  String get eventsWedding => 'Düğün';

  @override
  String get eventsWeddingHint =>
      'Resmi parçalar öne çıkar; spor ayakkabı, şort ve tişört elenir.';

  @override
  String familyCardTitle(Object n) {
    return 'Aile gardırobu · $n üye';
  }

  @override
  String get familyChildren =>
      'Çocuk profilleri bu sürümde yok. Çocuklar için sosyal paylaşım, beden fotoğrafı ve sanal deneme hiçbir zaman açılmaz.';

  @override
  String get familyCreate => 'Aile grubu oluştur';

  @override
  String get familyCreated => 'Aile grubu oluşturuldu.';

  @override
  String get familyEmpty => 'Henüz bir aile grubunda değilsin.';

  @override
  String get familyInviteAction => 'Üye davet et';

  @override
  String get familyInviteBody =>
      'Bu bağlantıyı yalnızca davet etmek istediğin kişiyle paylaş. Bağlantı 7 gün geçerlidir ve bir kez kullanılabilir.';

  @override
  String get familyInviteCopy => 'Kopyala';

  @override
  String familyInviteExpires(Object time) {
    return 'Son geçerlilik: $time';
  }

  @override
  String get familyInviteRevoke => 'Daveti iptal et';

  @override
  String get familyInviteRevoked => 'Davet iptal edildi.';

  @override
  String get familyInviteShare => 'Paylaş';

  @override
  String familyInviteShareText(Object link) {
    return 'ClosetNexa davetim: $link';
  }

  @override
  String get familyInviteTitle => 'Davet bağlantısı';

  @override
  String get familyInviteViewer => 'Görüntüleyici davet et';

  @override
  String get familyJoinAction => 'Katıl';

  @override
  String get familyJoinField => 'Davet bağlantısı veya kodu';

  @override
  String get familyJoinHint => 'Sana gönderilen bağlantıyı yapıştır';

  @override
  String get familyJoinTitle => 'Davetle katıl';

  @override
  String get familyJoined => 'Gruba katıldın.';

  @override
  String get familyLabelTitle => 'Bu cihazda gösterilecek ad';

  @override
  String get familyLeave => 'Gruptan ayrıl';

  @override
  String get familyLeaveBody =>
      'Gruptan ayrılırsan paylaştığın parçalar gruptan kaldırılır. Kendi dolabın sende kalır.';

  @override
  String get familyLeaveDeleteBody =>
      'Gruptaki tek kişi sensin; ayrılırsan grup ve paylaşımları silinir.';

  @override
  String get familyLeft => 'Gruptan ayrıldın.';

  @override
  String familyMemberAnon(Object id) {
    return 'Üye $id';
  }

  @override
  String familyMyRole(Object role) {
    return 'Rolün: $role';
  }

  @override
  String get familyNoContacts =>
      'Rehberine erişilmez; davet yalnızca senin paylaştığın bağlantıyla yapılır.';

  @override
  String get familyOwnership =>
      'Her üyenin dolabı kendisine aittir. Gruba yalnızca senin seçtiğin parçalar paylaşılır; erişim kaldırıldığında paylaşımlar silinir.';

  @override
  String get familyRemoveAction => 'Gruptan çıkar';

  @override
  String get familyRemoveBody =>
      'Bu üyenin erişimi kaldırılır ve paylaştığı parçalar gruptan silinir.';

  @override
  String get familyRemoveTitle => 'Üyeyi çıkar?';

  @override
  String get familyRemoved => 'Üye çıkarıldı.';

  @override
  String get familyRoleAdmin => 'Yönetici';

  @override
  String get familyRoleMember => 'Üye';

  @override
  String get familyRoleOwner => 'Sahip';

  @override
  String get familyRoleViewer => 'Görüntüleyici';

  @override
  String get familyTransferAction => 'Sahipliği devret';

  @override
  String get familyTransferBody =>
      'Bu üye grubun sahibi olur; sen yönetici olursun.';

  @override
  String get familyTransferTitle => 'Sahipliği devret?';

  @override
  String get familyYou => 'Sen';

  @override
  String get featureAuthReset => 'Parola sıfırlama';

  @override
  String get featureAuthSignIn => 'Giriş yap';

  @override
  String get featureAuthSignUp => 'Üye ol';

  @override
  String get featureAuthVerify => 'E-posta doğrulama';

  @override
  String get featureCalendar => 'Takvim';

  @override
  String get featureCalendarDay => 'Günlük plan';

  @override
  String get featureCalendarJournal => 'Stil günlüğü';

  @override
  String get featureCalendarJournalDesc =>
      'Giydiklerini notlar ve fotoğraflarla kaydet.';

  @override
  String get featureCalendarWeather => 'Hava durumu';

  @override
  String get featureCalendarWeatherDesc =>
      'Planlarını hava tahminiyle birlikte gör.';

  @override
  String get featureCalendarWeekPlan => 'Haftalık plan';

  @override
  String get featureCalendarWeekPlanDesc =>
      'Haftanın tüm kombinlerini tek seferde planla.';

  @override
  String get featureDailyStyle => 'Günün stili';

  @override
  String get featureDailyStyleDesc =>
      'Her sabah dolabından sana özel bir öneri.';

  @override
  String get featureInspiration => 'İlham panosu';

  @override
  String get featureInspirationDesc =>
      'Beğendiğin görünümleri topla ve dolabınla eşleştir.';

  @override
  String get featureNotifications => 'Bildirim merkezi';

  @override
  String get featureOnboarding => 'Tanıtım';

  @override
  String get featureOnboardingStyle => 'Stil tercihleri';

  @override
  String get featureOutfitDetail => 'Kombin detayı';

  @override
  String get featureOutfitEdit => 'Kombini düzenle';

  @override
  String get featureOutfitsAccessories => 'Aksesuar önerisi';

  @override
  String get featureOutfitsAccessoriesDesc =>
      'Kombinini tamamlayacak aksesuarları bul.';

  @override
  String get featureOutfitsCouple => 'Çift kombini';

  @override
  String get featureOutfitsCoupleDesc => 'Birlikte uyumlu görünümler planla.';

  @override
  String get featureOutfitsCreate => 'Kombin oluştur';

  @override
  String get featureOutfitsMood => 'Ruh haline göre';

  @override
  String get featureOutfitsMoodDesc =>
      'Bugünkü ruh haline uygun kombin önerileri.';

  @override
  String get featureOutfitsOneFive => '1 parça 5 kombin';

  @override
  String get featureOutfitsOneFiveDesc =>
      'Tek bir parçayla beş farklı kombin keşfet.';

  @override
  String get featureOutfitsPoll => 'Kombin anketi';

  @override
  String get featureOutfitsPollDesc =>
      'Arkadaşlarına sor, hangisini giymelisin?';

  @override
  String get featureOutfitsRecreate => 'Görünümü yeniden oluştur';

  @override
  String get featureOutfitsRecreateDesc =>
      'Beğendiğin bir görünümü kendi dolabınla oluştur.';

  @override
  String get featureOutfitsRefresh => 'Kombin tazele';

  @override
  String get featureOutfitsRefreshDesc =>
      'Sık giydiğin kombinlere yeni dokunuşlar.';

  @override
  String get featureOutfitsReplace => 'Parça değiştir';

  @override
  String get featureOutfitsReplaceDesc =>
      'Kombindeki bir parçaya uygun alternatif bul.';

  @override
  String get featureOutfitsSuggestAdvanced => 'Hava durumuna göre';

  @override
  String get featureOutfitsSuggestAdvancedDesc =>
      'Hava, etkinlik ve tercihlerine göre öğrenen öneriler.';

  @override
  String get featureOutfitsSuggestBasic => 'Akıllı kombin';

  @override
  String get featureOutfitsSuggestBasicDesc =>
      'Dolabından kurallara dayalı öneriler';

  @override
  String get featureOutfitsTryOn => 'Sanal deneme';

  @override
  String get featureOutfitsTryOnDesc => 'Kombini giymeden önce üzerinde gör.';

  @override
  String get featureProfileAccount => 'Hesap';

  @override
  String get featureProfileAppearance => 'Tema ve görünüm';

  @override
  String get featureProfileColorAnalysis => 'Renk analizi';

  @override
  String get featureProfileColorAnalysisDesc =>
      'Sana en çok yakışan renk paletini keşfet.';

  @override
  String get featureProfileFamily => 'Aile';

  @override
  String get featureProfileFamilyDesc =>
      'Aile üyelerinin dolaplarını ayrı ve güvenli yönet.';

  @override
  String get featureProfilePermissions => 'İzinler';

  @override
  String get featureProfilePremium => 'Premium';

  @override
  String get featureProfilePremiumDesc =>
      'Gelişmiş yapay zekâ ve yoğun analiz için ek kota.';

  @override
  String get featureProfilePrivacy => 'Gizlilik ve veriler';

  @override
  String get featureProfileSettings => 'Ayarlar';

  @override
  String get featureProfileSizes => 'Beden bilgilerim';

  @override
  String get featureProfileSizesDesc =>
      'Ölçülerini ve marka bazlı bedenlerini sakla.';

  @override
  String get featureProfileStatsAdvanced => 'Gardırop sağlık puanı';

  @override
  String get featureProfileStatsAdvancedDesc =>
      'Dolabının dengesini ve kullanım verimini ölç.';

  @override
  String get featureProfileStatsBasic => 'Gardırop analizi';

  @override
  String get featureProfileStatsBasicDesc => 'Kullanım ve maliyet özeti';

  @override
  String get featureProfileStyleAdvanced => 'Gelişmiş stil profili';

  @override
  String get featureProfileStyleAdvancedDesc =>
      'Vücut tipi, renk ve tarz tercihlerinle daha isabetli öneriler.';

  @override
  String get featureProfileStyleBasic => 'Stil profilim';

  @override
  String get featureProfileSupport => 'Destek';

  @override
  String get featureProfileSync => 'Bulut senkronizasyonu';

  @override
  String get featureProfileSyncDesc =>
      'Dolabını cihazların arasında güvenle eşitle.';

  @override
  String get featureShopping => 'Alışveriş listesi';

  @override
  String get featureShoppingAdd => 'Listeye ekle';

  @override
  String get featureShoppingAnalyze => 'Satın almadan analiz';

  @override
  String get featureShoppingAnalyzeDesc =>
      'Almadan önce ürünün dolabınla kaç kombin oluşturacağını gör.';

  @override
  String get featureShoppingDesc => 'İhtiyaçlarını ve isteklerini planla.';

  @override
  String get featureShoppingItem => 'Liste öğesi';

  @override
  String get featureSpecialEvents => 'Özel günler';

  @override
  String get featureSpecialEventsDesc =>
      'Düğün, toplantı gibi etkinlikler için kombin planla.';

  @override
  String get featureStyleChat => 'Stil asistanı';

  @override
  String get featureStyleChatDesc =>
      'Sorularını yazarak veya sesle sor, dolabına göre yanıt al.';

  @override
  String get featureStyleWorldAdvice => 'Stil danışma';

  @override
  String get featureStyleWorldAdviceDesc =>
      'Topluluktan kontrollü şekilde fikir iste.';

  @override
  String get featureStyleWorldAffiliate => 'Ürün bağlantıları';

  @override
  String get featureStyleWorldAffiliateDesc =>
      'Paylaşımlardaki ürünlere açıkça belirtilen bağlantılar.';

  @override
  String get featureStyleWorldBadges => 'Rozetler';

  @override
  String get featureStyleWorldBadgesDesc => 'Katkıların için rozet kazan.';

  @override
  String get featureStyleWorldBattles => 'Kombin oylaması';

  @override
  String get featureStyleWorldBattlesDesc =>
      'İki kombin karşı karşıya, topluluk seçsin.';

  @override
  String get featureStyleWorldBrands => 'Marka profilleri';

  @override
  String get featureStyleWorldBrandsDesc =>
      'Markaların koleksiyonlarını keşfet.';

  @override
  String get featureStyleWorldBudget => 'Bütçe ve tarz uyarlama';

  @override
  String get featureStyleWorldBudgetDesc =>
      'Bir görünümü bütçene ve tarzına uyarla.';

  @override
  String get featureStyleWorldChallenges => 'Yarışmalar';

  @override
  String get featureStyleWorldChallengesDesc =>
      'Temalı stil yarışmalarına katıl.';

  @override
  String get featureStyleWorldClubs => 'Stil kulüpleri';

  @override
  String get featureStyleWorldClubsDesc =>
      'Ortak ilgi alanlarına sahip topluluklar.';

  @override
  String get featureStyleWorldCollab => 'Ortak kombin';

  @override
  String get featureStyleWorldCollabDesc =>
      'Bir arkadaşınla birlikte kombin oluştur.';

  @override
  String get featureStyleWorldCollections => 'Koleksiyonlar';

  @override
  String get featureStyleWorldCollectionsDesc =>
      'Beğendiğin kombinleri koleksiyonlarda sakla.';

  @override
  String get featureStyleWorldCreator => 'Üretici analizi';

  @override
  String get featureStyleWorldCreatorDesc =>
      'Paylaşımlarının erişimini ve etkileşimini gör.';

  @override
  String get featureStyleWorldDesc =>
      'Kombinlerini paylaş, ilham al ve kendi dolabınla yeniden oluştur.';

  @override
  String get featureStyleWorldFollowing => 'Takip ettiklerim';

  @override
  String get featureStyleWorldFollowingDesc =>
      'Takip ettiğin kişilerin paylaşımları.';

  @override
  String get featureStyleWorldGlobal => 'Global keşfet ayarları';

  @override
  String get featureStyleWorldGlobalDesc =>
      'Ülke, sezon ve para birimine göre yerel veya global trendleri seç.';

  @override
  String get featureStyleWorldLineage => 'Kombin soy ağacı';

  @override
  String get featureStyleWorldLineageDesc =>
      'Bir kombinin nasıl yeniden yorumlandığını izle.';

  @override
  String get featureStyleWorldPost => 'Gönderi';

  @override
  String get featureStyleWorldPostDesc =>
      'Kombin ayrıntıları, parçalar ve yorumlar.';

  @override
  String get featureStyleWorldPrivacy => 'Sosyal gizlilik';

  @override
  String get featureStyleWorldPrivacyDesc =>
      'Kimlerin seni görebileceğini sen belirle.';

  @override
  String get featureStyleWorldPublish => 'Paylaş';

  @override
  String get featureStyleWorldPublishDesc =>
      'Kombinini seçtiğin bilgilerle güvenle paylaş.';

  @override
  String get featureStyleWorldRemix => 'Yeniden oluştur';

  @override
  String get featureStyleWorldRemixDesc =>
      'Bir paylaşımı kendi dolabınla yeniden yorumla.';

  @override
  String get featureStyleWorldReport => 'Şikâyet ve engelleme';

  @override
  String get featureStyleWorldReportDesc =>
      'Uygunsuz içeriği bildir, kişileri engelle.';

  @override
  String get featureStyleWorldSearch => 'Keşfet araması';

  @override
  String get featureStyleWorldSearchDesc =>
      'Kombinleri renk, tarz ve bütçeye göre ara.';

  @override
  String get featureStyleWorldTrends => 'Trendler';

  @override
  String get featureStyleWorldTrendsDesc => 'Topluluğun öne çıkan stilleri.';

  @override
  String get featureStyleWorldTryOn => 'Paylaşımı dene';

  @override
  String get featureStyleWorldTryOnDesc =>
      'Beğendiğin görünümü sanal olarak üzerinde gör.';

  @override
  String get featureStyleWorldUser => 'Kullanıcı profili';

  @override
  String get featureStyleWorldUserDesc =>
      'Paylaşımlar, koleksiyonlar ve takip listeleri.';

  @override
  String get featureStyleWorldWardrobeMatch => 'Gardırobumla keşfet';

  @override
  String get featureStyleWorldWardrobeMatchDesc =>
      'Dolabındaki parçalarla yapılabilecek paylaşımları gör.';

  @override
  String get featureTravel => 'Valiz hazırla';

  @override
  String get featureTravelDesc =>
      'Seyahat gün sayısına göre valiz listesi oluştur.';

  @override
  String get featureWardrobeAdd => 'Kıyafet ekle';

  @override
  String get featureWardrobeAddDesc => 'Fotoğrafla hızlıca ekle';

  @override
  String get featureWardrobeArchive => 'Arşiv';

  @override
  String get featureWardrobeArchiveDesc =>
      'Kullanmadığın parçaları ayrı bir arşivde yönet.';

  @override
  String get featureWardrobeBatch => 'Toplu ekle';

  @override
  String get featureWardrobeCapsule => 'Kapsül dolap';

  @override
  String get featureWardrobeCapsuleDesc =>
      'Az parçayla çok kombin oluşturan seçki hazırla.';

  @override
  String get featureWardrobeCareAdvanced => 'Gelişmiş bakım';

  @override
  String get featureWardrobeCareAdvancedDesc =>
      'Yıkama talimatları ve bakım hatırlatmaları.';

  @override
  String get featureWardrobeCareBasic => 'Bakım ve çamaşır';

  @override
  String get featureWardrobeChallenges => 'Dolap görevleri';

  @override
  String get featureWardrobeChallengesDesc =>
      'Unuttuğun parçaları giymen için eğlenceli görevler.';

  @override
  String get featureWardrobeFilter => 'Filtreler';

  @override
  String get featureWardrobeImport => 'İçe aktar';

  @override
  String get featureWardrobeImportDesc =>
      'Kayıtlı dolabını başka kaynaklardan aktar.';

  @override
  String get featureWardrobeItem => 'Kıyafet detayı';

  @override
  String get featureWardrobeItemEdit => 'Kıyafeti düzenle';

  @override
  String get featureWardrobeLocations => 'Dolap konumları';

  @override
  String get featureWardrobeLocationsDesc =>
      'Birden fazla dolabı ve konumu ayrı yönet.';

  @override
  String get featureWardrobeOptimize => 'Dolap optimizasyonu';

  @override
  String get featureWardrobeOptimizeDesc =>
      'Az kullanılan ve eksik parçaları keşfet.';

  @override
  String get featureWelcomeAuth => 'Hoş geldin';

  @override
  String get featureWelcomeLanguage => 'Dil seçimi';

  @override
  String get garment2Location => 'Konum (dolap/ev/depo)';

  @override
  String get garment2Material => 'Malzeme';

  @override
  String get garment2MaterialHint => 'ör. pamuk, yün, keten';

  @override
  String get garment2SizeSystem => 'Beden sistemi (isteğe bağlı)';

  @override
  String get healthCOutfits => 'Kombin potansiyeli';

  @override
  String get healthCUnique => 'Benzersizlik';

  @override
  String get healthCUsage => 'Kullanım';

  @override
  String get healthCVariety => 'Çeşitlilik';

  @override
  String healthDOutfits(Object count, Object full) {
    return '$count geçerli kombin ($full ve üzeri tam puan)';
  }

  @override
  String healthDUnique(Object dupes) {
    return 'Birbirine çok benzeyen $dupes parça (aynı tür, renk ve desen)';
  }

  @override
  String healthDUsage(Object active, Object worn) {
    return 'Son 90 günde $active aktif parçanın $worn tanesi giyildi.';
  }

  @override
  String healthDUsageInsufficient(
    Object days,
    Object minDays,
    Object minWears,
    Object wears,
  ) {
    return 'Yetersiz veri: $days günlük geçmiş, $wears kayıt (en az $minDays gün ve $minWears kayıt gerekir).';
  }

  @override
  String healthDVariety(Object families, Object slots) {
    return 'Temel yuvalar: $slots/4 · renk ailesi: $families';
  }

  @override
  String get healthFormula =>
      'Formül: 100 × (0,40 Kullanım + 0,20 Çeşitlilik + 0,25 Kombin + 0,15 Benzersizlik). Eksik veri olan bileşen dışarıda bırakılır ve ağırlıklar yeniden ölçeklenir.';

  @override
  String healthNotEnough(Object count, Object min) {
    return 'Puan için en az $min aktif parça gerekir (şu an $count).';
  }

  @override
  String get healthNotPerson =>
      'Bu puan yalnızca gardırobunun işlevselliğini ölçer; seni, bedenini veya görünüşünü puanlamaz.';

  @override
  String get healthPartial =>
      'Kullanım verisi yetersiz olduğu için puan diğer bileşenlerle hesaplandı.';

  @override
  String healthScoreLabel(Object score) {
    return 'Sağlık puanı $score / 100';
  }

  @override
  String get healthTitle => 'Gardırop Sağlık Puanı';

  @override
  String get homeDayNone => 'Plan yok';

  @override
  String get homeGreeting => 'Bugün ne giysem?';

  @override
  String get homeGuideBody => 'Dolabın henüz boş. Üç adımda başlayalım:';

  @override
  String get homeGuideStep1 => 'İlk kıyafetini ekle';

  @override
  String get homeGuideStep1Desc => 'Fotoğraf çek veya galeriden seç.';

  @override
  String get homeGuideStep2 => 'Toplu ekle';

  @override
  String get homeGuideStep2Desc => 'Birden fazla fotoğrafı tek seferde işle.';

  @override
  String get homeGuideStep3 => 'İlk kombinini oluştur';

  @override
  String get homeGuideStep3Desc => 'Parçaları birleştir ve takvime planla.';

  @override
  String get homeGuideTitle => 'Başlangıç rehberi';

  @override
  String get homeOutfitUnnamed => 'Adsız kombin';

  @override
  String get homePlanToday => 'Bugünü planla';

  @override
  String get homePlanned => 'Planlandı';

  @override
  String get homeQuickAdd => 'Hızlı ekle';

  @override
  String get homeTodayNone => 'Bugün için planlanmış kombin yok.';

  @override
  String get homeTodayOutfit => 'Bugünün kombini';

  @override
  String get homeTools => 'Araçlar';

  @override
  String homeUnread(Object count) {
    return '$count okunmamış bildirim';
  }

  @override
  String get homeWeek => 'Bu hafta';

  @override
  String homeWeekSummary(Object planned, Object worn) {
    return '$planned gün planlı, $worn gün giyildi';
  }

  @override
  String get homeWorn => 'Giyildi';

  @override
  String importApply(Object count) {
    return '$count kaydı içe aktar';
  }

  @override
  String importDone(Object count) {
    return 'İçe aktarma tamamlandı: $count kayıt eklendi.';
  }

  @override
  String get importErrorFormat =>
      'Bu dosya bu uygulamanın dışa aktarım biçiminde değil.';

  @override
  String get importErrorNewer =>
      'Dosya uygulamanın daha yeni bir sürümünden. Önce uygulamayı güncelle.';

  @override
  String get importErrorNotJson => 'Dosya okunabilir bir JSON değil.';

  @override
  String get importErrorRead => 'Dosya okunamadı.';

  @override
  String get importIntro =>
      'Bu uygulamadan aldığın dışa aktarım dosyasını (JSON) içe aktar. Aynı kayıtlar ikinci kez eklenmez.';

  @override
  String get importInvalid => 'Bu dosya içe aktarılamıyor';

  @override
  String importMissingPhotos(Object count) {
    return '$count fotoğraf bu cihazda bulunamadı; ilgili kıyafetler görselsiz eklenir.';
  }

  @override
  String get importNothing => 'Eklenecek yeni kayıt yok';

  @override
  String get importOnDevice => 'Bu cihazdaki dışa aktarımlar';

  @override
  String get importPhotosNote =>
      'Fotoğraflar dışa aktarım dosyasının içinde değildir. Fotoğraf bu cihazda yoksa kıyafet görselsiz eklenir. Hatırlatmalar yeniden kurulmaz; başka uygulama veya sitelerden içe aktarma yapılmaz.';

  @override
  String get importPickFile => 'Dosya seç';

  @override
  String importPreview(Object source) {
    return 'Önizleme: $source';
  }

  @override
  String get importRemindersNote =>
      'Plan hatırlatmaları içe aktarılmaz; gerekirse takvimden yeniden kur.';

  @override
  String importSkipped(Object count) {
    return '$count kayıt zaten vardı, atlandı.';
  }

  @override
  String get importTGarments => 'Kıyafet';

  @override
  String get importTLocations => 'Konum';

  @override
  String get importTOther => 'Diğer kayıtlar';

  @override
  String get importTOutfits => 'Kombin';

  @override
  String get importTPlans => 'Takvim planı';

  @override
  String get importTShopping => 'Alışveriş kalemi';

  @override
  String get importTWears => 'Giyilme kaydı';

  @override
  String get inspoAddPiece => 'Parça ekle';

  @override
  String get inspoCategoryOnly =>
      'Renk belirtilmediği için yalnızca kategoriye göre eşleşti.';

  @override
  String get inspoConfirmPiece => 'Parçayı onayla';

  @override
  String get inspoDoIHave => 'Gardırobumda bu kombin var mı?';

  @override
  String get inspoEdit => 'İlhamı düzenle';

  @override
  String get inspoEmptyBody =>
      'Beğendiğin bir kombinin fotoğrafını veya ekran görüntüsünü ekle, içindeki parçaları işaretle; dolabında benzerleri olup olmadığını görelim.';

  @override
  String get inspoEmptyError => 'Fotoğraf, not veya en az bir parça ekle.';

  @override
  String get inspoEmptyTitle => 'İlham panon boş';

  @override
  String inspoHaveCount(Object have, Object total) {
    return '$total parçanın $have tanesine benzer var';
  }

  @override
  String get inspoLink => 'Kaynak bağlantısı';

  @override
  String inspoMissing(Object count) {
    return 'Eksik parçalar ($count)';
  }

  @override
  String get inspoMissingToShopping => 'Eksikleri istek listesine ekle';

  @override
  String get inspoNew => 'İlham ekle';

  @override
  String get inspoNoPieces => 'Parça işaretlenmedi';

  @override
  String get inspoNoPiecesHelp =>
      'Karşılaştırmak için önce görseldeki parçaları işaretle.';

  @override
  String get inspoNotFound => 'Bu ilham bulunamadı veya silindi.';

  @override
  String get inspoNote => 'Not';

  @override
  String get inspoPhotoAdd => 'Fotoğraf veya ekran görüntüsü ekle';

  @override
  String get inspoPhotoChange => 'Fotoğrafı değiştir';

  @override
  String get inspoPhotoNote =>
      'Fotoğraf yalnızca bu cihazda saklanır. Başkasına ait görselleri yalnızca kişisel ilham için kaydet.';

  @override
  String get inspoPieces => 'Görseldeki parçalar';

  @override
  String get inspoPiecesNote =>
      'Uygulamada otomatik parça tanıma yok. Gördüğün parçaları kategori ve renkle sen işaretlersin.';

  @override
  String get inspoResultComplete =>
      'Her parça için dolabında benzer bir parça var.';

  @override
  String inspoResultPartial(Object have, Object total) {
    return '$total parçanın $have tanesi için dolabında benzer var.';
  }

  @override
  String get inspoShoppingNote => 'İlham panosundan eklendi';

  @override
  String get inspoUntitled => 'İlham';

  @override
  String get journalAdd => 'Günlüğe ekle';

  @override
  String get journalDeleteMessage => 'Kayıt ve fotoğrafı bu cihazdan silinir.';

  @override
  String get journalDeleteTitle => 'Kayıt silinsin mi?';

  @override
  String get journalEmptyMessage =>
      'Giydiğin kombinleri fotoğraf ve notlarla kaydet.';

  @override
  String get journalEmptyTitle => 'Günlüğün boş';

  @override
  String get journalFilterNone => 'Bu filtreye uyan kayıt yok.';

  @override
  String get journalFilterPhoto => 'Fotoğraflı';

  @override
  String get journalNeedContent => 'Kombin, fotoğraf veya not ekle.';

  @override
  String get journalOutfitOptional => 'Kombin seç (isteğe bağlı)';

  @override
  String get journalPhotoCamera => 'Kamerayla';

  @override
  String get journalPhotoConfirmMessage =>
      'Fotoğraf yalnızca bu cihazdaki günlüğünde saklanır.';

  @override
  String get journalPhotoConfirmTitle => 'Bu fotoğraf eklensin mi?';

  @override
  String get journalPhotoFailed =>
      'Fotoğraf işlenemedi. Başka bir fotoğraf dene.';

  @override
  String get journalPhotoGallery => 'Galeriden';

  @override
  String get journalPhotoNote =>
      'Fotoğraf yalnızca senin seçtiğin görseldir; sistem fotoğraf seçicisi kullanılır, galeri erişimi istenmez.';

  @override
  String get journalPrivate =>
      'Günlüğün özeldir: yalnızca bu cihazda tutulur, paylaşılmaz.';

  @override
  String get locationsAdd => 'Konum ekle';

  @override
  String get locationsAll => 'Tümü';

  @override
  String get locationsAssign => 'Kıyafet taşı';

  @override
  String locationsAssignTitle(Object name) {
    return '$name konumuna taşı';
  }

  @override
  String locationsAssigned(Object count) {
    return '$count kıyafet taşındı.';
  }

  @override
  String get locationsDefault => 'varsayılan';

  @override
  String locationsDeleteBody(Object count, Object target) {
    return 'Buradaki $count kıyafet “$target” konumuna taşınacak.';
  }

  @override
  String get locationsDeleteTitle => 'Konum silinsin mi?';

  @override
  String locationsDeleted(Object count) {
    return 'Konum silindi, $count kıyafet taşındı.';
  }

  @override
  String get locationsIntro =>
      'Kıyafetlerini dolap, ev ve saklama alanlarına göre düzenle. Bir konumu silersen içindekiler varsayılan dolaba taşınır; hiçbir kıyafet silinmez.';

  @override
  String get locationsKindCloset => 'Dolap';

  @override
  String get locationsKindHome => 'Diğer ev';

  @override
  String get locationsKindStorage => 'Saklama alanı';

  @override
  String get locationsMoveDown => 'Aşağı taşı';

  @override
  String get locationsMoveUp => 'Yukarı taşı';

  @override
  String get locationsName => 'Konum adı';

  @override
  String get locationsShowInWardrobe => 'Dolapta göster';

  @override
  String get moodBold => 'Cesur';

  @override
  String get moodBoldDesc => 'Güçlü renkler ve desenler.';

  @override
  String get moodClassic => 'Klasik';

  @override
  String get moodClassicDesc => 'Nötr renkler ve şık parçalar.';

  @override
  String get moodEnergetic => 'Enerjik';

  @override
  String get moodEnergeticDesc => 'Canlı, parlak renkler.';

  @override
  String get moodIntro =>
      'Bugün nasıl hissetmek istiyorsun? Seçtiğin hissiyat önerileri yönlendirir; seni etiketlemez.';

  @override
  String get moodMinimal => 'Sade';

  @override
  String get moodMinimalDesc => 'Düz, nötr ve az parçalı.';

  @override
  String get moodNote =>
      'Hissiyat yalnızca renk ve parça türlerine göre puan ekler.';

  @override
  String get moodRelaxed => 'Rahat';

  @override
  String get moodRelaxedDesc => 'Gündelik, rahat parçalar.';

  @override
  String get moodRomantic => 'Romantik';

  @override
  String get moodRomanticDesc =>
      'Yumuşak tonlar, çiçek desenleri, akışkan parçalar.';

  @override
  String get moodSporty => 'Sportif';

  @override
  String get moodSportyDesc => 'Hareket rahatlığı olan parçalar.';

  @override
  String get moodTitle => 'Hissiyat';

  @override
  String get notifChannelReminders => 'Hatırlatmalar';

  @override
  String get notifChannelRemindersDesc =>
      'Kombin planı ve günlük stil hatırlatmaları';

  @override
  String get notifClear => 'Tümünü temizle';

  @override
  String get notifClearConfirm => 'Tüm bildirimler bu cihazdan silinecek.';

  @override
  String get notifEmptyBody =>
      'Plan hatırlatmaları ve uygulama bilgileri burada görünür. İzin vermediğin sürece bildirim gönderilmez.';

  @override
  String get notifEmptyTitle => 'Bildirim yok';

  @override
  String get notifMarkAllRead => 'Tümünü okundu say';

  @override
  String get notifMenu => 'Bildirim seçenekleri';

  @override
  String get notifReminderSettings => 'Hatırlatma ayarları';

  @override
  String get occasionDaily => 'Günlük';

  @override
  String get occasionHome => 'Ev';

  @override
  String get occasionSpecial => 'Özel gün';

  @override
  String get occasionSport => 'Spor';

  @override
  String get occasionWork => 'İş';

  @override
  String get onbAuthGuest => 'Misafir olarak devam et';

  @override
  String get onbAuthGuestNote =>
      'Misafir modunda dolabın yalnızca bu cihazda saklanır. Daha sonra hesap açarsan güvenle aktarabilirsin.';

  @override
  String get onbAuthSubtitle =>
      'Üyelik ücretsizdir. İstersen hesap açmadan da kullanabilirsin.';

  @override
  String get onbAuthTitle => 'Hoş geldin!';

  @override
  String get onbGenderFemale => 'Kadın';

  @override
  String get onbGenderMale => 'Erkek';

  @override
  String get onbGenderNeutral => 'Nötr';

  @override
  String get onbGenderNone => 'Belirtmek istemiyorum';

  @override
  String get onbLanguageSubtitle =>
      'Dili daha sonra Ayarlar\'dan değiştirebilirsin.';

  @override
  String get onbLanguageTitle => 'Dilini seç';

  @override
  String get onbPage1Body =>
      'Kıyafetlerini fotoğrafla ekle, kategori, renk ve duruma göre düzenle.';

  @override
  String get onbPage1Title => 'Dolabın cebinde';

  @override
  String get onbPage2Body =>
      'Parçaları kendin birleştir ya da açıklanabilir kurallarla öneri al.';

  @override
  String get onbPage2Title => 'Kombinlerini oluştur';

  @override
  String get onbPage3Body =>
      'Takvimde kombin planla, giydiğinde onayla ve gerçek kullanımını gör.';

  @override
  String get onbPage3Title => 'Haftanı planla';

  @override
  String onbPageOf(Object n, Object total) {
    return 'Sayfa $n / $total';
  }

  @override
  String get onbStart => 'Başlayalım';

  @override
  String get onbStyleGender => 'Cinsiyet (isteğe bağlı)';

  @override
  String get onbStyleGenderNote =>
      'Yalnızca varsayılan görünümü önerir. Hiçbir kategori kapatılmaz; görünümü istediğin zaman değiştirebilirsin.';

  @override
  String get onbStyleIntro =>
      'Bu bilgilerin hepsi isteğe bağlıdır ve yalnızca bu cihazda saklanır. Önerileri ve görünümü sana göre ayarlamak için kullanılır.';

  @override
  String get optimizeDays => 'gün';

  @override
  String optimizeInsufficient(Object days, Object threshold) {
    return 'Kayıt geçmişin $days gün; $threshold günlük eşik için henüz yeterli değil. Sonuçlar kesin değildir.';
  }

  @override
  String get optimizeIntro =>
      'Uzun süredir giymediğin kıyafetleri gerçek giyilme kayıtlarına göre gör ve istersen bağış, satış veya tamir listesine ekle.';

  @override
  String optimizeLastWorn(Object date, Object days) {
    return 'Son giyilme: $date ($days gün önce)';
  }

  @override
  String optimizeNeverWorn(Object days) {
    return 'Hiç giyilme kaydı yok · $days gündür dolapta';
  }

  @override
  String get optimizeNotAnOrder =>
      'Bunlar yalnızca öneridir; hiçbir şeyi silmen ya da yeni bir şey satın alman gerekmez.';

  @override
  String optimizeThreshold(Object days) {
    return '$days gün';
  }

  @override
  String get optimizeThresholdCustom => 'Özel süre';

  @override
  String optimizeTooNew(Object count) {
    return '$count yeni parça henüz değerlendirilmedi.';
  }

  @override
  String optimizeUnusedSummary(Object count, Object days) {
    return '$days gündür giyilmeyen: $count parça.';
  }

  @override
  String get optimizeUnusedTitle => 'Kullanılmayan kıyafetler';

  @override
  String get outfitAddAccessory => 'Aksesuar ekle';

  @override
  String get outfitChoose => 'Parça seç';

  @override
  String get outfitCopy => 'Kopyala';

  @override
  String get outfitDeleteMessage =>
      'Kıyafetlerin dolabında kalır. Takvimdeki geçmiş planlar korunur.';

  @override
  String get outfitDeleteTitle => 'Kombin silinsin mi?';

  @override
  String get outfitHistory => 'Giyilme geçmişi';

  @override
  String get outfitHistoryEmpty => 'Bu kombin henüz giyilmedi.';

  @override
  String get outfitModeOnePiece => 'Tek parça';

  @override
  String get outfitModeSeparates => 'Üst + alt';

  @override
  String get outfitMore => 'Diğer işlemler';

  @override
  String get outfitMoveDown => 'Aşağı taşı';

  @override
  String get outfitMoveUp => 'Yukarı taşı';

  @override
  String get outfitName => 'Kombin adı';

  @override
  String get outfitNameHint => 'Örn. Ofis pazartesi';

  @override
  String get outfitNoAccessories => 'Aksesuar eklenmedi (isteğe bağlı).';

  @override
  String get outfitNotFound => 'Kombin bulunamadı';

  @override
  String get outfitNote => 'Not';

  @override
  String get outfitPickGarment => 'Parça seç';

  @override
  String get outfitPickerEmpty => 'Bu yuvaya uygun parça yok';

  @override
  String get outfitPickerEmptyHint =>
      'Dolabına parça ekleyebilir veya tüm kategorileri gösterebilirsin.';

  @override
  String get outfitPickerShowAll => 'Tüm kategorileri göster';

  @override
  String get outfitPieces => 'Parçalar';

  @override
  String outfitPiecesCount(Object count) {
    return '$count parça';
  }

  @override
  String get outfitPlanToCalendar => 'Takvime planla';

  @override
  String get outfitRemovedFromCloset => 'Dolaptan kaldırıldı';

  @override
  String get outfitSaved => 'Kombin kaydedildi';

  @override
  String get outfitUnnamedGarment => 'Adsız parça';

  @override
  String get outfitUntitled => 'Adsız kombin';

  @override
  String get outfitValidationDuplicate => 'Aynı parça iki kez kullanılamaz.';

  @override
  String get outfitValidationNeedBase =>
      'Bir üst ve bir alt ya da tek parça (elbise, tulum, takım) seçmelisin.';

  @override
  String get outfitValidationNeedBottom =>
      'Üst seçildi; bir alt parça da seçmelisin.';

  @override
  String get outfitValidationNeedTop =>
      'Alt seçildi; bir üst parça da seçmelisin.';

  @override
  String outfitWarningNotClean(Object items) {
    return 'Şu parçalar şu an giyilmeye hazır değil: $items. Yine de kaydedebilirsin.';
  }

  @override
  String get outfitWornToday => 'Bugün giydim';

  @override
  String get outfitWornTodayDone => 'Bugün giyildi olarak kaydedildi';

  @override
  String get outfitWornTodayUndo => 'Bugün giyildi · geri al';

  @override
  String get outfitsEmptyFavTitle => 'Favori kombinin yok';

  @override
  String get outfitsEmptyMessage =>
      'Dolabındaki parçalarla ilk kombinini oluştur ya da öneri al.';

  @override
  String get outfitsEmptyTitle => 'Henüz kombin yok';

  @override
  String get outfitsModes => 'Kombin modları';

  @override
  String get outfitsMoreModes => 'Diğer kombin araçları';

  @override
  String get outfitsSaved => 'Kayıtlı kombinler';

  @override
  String get packingEssCharger => 'Şarj aleti';

  @override
  String get packingEssGloves => 'Eldiven';

  @override
  String get packingEssRainLayer => 'Yağmurluk';

  @override
  String get packingEssSleepwear => 'Pijama';

  @override
  String get packingEssSocks => 'Çorap (çift)';

  @override
  String get packingEssSwimwear => 'Mayo / bikini';

  @override
  String get packingEssThermal => 'Termal içlik';

  @override
  String get packingEssToiletries => 'Kişisel bakım çantası';

  @override
  String get packingEssUmbrella => 'Şemsiye';

  @override
  String get packingEssUnderwear => 'İç çamaşırı';

  @override
  String get patternChecked => 'Kareli';

  @override
  String get patternDotted => 'Puantiyeli';

  @override
  String get patternFloral => 'Çiçekli';

  @override
  String get patternOther => 'Diğer';

  @override
  String get patternPrinted => 'Desenli / baskılı';

  @override
  String get patternSolid => 'Düz';

  @override
  String get patternStriped => 'Çizgili';

  @override
  String get permCamera => 'Kamera';

  @override
  String get permCameraBody =>
      'Yalnızca kıyafet fotoğrafı çekmek istediğinde istenir.';

  @override
  String get permGranted => 'İzin verildi';

  @override
  String get permIntro =>
      'İzinler yalnızca ilgili özelliği kullandığında istenir ve istediğin zaman sistem ayarlarından değiştirilebilir.';

  @override
  String get permLocation => 'Konum';

  @override
  String get permLocationBody => 'Bu sürümde konum izni kullanılmaz.';

  @override
  String get permNotGranted => 'İzin verilmedi';

  @override
  String get permNotifications => 'Bildirimler';

  @override
  String get permNotificationsBody =>
      'Yalnızca plan hatırlatmalarını açtığında istenir.';

  @override
  String get permPhotos => 'Fotoğraf seçici';

  @override
  String get permPhotosBody =>
      'Sistem fotoğraf seçicisi kullanılır; galerinin tamamına erişim izni istenmez. Yalnızca seçtiğin fotoğraflar uygulamaya kopyalanır.';

  @override
  String get pickerEmpty => 'Seçilecek kıyafet yok.';

  @override
  String pickerMax(Object count) {
    return 'En fazla $count parça seçebilirsin.';
  }

  @override
  String pickerSelected(Object count) {
    return '$count seçili';
  }

  @override
  String get pollAnonymous => 'Anonim oylama';

  @override
  String get pollAnonymousHelp =>
      'Açıksa kimin neye oy verdiğini sen de göremezsin; yalnızca toplamlar görünür.';

  @override
  String get pollAnonymousOn => 'Bu oylama anonimdir.';

  @override
  String get pollClose => 'Oylamayı şimdi bitir';

  @override
  String get pollClosed => 'Oylama bitti';

  @override
  String get pollCreate => 'Oylamayı başlat';

  @override
  String get pollCreated => 'Oylama başlatıldı.';

  @override
  String pollDays(Object n) {
    return '$n gün';
  }

  @override
  String get pollDelete => 'Oylamayı sil';

  @override
  String get pollDeleteBody => 'Oylama ve sonuçları kalıcı olarak silinir.';

  @override
  String get pollDuration => 'Süre';

  @override
  String get pollErrorDuration => 'Süre 14 günden kısa olmalı.';

  @override
  String get pollErrorInvitees => 'En az bir kişi davet et (en fazla 50).';

  @override
  String get pollErrorOptions => '2 ile 4 arasında kombin seç.';

  @override
  String get pollErrorTitle => 'Bir başlık yaz (en fazla 120 karakter).';

  @override
  String get pollIntro =>
      'Kombinlerinden 2–4 tanesini seç, aile üyelerin hangisini giymen gerektiğine oy versin. Her kişi bir kez oy verir.';

  @override
  String get pollInvited => 'Davet edildiğin oylamalar';

  @override
  String get pollInvitedEmpty => 'Seni davet eden bir oylama yok.';

  @override
  String get pollInvitees => 'Kimler oy versin?';

  @override
  String get pollMine => 'Oylamaların';

  @override
  String get pollMineEmpty => 'Henüz oylama başlatmadın.';

  @override
  String get pollNeedOutfits => 'Oylama için en az 2 kayıtlı kombinin olmalı.';

  @override
  String get pollNew => 'Yeni oylama';

  @override
  String get pollNoPeople =>
      'Davet edebileceğin aile üyesi yok. Önce Profil > Aile bölümünden birini ekle.';

  @override
  String get pollNoPhotos =>
      'Oylamaya fotoğraf eklenmez; yalnızca kombin adı ve parça adları paylaşılır.';

  @override
  String pollOpenUntil(Object time) {
    return '$time tarihine kadar açık';
  }

  @override
  String get pollPickOutfits => 'Kombinleri seç (2–4)';

  @override
  String get pollResultsPending =>
      'Sonuçlar oylama bitince sunucu tarafından hesaplanır.';

  @override
  String pollResultsTotal(Object n) {
    return 'Toplam oy: $n';
  }

  @override
  String get pollTitle => 'Soru';

  @override
  String get pollVote => 'Buna oy ver';

  @override
  String get pollVoted => 'Oyun kaydedildi.';

  @override
  String pollVotes(Object n) {
    return '$n oy';
  }

  @override
  String get pollYourVote => 'Senin oyun';

  @override
  String get premiumActivated =>
      'Premium sunucu tarafından doğrulandı ve etkin.';

  @override
  String get premiumBuy => 'Abone ol';

  @override
  String get premiumErrNetwork =>
      'Bağlantı yok; satın alma daha sonra doğrulanacak.';

  @override
  String get premiumErrNotConfigured =>
      'Abonelik doğrulaması bu sürümde sunucuda kurulu değil.';

  @override
  String get premiumErrOtherAccount => 'Bu satın alma başka bir hesaba bağlı.';

  @override
  String get premiumErrSignIn =>
      'Satın alma ve geri yükleme için hesapla giriş yap.';

  @override
  String get premiumErrStore => 'Mağaza işlemi tamamlanamadı.';

  @override
  String get premiumErrUnknownProduct => 'Bu ürün tanınmıyor.';

  @override
  String get premiumErrVerify =>
      'Satın alma doğrulanamadı; Premium açılmadı. Mağaza işlemi tekrar iletecek.';

  @override
  String get premiumFreeForever =>
      'Kıyafet ve kombin ekleme, takvim, temel istatistik, alışveriş listesi ve cihazda çalışan tüm özellikler ücretsizdir ve sınırsızdır.';

  @override
  String get premiumManage => 'Aboneliği yönet / iptal et';

  @override
  String get premiumNotActive =>
      'Satın alma kaydedildi ancak abonelik şu anda etkin değil.';

  @override
  String get premiumNoteAdult =>
      'Satın alma yalnız yetişkin hesabı üzerinden yapılır.';

  @override
  String get premiumNoteData =>
      'Premium biterse verilerin silinmez; görüntüleyebilir ve dışa aktarabilirsin, yalnız yeni ücretli işlemler durur.';

  @override
  String get premiumNoteNoAds => 'Uygulamada reklam yoktur.';

  @override
  String get premiumPending =>
      'Ödemen beklemede. Mağaza onaylayana kadar Premium açılmaz.';

  @override
  String get premiumRestore => 'Satın alımları geri yükle';

  @override
  String get premiumRestored => 'Sunucudaki abonelik durumun yenilendi.';

  @override
  String get premiumSignIn =>
      'Abone olmak için hesap gerekir. Misafir olarak tüm ücretsiz özellikleri kullanmaya devam edebilirsin.';

  @override
  String get premiumStatusActive => 'Premium etkin';

  @override
  String get premiumStatusFree => 'Ücretsiz plan';

  @override
  String get premiumStoreTerms =>
      'Fiyat, deneme süresi ve yenileme koşulları mağaza tarafından ödeme ekranında gösterilir. İstediğin zaman mağazadan iptal edebilirsin.';

  @override
  String get premiumStoreUnavailable =>
      'Abonelik ürünleri şu anda mağazadan alınamıyor veya bu sürümde yapılandırılmadı. Fiyat gösterilmez ve satın alma yapılamaz.';

  @override
  String get premiumTableChat => 'AI stil sohbeti';

  @override
  String get premiumTableFree => 'Ücretsiz';

  @override
  String premiumTableLimits(Object d, Object m) {
    return 'Günde $d · ayda $m';
  }

  @override
  String get premiumTableLocal => 'Cihazdaki özellikler';

  @override
  String get premiumTableNote =>
      'Sunucu hakları sunucu yapılandırmasından gelir ve değişebilir; güncel kalan hakkın her özellikte gösterilir.';

  @override
  String get premiumTablePremium => 'Premium';

  @override
  String get premiumTableRecognition => 'Sunucu kıyafet tanıma';

  @override
  String get premiumTableTryOn => 'Sanal deneme';

  @override
  String get premiumTableUnlimitedLocal => 'Ücretsiz';

  @override
  String get privacyAccountBody =>
      'Hesap açarsan yalnızca kimlik bilgilerin (e-posta, doğrulama durumu) kimlik doğrulama servisinde (Firebase Authentication) tutulur. Misafir modunda hiçbir veri sunucuya gönderilmez.';

  @override
  String get privacyAccountTitle => 'Hesap bilgileri';

  @override
  String get privacyAiBody =>
      'Fotoğrafların ve dolap içeriğin hiçbir yapay zekâ servisine veya analitik aracına gönderilmez. Renk ve kategori önerileri cihaz üzerinde yapılır. Bulut ve yapay zekâ özellikleri ileride ayrı ayrı onayınla açılacaktır.';

  @override
  String get privacyAiTitle => 'Yapay zekâ ve analitik';

  @override
  String get privacyDeleteLocal => 'Yerel verileri sil';

  @override
  String get privacyDeleteLocalBody =>
      'Aktif profilin bu cihazdaki tüm kıyafetleri, fotoğrafları, kombinleri, planları ve listeleri silinir. Hesabın silinmez.';

  @override
  String get privacyDeleteLocalConfirm =>
      'Bu işlem geri alınamaz. Devam etmeden önce verilerini dışa aktarmak isteyebilirsin.';

  @override
  String get privacyDeleteLocalDone => 'Yerel veriler silindi.';

  @override
  String get privacyExport => 'Verilerimi dışa aktar';

  @override
  String get privacyExportBody =>
      'Tüm kayıtların okunabilir bir JSON dosyası olarak hazırlanır ve paylaşım menüsü açılır.';

  @override
  String get privacyExportFailed => 'Dışa aktarım oluşturulamadı.';

  @override
  String get privacyExportPhotos => 'Fotoğrafları da ekle';

  @override
  String get privacyExportReady => 'Dışa aktarım dosyası hazır.';

  @override
  String get privacyExportSubject => 'ClosetNexa veri dışa aktarımı';

  @override
  String get privacyFullPolicy => 'Gizlilik politikasının tamamı';

  @override
  String get privacyPhotosBody =>
      'Fotoğraflar uygulamanın özel klasöründe tutulur; kaydedilirken konum (EXIF) bilgileri temizlenir. Galerine genel erişim istenmez; yalnızca seçtiğin fotoğraflar kullanılır.';

  @override
  String get privacyPhotosTitle => 'Fotoğraflar';

  @override
  String get privacyRightsBody =>
      'Verilerini dışa aktarabilir, bu cihazdaki yerel verileri silebilir ve hesabını kalıcı olarak silebilirsin.';

  @override
  String get privacyRightsTitle => 'Kontrol sende';

  @override
  String get privacyWhereBody =>
      'Bu sürümde dolabın, kombinlerin, planların, alışveriş listen ve stil tercihlerin yalnızca bu cihazda saklanır. Bulut senkronizasyonu henüz yoktur.';

  @override
  String get privacyWhereTitle => 'Verilerin nerede?';

  @override
  String get profileFavoriteColors => 'Favori renklerim';

  @override
  String get profileGuest => 'Misafir';

  @override
  String get profileGuestNote => 'Verilerin yalnızca bu cihazda.';

  @override
  String get profileNotVerified => 'E-posta doğrulanmadı';

  @override
  String get profileSectionAccount => 'Hesap';

  @override
  String get profileSectionAnalysis => 'Analiz';

  @override
  String get profileSectionFamily => 'Aile';

  @override
  String get profileSectionPremium => 'Premium';

  @override
  String get profileSectionPrivacy => 'Gizlilik ve izinler';

  @override
  String get profileSectionSettings => 'Ayarlar';

  @override
  String get profileSectionStyle => 'Stil';

  @override
  String get profileSectionSupport => 'Destek';

  @override
  String get profileSignedIn => 'Giriş yapıldı';

  @override
  String get profileSizeBottom => 'Alt beden';

  @override
  String get profileSizeBottomHelp =>
      'Pantolon, kot, etek ve şort gibi belden aşağı giydiklerin. Kot için bel/boy yazabilirsin (30/32).';

  @override
  String get profileSizeBottomHint => 'Örn: M, 38 veya 30/32';

  @override
  String get profileSizeShoe => 'Ayakkabı numarası';

  @override
  String get profileSizeShoeHelp => 'Ayakkabı, bot ve spor ayakkabı numaran.';

  @override
  String get profileSizeShoeHint => 'Örn: 38 veya 42,5';

  @override
  String get profileSizeTop => 'Üst beden';

  @override
  String get profileSizeTopHelp =>
      'Tişört, gömlek, bluz, kazak, ceket ve mont gibi belden yukarı giydiklerin.';

  @override
  String get profileSizeTopHint => 'Örn: M veya 38';

  @override
  String get profileSizes => 'Bedenler';

  @override
  String get profileStyleTags => 'Tarzım';

  @override
  String get profileTagBohemian => 'Bohem';

  @override
  String get profileTagBusiness => 'İş';

  @override
  String get profileTagCasual => 'Günlük';

  @override
  String get profileTagClassic => 'Klasik';

  @override
  String get profileTagElegant => 'Şık';

  @override
  String get profileTagMinimal => 'Minimal';

  @override
  String get profileTagRomantic => 'Romantik';

  @override
  String get profileTagSporty => 'Sportif';

  @override
  String get profileTagStreetwear => 'Sokak stili';

  @override
  String get profileTagVintage => 'Vintage';

  @override
  String quotaDay(Object n) {
    return 'Bugün $n hak';
  }

  @override
  String quotaMonth(Object n) {
    return 'Bu ay $n hak';
  }

  @override
  String quotaReset(Object date) {
    return 'Yenilenme: $date';
  }

  @override
  String get quotaUnknown => 'Kalan hak bilgisi henüz yok';

  @override
  String get ruleAccessoryAdded =>
      'Renk uyumunu bozmayan bir aksesuar eklendi.';

  @override
  String get ruleAlreadySaved => 'Zaten kayıtlı';

  @override
  String get ruleAnchor => 'Seçtiğin sabit parçayı içeriyor.';

  @override
  String get ruleClean => 'Tüm parçalar temiz ve giyilmeye hazır.';

  @override
  String get ruleColorAllNeutral => 'Tamamen nötr renkler her zaman uyumludur.';

  @override
  String get ruleColorAnalogous => 'Renk çarkında komşu (analog) renkler.';

  @override
  String get ruleColorClash => 'Bu iki vurgu rengi birbiriyle uyumsuz.';

  @override
  String get ruleColorComplementary =>
      'Renk çarkında karşıt (tamamlayıcı) renkler.';

  @override
  String get ruleColorMonochromeWithNeutrals =>
      'Tek renk ailesi nötrlerle dengelenmiş.';

  @override
  String get ruleColorTooMany => 'İkiden fazla vurgu rengi var.';

  @override
  String get ruleFresh => 'Bu parçaları henüz hiç giymedin.';

  @override
  String ruleMissingAnchorNotClean(Object status) {
    return 'Seçtiğin sabit parça şu an giyilmeye hazır değil ($status).';
  }

  @override
  String get ruleMissingAnchorUnavailable =>
      'Seçtiğin sabit parça artık dolabında değil.';

  @override
  String get ruleMissingBase =>
      'Gövde için temiz bir üst + alt ya da tek parça gerekiyor.';

  @override
  String get ruleMissingColor =>
      'Uygun parçalar var ama renkleri birbiriyle uyumlu bir kombin oluşturmuyor.';

  @override
  String ruleMissingDirty(Object slot) {
    return 'Tüm parçalar kirli, yıkamada veya tamirde: $slot.';
  }

  @override
  String ruleMissingNone(Object slot) {
    return 'Dolabında hiç parça yok: $slot.';
  }

  @override
  String ruleMissingOccasion(Object slot) {
    return 'Seçilen etkinliğe uygun parça yok: $slot.';
  }

  @override
  String get ruleMissingRepeat => 'Olası tüm kombinler son 7 günde giyildi.';

  @override
  String ruleMissingSeason(Object season, Object slot) {
    return '$season için uygun parça yok: $slot.';
  }

  @override
  String ruleOccasion(Object occasion) {
    return 'Seçilen etkinliğe uygun: $occasion.';
  }

  @override
  String ruleOuterColdSeason(Object season) {
    return '$season için dış giyim eklendi.';
  }

  @override
  String ruleSeason(Object season) {
    return '$season mevsimine uygun parçalar.';
  }

  @override
  String get seasonAutumn => 'Sonbahar';

  @override
  String get seasonSpring => 'İlkbahar';

  @override
  String get seasonSummer => 'Yaz';

  @override
  String get seasonWinter => 'Kış';

  @override
  String get settingsCurrency => 'Para birimi';

  @override
  String get settingsCurrencyDefault => 'Varsayılan para birimi';

  @override
  String get settingsDensity => 'Yoğunluk';

  @override
  String get settingsDensityDetailed => 'Detaylı';

  @override
  String get settingsDensityDetailedDesc =>
      'Görsel zengin, açıklamalı kartlar ve alt kategoriler.';

  @override
  String get settingsDensitySimple => 'Sade';

  @override
  String get settingsDensitySimpleDesc => 'Hızlı eylemler ve kısa özetler.';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsLanguageSystem => 'Cihaz dili';

  @override
  String get settingsLook => 'Görünüm profili';

  @override
  String get settingsLookFeminine => 'Zarif (pudra ve şampanya)';

  @override
  String get settingsLookMasculine => 'Sade (lacivert ve antrasit)';

  @override
  String get settingsLookNeutral => 'Nötr';

  @override
  String get settingsLookNote =>
      'Görünüm yalnızca renkleri ve yerleşim yoğunluğunu değiştirir. Tüm kategoriler ve özellikler her görünümde aynıdır.';

  @override
  String get settingsPreview => 'Önizleme';

  @override
  String get settingsReducedMotion => 'Hareketi azalt';

  @override
  String get settingsReducedMotionDesc => 'Geçiş animasyonlarını kapatır.';

  @override
  String get settingsReminderDenied =>
      'Bildirim izni verilmedi; hatırlatmalar kapalı kaldı. İzni sistem ayarlarından verebilirsin.';

  @override
  String get settingsReminderDesc =>
      'Planladığın günlerde yerel bildirim. Açtığında bildirim izni istenir.';

  @override
  String get settingsReminderEnable => 'Plan hatırlatmaları';

  @override
  String get settingsReminderTime => 'Varsayılan saat';

  @override
  String get settingsReminders => 'Hatırlatmalar';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeDark => 'Koyu';

  @override
  String get settingsThemeLight => 'Açık';

  @override
  String get settingsThemeSystem => 'Sistem';

  @override
  String get shopActions => 'İşlemler';

  @override
  String shopBought(Object count) {
    return 'Alınanlar ($count)';
  }

  @override
  String get shopBudget => 'Alışveriş bütçesi';

  @override
  String get shopBudgetEmpty => 'Listede alınacak öğe yok.';

  @override
  String get shopBudgetNoPrices =>
      'Alınacak öğelerin fiyatı girilmemiş; toplam hesaplanamaz.';

  @override
  String shopBudgetUnknown(Object count) {
    return 'Fiyatı bilinmeyen $count öğe toplama dahil değil.';
  }

  @override
  String get shopCategory => 'Kategori';

  @override
  String get shopCurrency => 'Para birimi';

  @override
  String get shopEmptyBody =>
      'İhtiyaçlarını ve isteklerini ekleyerek bilinçli alışveriş yap.';

  @override
  String get shopEmptyTitle => 'Listen boş';

  @override
  String get shopEstPrice => 'Tahmini fiyat';

  @override
  String get shopKindNeed => 'İhtiyaç';

  @override
  String get shopKindWant => 'İstek';

  @override
  String get shopMarkBought => 'Alındı olarak işaretle';

  @override
  String get shopName => 'Ne alınacak?';

  @override
  String get shopNotFound => 'Bu liste öğesi bulunamadı.';

  @override
  String get shopNote => 'Not';

  @override
  String get shopPriceInvalid => 'Geçerli bir tutar gir (ör. 1299,90).';

  @override
  String get shopPriceUnknown => 'Fiyat bilinmiyor';

  @override
  String get shopPriority => 'Öncelik';

  @override
  String get shopPriority1 => 'Yüksek';

  @override
  String get shopPriority2 => 'Orta';

  @override
  String get shopPriority3 => 'Düşük';

  @override
  String shopToBuy(Object count) {
    return 'Alınacaklar ($count)';
  }

  @override
  String get shopToCloset => 'Dolaba aktar';

  @override
  String get shopTransferred => 'Dolaba aktarıldı';

  @override
  String get sizesAddBrand => 'Beden ekle';

  @override
  String get sizesBrand => 'Marka';

  @override
  String get sizesCategory => 'Kategori';

  @override
  String get sizesFit => 'Nasıl oldu?';

  @override
  String get sizesFitGood => 'Tam oldu';

  @override
  String get sizesFitLarge => 'Bol geldi';

  @override
  String get sizesFitSmall => 'Dar geldi';

  @override
  String get sizesHistory => 'Marka / kategori beden geçmişi';

  @override
  String get sizesHistoryEmpty => 'Henüz kayıt yok.';

  @override
  String get sizesIntro =>
      'Kendi beden geçmişini ve istersen ölçülerini kaydet. Bilgiler yalnızca bu cihazda tutulur.';

  @override
  String get sizesInvalid => 'Geçerli bir değer gir.';

  @override
  String get sizesMChest => 'Göğüs';

  @override
  String get sizesMFoot => 'Ayak uzunluğu';

  @override
  String get sizesMHeight => 'Boy';

  @override
  String get sizesMHips => 'Kalça';

  @override
  String get sizesMInseam => 'İç bacak boyu';

  @override
  String get sizesMShoulder => 'Omuz genişliği';

  @override
  String get sizesMWaist => 'Bel';

  @override
  String get sizesMeasurements => 'Ölçüler';

  @override
  String get sizesMeasurementsOptional =>
      'Tamamen isteğe bağlı; istediğin zaman silebilirsin.';

  @override
  String get sizesNoGuarantee =>
      'Bu rehber yalnızca senin geçmişini gösterir; satın alacağın ürünün bedeni için garanti vermez. Markaların kalıpları farklı olabilir.';

  @override
  String get sizesNotSet => 'Girilmedi';

  @override
  String get sizesSize => 'Beden';

  @override
  String get sizesSizeHint => 'ör. M, 38, 42';

  @override
  String get sizesSystem => 'Beden sistemi';

  @override
  String get sizesUsual => 'Genelde aldığın beden';

  @override
  String get sizesUsualNone =>
      'Kategori seçerek “tam oldu” işaretli beden ekledikçe burada özet görünür.';

  @override
  String get slotAccessory => 'Aksesuar';

  @override
  String get slotBottom => 'Alt';

  @override
  String get slotOnePiece => 'Tek parça';

  @override
  String get slotOuter => 'Dış giyim';

  @override
  String get slotShoes => 'Ayakkabı';

  @override
  String get slotTop => 'Üst';

  @override
  String get stateErrorMessage => 'İşlem tamamlanamadı. Lütfen tekrar deneyin.';

  @override
  String get stateErrorTitle => 'Bir sorun oluştu';

  @override
  String get stateNotFoundMessage => 'Aradığın sayfa mevcut değil.';

  @override
  String get stateNotFoundTitle => 'Sayfa bulunamadı';

  @override
  String get stateOfflineMessage =>
      'Dolabın ve kombinlerin çevrimdışı çalışmaya devam eder. Hesap işlemleri için bağlantı gerekir.';

  @override
  String get stateOfflineTitle => 'İnternet bağlantısı yok';

  @override
  String get statePermissionAllow => 'İzin ver';

  @override
  String get statePermissionTitle => 'İzin gerekiyor';

  @override
  String get stateUnavailableMessage =>
      'Bu bölümde teknik bir sorun var. Verilerin güvende; lütfen daha sonra tekrar dene.';

  @override
  String get stateUnavailableTitle => 'Geçici olarak kullanılamıyor';

  @override
  String get stats2ByCategory => 'Türe göre giyilme';

  @override
  String get stats2ByColor => 'Renk ailesine göre giyilme';

  @override
  String get stats2CostPerWear => 'Kullanım başına maliyet';

  @override
  String stats2CpwAvg(Object value) {
    return 'Ortalama: $value';
  }

  @override
  String get stats2CpwNone =>
      'Hesaplamak için fiyatı girilmiş ve en az bir kez giyilmiş kıyafet gerekir.';

  @override
  String stats2CpwNote(Object priced, Object total) {
    return '$total parçanın $priced tanesinin fiyatı biliniyor; yalnızca bunlar hesaba katılır.';
  }

  @override
  String get stats2DataNote =>
      'Tüm sayılar yalnızca bu cihazdaki gerçek kayıtlarından hesaplanır; tahmin veya örnek veri kullanılmaz.';

  @override
  String get stats2Monthly => 'Aylık giyilme (son 12 ay)';

  @override
  String get stats2MostUsed => 'En çok kullanılanlar';

  @override
  String get stats2NoWears =>
      'Henüz giyilme kaydı yok. Takvimde kombini “giyildi” olarak onayladığında burada görünür.';

  @override
  String get stats2Yearly => 'Yıllık giyilme';

  @override
  String get statsAvgCpw => 'Ortalama';

  @override
  String get statsByCategory => 'Kategori dağılımı';

  @override
  String get statsByStatus => 'Durum';

  @override
  String get statsCost => 'Bilinen alış maliyeti';

  @override
  String get statsCostPerWear => 'Maliyet / kullanım';

  @override
  String get statsCpwNote =>
      'Yalnızca fiyatı bilinen ve en az bir kez giyilen parçalar hesaba katılır.';

  @override
  String get statsEmptyBody =>
      'Kıyafet ekleyip giydiklerini takvimden onayladıkça gerçek istatistiklerin burada oluşur.';

  @override
  String get statsEmptyTitle => 'Henüz veri yok';

  @override
  String get statsKnownCost => 'Toplam';

  @override
  String get statsLeastWorn => 'En az giyilenler';

  @override
  String get statsMostWorn => 'En çok giyilenler';

  @override
  String get statsNeverWorn => 'Hiç giyilmeyen';

  @override
  String statsPricedItems(Object count, Object total) {
    return '$total kıyafetin $count tanesinin fiyatı biliniyor.';
  }

  @override
  String get statsStyle => 'Stil profilim';

  @override
  String get statsStyleEmpty => 'Henüz stil tercihi eklemedin.';

  @override
  String get statsTotal => 'Toplam kıyafet';

  @override
  String get statsTotalWears => 'Kayıtlı giyilme';

  @override
  String get statsUsage => 'Kullanım';

  @override
  String statsWears(Object count) {
    return '$count kez';
  }

  @override
  String get statusClean => 'Temiz';

  @override
  String get statusDirty => 'Kirli';

  @override
  String get statusLaundry => 'Yıkamada';

  @override
  String get statusRepair => 'Tamirde';

  @override
  String get style2AvoidedColors => 'Kaçındığın renkler';

  @override
  String get style2AvoidedColorsHint =>
      'Bu renklerdeki parçalar katı kuralda önerilmez, esnek kuralda puan kaybeder.';

  @override
  String get style2AvoidedMaterials => 'Kaçındığın malzemeler';

  @override
  String get style2City => 'Şehrin';

  @override
  String get style2CityHint =>
      'Elle hava girişinde varsayılan şehir olarak kullanılır; konum izni istenmez.';

  @override
  String get style2EditBasic => 'Tarz ve favori renkleri düzenle';

  @override
  String get style2FavMaterials => 'Sevdiğin malzemeler';

  @override
  String get style2Intro =>
      'Önerilerin nasıl hazırlanacağını belirle. Bilgiler bu cihazda kalır ve istediğin an sıfırlanabilir.';

  @override
  String get style2Learning => 'Öğrenme';

  @override
  String style2LearningCount(Object n) {
    return 'Kayıtlı geri bildirim: $n';
  }

  @override
  String get style2LearningDesc =>
      'Yalnızca açıkça verdiğin beğeni/ret kullanılır; kapalıyken hiçbir geri bildirim kaydedilmez.';

  @override
  String get style2LearningToggle => 'Geri bildirimlerimden öğren';

  @override
  String get style2LengthUnit => 'Uzunluk';

  @override
  String get style2MaterialCashmere => 'Kaşmir';

  @override
  String get style2MaterialCotton => 'Pamuk';

  @override
  String get style2MaterialDenim => 'Denim';

  @override
  String get style2MaterialFleece => 'Polar';

  @override
  String get style2MaterialKnit => 'Triko';

  @override
  String get style2MaterialLeather => 'Deri';

  @override
  String get style2MaterialLinen => 'Keten';

  @override
  String get style2MaterialNylon => 'Naylon';

  @override
  String get style2MaterialPolyester => 'Polyester';

  @override
  String get style2MaterialSilk => 'İpek';

  @override
  String get style2MaterialSuede => 'Süet';

  @override
  String get style2MaterialSyntheticLeather => 'Suni deri';

  @override
  String get style2MaterialViscose => 'Viskon';

  @override
  String get style2MaterialWool => 'Yün';

  @override
  String get style2MaterialsNote =>
      'Malzeme yalnızca kıyafete girildiyse kullanılır.';

  @override
  String get style2Reset => 'Öğrenilenleri sıfırla';

  @override
  String get style2ResetConfirm => 'Sıfırla';

  @override
  String get style2ResetDone => 'Öğrenilenler sıfırlandı';

  @override
  String get style2ResetMessage =>
      'Tüm beğeni ve ret kayıtların silinir. Tercihlerin ve kombinlerin korunur.';

  @override
  String get style2SizeSystem => 'Beden sistemi';

  @override
  String get style2Strictness => 'Kural esnekliği';

  @override
  String get style2StrictnessRelaxed => 'Esnek';

  @override
  String get style2StrictnessRelaxedDesc =>
      'Bu kurallar yalnızca puanı düşürür; daha fazla, daha cesur kombin görürsün.';

  @override
  String get style2StrictnessStrict => 'Katı';

  @override
  String get style2StrictnessStrictDesc =>
      'Renk uyumu, etkinlik ve kaçındıkların kesin kuraldır.';

  @override
  String get style2TempUnit => 'Sıcaklık';

  @override
  String get style2UnitC => '°C';

  @override
  String get style2UnitCm => 'cm';

  @override
  String get style2UnitF => '°F';

  @override
  String get style2UnitIn => 'inç';

  @override
  String get style2UnitKg => 'kg';

  @override
  String get style2UnitLb => 'lb';

  @override
  String get style2Units => 'Beden sistemi ve birimler';

  @override
  String get style2WeightUnit => 'Ağırlık';

  @override
  String get suggest2Disclaimer =>
      'Puan kombinin kurallara uygunluğunu gösterir; seni veya görünüşünü değerlendirmez. Son karar her zaman senin.';

  @override
  String get suggest2Dislike => 'Beğenmedim';

  @override
  String get suggest2FeedbackDisliked =>
      'Teşekkürler; bu kombin bir daha önerilmeyecek.';

  @override
  String get suggest2FeedbackLearningOff =>
      'Öğrenme kapalı; geri bildirim kaydedilmedi. Stil profilinden açabilirsin.';

  @override
  String get suggest2FeedbackLiked =>
      'Teşekkürler; benzer öneriler öne çıkacak.';

  @override
  String get suggest2Intro =>
      'Öneriler bu cihazda; dolabındaki temiz parçalardan, hava, etkinlik, ruh hali ve tercihlerine göre açık kurallarla puanlanır. Parça kilitleyebilir, tek parçayı değiştirebilirsin.';

  @override
  String get suggest2Like => 'Beğendim';

  @override
  String get suggest2Lock => 'Bu parçayı kilitle';

  @override
  String get suggest2LockPick => 'Giymek istediğin parçayı seç';

  @override
  String get suggest2Locked => 'Kilitli parçalar';

  @override
  String suggest2MissingFiltered(Object slot) {
    return 'Tercihlerin ve kurallar nedeniyle uygun parça kalmadı: $slot. Stil profilinde kuralları esnetebilirsin.';
  }

  @override
  String get suggest2MissingLockBodyConflict =>
      'Tek parça ile üst/alt birlikte kilitlenemez.';

  @override
  String suggest2MissingLockConflict(Object slot) {
    return 'Aynı yuvada iki parça kilitlenemez: $slot.';
  }

  @override
  String get suggest2MissingNoMore =>
      'Gösterilecek başka geçerli kombin kalmadı.';

  @override
  String get suggest2More => 'Başka öneriler göster';

  @override
  String suggest2OneFiveCount(Object n) {
    return '$n farklı kombin';
  }

  @override
  String get suggest2OneFiveFewer =>
      'Dolabındaki temiz ve uyumlu parçalarla bu kadar geçerli kombin oluşabildi.';

  @override
  String get suggest2OneFiveIntro =>
      'Bir parça seç; onunla en fazla beş farklı kombin hazırlanır. Yeterli geçerli kombin yoksa daha az gösterilir.';

  @override
  String get suggest2OneFivePick => 'Parça seç';

  @override
  String get suggest2ReasonColor => 'Renkler';

  @override
  String get suggest2ReasonComfort => 'Rahat değil';

  @override
  String get suggest2ReasonOccasion => 'Etkinliğe uymuyor';

  @override
  String get suggest2ReasonOther => 'Diğer';

  @override
  String get suggest2ReasonStyle => 'Tarzıma uymuyor';

  @override
  String get suggest2ReasonTitle => 'Neden beğenmedin?';

  @override
  String get suggest2ReasonWeather => 'Havaya uymuyor';

  @override
  String get suggest2RefreshIntro =>
      'Geçmiş bir kombinin gövdesini koru; ayakkabı, dış giyim ve aksesuar için alternatifler gör.';

  @override
  String get suggest2RefreshNone => 'Bu yuva için uyumlu temiz alternatif yok.';

  @override
  String get suggest2RefreshSaveVariant => 'Varyasyon kaydet';

  @override
  String get suggest2ReplaceIntro =>
      'Kayıtlı bir kombinde tek parçayı değiştir; diğer parçalar korunur ve alternatifler yeniden puanlanır.';

  @override
  String get suggest2ReplaceNone =>
      'Diğer parçalarla uyumlu başka temiz seçenek yok.';

  @override
  String get suggest2ReplacePiece => 'Bu parçayı değiştir';

  @override
  String get suggest2ReplaceRemoved =>
      'Bu kombinde dolaptan kaldırılmış bir parça var; önce kombini düzenle.';

  @override
  String get suggest2ReplaceResult => 'Yeni kombin';

  @override
  String get suggest2ReplaceSaveNew => 'Yeni kombin olarak kaydet';

  @override
  String suggest2ReplaceTitle(Object slot) {
    return 'Alternatif: $slot';
  }

  @override
  String get suggest2ReplaceUpdate => 'Mevcut kombini güncelle';

  @override
  String get suggest2ReplaceUpdateMsg =>
      'Kombinin parçaları değişecek. Takvimdeki geçmiş planlar kayıtlı görünümleriyle korunur.';

  @override
  String get suggest2ReplaceWhich => 'Hangi parçayı değiştirmek istiyorsun?';

  @override
  String get suggest2Restart => 'Baştan göster';

  @override
  String get suggest2ScoreAvoidedColor =>
      'Kaçındığın bir renk var (esnek kural).';

  @override
  String get suggest2ScoreAvoidedColorLocked =>
      'Kilitlediğin parça kaçındığın bir renkte.';

  @override
  String get suggest2ScoreAvoidedMaterial =>
      'Kaçındığın bir malzeme var (esnek kural).';

  @override
  String suggest2ScoreDressCode(Object code, Object event) {
    return '$event · kıyafet kuralı: $code.';
  }

  @override
  String get suggest2ScoreFavColor => 'Favori renklerini içeriyor.';

  @override
  String get suggest2ScoreFavMaterial => 'Sevdiğin malzemeler.';

  @override
  String get suggest2ScoreFavorites => 'Favori parçalarını içeriyor.';

  @override
  String suggest2ScoreLabel(Object score) {
    return 'Puan $score';
  }

  @override
  String get suggest2ScoreLearned => 'Önceki beğeni/retlerine göre ayarlandı.';

  @override
  String get suggest2ScoreLikedBefore => 'Bu kombini daha önce beğendin.';

  @override
  String suggest2ScoreMood(Object mood) {
    return 'Seçtiğin hissiyata uygun: $mood.';
  }

  @override
  String get suggest2ScoreNote =>
      'Puan yalnızca yukarıdaki bileşenlerin toplamıdır; rastgele değer yoktur.';

  @override
  String suggest2ScoreOccasionMismatch(Object occasion) {
    return 'Bazı parçalar $occasion için işaretlenmemiş.';
  }

  @override
  String get suggest2ScoreRecentRepeat =>
      'Bu set son günlerde önerildi veya kaydedildi.';

  @override
  String suggest2ScoreRotation(Object n) {
    return 'Parçalar toplam $n kez giyildi; az giyilenler öne alınır.';
  }

  @override
  String get suggest2ScoreStyle => 'Stil profilindeki tarzlara uygun.';

  @override
  String get suggest2ScoreWeatherHeavy => 'Sıcak hava için kalın parça var.';

  @override
  String get suggest2ScoreWeatherLight => 'Sıcak hava için hafif parçalar.';

  @override
  String get suggest2ScoreWeatherNoOuter => 'Serin/soğuk havada dış giyim yok.';

  @override
  String get suggest2ScoreWeatherOuter =>
      'Serin/soğuk hava için dış giyim var.';

  @override
  String get suggest2ScoreWeatherWarm =>
      'Soğuk hava için sıcak tutan parçalar.';

  @override
  String get suggest2ScoreWeatherWetBad =>
      'Yağışlı havaya uygun olmayan ayakkabı.';

  @override
  String get suggest2ScoreWeatherWetGood => 'Yağışlı hava için uygun parçalar.';

  @override
  String get suggest2ScoreWeatherWindy =>
      'Rüzgârlı havada uçuşabilecek parçalar.';

  @override
  String get suggest2Unlock => 'Kilidi kaldır';

  @override
  String suggest2ValidCount(Object n) {
    return '$n geçerli kombin';
  }

  @override
  String get suggest2WarnNoOuter =>
      'Hava soğuk ama uygun temiz bir dış giyim yok.';

  @override
  String get suggest2WhyScore => 'Neden bu puan?';

  @override
  String get suggestAdvancedModes => 'Gelişmiş modlar';

  @override
  String get suggestAnchorClear => 'Sabit parçayı kaldır';

  @override
  String get suggestAnchorPick => 'Sabit parça seç';

  @override
  String suggestAnchorWith(Object name) {
    return 'Sabit: $name';
  }

  @override
  String suggestCandidate(Object n) {
    return 'Öneri $n';
  }

  @override
  String suggestDefaultName(Object date) {
    return 'Öneri · $date';
  }

  @override
  String get suggestDisclaimer =>
      'Öneriler kesin stil tavsiyesi değildir; son karar her zaman senin.';

  @override
  String get suggestEmptyMessage =>
      'En az bir üst, bir alt (veya tek parça) ve bir ayakkabı ekle.';

  @override
  String get suggestEmptyTitle => 'Öneri için dolabında parça yok';

  @override
  String get suggestInsufficientTitle =>
      'Şu an geçerli bir kombin oluşturulamıyor';

  @override
  String get suggestIntro =>
      'Öneriler yalnızca bu cihazda, dolabındaki temiz parçalardan ve açık kurallarla hazırlanır. Kaydetmek için onayın gerekir.';

  @override
  String get suggestOccasion => 'Etkinlik';

  @override
  String get suggestOccasionAny => 'Fark etmez';

  @override
  String get suggestPlan => 'Bu tarihe planla';

  @override
  String get suggestResults => 'Öneriler';

  @override
  String get suggestSave => 'Kombin olarak kaydet';

  @override
  String get suggestSeason => 'Mevsim';

  @override
  String get suggestView => 'Görüntüle';

  @override
  String get suggestWhy => 'Neden bu kombin?';

  @override
  String get supportFaq => 'Sık sorulan sorular';

  @override
  String get supportFaqA1 =>
      'Bu sürümde dolabın ve fotoğrafların yalnızca cihazında saklanır. Hesap açarsan yalnızca kimlik bilgilerin sunucuda tutulur.';

  @override
  String get supportFaqA2 =>
      'Bulut senkronizasyonu gelecek güncellemede gelecek. Şimdilik Gizlilik ekranından verilerini dışa aktarabilirsin.';

  @override
  String get supportFaqA3 =>
      'Cihaz üzerinde mevsim, renk uyumu, kategori ve kıyafetin temiz olup olmadığına göre açıklanabilir kurallarla. Rastgele puan kullanılmaz.';

  @override
  String get supportFaqA4 => 'Hayır. Uygulama ücretsizdir ve reklam içermez.';

  @override
  String get supportFaqQ1 => 'Verilerim nerede saklanıyor?';

  @override
  String get supportFaqQ2 => 'Telefon değiştirirsem dolabım taşınır mı?';

  @override
  String get supportFaqQ3 => 'Kombin önerileri nasıl oluşuyor?';

  @override
  String get supportFaqQ4 => 'Uygulama ücretli mi?';

  @override
  String get supportIntro =>
      'Soruların, önerilerin veya bir sorun bildirmek için bize e-posta gönderebilirsin.';

  @override
  String get supportNoMailApp => 'E-posta uygulaması açılamadı.';

  @override
  String get supportNotConfigured =>
      'Destek e-posta adresi bu derlemede henüz tanımlanmadı. Sorular için uygulamanın mağaza sayfasındaki geliştirici iletişim bilgisini kullanabilirsin.';

  @override
  String supportVersion(Object v) {
    return 'Sürüm: $v';
  }

  @override
  String get swAffiliateDisclosure =>
      'Bu gönderide ürün bağlantısı var; içerik üreticisi satıştan pay alabilir.';

  @override
  String get swBrandPlaceholderBody =>
      'Doğrulanmış marka profilleri burada yer alacak.';

  @override
  String get swBrandPlaceholderTitle => 'Marka alanı';

  @override
  String get swBrandUnknown => 'Marka belirtilmedi';

  @override
  String get swComment => 'Yorum yap';

  @override
  String get swFieldBrand => 'Marka';

  @override
  String get swFieldPhoto => 'Fotoğraf';

  @override
  String get swFieldPrice => 'Fiyat';

  @override
  String get swFieldSize => 'Beden';

  @override
  String get swFollow => 'Takip et';

  @override
  String get swItems => 'Parçalar';

  @override
  String get swLike => 'Beğen';

  @override
  String get swPriceUnknown => 'Fiyat bilgisi paylaşılmadı';

  @override
  String get swPublishButton => 'Yayınla';

  @override
  String get swPublishCopyNotice =>
      'Herkese açık paylaşımlar başkaları tarafından kopyalanabilir. Dolabın, bedenin ve aile kayıtların varsayılan olarak gizlidir; yalnızca seçtiğin alanların bir kopyası paylaşılır.';

  @override
  String get swPublishFields => 'Paylaşılacak bilgiler';

  @override
  String get swPublishTitle => 'Kombinini paylaş';

  @override
  String get swRecreateCta => 'Kendi dolabımla oluştur';

  @override
  String get swReport => 'Şikâyet et';

  @override
  String get swSave => 'Kaydet';

  @override
  String get swShare => 'Paylaş';

  @override
  String get swSizeUnknown => 'Beden belirtilmedi';

  @override
  String get swTabExplore => 'Keşfet';

  @override
  String get swTotalPrice => 'Toplam fiyat';

  @override
  String syncBytes(Object size) {
    return 'Bu cihazdan gönderilen veri: $size';
  }

  @override
  String get syncConflictApply => 'Seçimleri uygula';

  @override
  String syncConflictCloud(Object v) {
    return 'Bulut: $v';
  }

  @override
  String get syncConflictDeleted =>
      'Silme durumu (bir cihazda silindi, diğerinde değişti)';

  @override
  String syncConflictDevice(Object v) {
    return 'Bu cihaz: $v';
  }

  @override
  String syncConflictItem(Object name) {
    return 'Çakışma: $name';
  }

  @override
  String get syncConflictsTitle => 'Senin kararını bekleyen çakışmalar';

  @override
  String get syncConsentBody =>
      'Açarsan kıyafet, kombin, takvim, liste ve tercih bilgilerin hesabına yedeklenir ve diğer cihazlarınla eşitlenir. Bu veriler yapay zekâya veya analitiğe gönderilmez. İstediğin zaman kapatabilirsin.';

  @override
  String get syncConsentTitle => 'Bulut yedekleme';

  @override
  String get syncConsentToggle => 'Hesabıma yedekle ve eşitle';

  @override
  String get syncErrorWifiRequired =>
      'Yalnızca Wi-Fi seçili ve şu anda Wi-Fi bağlantısı yok.';

  @override
  String get syncGateNoConsent =>
      'Senkron için önce bulut yedekleme onayını açmalısın.';

  @override
  String syncLast(Object time) {
    return 'Son senkron: $time';
  }

  @override
  String get syncNever => 'Henüz senkron yapılmadı.';

  @override
  String get syncNoteFairUse =>
      'Temel yedekleme ücretsizdir. Adil kullanım sınırı aşılırsa yerel verin silinmez; yalnızca yeni yükleme durur.';

  @override
  String get syncNoteOffKeepsLocal =>
      'Yedeklemeyi kapatırsan yeni senkron başlamaz; bu cihazdaki verilerin olduğu gibi kalır.';

  @override
  String get syncNotePhotos =>
      'Bu sürümde kıyafet fotoğrafları yalnızca bu cihazda kalır; buluta parça bilgileri yedeklenir.';

  @override
  String get syncNow => 'Şimdi eşitle';

  @override
  String syncQueue(Object failed, Object pending) {
    return 'Bekleyen: $pending · Başarısız: $failed';
  }

  @override
  String syncReport(
    Object conflicts,
    Object merged,
    Object pulled,
    Object pushed,
  ) {
    return 'Son tur: $pushed gönderildi, $pulled alındı, $merged birleştirildi, $conflicts çakışma';
  }

  @override
  String get syncWifiOnly => 'Yalnızca Wi-Fi ile eşitle';

  @override
  String get tabHome => 'Ana Sayfa';

  @override
  String get tabOutfits => 'Kombinler';

  @override
  String get tabProfile => 'Profil';

  @override
  String get tabStyleWorld => 'Stil Dünyası';

  @override
  String get tabWardrobe => 'Dolabım';

  @override
  String get travelAddItem => 'Kalem ekle';

  @override
  String travelChecklist(Object packed, Object total) {
    return 'Valiz listesi ($packed/$total)';
  }

  @override
  String get travelCreatePlan => 'Kaydet ve planı oluştur';

  @override
  String travelDays(Object count) {
    return '$count gün';
  }

  @override
  String get travelDecrease => 'Azalt';

  @override
  String get travelDestination => 'Hedef şehir';

  @override
  String get travelEdit => 'Seyahati düzenle';

  @override
  String get travelEmptyBody =>
      'Bir seyahat ekle; dolabındaki temiz parçalardan gün gün kombin ve valiz listesi hazırlayalım.';

  @override
  String get travelEmptyTitle => 'Henüz seyahat yok';

  @override
  String get travelEvents => 'Etkinlikler';

  @override
  String get travelFewPieces => 'Az parçayla çeşitlilik';

  @override
  String get travelFewPiecesHelp =>
      'Açıkken aynı parçalar farklı günlerde yeniden kullanılır; kapalıyken mümkün olduğunca farklı parça seçilir.';

  @override
  String get travelGarmentRemoved => 'Silinmiş kıyafet';

  @override
  String get travelIncrease => 'Artır';

  @override
  String get travelItemName => 'Ad';

  @override
  String get travelKind => 'Seyahat türü';

  @override
  String get travelKindBeach => 'Deniz';

  @override
  String get travelKindBusiness => 'İş';

  @override
  String get travelKindCamping => 'Kamp';

  @override
  String get travelKindCity => 'Şehir';

  @override
  String get travelKindSki => 'Kayak';

  @override
  String get travelLaundry => 'Çamaşır yıkama imkânı var';

  @override
  String travelLaundryHelp(Object days) {
    return 'Kıyafetler en fazla $days günde bir tekrar planlanır.';
  }

  @override
  String get travelLimitInvalid => 'Geçerli bir ağırlık gir.';

  @override
  String get travelLuggageLimit => 'Bagaj sınırı (kg)';

  @override
  String get travelLuggageLimitNote =>
      'Sınırı kendin gir; havayolu kuralları uygulamada yoktur ve tahmin edilmez.';

  @override
  String get travelMaxTemp => 'En yüksek °C';

  @override
  String get travelMinTemp => 'En düşük °C';

  @override
  String travelMissingAdded(Object count) {
    return '$count öğe alışveriş listesine eklendi.';
  }

  @override
  String get travelMissingTitle =>
      'Eksik eşya: dolabında uygun temiz parça yok';

  @override
  String get travelMissingToShopping => 'Alışveriş listesine ekle';

  @override
  String get travelName => 'Seyahat adı';

  @override
  String get travelNew => 'Yeni seyahat';

  @override
  String get travelNoWeather =>
      'Hava koşulu girilmedi; plan tarih ve seyahat türüne göre yapıldı.';

  @override
  String get travelNotFound => 'Bu seyahat bulunamadı veya silindi.';

  @override
  String get travelPacked => 'Valize kondu';

  @override
  String get travelPast => 'Geçmiş seyahatler';

  @override
  String get travelPlan => 'Gün gün kombinler';

  @override
  String get travelPlanNone =>
      'Plan oluşturulamadı. Eksik eşyalara bak veya kıyafetlerinin temiz olduğundan emin ol.';

  @override
  String get travelQuantity => 'Adet';

  @override
  String get travelRain => 'Yağmur bekleniyor';

  @override
  String get travelRegenerate => 'Planı yeniden oluştur';

  @override
  String get travelRegenerated =>
      'Plan güncel dolabına göre yeniden oluşturuldu.';

  @override
  String get travelReturn => 'Dönüş: giydiklerimi işaretle';

  @override
  String travelReturnConfirm(Object count) {
    return 'Dönüşü tamamla ($count kirli)';
  }

  @override
  String travelReturnDone(Object count) {
    return '$count parça kirli olarak işaretlendi.';
  }

  @override
  String get travelReturnIntro =>
      'Seyahatte giydiğin parçaları seç. Yalnızca seçtiklerin kirli olarak işaretlenir; diğerleri olduğu gibi kalır.';

  @override
  String get travelReturnNothing => 'Valizde dolabından parça yok.';

  @override
  String get travelReturned => 'Dönüldü';

  @override
  String travelReturnedNote(Object count) {
    return 'Bu seyahatten dönüldü; $count parça giyildi olarak işaretlendi.';
  }

  @override
  String get travelSetWeight => 'Ağırlık gir';

  @override
  String get travelShare => 'Paylaş';

  @override
  String get travelShareChecklist => 'Valiz listesi:';

  @override
  String get travelShareCopy => 'Kopyala';

  @override
  String get travelShareNote =>
      'Yalnızca aşağıdaki metin paylaşılır; fotoğraf paylaşılmaz.';

  @override
  String get travelSharePreview => 'Paylaşım önizlemesi';

  @override
  String get travelTempInvalid => '-50 ile 60 arasında bir tam sayı gir.';

  @override
  String get travelUpcoming => 'Planlanan';

  @override
  String get travelWeather => 'Hava koşulları';

  @override
  String get travelWeatherManual =>
      'Hava durumu servisi bağlı değil. Beklediğin koşulları elle girebilirsin; boş bırakırsan tarih ve seyahat türü kullanılır.';

  @override
  String travelWeatherSummary(Object max, Object min, Object season) {
    return 'Girdiğin koşullar: $min…$max °C. Plan mevsimi: $season.';
  }

  @override
  String get travelWeight => 'Bagaj ağırlığı';

  @override
  String get travelWeightBlankUnknown => 'Bilmiyorsan boş bırak.';

  @override
  String get travelWeightG => 'Ağırlık (g)';

  @override
  String travelWeightKnown(Object kg) {
    return 'Girilen ağırlıklar: $kg kg';
  }

  @override
  String travelWeightMissing(Object count, Object total) {
    return '$total kalemin $count tanesinin ağırlığı girilmedi; gerçek toplam daha fazla olabilir.';
  }

  @override
  String get travelWeightNote =>
      'Ağırlık yalnızca senin girdiğin değerlerden hesaplanır; valizin kendi ağırlığını ayrı bir kalem olarak ekleyebilirsin.';

  @override
  String travelWeightOver(Object limit) {
    return 'Girilen ağırlıklar $limit kg sınırını aşıyor.';
  }

  @override
  String travelWeightUncertain(Object limit) {
    return 'Girilen ağırlıklar $limit kg sınırının altında, ancak eksik ağırlıklar yüzünden sonuç kesin değil.';
  }

  @override
  String get travelWeightUnknown => 'ağırlık girilmedi';

  @override
  String travelWeightWithin(Object limit) {
    return 'Tüm ağırlıklar girildi; toplam $limit kg sınırının içinde.';
  }

  @override
  String get travelWind => 'Rüzgâr bekleniyor';

  @override
  String get tryonCancel => 'İptal et';

  @override
  String get tryonConsentDelete =>
      'Girdi fotoğrafını ve sonucu istediğin an silebilirsin.';

  @override
  String get tryonConsentTitle =>
      'Sanal deneme için fotoğraf yüklemeye izin ver';

  @override
  String get tryonConsentTraining =>
      'Fotoğrafın model eğitimi veya analitik için kullanılmaz.';

  @override
  String get tryonConsentUpload =>
      'Seçtiğin fotoğraf yalnız senin hesabına ait güvenli alana yüklenir ve deneme sağlayıcısına gönderilir.';

  @override
  String get tryonCost =>
      'Her deneme 1 sanal deneme hakkı kullanır. İş başarısız olur, zaman aşımına uğrar veya iptal edilirse hak iade edilir.';

  @override
  String get tryonDelete => 'Sonucu sil';

  @override
  String get tryonErrChild => 'Çocuk profillerinde sanal deneme kapalıdır.';

  @override
  String get tryonErrConsent => 'Önce sanal deneme iznini aç.';

  @override
  String get tryonErrGarment =>
      'Bu kıyafet bulut yedeğinde bulunamadı. Önce bulut yedeklemeyi açıp senkronize et.';

  @override
  String get tryonErrGeneric => 'Deneme başlatılamadı. Hakkın kullanılmadı.';

  @override
  String get tryonErrNetwork => 'Bağlantı yok. Hakkın kullanılmadı.';

  @override
  String get tryonErrNotConfigured =>
      'Sanal deneme sağlayıcısı bu sürümde kurulu değil. İş oluşturulmadı, hakkın kullanılmadı ve yüklenen fotoğraf silindi.';

  @override
  String get tryonErrQuota => 'Sanal deneme hakkın doldu.';

  @override
  String get tryonErrSignIn => 'Sanal deneme için hesapla giriş yap.';

  @override
  String get tryonErrUpload => 'Fotoğraf yüklenemedi. Hakkın kullanılmadı.';

  @override
  String get tryonFailedNote => 'İş başarısız oldu; hakkın iade edilir.';

  @override
  String get tryonGarmentCloudNote =>
      'Sunucu yalnız bulut yedeğindeki kendi kıyafetlerini kabul eder.';

  @override
  String get tryonGarmentPick => 'Kıyafet seç';

  @override
  String get tryonGarmentTitle => 'Denenecek kıyafet';

  @override
  String get tryonPhotoChange => 'Fotoğrafı değiştir';

  @override
  String get tryonPhotoOwnConfirm =>
      'Bu fotoğraf bana ait; başka birinin fotoğrafını izni olmadan kullanmıyorum.';

  @override
  String get tryonPhotoPick => 'Kendi fotoğrafını seç';

  @override
  String get tryonPhotoTitle => 'Fotoğrafın';

  @override
  String get tryonRefunded => 'Hakkın iade edildi.';

  @override
  String tryonRetentionDays(Object n) {
    return 'Fotoğraf ve sonuç $n gün sonra otomatik silinir.';
  }

  @override
  String get tryonSignIn => 'Sanal deneme hesap gerektirir.';

  @override
  String get tryonStart => 'Denemeyi başlat';

  @override
  String get tryonStatusCancelled => 'İptal edildi';

  @override
  String get tryonStatusDone => 'Hazır';

  @override
  String get tryonStatusFailed => 'Başarısız';

  @override
  String get tryonStatusQueued => 'Sırada';

  @override
  String get tryonStatusRunning => 'Hazırlanıyor';

  @override
  String get tryonStatusUnknown => 'Durum bilinmiyor';

  @override
  String get tryonWarnChild =>
      'Çocuk profillerinde beden fotoğrafı ve sanal deneme kapalıdır.';

  @override
  String get tryonWarnNoScore =>
      'Beden, görünüş veya çekicilik puanı üretilmez.';

  @override
  String get tryonWarnOwnPhoto =>
      'Yalnız kendi fotoğrafını kullan; başkasının fotoğrafını izni olmadan yükleme.';

  @override
  String get tryonWarnRetention =>
      'Yüklenen fotoğraf ve sonuç sınırlı süre saklanır, sonra otomatik silinir; daha önce kendin de silebilirsin.';

  @override
  String get tryonWarnSimulation =>
      'Sonuç görsel bir simülasyondur; gerçek beden veya kalıp garantisi değildir.';

  @override
  String get wardrobeAddBatchHint => 'Birden fazla fotoğrafı tek seferde ekle';

  @override
  String get wardrobeAddCamera => 'Fotoğraf çek';

  @override
  String get wardrobeAddChooseSource => 'Nasıl eklemek istersin?';

  @override
  String get wardrobeAddGallery => 'Galeriden seç';

  @override
  String get wardrobeAddNoPhoto => 'Fotoğrafsız kaydet';

  @override
  String get wardrobeAddNoPhotoHint => 'Fotoğrafı sonra ekleyebilirsin';

  @override
  String get wardrobeAddNoPhotoSelected =>
      'Görselsiz kayıt: kategoriye uygun bir simge gösterilir.';

  @override
  String get wardrobeAddPrivacyNote =>
      'Fotoğraflar cihazında işlenir ve saklanır; konum bilgisi silinir, hiçbir yere gönderilmez.';

  @override
  String get wardrobeArchive => 'Arşive kaldır';

  @override
  String get wardrobeArchived => 'Arşivde';

  @override
  String get wardrobeArchivedNote =>
      'Bu parça arşivde; dolap listesinde ve önerilerde görünmez.';

  @override
  String get wardrobeBatchCancelAll => 'Kalanların tümünü iptal et';

  @override
  String get wardrobeBatchCancelAllMessage =>
      'Kaydedilmemiş tüm fotoğraflar kuyruktan çıkarılacak. Kaydedilenler dolabında kalır.';

  @override
  String get wardrobeBatchClearFinished => 'Tamamlananları listeden kaldır';

  @override
  String get wardrobeBatchEmpty => 'Kuyrukta fotoğraf yok';

  @override
  String get wardrobeBatchIntro =>
      'Birden fazla fotoğraf seç. Her fotoğraf ayrı bir parça olur; kaydetmeden önce her birini kontrol edebilir, düzenleyebilir veya atlayabilirsin.';

  @override
  String wardrobeBatchNeedsCategory(Object count) {
    return '$count parça için kategori seçmen gerekiyor.';
  }

  @override
  String get wardrobeBatchNoCategory => 'Kategori seçilmedi';

  @override
  String get wardrobeBatchPick => 'Fotoğrafları seç';

  @override
  String wardrobeBatchProgress(Object done, Object total) {
    return '$done / $total fotoğraf işlendi';
  }

  @override
  String wardrobeBatchSaveReady(Object count) {
    return 'Hazır olanları kaydet ($count)';
  }

  @override
  String wardrobeBatchSaved(Object count, Object failed) {
    return '$count parça kaydedildi, $failed başarısız.';
  }

  @override
  String get wardrobeBatchStatusDuplicate =>
      'Bu fotoğraf zaten dolabında; atlandı';

  @override
  String get wardrobeBatchStatusFailed => 'İşlenemedi';

  @override
  String get wardrobeBatchStatusNeedsCategory => 'Kategori seç';

  @override
  String get wardrobeBatchStatusPending => 'İşleniyor…';

  @override
  String get wardrobeBatchStatusReady => 'Kaydetmeye hazır';

  @override
  String get wardrobeBatchStatusSaved => 'Kaydedildi';

  @override
  String get wardrobeBatchStatusSkipped => 'Atlandı';

  @override
  String get wardrobeBgFailed =>
      'Arka plan kaldırılamadı; orijinal fotoğraf korunuyor.';

  @override
  String get wardrobeBgHint =>
      'Cihazında yapılır; sonucu beğenmezsen kapatıp geri dönebilirsin.';

  @override
  String get wardrobeBgRemove => 'Arka planı kaldır';

  @override
  String get wardrobeBgUnavailable => 'Bu cihazda kullanılamıyor.';

  @override
  String get wardrobeBgWorking => 'Arka plan kaldırılıyor';

  @override
  String get wardrobeCareAllClean => 'Tümü temiz';

  @override
  String get wardrobeCareAllToLaundry => 'Tümünü yıkamaya gönder';

  @override
  String wardrobeCareBulkDone(Object count) {
    return '$count parça güncellendi.';
  }

  @override
  String get wardrobeCareGroupEmpty => 'Bu grupta parça yok.';

  @override
  String get wardrobeCareIntro =>
      'Kirli, yıkamada ve tamirdeki parçalarını buradan takip et. Yalnızca temiz parçalar kombin önerilerinde kullanılır.';

  @override
  String get wardrobeCareNoEvents => 'Henüz bakım kaydı yok.';

  @override
  String get wardrobeCareRecent => 'Son bakım hareketleri';

  @override
  String get wardrobeCategoryAll => 'Tümü';

  @override
  String get wardrobeCategoryName => 'Kategori adı';

  @override
  String get wardrobeCategoryNew => 'Yeni kategori';

  @override
  String get wardrobeCategorySlot => 'Kombindeki yeri';

  @override
  String get wardrobeCategoryUnknown => 'Kategorisiz';

  @override
  String wardrobeCount(Object count) {
    return '$count parça';
  }

  @override
  String get wardrobeDefaultName => 'Ana dolabım';

  @override
  String get wardrobeDeleteMessage =>
      'Parça ve fotoğrafı bu cihazdan silinecek.';

  @override
  String wardrobeDeleteMessageUsed(Object count) {
    return 'Bu parça $count kombinde kullanılıyor. Kombin geçmişin korunur; parça bu kombinlerde \"silinmiş\" olarak görünür.';
  }

  @override
  String get wardrobeDeleteTitle => 'Parça silinsin mi?';

  @override
  String get wardrobeDeletedItem => 'Silinmiş parça';

  @override
  String get wardrobeDetailChangeStatus => 'Durumu değiştir';

  @override
  String get wardrobeDetailCreateOutfit => 'Bu parçayla kombin oluştur';

  @override
  String get wardrobeDetailInfo => 'Bilgiler';

  @override
  String get wardrobeDetailNeverWorn => 'Henüz giyildi olarak kaydedilmedi.';

  @override
  String get wardrobeDetailSuggest => 'Bu parçaya kombin öner';

  @override
  String get wardrobeDetailWearCount => 'Giyilme sayısı';

  @override
  String get wardrobeDetailWearHistory => 'Giyilme geçmişi';

  @override
  String get wardrobeEmptyMessage =>
      'Dolabın henüz boş. Kıyafetlerin yalnızca bu cihazda saklanır.';

  @override
  String get wardrobeEmptyStep1 =>
      'Bir kıyafetin fotoğrafını çek veya galeriden seç.';

  @override
  String get wardrobeEmptyStep2 =>
      'Kategorisini seç; renk ve mevsim gibi bilgileri istersen ekle.';

  @override
  String get wardrobeEmptyStep3 =>
      'Birkaç parça ekledikten sonra kombin oluştur veya öneri al.';

  @override
  String get wardrobeEmptyTitle => 'Dolabını oluşturmaya başla';

  @override
  String get wardrobeFavoriteAdd => 'Favorilere ekle';

  @override
  String get wardrobeFavoriteRemove => 'Favorilerden çıkar';

  @override
  String get wardrobeFilterClearAll => 'Filtreleri temizle';

  @override
  String get wardrobeFilterColorFamily => 'Renk ailesi';

  @override
  String get wardrobeFilterFavoritesOnly => 'Yalnızca favoriler';

  @override
  String get wardrobeFilterIncludeArchived => 'Arşivdekileri de göster';

  @override
  String get wardrobeFilterSort => 'Sıralama';

  @override
  String get wardrobeFormBrand => 'Marka';

  @override
  String get wardrobeFormCategory => 'Kategori';

  @override
  String get wardrobeFormCategoryRequired => 'Kategori seçmelisin.';

  @override
  String get wardrobeFormColors => 'Renkler';

  @override
  String get wardrobeFormCurrency => 'Para birimi';

  @override
  String get wardrobeFormDetails => 'Ayrıntılar';

  @override
  String get wardrobeFormLocation => 'Konum (dolapta nerede?)';

  @override
  String get wardrobeFormLocationHint => 'Örn. Üst raf';

  @override
  String get wardrobeFormName => 'Ad';

  @override
  String get wardrobeFormNameHint => 'Örn. Mavi keten gömlek';

  @override
  String get wardrobeFormNote => 'Not';

  @override
  String get wardrobeFormOccasions => 'Kullanım alanı';

  @override
  String get wardrobeFormPattern => 'Desen';

  @override
  String get wardrobeFormPrice => 'Alış fiyatı';

  @override
  String get wardrobeFormPriceInvalid => 'Geçerli bir tutar gir (örn. 249,90).';

  @override
  String get wardrobeFormPurchaseDate => 'Alış tarihi';

  @override
  String get wardrobeFormPurchaseDateNone => 'Belirtilmedi';

  @override
  String get wardrobeFormSeasons => 'Mevsim';

  @override
  String get wardrobeFormSeasonsHint =>
      'Seçmezsen tüm mevsimlere uygun sayılır.';

  @override
  String get wardrobeFormSize => 'Beden';

  @override
  String get wardrobeFormStatus => 'Durum';

  @override
  String get wardrobeFormSubcategory => 'Alt kategori';

  @override
  String get wardrobeFormType => 'Tür';

  @override
  String get wardrobeMore => 'Diğer seçenekler';

  @override
  String get wardrobeNoMatchMessage =>
      'Aramayı veya filtreleri değiştirmeyi dene.';

  @override
  String get wardrobeNoMatchTitle => 'Eşleşen parça yok';

  @override
  String get wardrobeNotFound => 'Parça bulunamadı';

  @override
  String get wardrobeNotFoundMessage =>
      'Bu parça silinmiş veya bu hesaba ait değil.';

  @override
  String get wardrobePhotoCameraFailed =>
      'Kamera açılamadı. Kamera iznini ayarlardan kontrol edebilirsin.';

  @override
  String get wardrobePhotoCrop => 'Kırp / döndür';

  @override
  String get wardrobePhotoCropFailed => 'Kırpma ekranı açılamadı.';

  @override
  String get wardrobePhotoPickFailed =>
      'Fotoğraf seçilemedi. Lütfen tekrar dene.';

  @override
  String get wardrobePhotoPreview => 'Fotoğraf önizlemesi';

  @override
  String get wardrobePhotoProcessFailed =>
      'Bu fotoğraf işlenemedi. Başka bir fotoğraf dene.';

  @override
  String get wardrobePhotoProcessing => 'Fotoğraf hazırlanıyor';

  @override
  String get wardrobePhotoRequired =>
      'Bir fotoğraf seç veya fotoğrafsız kaydı seç.';

  @override
  String get wardrobeSearchHint => 'Ad, marka veya not ara';

  @override
  String get wardrobeSelectorLabel => 'Dolap seçici';

  @override
  String get wardrobeSortLeastWorn => 'En az giyilen';

  @override
  String get wardrobeSortMostWorn => 'En çok giyilen';

  @override
  String get wardrobeSortName => 'Ada göre';

  @override
  String get wardrobeSortNewest => 'En yeni';

  @override
  String get wardrobeSortOldest => 'En eski';

  @override
  String wardrobeStatusChanged(Object status) {
    return 'Durum: $status';
  }

  @override
  String get wardrobeStatusInvalid => 'Bu durum geçişi yapılamaz.';

  @override
  String wardrobeStatusMoveTo(Object status) {
    return '$status olarak işaretle';
  }

  @override
  String get wardrobeSuggestCategory =>
      'Kategori önerisi (onaylamak için dokun):';

  @override
  String get wardrobeSuggestColors => 'Fotoğraftan bulunan renkler:';

  @override
  String get wardrobeSuggestNone =>
      'Fotoğraftan kategori önerilemedi; lütfen kategoriyi sen seç.';

  @override
  String get wardrobeTools => 'Dolap araçları';

  @override
  String get wardrobeUnarchive => 'Arşivden çıkar';

  @override
  String get weatherAltNote =>
      'Plana eklemeden önce mevcut planı değiştirmek için onayın istenir.';

  @override
  String get weatherAltTitle => 'Alternatif kombinler';

  @override
  String get weatherCalendarIntro =>
      'Önümüzdeki 7 gün için koşulları gir. Planlı kombin havaya uymuyorsa alternatif önerilir; planın onayın olmadan değişmez.';

  @override
  String get weatherCity => 'Şehir';

  @override
  String get weatherDialogHint =>
      'Tahmin değil, senin girdiğin bilgi kaydedilir. Boş bırakılan alan kullanılmaz.';

  @override
  String get weatherDialogTitle => 'Hava koşulları';

  @override
  String get weatherEnter => 'Gir';

  @override
  String get weatherInvalid => 'Geçerli bir değer gir.';

  @override
  String get weatherNoAlt => 'Bu koşullar için uygun alternatif bulunamadı.';

  @override
  String get weatherNoProvider =>
      'Bu sürümde canlı hava tahmini yok; koşulları sen girersin ve öneriler buna göre yapılır.';

  @override
  String get weatherNotSet => 'Hava bilgisi girilmedi';

  @override
  String get weatherPlanOk =>
      'Planlı kombin girilen koşullara uygun görünüyor.';

  @override
  String get weatherPrecip => 'Yağış';

  @override
  String get weatherPrecipNone => 'Yağış yok';

  @override
  String get weatherPrecipRain => 'Yağmur';

  @override
  String get weatherPrecipSnow => 'Kar';

  @override
  String weatherSourceManual(Object time) {
    return 'Elle girildi · $time';
  }

  @override
  String weatherSourceManualPlace(Object place, Object time) {
    return '$place · elle girildi · $time';
  }

  @override
  String get weatherSuggestAlt => 'Havaya göre alternatif öner';

  @override
  String get weatherTempC => 'Sıcaklık (°C)';

  @override
  String get weatherTempF => 'Sıcaklık (°F)';

  @override
  String get weatherWind => 'Rüzgâr (km/sa)';

  @override
  String weatherWindValue(Object v) {
    return 'Rüzgâr $v km/sa';
  }

  @override
  String weekApplied(Object n, Object s) {
    return '$n gün planlandı, $s gün atlandı.';
  }

  @override
  String weekApply(Object n) {
    return 'Seçilen $n günü planla';
  }

  @override
  String get weekApplyNote =>
      'Yalnızca işaretli boş günler planlanır; bu sırada plan eklenen günler atlanır.';

  @override
  String get weekEditDay => 'Bu günü düzenle';

  @override
  String get weekIntro =>
      'Boş günler için tek dokunuşla öneri al; günler arasında aynı parçaları tekrarlamamaya çalışır. Planlı günlere dokunulmaz.';

  @override
  String get weekNext => 'Gelecek hafta';

  @override
  String get weekNoProposal => 'Bu gün için geçerli kombin bulunamadı.';

  @override
  String get weekOther => 'Başka';

  @override
  String weekOutfitName(Object date) {
    return 'Plan · $date';
  }

  @override
  String get weekPast => 'Geçmiş gün';

  @override
  String get weekPropose => 'Boş günler için öner';

  @override
  String get weekReplaceConfirm => 'Değiştir';

  @override
  String weekReplaceMessage(Object date) {
    return '$date için zaten bir plan var. Yeni kombinle değiştirilsin mi?';
  }

  @override
  String get weekReplaceTitle => 'Plan değiştirilsin mi?';

  @override
  String get weekRepropose => 'Yeniden öner';

  @override
  String get weekThis => 'Bu hafta';
}
