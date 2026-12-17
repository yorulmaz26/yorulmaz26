// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get accountDelete => 'Konto löschen';

  @override
  String get accountDeleteBody =>
      'Dein Konto und deine Identitätsdaten werden dauerhaft gelöscht. Optional auch die lokalen Daten auf diesem Gerät.';

  @override
  String get accountDeleteConfirm =>
      'Dein Konto wird dauerhaft gelöscht. Dies kann nicht rückgängig gemacht werden.';

  @override
  String get accountDeleted => 'Konto gelöscht';

  @override
  String get accountDeletedLocalQuestion =>
      'Auch die lokalen Daten dieses Kontos auf dem Gerät löschen?';

  @override
  String get accountGuestBody =>
      'Du nutzt die App als Gast. Mit einem Konto kannst du deinen Schrank sicher übertragen; die Daten bleiben in dieser Version auf dem Gerät.';

  @override
  String get accountReauthBody =>
      'Gib zu deiner Sicherheit dein Passwort erneut ein.';

  @override
  String get accountReauthTitle => 'Identität bestätigen';

  @override
  String get accountResetPassword => 'Link zum Zurücksetzen senden';

  @override
  String get accountSignOut => 'Abmelden';

  @override
  String get accountSignOutBody =>
      'Nach dem Abmelden bleibt dein Schrank auf diesem Gerät mit deinem Konto verknüpft und erscheint bei erneuter Anmeldung. Du wechselst in den Gastmodus; andere Konten sehen diese Daten nicht.';

  @override
  String get accountSignOutDeleteLocal =>
      'Auch die Daten dieses Kontos auf dem Gerät löschen';

  @override
  String get accountSignedOut => 'Abgemeldet.';

  @override
  String get accountVerified => 'E-Mail bestätigt';

  @override
  String get appCompany => 'Magic Lumos Software';

  @override
  String get appName => 'ClosetNexa';

  @override
  String get appNameShort => 'ClosetNexa';

  @override
  String get appSlogan => 'Dein Kleiderschrank. Dein Stil. Deine Welt.';

  @override
  String get authEmail => 'E-Mail';

  @override
  String get authErrorAccountExistsWithDifferentCredential =>
      'Diese E-Mail ist mit einer anderen Anmeldemethode registriert. Nutze diese.';

  @override
  String get authErrorCancelled => 'Der Vorgang wurde abgebrochen.';

  @override
  String get authErrorEmailInUse =>
      'Mit dieser E-Mail existiert bereits ein Konto. Versuche dich anzumelden.';

  @override
  String get authErrorGoogleFailed =>
      'Google-Anmeldung fehlgeschlagen. Versuche es erneut oder nutze E-Mail.';

  @override
  String get authErrorInvalidEmail => 'Gib eine gültige E-Mail-Adresse ein.';

  @override
  String get authErrorNetwork =>
      'Keine Internetverbindung. Prüfe die Verbindung und versuche es erneut.';

  @override
  String get authErrorNotConfigured =>
      'Der Kontodienst ist in diesem Build nicht eingerichtet. Du kannst die App als Gast nutzen.';

  @override
  String get authErrorNotVerified =>
      'Deine E-Mail ist noch nicht bestätigt. Prüfe Posteingang und Spam.';

  @override
  String get authErrorRequiresRecentLogin =>
      'Zu deiner Sicherheit melde dich vor dieser Aktion erneut an.';

  @override
  String get authErrorTooManyRequests =>
      'Zu viele Versuche. Bitte später erneut versuchen.';

  @override
  String get authErrorUnknown =>
      'Ein unerwarteter Fehler ist aufgetreten. Bitte erneut versuchen.';

  @override
  String get authErrorUserDisabled => 'Dieses Konto wurde deaktiviert.';

  @override
  String get authErrorUserNotFound => 'Kein Konto mit dieser E-Mail gefunden.';

  @override
  String get authErrorWeakPassword =>
      'Das Passwort braucht mindestens 8 Zeichen mit Buchstabe und Zahl.';

  @override
  String get authErrorWrongCredentials => 'E-Mail oder Passwort ist falsch.';

  @override
  String get authForgot => 'Passwort vergessen';

  @override
  String get authGoogle => 'Mit Google fortfahren';

  @override
  String get authHaveAccount => 'Schon ein Konto? Anmelden';

  @override
  String get authHidePassword => 'Passwort verbergen';

  @override
  String get authMigrateBody =>
      'Auf diesem Gerät gibt es als Gast gespeicherte Kleidung, Outfits und Pläne. Auf dieses Konto übertragen? Gleiche Fotos werden nicht doppelt angelegt.';

  @override
  String authMigrateDone(Object count) {
    return 'Übertragung abgeschlossen ($count Teile).';
  }

  @override
  String get authMigrateFailed =>
      'Übertragung fehlgeschlagen; keine Daten wurden geändert.';

  @override
  String get authMigrateKeep => 'Getrennt lassen';

  @override
  String get authMigrateTitle => 'Gast-Schrank übertragen?';

  @override
  String get authMigrateTransfer => 'Übertragen';

  @override
  String get authName => 'Name';

  @override
  String get authNoAccount => 'Kein Konto? Registrieren';

  @override
  String get authOr => 'oder';

  @override
  String get authPassword => 'Passwort';

  @override
  String get authPasswordConfirm => 'Passwort bestätigen';

  @override
  String get authPasswordMismatch => 'Passwörter stimmen nicht überein.';

  @override
  String get authPasswordRule =>
      'Mindestens 8 Zeichen, mit einem Buchstaben und einer Zahl.';

  @override
  String get authResetBody =>
      'Gib deine E-Mail ein; falls ein Konto existiert, senden wir einen Link.';

  @override
  String get authResetSend => 'Link senden';

  @override
  String get authResetSent =>
      'Falls ein Konto existiert, wurde ein Link an die E-Mail gesendet.';

  @override
  String get authShowPassword => 'Passwort anzeigen';

  @override
  String get authSignUpPrivacyNote =>
      'Das Konto dient nur der Identitätsprüfung. In dieser Version bleibt dein Schrank auf dem Gerät und wird nicht hochgeladen.';

  @override
  String authVerifyBody(Object email) {
    return 'Wir haben einen Bestätigungslink an $email gesendet. Tippe danach auf die Schaltfläche unten.';
  }

  @override
  String get authVerifyCheck => 'Ich habe bestätigt';

  @override
  String get authVerifyLater => 'Später';

  @override
  String get authVerifyLaterNote =>
      'Du kannst deinen Schrank auch ohne Bestätigung nutzen; schließe sie später im Profil ab.';

  @override
  String get authVerifyOk => 'Deine E-Mail ist bestätigt.';

  @override
  String get authVerifyResend => 'Link erneut senden';

  @override
  String authVerifyResendWait(Object s) {
    return 'Erneut senden in $s s';
  }

  @override
  String get authVerifySent => 'Bestätigungs-E-Mail gesendet.';

  @override
  String get calendarChangeOutfit => 'Outfit ändern';

  @override
  String get calendarConfirmWorn => 'Als getragen bestätigen';

  @override
  String get calendarDayEmpty => 'Für diesen Tag kein Plan';

  @override
  String get calendarInvalidDate => 'Das Datum ist ungültig.';

  @override
  String get calendarMonth => 'Monat';

  @override
  String get calendarMore => 'Weitere Kalender-Tools';

  @override
  String get calendarNext => 'Weiter';

  @override
  String get calendarNoPlan => 'Kein Plan';

  @override
  String get calendarOpenToday => 'Heutiger Plan';

  @override
  String get calendarOutfitRemoved =>
      'Dieses Outfit wurde gelöscht; gespeicherte Ansicht wird gezeigt.';

  @override
  String get calendarPickOutfit => 'Gespeichertes Outfit wählen';

  @override
  String calendarPlannedFor(Object date) {
    return 'Geplant für $date';
  }

  @override
  String get calendarPrevious => 'Zurück';

  @override
  String get calendarReminder => 'Plan-Erinnerung';

  @override
  String calendarReminderAt(Object time) {
    return 'Eingestellt auf $time';
  }

  @override
  String calendarReminderBody(Object name) {
    return 'Dein geplantes Outfit: $name';
  }

  @override
  String get calendarReminderHint =>
      'Optional; beim Einschalten wird die Benachrichtigungsberechtigung erfragt.';

  @override
  String get calendarReminderPast =>
      'Für eine vergangene Zeit ist keine Erinnerung möglich.';

  @override
  String get calendarReminderPermission =>
      'Erinnerungen benötigen die Benachrichtigungsberechtigung. Du kannst sie in den Geräteeinstellungen erteilen; ohne sie wird nichts gesendet.';

  @override
  String get calendarReminderSet => 'Erinnerung eingestellt';

  @override
  String get calendarReminderTitle => 'Heutiges Outfit';

  @override
  String get calendarReminderTime => 'Erinnerungszeit';

  @override
  String get calendarRemovePlan => 'Plan entfernen';

  @override
  String get calendarRemovePlanMessage =>
      'Der Plan dieses Tages wird entfernt. Das Outfit bleibt.';

  @override
  String get calendarRemovePlanWornMessage =>
      'Beim Entfernen werden auch die Trage-Einträge dieses Tages zurückgenommen.';

  @override
  String get calendarStatusPlanned => 'Geplant';

  @override
  String get calendarStatusWorn => 'Getragen';

  @override
  String get calendarUndoWorn => 'Trage-Bestätigung zurücknehmen';

  @override
  String get calendarWeek => 'Woche';

  @override
  String get calendarWornDone => 'Als getragen markiert; Zähler aktualisiert.';

  @override
  String get calendarWornFuture =>
      'Bestätigen ist ab dem geplanten Tag möglich.';

  @override
  String get calendarWornLocked =>
      'Ein getragener Plan kann nicht geändert werden; zuerst Bestätigung zurücknehmen.';

  @override
  String get catAccessories => 'Weitere Accessoires';

  @override
  String get catBags => 'Taschen';

  @override
  String get catBelts => 'Gürtel';

  @override
  String get catBottoms => 'Unterteile';

  @override
  String get catBottomsJeans => 'Jeans';

  @override
  String get catBottomsLeggings => 'Leggings';

  @override
  String get catBottomsShorts => 'Shorts';

  @override
  String get catBottomsTrousers => 'Hose';

  @override
  String get catDresses => 'Kleider';

  @override
  String get catJewelry => 'Schmuck';

  @override
  String get catJumpsuits => 'Overalls';

  @override
  String get catOuterwear => 'Oberbekleidung';

  @override
  String get catOuterwearBlazer => 'Blazer';

  @override
  String get catOuterwearCoat => 'Mantel';

  @override
  String get catOuterwearJacket => 'Jacke';

  @override
  String get catOuterwearTrench => 'Trenchcoat';

  @override
  String get catScarves => 'Schals';

  @override
  String get catShoes => 'Schuhe';

  @override
  String get catShoesBoots => 'Stiefel';

  @override
  String get catShoesFlats => 'Ballerinas';

  @override
  String get catShoesHeels => 'Absatzschuhe';

  @override
  String get catShoesLoafers => 'Loafer';

  @override
  String get catShoesSandals => 'Sandalen';

  @override
  String get catShoesSneakers => 'Sneaker';

  @override
  String get catSkirts => 'Röcke';

  @override
  String get catSuits => 'Anzüge';

  @override
  String get catTies => 'Krawatten';

  @override
  String get catTops => 'Oberteile';

  @override
  String get catTopsBlouse => 'Bluse';

  @override
  String get catTopsCardigan => 'Strickjacke';

  @override
  String get catTopsShirt => 'Hemd';

  @override
  String get catTopsSweater => 'Pullover';

  @override
  String get catTopsTshirt => 'T-Shirt';

  @override
  String get catWatches => 'Uhren';

  @override
  String get colorBeige => 'Beige';

  @override
  String get colorBlack => 'Schwarz';

  @override
  String get colorBlue => 'Blau';

  @override
  String get colorBrown => 'Braun';

  @override
  String get colorBurgundy => 'Bordeaux';

  @override
  String get colorCamel => 'Camel';

  @override
  String get colorCharcoal => 'Anthrazit';

  @override
  String get colorCobalt => 'Kobaltblau';

  @override
  String get colorCopper => 'Kupfer';

  @override
  String get colorCoral => 'Koralle';

  @override
  String get colorCream => 'Creme';

  @override
  String get colorDenim => 'Jeansblau';

  @override
  String get colorEmerald => 'Smaragdgrün';

  @override
  String get colorFuchsia => 'Fuchsia';

  @override
  String get colorGold => 'Gold';

  @override
  String get colorGreen => 'Grün';

  @override
  String get colorGrey => 'Grau';

  @override
  String get colorIndigo => 'Indigo';

  @override
  String get colorKhaki => 'Khaki';

  @override
  String get colorLavender => 'Lavendel';

  @override
  String get colorLightblue => 'Hellblau';

  @override
  String get colorLightgrey => 'Hellgrau';

  @override
  String get colorLilac => 'Flieder';

  @override
  String get colorMint => 'Mintgrün';

  @override
  String get colorMustard => 'Senfgelb';

  @override
  String get colorNavy => 'Marineblau';

  @override
  String get colorOlive => 'Oliv';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorPowderpink => 'Puderrosa';

  @override
  String get colorPurple => 'Lila';

  @override
  String get colorRed => 'Rot';

  @override
  String get colorSalmon => 'Lachs';

  @override
  String get colorSilver => 'Silber';

  @override
  String get colorTaupe => 'Taupe';

  @override
  String get colorTeal => 'Petrol';

  @override
  String get colorTerracotta => 'Terrakotta';

  @override
  String get colorTurquoise => 'Türkis';

  @override
  String get colorWhite => 'Weiß';

  @override
  String get colorYellow => 'Gelb';

  @override
  String get colorfamilyBlue => 'Blautöne';

  @override
  String get colorfamilyBrown => 'Brauntöne';

  @override
  String get colorfamilyGreen => 'Grüntöne';

  @override
  String get colorfamilyNeutral => 'Neutral';

  @override
  String get colorfamilyOrange => 'Orangetöne';

  @override
  String get colorfamilyPink => 'Rosatöne';

  @override
  String get colorfamilyPurple => 'Lilatöne';

  @override
  String get colorfamilyRed => 'Rottöne';

  @override
  String get colorfamilyYellow => 'Gelbtöne';

  @override
  String get comingSoonBody =>
      'Diese Funktion wird in einem zukünftigen Update verfügbar.';

  @override
  String get comingSoonInterest => 'Interessiert mich';

  @override
  String get comingSoonInterestHint =>
      'Diese Auswahl wird nur auf diesem Gerät gespeichert und nirgendwohin gesendet.';

  @override
  String get comingSoonInterestRemovedSnack => 'Interesse entfernt.';

  @override
  String get comingSoonInterestSaved => 'Interesse gespeichert';

  @override
  String get comingSoonInterestSnack =>
      'Dein Interesse wurde auf diesem Gerät gespeichert.';

  @override
  String get comingSoonLabel => 'Kommt bald';

  @override
  String get commonAdd => 'Hinzufügen';

  @override
  String get commonApply => 'Anwenden';

  @override
  String get commonBack => 'Zurück';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonClear => 'Zurücksetzen';

  @override
  String get commonClose => 'Schließen';

  @override
  String get commonComingSoon => 'Demnächst';

  @override
  String get commonContinue => 'Weiter';

  @override
  String get commonDelete => 'Löschen';

  @override
  String get commonDeleted => 'Gelöscht';

  @override
  String get commonDone => 'Fertig';

  @override
  String get commonEdit => 'Bearbeiten';

  @override
  String get commonFavorite => 'Favorit';

  @override
  String get commonFavorites => 'Favoriten';

  @override
  String get commonFilter => 'Filtern';

  @override
  String get commonLoading => 'Wird geladen';

  @override
  String get commonNo => 'Nein';

  @override
  String get commonNone => 'Keine';

  @override
  String get commonNotCalculable => 'Noch nicht berechenbar';

  @override
  String get commonNotifications => 'Benachrichtigungen';

  @override
  String get commonOptional => 'Optional';

  @override
  String get commonRequired => 'Pflichtfeld';

  @override
  String get commonRetry => 'Erneut versuchen';

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonSaved => 'Gespeichert';

  @override
  String get commonSearch => 'Suchen';

  @override
  String get commonSeeAll => 'Alle anzeigen';

  @override
  String get commonSkip => 'Überspringen';

  @override
  String get commonToday => 'Heute';

  @override
  String get commonUndo => 'Rückgängig';

  @override
  String get commonUnknown => 'Unbekannt';

  @override
  String get commonYes => 'Ja';

  @override
  String get featureAuthReset => 'Passwort zurücksetzen';

  @override
  String get featureAuthSignIn => 'Anmelden';

  @override
  String get featureAuthSignUp => 'Registrieren';

  @override
  String get featureAuthVerify => 'E-Mail-Bestätigung';

  @override
  String get featureCalendar => 'Kalender';

  @override
  String get featureCalendarDay => 'Tagesplan';

  @override
  String get featureCalendarJournal => 'Stiltagebuch';

  @override
  String get featureCalendarJournalDesc =>
      'Halte Getragenes mit Notizen und Fotos fest.';

  @override
  String get featureCalendarWeather => 'Wetter';

  @override
  String get featureCalendarWeatherDesc =>
      'Sieh deine Pläne zusammen mit der Vorhersage.';

  @override
  String get featureCalendarWeekPlan => 'Wochenplan';

  @override
  String get featureCalendarWeekPlanDesc =>
      'Plane alle Outfits der Woche auf einmal.';

  @override
  String get featureDailyStyle => 'Stil des Tages';

  @override
  String get featureDailyStyleDesc =>
      'Jeden Morgen ein persönlicher Vorschlag aus deinem Schrank.';

  @override
  String get featureInspiration => 'Inspirationsboard';

  @override
  String get featureInspirationDesc =>
      'Sammle Looks, die dir gefallen, und kombiniere sie mit deinem Schrank.';

  @override
  String get featureNotifications => 'Benachrichtigungen';

  @override
  String get featureOnboarding => 'Einführung';

  @override
  String get featureOnboardingStyle => 'Stilvorlieben';

  @override
  String get featureOutfitDetail => 'Outfit-Details';

  @override
  String get featureOutfitEdit => 'Outfit bearbeiten';

  @override
  String get featureOutfitsAccessories => 'Accessoire-Ideen';

  @override
  String get featureOutfitsAccessoriesDesc =>
      'Finde Accessoires, die dein Outfit vervollständigen.';

  @override
  String get featureOutfitsCouple => 'Partner-Outfits';

  @override
  String get featureOutfitsCoupleDesc => 'Plant gemeinsam passende Looks.';

  @override
  String get featureOutfitsCreate => 'Outfit erstellen';

  @override
  String get featureOutfitsMood => 'Nach Stimmung';

  @override
  String get featureOutfitsMoodDesc =>
      'Outfit-Ideen passend zur heutigen Stimmung.';

  @override
  String get featureOutfitsOneFive => '1 Teil, 5 Outfits';

  @override
  String get featureOutfitsOneFiveDesc =>
      'Entdecke fünf Outfits rund um ein Teil.';

  @override
  String get featureOutfitsPoll => 'Outfit-Umfrage';

  @override
  String get featureOutfitsPollDesc => 'Frag Freunde, was du tragen sollst.';

  @override
  String get featureOutfitsRecreate => 'Look nachstylen';

  @override
  String get featureOutfitsRecreateDesc =>
      'Style einen Look mit deinem eigenen Schrank nach.';

  @override
  String get featureOutfitsRefresh => 'Outfits auffrischen';

  @override
  String get featureOutfitsRefreshDesc =>
      'Neue Akzente für oft getragene Outfits.';

  @override
  String get featureOutfitsReplace => 'Teil tauschen';

  @override
  String get featureOutfitsReplaceDesc =>
      'Finde eine passende Alternative für ein Teil.';

  @override
  String get featureOutfitsSuggestAdvanced => 'Nach Wetter';

  @override
  String get featureOutfitsSuggestAdvancedDesc =>
      'Vorschläge, die Wetter, Anlässe und Vorlieben berücksichtigen.';

  @override
  String get featureOutfitsSuggestBasic => 'Smartes Outfit';

  @override
  String get featureOutfitsSuggestBasicDesc =>
      'Regelbasierte Ideen aus deinem Schrank';

  @override
  String get featureOutfitsTryOn => 'Virtuelle Anprobe';

  @override
  String get featureOutfitsTryOnDesc =>
      'Sieh ein Outfit an dir, bevor du es trägst.';

  @override
  String get featureProfileAccount => 'Konto';

  @override
  String get featureProfileAppearance => 'Design & Darstellung';

  @override
  String get featureProfileColorAnalysis => 'Farbanalyse';

  @override
  String get featureProfileColorAnalysisDesc =>
      'Entdecke die Farbpalette, die dir am besten steht.';

  @override
  String get featureProfileFamily => 'Familie';

  @override
  String get featureProfileFamilyDesc =>
      'Verwalte die Schränke der Familie getrennt und sicher.';

  @override
  String get featureProfilePermissions => 'Berechtigungen';

  @override
  String get featureProfilePremium => 'Premium';

  @override
  String get featureProfilePremiumDesc =>
      'Zusätzliches Kontingent für erweiterte KI und Analysen.';

  @override
  String get featureProfilePrivacy => 'Datenschutz & Daten';

  @override
  String get featureProfileSettings => 'Einstellungen';

  @override
  String get featureProfileSizes => 'Meine Größen';

  @override
  String get featureProfileSizesDesc =>
      'Speichere Maße und markenspezifische Größen.';

  @override
  String get featureProfileStatsAdvanced => 'Schrank-Gesundheitswert';

  @override
  String get featureProfileStatsAdvancedDesc =>
      'Miss Balance und Nutzungseffizienz deines Schranks.';

  @override
  String get featureProfileStatsBasic => 'Schrankanalyse';

  @override
  String get featureProfileStatsBasicDesc => 'Nutzung und Kosten';

  @override
  String get featureProfileStyleAdvanced => 'Erweitertes Stilprofil';

  @override
  String get featureProfileStyleAdvancedDesc =>
      'Genauere Vorschläge anhand von Figur, Farben und Stil.';

  @override
  String get featureProfileStyleBasic => 'Mein Stilprofil';

  @override
  String get featureProfileSupport => 'Hilfe';

  @override
  String get featureProfileSync => 'Cloud-Synchronisierung';

  @override
  String get featureProfileSyncDesc =>
      'Synchronisiere deinen Schrank sicher zwischen Geräten.';

  @override
  String get featureShopping => 'Einkaufsliste';

  @override
  String get featureShoppingDesc => 'Plane Bedarf und Wünsche.';

  @override
  String get featureShoppingAdd => 'Zur Liste hinzufügen';

  @override
  String get featureShoppingAnalyze => 'Vor dem Kauf prüfen';

  @override
  String get featureShoppingAnalyzeDesc =>
      'Sieh vor dem Kauf, wie viele Outfits ein Teil mit deinem Schrank ergibt.';

  @override
  String get featureShoppingItem => 'Listeneintrag';

  @override
  String get featureSpecialEvents => 'Besondere Anlässe';

  @override
  String get featureSpecialEventsDesc =>
      'Plane Outfits für Hochzeiten, Meetings und andere Anlässe.';

  @override
  String get featureStyleChat => 'Stilassistent';

  @override
  String get featureStyleChatDesc =>
      'Frag per Text oder Sprache und erhalte Antworten passend zu deinem Schrank.';

  @override
  String get featureStyleWorldDesc =>
      'Teile Outfits, lass dich inspirieren und style Looks mit deinem Schrank nach.';

  @override
  String get featureStyleWorldAdvice => 'Stilberatung';

  @override
  String get featureStyleWorldAdviceDesc =>
      'Hol dir moderiertes Feedback aus der Community.';

  @override
  String get featureStyleWorldAffiliate => 'Produktlinks';

  @override
  String get featureStyleWorldAffiliateDesc =>
      'Klar gekennzeichnete Links zu Produkten in Beiträgen.';

  @override
  String get featureStyleWorldBadges => 'Abzeichen';

  @override
  String get featureStyleWorldBadgesDesc =>
      'Verdiene Abzeichen für deine Beiträge.';

  @override
  String get featureStyleWorldBattles => 'Outfit-Duelle';

  @override
  String get featureStyleWorldBattlesDesc =>
      'Zwei Outfits treten an; die Community entscheidet.';

  @override
  String get featureStyleWorldBrands => 'Markenprofile';

  @override
  String get featureStyleWorldBrandsDesc => 'Entdecke Kollektionen von Marken.';

  @override
  String get featureStyleWorldBudget => 'Budget- & Stilanpassung';

  @override
  String get featureStyleWorldBudgetDesc =>
      'Passe einen Look an Budget und Stil an.';

  @override
  String get featureStyleWorldChallenges => 'Wettbewerbe';

  @override
  String get featureStyleWorldChallengesDesc =>
      'Nimm an thematischen Stil-Wettbewerben teil.';

  @override
  String get featureStyleWorldClubs => 'Stilclubs';

  @override
  String get featureStyleWorldClubsDesc =>
      'Communities mit gemeinsamen Interessen.';

  @override
  String get featureStyleWorldCollab => 'Gemeinsames Outfit';

  @override
  String get featureStyleWorldCollabDesc =>
      'Erstelle gemeinsam mit Freunden ein Outfit.';

  @override
  String get featureStyleWorldCollections => 'Sammlungen';

  @override
  String get featureStyleWorldCollectionsDesc =>
      'Speichere Lieblingsoutfits in Sammlungen.';

  @override
  String get featureStyleWorldCreator => 'Creator-Statistiken';

  @override
  String get featureStyleWorldCreatorDesc =>
      'Sieh Reichweite und Interaktion deiner Beiträge.';

  @override
  String get featureStyleWorldFollowing => 'Abonniert';

  @override
  String get featureStyleWorldFollowingDesc =>
      'Beiträge von Personen, denen du folgst.';

  @override
  String get featureStyleWorldLineage => 'Outfit-Stammbaum';

  @override
  String get featureStyleWorldLineageDesc =>
      'Verfolge, wie ein Outfit neu interpretiert wurde.';

  @override
  String get featureStyleWorldPost => 'Beitrag';

  @override
  String get featureStyleWorldPostDesc =>
      'Outfit-Details, Teile und Kommentare.';

  @override
  String get featureStyleWorldPrivacy => 'Soziale Privatsphäre';

  @override
  String get featureStyleWorldPrivacyDesc =>
      'Du entscheidest, wer dich sehen kann.';

  @override
  String get featureStyleWorldPublish => 'Veröffentlichen';

  @override
  String get featureStyleWorldPublishDesc =>
      'Teile dein Outfit sicher mit nur den gewählten Angaben.';

  @override
  String get featureStyleWorldRemix => 'Remix';

  @override
  String get featureStyleWorldRemixDesc =>
      'Interpretiere einen Beitrag mit deinem Schrank neu.';

  @override
  String get featureStyleWorldReport => 'Melden & blockieren';

  @override
  String get featureStyleWorldReportDesc =>
      'Melde unangemessene Inhalte und blockiere Personen.';

  @override
  String get featureStyleWorldSearch => 'Entdecken-Suche';

  @override
  String get featureStyleWorldSearchDesc =>
      'Suche Outfits nach Farbe, Stil und Budget.';

  @override
  String get featureStyleWorldTrends => 'Trends';

  @override
  String get featureStyleWorldTrendsDesc =>
      'Die angesagtesten Stile der Community.';

  @override
  String get featureStyleWorldTryOn => 'Beitrag anprobieren';

  @override
  String get featureStyleWorldTryOnDesc => 'Sieh einen Look virtuell an dir.';

  @override
  String get featureStyleWorldUser => 'Nutzerprofil';

  @override
  String get featureStyleWorldUserDesc =>
      'Beiträge, Sammlungen und Follower-Listen.';

  @override
  String get featureStyleWorldWardrobeMatch => 'Mit meinem Schrank entdecken';

  @override
  String get featureStyleWorldWardrobeMatchDesc =>
      'Sieh Beiträge, die du mit deinen Teilen nachstylen kannst.';

  @override
  String get featureTravel => 'Koffer packen';

  @override
  String get featureTravelDesc =>
      'Erstelle eine Packliste passend zur Reisedauer.';

  @override
  String get featureWardrobeAdd => 'Teil hinzufügen';

  @override
  String get featureWardrobeAddDesc => 'Schnell per Foto hinzufügen';

  @override
  String get featureWardrobeArchive => 'Archiv';

  @override
  String get featureWardrobeArchiveDesc =>
      'Verwalte nicht mehr genutzte Teile in einem eigenen Archiv.';

  @override
  String get featureWardrobeBatch => 'Mehrere hinzufügen';

  @override
  String get featureWardrobeCapsule => 'Kapselgarderobe';

  @override
  String get featureWardrobeCapsuleDesc =>
      'Stelle eine kleine Auswahl für viele Outfits zusammen.';

  @override
  String get featureWardrobeCareAdvanced => 'Erweiterte Pflege';

  @override
  String get featureWardrobeCareAdvancedDesc =>
      'Waschhinweise und Pflegeerinnerungen.';

  @override
  String get featureWardrobeCareBasic => 'Pflege & Wäsche';

  @override
  String get featureWardrobeChallenges => 'Schrank-Challenges';

  @override
  String get featureWardrobeChallengesDesc =>
      'Spaßige Challenges, um vergessene Teile zu tragen.';

  @override
  String get featureWardrobeFilter => 'Filter';

  @override
  String get featureWardrobeImport => 'Importieren';

  @override
  String get featureWardrobeImportDesc =>
      'Übernimm deinen Schrank aus anderen Quellen.';

  @override
  String get featureWardrobeItem => 'Teildetails';

  @override
  String get featureWardrobeItemEdit => 'Teil bearbeiten';

  @override
  String get featureWardrobeLocations => 'Schrankorte';

  @override
  String get featureWardrobeLocationsDesc =>
      'Verwalte mehrere Schränke und Orte getrennt.';

  @override
  String get featureWardrobeOptimize => 'Schrankoptimierung';

  @override
  String get featureWardrobeOptimizeDesc =>
      'Entdecke selten getragene und fehlende Teile.';

  @override
  String get featureWelcomeAuth => 'Willkommen';

  @override
  String get featureWelcomeLanguage => 'Sprache';

  @override
  String get homeDayNone => 'Kein Plan';

  @override
  String get homeGreeting => 'Was ziehe ich heute an?';

  @override
  String get homeGuideBody =>
      'Dein Schrank ist noch leer. Starte in drei Schritten:';

  @override
  String get homeGuideStep1 => 'Erstes Teil hinzufügen';

  @override
  String get homeGuideStep1Desc =>
      'Foto aufnehmen oder aus der Galerie wählen.';

  @override
  String get homeGuideStep2 => 'Mehrere auf einmal';

  @override
  String get homeGuideStep2Desc => 'Mehrere Fotos auf einmal verarbeiten.';

  @override
  String get homeGuideStep3 => 'Erstes Outfit erstellen';

  @override
  String get homeGuideStep3Desc => 'Teile kombinieren und im Kalender planen.';

  @override
  String get homeGuideTitle => 'Erste Schritte';

  @override
  String get homeOutfitUnnamed => 'Unbenanntes Outfit';

  @override
  String get homePlanToday => 'Heute planen';

  @override
  String get homePlanned => 'Geplant';

  @override
  String get homeQuickAdd => 'Schnell hinzufügen';

  @override
  String get homeTodayNone => 'Für heute ist kein Outfit geplant.';

  @override
  String get homeTodayOutfit => 'Outfit des Tages';

  @override
  String get homeTools => 'Werkzeuge';

  @override
  String homeUnread(Object count) {
    return '$count ungelesene Benachrichtigungen';
  }

  @override
  String get homeWeek => 'Diese Woche';

  @override
  String homeWeekSummary(Object planned, Object worn) {
    return '$planned Tage geplant, $worn getragen';
  }

  @override
  String get homeWorn => 'Getragen';

  @override
  String get notifClear => 'Alle löschen';

  @override
  String get notifClearConfirm =>
      'Alle Benachrichtigungen werden von diesem Gerät entfernt.';

  @override
  String get notifEmptyBody =>
      'Planerinnerungen und App-Hinweise erscheinen hier. Ohne deine Erlaubnis wird nichts gesendet.';

  @override
  String get notifEmptyTitle => 'Keine Benachrichtigungen';

  @override
  String get notifMarkAllRead => 'Alle als gelesen markieren';

  @override
  String get notifMenu => 'Benachrichtigungsoptionen';

  @override
  String get notifReminderSettings => 'Erinnerungseinstellungen';

  @override
  String get occasionDaily => 'Alltag';

  @override
  String get occasionHome => 'Zuhause';

  @override
  String get occasionSpecial => 'Besonderer Anlass';

  @override
  String get occasionSport => 'Sport';

  @override
  String get occasionWork => 'Arbeit';

  @override
  String get onbAuthGuest => 'Als Gast fortfahren';

  @override
  String get onbAuthGuestNote =>
      'Im Gastmodus wird dein Schrank nur auf diesem Gerät gespeichert. Mit einem späteren Konto kannst du ihn sicher übertragen.';

  @override
  String get onbAuthSubtitle =>
      'Die Mitgliedschaft ist kostenlos. Du kannst die App auch ohne Konto nutzen.';

  @override
  String get onbAuthTitle => 'Willkommen!';

  @override
  String get onbGenderFemale => 'Frau';

  @override
  String get onbGenderMale => 'Mann';

  @override
  String get onbGenderNeutral => 'Neutral';

  @override
  String get onbGenderNone => 'Keine Angabe';

  @override
  String get onbLanguageSubtitle =>
      'Du kannst sie später in den Einstellungen ändern.';

  @override
  String get onbLanguageTitle => 'Wähle deine Sprache';

  @override
  String get onbPage1Body =>
      'Füge Kleidung per Foto hinzu und ordne sie nach Kategorie, Farbe und Zustand.';

  @override
  String get onbPage1Title => 'Dein Schrank in der Tasche';

  @override
  String get onbPage2Body =>
      'Kombiniere selbst oder erhalte Vorschläge nach nachvollziehbaren Regeln.';

  @override
  String get onbPage2Title => 'Stelle Outfits zusammen';

  @override
  String get onbPage3Body =>
      'Plane Outfits im Kalender, bestätige das Tragen und sieh deine echte Nutzung.';

  @override
  String get onbPage3Title => 'Plane deine Woche';

  @override
  String onbPageOf(Object n, Object total) {
    return 'Seite $n von $total';
  }

  @override
  String get onbStart => 'Los geht\'s';

  @override
  String get onbStyleGender => 'Geschlecht (optional)';

  @override
  String get onbStyleGenderNote =>
      'Schlägt nur eine Standarddarstellung vor. Keine Kategorie wird ausgeblendet; du kannst sie jederzeit ändern.';

  @override
  String get onbStyleIntro =>
      'Alles ist optional und wird nur auf diesem Gerät gespeichert. Es dient dazu, Vorschläge und Darstellung anzupassen.';

  @override
  String get outfitAddAccessory => 'Accessoire hinzufügen';

  @override
  String get outfitChoose => 'Teil wählen';

  @override
  String get outfitCopy => 'Kopieren';

  @override
  String get outfitDeleteMessage =>
      'Deine Teile bleiben im Schrank. Vergangene Pläne bleiben erhalten.';

  @override
  String get outfitDeleteTitle => 'Outfit löschen?';

  @override
  String get outfitHistory => 'Tragehistorie';

  @override
  String get outfitHistoryEmpty => 'Dieses Outfit wurde noch nicht getragen.';

  @override
  String get outfitModeOnePiece => 'Einteiler';

  @override
  String get outfitModeSeparates => 'Oberteil + Unterteil';

  @override
  String get outfitMore => 'Weitere Aktionen';

  @override
  String get outfitMoveDown => 'Nach unten';

  @override
  String get outfitMoveUp => 'Nach oben';

  @override
  String get outfitName => 'Outfit-Name';

  @override
  String get outfitNameHint => 'z. B. Büro-Montag';

  @override
  String get outfitNoAccessories => 'Keine Accessoires (optional).';

  @override
  String get outfitNotFound => 'Outfit nicht gefunden';

  @override
  String get outfitNote => 'Notiz';

  @override
  String get outfitPickGarment => 'Teil wählen';

  @override
  String get outfitPickerEmpty => 'Keine Teile für diesen Platz';

  @override
  String get outfitPickerEmptyHint =>
      'Füge Teile hinzu oder zeige alle Kategorien.';

  @override
  String get outfitPickerShowAll => 'Alle Kategorien anzeigen';

  @override
  String get outfitPieces => 'Teile';

  @override
  String outfitPiecesCount(Object count) {
    return '$count Teile';
  }

  @override
  String get outfitPlanToCalendar => 'Im Kalender planen';

  @override
  String get outfitRemovedFromCloset => 'Aus dem Schrank entfernt';

  @override
  String get outfitSaved => 'Outfit gespeichert';

  @override
  String get outfitUnnamedGarment => 'Unbenanntes Teil';

  @override
  String get outfitUntitled => 'Unbenanntes Outfit';

  @override
  String get outfitValidationDuplicate =>
      'Dasselbe Teil kann nicht zweimal verwendet werden.';

  @override
  String get outfitValidationNeedBase =>
      'Wähle Ober- und Unterteil oder einen Einteiler (Kleid, Overall, Anzug).';

  @override
  String get outfitValidationNeedBottom =>
      'Oberteil gewählt; bitte auch ein Unterteil wählen.';

  @override
  String get outfitValidationNeedTop =>
      'Unterteil gewählt; bitte auch ein Oberteil wählen.';

  @override
  String outfitWarningNotClean(Object items) {
    return 'Diese Teile sind gerade nicht tragbereit: $items. Speichern ist trotzdem möglich.';
  }

  @override
  String get outfitWornToday => 'Heute getragen';

  @override
  String get outfitWornTodayDone => 'Als heute getragen gespeichert';

  @override
  String get outfitWornTodayUndo => 'Heute getragen · rückgängig';

  @override
  String get outfitsEmptyMessage =>
      'Erstelle dein erstes Outfit aus deinem Schrank oder hol dir einen Vorschlag.';

  @override
  String get outfitsEmptyTitle => 'Noch keine Outfits';

  @override
  String get outfitsEmptyFavTitle => 'Keine Lieblingsoutfits';

  @override
  String get outfitsModes => 'Outfit-Modi';

  @override
  String get outfitsMoreModes => 'Weitere Outfit-Tools';

  @override
  String get outfitsSaved => 'Gespeicherte Outfits';

  @override
  String get patternChecked => 'Kariert';

  @override
  String get patternDotted => 'Gepunktet';

  @override
  String get patternFloral => 'Geblümt';

  @override
  String get patternOther => 'Andere';

  @override
  String get patternPrinted => 'Bedruckt';

  @override
  String get patternSolid => 'Uni';

  @override
  String get patternStriped => 'Gestreift';

  @override
  String get permCamera => 'Kamera';

  @override
  String get permCameraBody =>
      'Nur angefragt, wenn du ein Kleidungsfoto aufnehmen möchtest.';

  @override
  String get permGranted => 'Erlaubt';

  @override
  String get permIntro =>
      'Berechtigungen werden nur bei Nutzung der Funktion angefragt und sind jederzeit in den Systemeinstellungen änderbar.';

  @override
  String get permLocation => 'Standort';

  @override
  String get permLocationBody =>
      'In dieser Version wird kein Standort verwendet.';

  @override
  String get permNotGranted => 'Nicht erlaubt';

  @override
  String get permNotifications => 'Benachrichtigungen';

  @override
  String get permNotificationsBody =>
      'Nur beim Einschalten von Planerinnerungen angefragt.';

  @override
  String get permPhotos => 'Fotoauswahl';

  @override
  String get permPhotosBody =>
      'Die System-Fotoauswahl wird genutzt; kein Vollzugriff auf die Galerie. Nur ausgewählte Fotos werden kopiert.';

  @override
  String get privacyAccountBody =>
      'Mit einem Konto werden nur Identitätsdaten (E-Mail, Bestätigungsstatus) im Authentifizierungsdienst (Firebase Authentication) gespeichert. Im Gastmodus wird nichts an einen Server gesendet.';

  @override
  String get privacyAccountTitle => 'Kontodaten';

  @override
  String get privacyAiBody =>
      'Fotos und Schrankinhalt werden an keinen KI-Dienst oder Analyse-Tool gesendet. Farb- und Kategorievorschläge laufen auf dem Gerät. Cloud- und KI-Funktionen erfordern später jeweils eine eigene Zustimmung.';

  @override
  String get privacyAiTitle => 'KI und Analyse';

  @override
  String get privacyDeleteLocal => 'Lokale Daten löschen';

  @override
  String get privacyDeleteLocalBody =>
      'Alle Teile, Fotos, Outfits, Pläne und Listen des aktiven Profils auf diesem Gerät werden gelöscht. Dein Konto bleibt bestehen.';

  @override
  String get privacyDeleteLocalConfirm =>
      'Dies kann nicht rückgängig gemacht werden. Exportiere ggf. vorher deine Daten.';

  @override
  String get privacyDeleteLocalDone => 'Lokale Daten gelöscht.';

  @override
  String get privacyExport => 'Meine Daten exportieren';

  @override
  String get privacyExportBody =>
      'Alle Einträge werden als lesbare JSON-Datei erstellt und das Teilen-Menü öffnet sich.';

  @override
  String get privacyExportFailed => 'Der Export konnte nicht erstellt werden.';

  @override
  String get privacyExportPhotos => 'Fotos einschließen';

  @override
  String get privacyExportReady => 'Exportdatei ist bereit.';

  @override
  String get privacyExportSubject => 'Datenexport';

  @override
  String get privacyFullPolicy => 'Vollständige Datenschutzerklärung';

  @override
  String get privacyPhotosBody =>
      'Fotos liegen im privaten App-Ordner; Standortdaten (EXIF) werden beim Speichern entfernt. Kein allgemeiner Galeriezugriff; nur ausgewählte Fotos werden genutzt.';

  @override
  String get privacyPhotosTitle => 'Fotos';

  @override
  String get privacyRightsBody =>
      'Du kannst Daten exportieren, lokale Daten löschen und dein Konto dauerhaft löschen.';

  @override
  String get privacyRightsTitle => 'Du hast die Kontrolle';

  @override
  String get privacyWhereBody =>
      'In dieser Version werden Schrank, Outfits, Pläne, Einkaufsliste und Stilvorlieben nur auf diesem Gerät gespeichert. Es gibt noch keine Cloud-Synchronisierung.';

  @override
  String get privacyWhereTitle => 'Wo sind deine Daten?';

  @override
  String get profileFavoriteColors => 'Lieblingsfarben';

  @override
  String get profileGuest => 'Gast';

  @override
  String get profileGuestNote => 'Deine Daten sind nur auf diesem Gerät.';

  @override
  String get profileNotVerified => 'E-Mail nicht bestätigt';

  @override
  String get profileSectionAccount => 'Konto';

  @override
  String get profileSectionAnalysis => 'Analyse';

  @override
  String get profileSectionFamily => 'Familie';

  @override
  String get profileSectionPremium => 'Premium';

  @override
  String get profileSectionPrivacy => 'Datenschutz & Berechtigungen';

  @override
  String get profileSectionSettings => 'Einstellungen';

  @override
  String get profileSectionStyle => 'Stil';

  @override
  String get profileSectionSupport => 'Hilfe';

  @override
  String get profileSignedIn => 'Angemeldet';

  @override
  String get profileSizeBottom => 'Hosengröße';

  @override
  String get profileSizeBottomHelp =>
      'Für alles unterhalb der Taille: Hosen, Jeans, Röcke und Shorts. Bei Jeans Weite/Länge (30/32).';

  @override
  String get profileSizeBottomHint => 'z. B. M, 38 oder 30/32';

  @override
  String get profileSizeShoe => 'Schuhgröße';

  @override
  String get profileSizeShoeHelp =>
      'Deine Größe für Schuhe, Stiefel und Sneaker.';

  @override
  String get profileSizeShoeHint => 'z. B. 38 oder 42,5';

  @override
  String get profileSizeTop => 'Oberteilgröße';

  @override
  String get profileSizeTopHelp =>
      'Für alles oberhalb der Taille: T-Shirts, Hemden, Blusen, Pullover, Jacken und Mäntel.';

  @override
  String get profileSizeTopHint => 'z. B. M oder 38';

  @override
  String get profileSizes => 'Größen';

  @override
  String get profileStyleTags => 'Mein Stil';

  @override
  String get profileTagBohemian => 'Boho';

  @override
  String get profileTagBusiness => 'Business';

  @override
  String get profileTagCasual => 'Lässig';

  @override
  String get profileTagClassic => 'Klassisch';

  @override
  String get profileTagElegant => 'Elegant';

  @override
  String get profileTagMinimal => 'Minimalistisch';

  @override
  String get profileTagRomantic => 'Romantisch';

  @override
  String get profileTagSporty => 'Sportlich';

  @override
  String get profileTagStreetwear => 'Streetwear';

  @override
  String get profileTagVintage => 'Vintage';

  @override
  String get ruleAccessoryAdded =>
      'Ein farblich passendes Accessoire wurde ergänzt.';

  @override
  String get ruleAlreadySaved => 'Bereits gespeichert';

  @override
  String get ruleAnchor => 'Enthält dein festes Teil.';

  @override
  String get ruleClean => 'Alle Teile sind sauber und tragbereit.';

  @override
  String get ruleColorAllNeutral =>
      'Rein neutrale Farben passen immer zusammen.';

  @override
  String get ruleColorAnalogous => 'Benachbarte (analoge) Farben im Farbkreis.';

  @override
  String get ruleColorClash => 'Diese zwei Akzentfarben beißen sich.';

  @override
  String get ruleColorComplementary =>
      'Gegenüberliegende (Komplementär-)Farben.';

  @override
  String get ruleColorMonochromeWithNeutrals =>
      'Eine Farbfamilie, ausgeglichen mit Neutraltönen.';

  @override
  String get ruleColorTooMany => 'Mehr als zwei Akzentfarben.';

  @override
  String get ruleFresh => 'Diese Teile hast du noch nie getragen.';

  @override
  String ruleMissingAnchorNotClean(Object status) {
    return 'Dein festes Teil ist nicht tragbereit ($status).';
  }

  @override
  String get ruleMissingAnchorUnavailable =>
      'Dein festes Teil ist nicht mehr im Schrank.';

  @override
  String get ruleMissingBase =>
      'Benötigt wird ein sauberes Ober- + Unterteil oder ein Einteiler.';

  @override
  String get ruleMissingColor =>
      'Passende Teile gibt es, aber die Farben ergeben kein stimmiges Outfit.';

  @override
  String ruleMissingDirty(Object slot) {
    return 'Alle Teile sind schmutzig, in der Wäsche oder in Reparatur: $slot.';
  }

  @override
  String ruleMissingNone(Object slot) {
    return 'Keine Teile im Schrank: $slot.';
  }

  @override
  String ruleMissingOccasion(Object slot) {
    return 'Keine Teile für den gewählten Anlass: $slot.';
  }

  @override
  String get ruleMissingRepeat =>
      'Alle möglichen Outfits wurden in den letzten 7 Tagen getragen.';

  @override
  String ruleMissingSeason(Object season, Object slot) {
    return 'Keine Teile für $season: $slot.';
  }

  @override
  String ruleOccasion(Object occasion) {
    return 'Passt zum gewählten Anlass: $occasion.';
  }

  @override
  String ruleOuterColdSeason(Object season) {
    return 'Oberbekleidung für $season hinzugefügt.';
  }

  @override
  String ruleSeason(Object season) {
    return 'Teile passend für $season.';
  }

  @override
  String get seasonAutumn => 'Herbst';

  @override
  String get seasonSpring => 'Frühling';

  @override
  String get seasonSummer => 'Sommer';

  @override
  String get seasonWinter => 'Winter';

  @override
  String get settingsCurrency => 'Währung';

  @override
  String get settingsCurrencyDefault => 'Standardwährung';

  @override
  String get settingsDensity => 'Dichte';

  @override
  String get settingsDensityDetailed => 'Detailliert';

  @override
  String get settingsDensityDetailedDesc =>
      'Bildreich, beschreibende Karten und Unterkategorien.';

  @override
  String get settingsDensitySimple => 'Einfach';

  @override
  String get settingsDensitySimpleDesc =>
      'Schnelle Aktionen und kurze Übersichten.';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLook => 'Darstellungsprofil';

  @override
  String get settingsLookFeminine => 'Elegant (Puder & Champagner)';

  @override
  String get settingsLookMasculine => 'Klar (Marine & Anthrazit)';

  @override
  String get settingsLookNeutral => 'Neutral';

  @override
  String get settingsLookNote =>
      'Die Darstellung ändert nur Farben und Dichte. Alle Kategorien und Funktionen bleiben gleich.';

  @override
  String get settingsPreview => 'Vorschau';

  @override
  String get settingsReducedMotion => 'Bewegung reduzieren';

  @override
  String get settingsReducedMotionDesc => 'Schaltet Übergangsanimationen aus.';

  @override
  String get settingsReminderDenied =>
      'Keine Benachrichtigungsberechtigung; Erinnerungen bleiben aus. Du kannst sie in den Systemeinstellungen erlauben.';

  @override
  String get settingsReminderDesc =>
      'Lokale Benachrichtigung an geplanten Tagen. Beim Einschalten wird die Berechtigung angefragt.';

  @override
  String get settingsReminderEnable => 'Planerinnerungen';

  @override
  String get settingsReminderTime => 'Standardzeit';

  @override
  String get settingsReminders => 'Erinnerungen';

  @override
  String get settingsTheme => 'Design';

  @override
  String get settingsThemeDark => 'Dunkel';

  @override
  String get settingsThemeLight => 'Hell';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get shopActions => 'Aktionen';

  @override
  String shopBought(Object count) {
    return 'Gekauft ($count)';
  }

  @override
  String get shopBudget => 'Einkaufsbudget';

  @override
  String get shopBudgetEmpty => 'Nichts mehr zu kaufen auf der Liste.';

  @override
  String get shopBudgetNoPrices =>
      'Für offene Einträge sind keine Preise angegeben; keine Summe möglich.';

  @override
  String shopBudgetUnknown(Object count) {
    return '$count Einträge ohne Preis sind nicht enthalten.';
  }

  @override
  String get shopCategory => 'Kategorie';

  @override
  String get shopCurrency => 'Währung';

  @override
  String get shopEmptyBody =>
      'Füge Bedarf und Wünsche hinzu, um bewusster einzukaufen.';

  @override
  String get shopEmptyTitle => 'Deine Liste ist leer';

  @override
  String get shopEstPrice => 'Geschätzter Preis';

  @override
  String get shopKindNeed => 'Bedarf';

  @override
  String get shopKindWant => 'Wunsch';

  @override
  String get shopMarkBought => 'Als gekauft markieren';

  @override
  String get shopName => 'Was kaufen?';

  @override
  String get shopNotFound => 'Dieser Eintrag wurde nicht gefunden.';

  @override
  String get shopNote => 'Notiz';

  @override
  String get shopPriceInvalid =>
      'Gib einen gültigen Betrag ein (z. B. 1299,90).';

  @override
  String get shopPriceUnknown => 'Preis unbekannt';

  @override
  String get shopPriority => 'Priorität';

  @override
  String get shopPriority1 => 'Hoch';

  @override
  String get shopPriority2 => 'Mittel';

  @override
  String get shopPriority3 => 'Niedrig';

  @override
  String shopToBuy(Object count) {
    return 'Zu kaufen ($count)';
  }

  @override
  String get shopToCloset => 'In den Schrank übernehmen';

  @override
  String get shopTransferred => 'Im Schrank';

  @override
  String get slotAccessory => 'Accessoire';

  @override
  String get slotBottom => 'Unterteil';

  @override
  String get slotOnePiece => 'Einteiler';

  @override
  String get slotOuter => 'Oberbekleidung';

  @override
  String get slotShoes => 'Schuhe';

  @override
  String get slotTop => 'Oberteil';

  @override
  String get stateErrorMessage =>
      'Der Vorgang konnte nicht abgeschlossen werden. Bitte erneut versuchen.';

  @override
  String get stateErrorTitle => 'Etwas ist schiefgelaufen';

  @override
  String get stateNotFoundMessage => 'Die gesuchte Seite existiert nicht.';

  @override
  String get stateNotFoundTitle => 'Seite nicht gefunden';

  @override
  String get stateOfflineMessage =>
      'Schrank und Outfits funktionieren offline weiter. Kontoaktionen benötigen eine Verbindung.';

  @override
  String get stateOfflineTitle => 'Keine Internetverbindung';

  @override
  String get statePermissionAllow => 'Erlauben';

  @override
  String get statePermissionTitle => 'Berechtigung erforderlich';

  @override
  String get stateUnavailableMessage =>
      'In diesem Bereich gibt es ein technisches Problem. Deine Daten sind sicher; bitte später erneut versuchen.';

  @override
  String get stateUnavailableTitle => 'Vorübergehend nicht verfügbar';

  @override
  String get statsAvgCpw => 'Durchschnitt';

  @override
  String get statsByCategory => 'Nach Kategorie';

  @override
  String get statsByStatus => 'Zustand';

  @override
  String get statsCost => 'Bekannte Kaufkosten';

  @override
  String get statsCostPerWear => 'Kosten pro Tragen';

  @override
  String get statsCpwNote =>
      'Nur Teile mit bekanntem Preis, die mindestens einmal getragen wurden.';

  @override
  String get statsEmptyBody =>
      'Sobald du Teile hinzufügst und Getragenes bestätigst, erscheinen hier echte Statistiken.';

  @override
  String get statsEmptyTitle => 'Noch keine Daten';

  @override
  String get statsKnownCost => 'Gesamt';

  @override
  String get statsLeastWorn => 'Am seltensten getragen';

  @override
  String get statsMostWorn => 'Am häufigsten getragen';

  @override
  String get statsNeverWorn => 'Nie getragen';

  @override
  String statsPricedItems(Object count, Object total) {
    return 'Preis bekannt für $count von $total Teilen.';
  }

  @override
  String get statsStyle => 'Mein Stilprofil';

  @override
  String get statsStyleEmpty => 'Du hast noch keine Stilvorlieben angegeben.';

  @override
  String get statsTotal => 'Teile gesamt';

  @override
  String get statsTotalWears => 'Erfasstes Tragen';

  @override
  String get statsUsage => 'Nutzung';

  @override
  String statsWears(Object count) {
    return '$count-mal';
  }

  @override
  String get statusClean => 'Sauber';

  @override
  String get statusDirty => 'Schmutzig';

  @override
  String get statusLaundry => 'In der Wäsche';

  @override
  String get statusRepair => 'In Reparatur';

  @override
  String get suggestAdvancedModes => 'Erweiterte Modi';

  @override
  String get suggestAnchorClear => 'Festes Teil entfernen';

  @override
  String get suggestAnchorPick => 'Festes Teil wählen';

  @override
  String suggestAnchorWith(Object name) {
    return 'Fest: $name';
  }

  @override
  String suggestCandidate(Object n) {
    return 'Vorschlag $n';
  }

  @override
  String suggestDefaultName(Object date) {
    return 'Vorschlag · $date';
  }

  @override
  String get suggestDisclaimer =>
      'Vorschläge sind keine verbindliche Stilberatung; die Entscheidung liegt bei dir.';

  @override
  String get suggestEmptyMessage =>
      'Füge mindestens Ober-, Unterteil (oder Einteiler) und Schuhe hinzu.';

  @override
  String get suggestEmptyTitle => 'Dein Schrank ist leer';

  @override
  String get suggestInsufficientTitle =>
      'Derzeit lässt sich kein gültiges Outfit bilden';

  @override
  String get suggestIntro =>
      'Vorschläge entstehen nur auf diesem Gerät aus sauberen Teilen nach nachvollziehbaren Regeln. Speichern erfordert deine Bestätigung.';

  @override
  String get suggestOccasion => 'Anlass';

  @override
  String get suggestOccasionAny => 'Egal';

  @override
  String get suggestPlan => 'Für dieses Datum planen';

  @override
  String get suggestResults => 'Vorschläge';

  @override
  String get suggestSave => 'Als Outfit speichern';

  @override
  String get suggestSeason => 'Jahreszeit';

  @override
  String get suggestView => 'Ansehen';

  @override
  String get suggestWhy => 'Warum dieses Outfit?';

  @override
  String get supportFaq => 'Häufige Fragen';

  @override
  String get supportFaqA1 =>
      'In dieser Version werden Schrank und Fotos nur auf dem Gerät gespeichert. Mit Konto werden nur Identitätsdaten auf dem Server gehalten.';

  @override
  String get supportFaqA2 =>
      'Cloud-Synchronisierung kommt in einem künftigen Update. Bis dahin kannst du im Datenschutz-Bereich exportieren.';

  @override
  String get supportFaqA3 =>
      'Auf dem Gerät mit nachvollziehbaren Regeln zu Saison, Farbharmonie, Kategorie und Sauberkeit. Keine Zufallswerte.';

  @override
  String get supportFaqA4 => 'Nein. Die App ist kostenlos und werbefrei.';

  @override
  String get supportFaqQ1 => 'Wo werden meine Daten gespeichert?';

  @override
  String get supportFaqQ2 => 'Wird mein Schrank beim Handywechsel übertragen?';

  @override
  String get supportFaqQ3 => 'Wie entstehen Outfit-Vorschläge?';

  @override
  String get supportFaqQ4 => 'Ist die App kostenpflichtig?';

  @override
  String get supportIntro =>
      'Schreib uns bei Fragen, Vorschlägen oder Problemen eine E-Mail.';

  @override
  String get supportNoMailApp => 'Keine E-Mail-App gefunden.';

  @override
  String supportVersion(Object v) {
    return 'Version: $v';
  }

  @override
  String get swAffiliateDisclosure =>
      'Dieser Beitrag enthält Produktlinks; die Person kann eine Provision erhalten.';

  @override
  String get swBrandPlaceholderBody =>
      'Hier erscheinen verifizierte Markenprofile.';

  @override
  String get swBrandPlaceholderTitle => 'Markenbereich';

  @override
  String get swBrandUnknown => 'Marke nicht angegeben';

  @override
  String get swComment => 'Kommentieren';

  @override
  String get swFieldBrand => 'Marke';

  @override
  String get swFieldPhoto => 'Foto';

  @override
  String get swFieldPrice => 'Preis';

  @override
  String get swFieldSize => 'Größe';

  @override
  String get swFollow => 'Folgen';

  @override
  String get swItems => 'Teile';

  @override
  String get swLike => 'Gefällt mir';

  @override
  String get swPriceUnknown => 'Preis nicht angegeben';

  @override
  String get swPublishButton => 'Veröffentlichen';

  @override
  String get swPublishCopyNotice =>
      'Öffentliche Beiträge können von anderen kopiert werden. Schrank, Größen und Familiendaten bleiben standardmäßig privat; geteilt wird nur eine Kopie der gewählten Felder.';

  @override
  String get swPublishFields => 'Zu teilende Angaben';

  @override
  String get swPublishTitle => 'Teile dein Outfit';

  @override
  String get swRecreateCta => 'Mit meinem Schrank erstellen';

  @override
  String get swReport => 'Melden';

  @override
  String get swSave => 'Speichern';

  @override
  String get swShare => 'Teilen';

  @override
  String get swSizeUnknown => 'Größe nicht angegeben';

  @override
  String get swTabExplore => 'Entdecken';

  @override
  String get swTotalPrice => 'Gesamtpreis';

  @override
  String get tabHome => 'Start';

  @override
  String get tabOutfits => 'Outfits';

  @override
  String get tabProfile => 'Profil';

  @override
  String get tabStyleWorld => 'Stilwelt';

  @override
  String get tabWardrobe => 'Mein Schrank';

  @override
  String get wardrobeAddBatchHint => 'Mehrere Fotos auf einmal hinzufügen';

  @override
  String get wardrobeAddCamera => 'Foto aufnehmen';

  @override
  String get wardrobeAddChooseSource => 'Wie möchtest du es hinzufügen?';

  @override
  String get wardrobeAddGallery => 'Aus Galerie wählen';

  @override
  String get wardrobeAddNoPhoto => 'Ohne Foto speichern';

  @override
  String get wardrobeAddNoPhotoHint => 'Du kannst später ein Foto hinzufügen';

  @override
  String get wardrobeAddNoPhotoSelected =>
      'Eintrag ohne Foto: Es wird ein Kategoriesymbol angezeigt.';

  @override
  String get wardrobeAddPrivacyNote =>
      'Fotos werden auf deinem Gerät verarbeitet und gespeichert; Standortdaten werden entfernt, nichts wird hochgeladen.';

  @override
  String get wardrobeArchive => 'Archivieren';

  @override
  String get wardrobeArchived => 'Archiviert';

  @override
  String get wardrobeArchivedNote =>
      'Dieses Teil ist archiviert und erscheint nicht in Liste und Vorschlägen.';

  @override
  String get wardrobeBatchCancelAll => 'Alle verbleibenden abbrechen';

  @override
  String get wardrobeBatchCancelAllMessage =>
      'Alle nicht gespeicherten Fotos werden aus der Warteschlange entfernt. Gespeicherte bleiben im Schrank.';

  @override
  String get wardrobeBatchClearFinished => 'Erledigte aus Liste entfernen';

  @override
  String get wardrobeBatchEmpty => 'Keine Fotos in der Warteschlange';

  @override
  String get wardrobeBatchIntro =>
      'Wähle mehrere Fotos. Jedes wird ein eigenes Teil; vor dem Speichern kannst du jedes prüfen, bearbeiten oder überspringen.';

  @override
  String wardrobeBatchNeedsCategory(Object count) {
    return '$count Teile brauchen eine Kategorie.';
  }

  @override
  String get wardrobeBatchNoCategory => 'Keine Kategorie gewählt';

  @override
  String get wardrobeBatchPick => 'Fotos auswählen';

  @override
  String wardrobeBatchProgress(Object done, Object total) {
    return '$done / $total Fotos verarbeitet';
  }

  @override
  String wardrobeBatchSaveReady(Object count) {
    return 'Fertige speichern ($count)';
  }

  @override
  String wardrobeBatchSaved(Object count, Object failed) {
    return '$count Teile gespeichert, $failed fehlgeschlagen.';
  }

  @override
  String get wardrobeBatchStatusDuplicate => 'Bereits im Schrank; übersprungen';

  @override
  String get wardrobeBatchStatusFailed => 'Konnte nicht verarbeitet werden';

  @override
  String get wardrobeBatchStatusNeedsCategory => 'Kategorie wählen';

  @override
  String get wardrobeBatchStatusPending => 'Wird verarbeitet…';

  @override
  String get wardrobeBatchStatusReady => 'Bereit zum Speichern';

  @override
  String get wardrobeBatchStatusSaved => 'Gespeichert';

  @override
  String get wardrobeBatchStatusSkipped => 'Übersprungen';

  @override
  String get wardrobeBgFailed =>
      'Der Hintergrund konnte nicht entfernt werden; das Originalfoto bleibt.';

  @override
  String get wardrobeBgHint =>
      'Erfolgt auf deinem Gerät; bei Nichtgefallen wieder ausschalten.';

  @override
  String get wardrobeBgRemove => 'Hintergrund entfernen';

  @override
  String get wardrobeBgUnavailable => 'Auf diesem Gerät nicht verfügbar.';

  @override
  String get wardrobeBgWorking => 'Hintergrund wird entfernt';

  @override
  String get wardrobeCareAllClean => 'Alle sauber';

  @override
  String get wardrobeCareAllToLaundry => 'Alle in die Wäsche';

  @override
  String wardrobeCareBulkDone(Object count) {
    return '$count Teile aktualisiert.';
  }

  @override
  String get wardrobeCareGroupEmpty => 'Keine Teile in dieser Gruppe.';

  @override
  String get wardrobeCareIntro =>
      'Verfolge hier schmutzige, gewaschene und reparaturbedürftige Teile. Nur saubere Teile kommen in Vorschläge.';

  @override
  String get wardrobeCareNoEvents => 'Noch keine Pflegeaktivitäten.';

  @override
  String get wardrobeCareRecent => 'Letzte Pflegeaktivitäten';

  @override
  String get wardrobeCategoryAll => 'Alle';

  @override
  String get wardrobeCategoryName => 'Kategoriename';

  @override
  String get wardrobeCategoryNew => 'Neue Kategorie';

  @override
  String get wardrobeCategorySlot => 'Platz im Outfit';

  @override
  String get wardrobeCategoryUnknown => 'Ohne Kategorie';

  @override
  String wardrobeCount(Object count) {
    return '$count Teile';
  }

  @override
  String get wardrobeDefaultName => 'Mein Hauptschrank';

  @override
  String get wardrobeDeleteMessage =>
      'Das Teil und sein Foto werden von diesem Gerät gelöscht.';

  @override
  String wardrobeDeleteMessageUsed(Object count) {
    return 'Dieses Teil wird in $count Outfits verwendet. Der Verlauf bleibt erhalten; dort erscheint es als „gelöscht“.';
  }

  @override
  String get wardrobeDeleteTitle => 'Dieses Teil löschen?';

  @override
  String get wardrobeDeletedItem => 'Gelöschtes Teil';

  @override
  String get wardrobeDetailChangeStatus => 'Status ändern';

  @override
  String get wardrobeDetailCreateOutfit => 'Outfit mit diesem Teil erstellen';

  @override
  String get wardrobeDetailInfo => 'Informationen';

  @override
  String get wardrobeDetailNeverWorn => 'Noch nicht als getragen erfasst.';

  @override
  String get wardrobeDetailSuggest => 'Outfits zu diesem Teil vorschlagen';

  @override
  String get wardrobeDetailWearCount => 'Getragen';

  @override
  String get wardrobeDetailWearHistory => 'Trageverlauf';

  @override
  String get wardrobeEmptyMessage =>
      'Dein Schrank ist leer. Deine Kleidung wird nur auf diesem Gerät gespeichert.';

  @override
  String get wardrobeEmptyStep1 =>
      'Fotografiere ein Teil oder wähle ein Foto aus der Galerie.';

  @override
  String get wardrobeEmptyStep2 =>
      'Wähle die Kategorie; ergänze Farbe, Saison usw. nach Wunsch.';

  @override
  String get wardrobeEmptyStep3 =>
      'Erstelle nach ein paar Teilen Outfits oder hol dir Vorschläge.';

  @override
  String get wardrobeEmptyTitle => 'Leg deinen Schrank an';

  @override
  String get wardrobeFavoriteAdd => 'Zu Favoriten hinzufügen';

  @override
  String get wardrobeFavoriteRemove => 'Aus Favoriten entfernen';

  @override
  String get wardrobeFilterClearAll => 'Filter zurücksetzen';

  @override
  String get wardrobeFilterColorFamily => 'Farbfamilie';

  @override
  String get wardrobeFilterFavoritesOnly => 'Nur Favoriten';

  @override
  String get wardrobeFilterIncludeArchived => 'Archivierte einbeziehen';

  @override
  String get wardrobeFilterSort => 'Sortierung';

  @override
  String get wardrobeFormBrand => 'Marke';

  @override
  String get wardrobeFormCategory => 'Kategorie';

  @override
  String get wardrobeFormCategoryRequired => 'Bitte wähle eine Kategorie.';

  @override
  String get wardrobeFormColors => 'Farben';

  @override
  String get wardrobeFormCurrency => 'Währung';

  @override
  String get wardrobeFormDetails => 'Details';

  @override
  String get wardrobeFormLocation => 'Ort (wo im Schrank?)';

  @override
  String get wardrobeFormLocationHint => 'z. B. Oberes Fach';

  @override
  String get wardrobeFormName => 'Name';

  @override
  String get wardrobeFormNameHint => 'z. B. Blaues Leinenhemd';

  @override
  String get wardrobeFormNote => 'Notiz';

  @override
  String get wardrobeFormOccasions => 'Anlass';

  @override
  String get wardrobeFormPattern => 'Muster';

  @override
  String get wardrobeFormPrice => 'Kaufpreis';

  @override
  String get wardrobeFormPriceInvalid =>
      'Gib einen gültigen Betrag ein (z. B. 249,90).';

  @override
  String get wardrobeFormPurchaseDate => 'Kaufdatum';

  @override
  String get wardrobeFormPurchaseDateNone => 'Nicht angegeben';

  @override
  String get wardrobeFormSeasons => 'Saison';

  @override
  String get wardrobeFormSeasonsHint => 'Ohne Auswahl gilt es als ganzjährig.';

  @override
  String get wardrobeFormSize => 'Größe';

  @override
  String get wardrobeFormStatus => 'Status';

  @override
  String get wardrobeFormSubcategory => 'Unterkategorie';

  @override
  String get wardrobeFormType => 'Art';

  @override
  String get wardrobeMore => 'Weitere Optionen';

  @override
  String get wardrobeNoMatchMessage => 'Ändere die Suche oder die Filter.';

  @override
  String get wardrobeNoMatchTitle => 'Keine passenden Teile';

  @override
  String get wardrobeNotFound => 'Teil nicht gefunden';

  @override
  String get wardrobeNotFoundMessage =>
      'Dieses Teil wurde gelöscht oder gehört nicht zu diesem Konto.';

  @override
  String get wardrobePhotoCameraFailed =>
      'Die Kamera konnte nicht geöffnet werden. Prüfe die Kameraberechtigung in den Einstellungen.';

  @override
  String get wardrobePhotoCrop => 'Zuschneiden / drehen';

  @override
  String get wardrobePhotoCropFailed =>
      'Der Zuschnitt konnte nicht geöffnet werden.';

  @override
  String get wardrobePhotoPickFailed =>
      'Das Foto konnte nicht ausgewählt werden. Bitte erneut versuchen.';

  @override
  String get wardrobePhotoPreview => 'Fotovorschau';

  @override
  String get wardrobePhotoProcessFailed =>
      'Dieses Foto konnte nicht verarbeitet werden. Versuche ein anderes.';

  @override
  String get wardrobePhotoProcessing => 'Foto wird vorbereitet';

  @override
  String get wardrobePhotoRequired =>
      'Wähle ein Foto oder speichere ohne Foto.';

  @override
  String get wardrobeSearchHint => 'Name, Marke oder Notiz suchen';

  @override
  String get wardrobeSelectorLabel => 'Schrankauswahl';

  @override
  String get wardrobeSortLeastWorn => 'Am seltensten getragen';

  @override
  String get wardrobeSortMostWorn => 'Am häufigsten getragen';

  @override
  String get wardrobeSortName => 'Nach Name';

  @override
  String get wardrobeSortNewest => 'Neueste';

  @override
  String get wardrobeSortOldest => 'Älteste';

  @override
  String wardrobeStatusChanged(Object status) {
    return 'Status: $status';
  }

  @override
  String get wardrobeStatusInvalid => 'Dieser Statuswechsel ist nicht möglich.';

  @override
  String wardrobeStatusMoveTo(Object status) {
    return 'Als $status markieren';
  }

  @override
  String get wardrobeSuggestCategory =>
      'Kategorievorschlag (zum Bestätigen tippen):';

  @override
  String get wardrobeSuggestColors => 'Im Foto erkannte Farben:';

  @override
  String get wardrobeSuggestNone =>
      'Aus dem Foto ließ sich keine Kategorie ableiten; bitte selbst wählen.';

  @override
  String get wardrobeTools => 'Schrank-Tools';

  @override
  String get wardrobeUnarchive => 'Aus Archiv holen';

  @override
  String get settingsLanguageSystem => 'Gerätesprache';
}
