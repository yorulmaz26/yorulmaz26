// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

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
  String get appCompany => 'Magic Lumos Software';

  @override
  String get appName => 'Dolabımda Ne Var? – ClosetNexa';

  @override
  String get appNameShort => 'Dolabımda Ne Var?';

  @override
  String get appSlogan => 'Senin Dolabın. Senin Tarzın. Senin Dünyan.';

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
  String get calendarReminderTitle => 'Bugünün kombini';

  @override
  String get calendarReminderTime => 'Hatırlatma saati';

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
  String get commonUndo => 'Geri al';

  @override
  String get commonUnknown => 'Bilinmiyor';

  @override
  String get commonYes => 'Evet';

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
  String get featureShoppingDesc => 'İhtiyaçlarını ve isteklerini planla.';

  @override
  String get featureShoppingAdd => 'Listeye ekle';

  @override
  String get featureShoppingAnalyze => 'Satın almadan analiz';

  @override
  String get featureShoppingAnalyzeDesc =>
      'Almadan önce ürünün dolabınla kaç kombin oluşturacağını gör.';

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
  String get featureStyleWorldDesc =>
      'Kombinlerini paylaş, ilham al ve kendi dolabınla yeniden oluştur.';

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
  String get featureStyleWorldFollowing => 'Takip ettiklerim';

  @override
  String get featureStyleWorldFollowingDesc =>
      'Takip ettiğin kişilerin paylaşımları.';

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
  String get outfitsEmptyMessage =>
      'Dolabındaki parçalarla ilk kombinini oluştur ya da öneri al.';

  @override
  String get outfitsEmptyTitle => 'Henüz kombin yok';

  @override
  String get outfitsEmptyFavTitle => 'Favori kombinin yok';

  @override
  String get outfitsModes => 'Kombin modları';

  @override
  String get outfitsMoreModes => 'Diğer kombin araçları';

  @override
  String get outfitsSaved => 'Kayıtlı kombinler';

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
  String get settingsLanguageSystem => 'Cihaz dili';
}
