// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get accAddToOutfit => 'Zum Outfit hinzufügen';

  @override
  String get accAdded => 'Accessoire zum Outfit hinzugefügt';

  @override
  String get accColorCheck => 'Farbabstimmung prüfen';

  @override
  String get accColorOk => 'Farben passen';

  @override
  String get accIdeaHair =>
      'Eine schlichte oder hochgesteckte Frisur passend zum Outfit.';

  @override
  String get accIdeaMakeup => 'Ein Lippen- oder Augenton nahe der Akzentfarbe.';

  @override
  String get accIdeaNails => 'Nagellack in der Akzentfarbe oder neutral.';

  @override
  String accIdeaWithColor(Object color) {
    return 'Ein Teil in $color könnte das Outfit abrunden.';
  }

  @override
  String get accIdeas => 'Ideen (nicht in deinem Schrank)';

  @override
  String get accIdeasNote => 'Das sind nur Ideen, keine Kaufempfehlungen.';

  @override
  String get accIntro =>
      'Wähle ein Outfit, um passende Accessoires aus deinem Schrank und getrennt davon Ideen zu sehen, die du nicht besitzt. Accessoires sind für alle.';

  @override
  String get accKindBag => 'Tasche';

  @override
  String get accKindBelt => 'Gürtel';

  @override
  String get accKindHair => 'Haare';

  @override
  String get accKindJewelry => 'Schmuck';

  @override
  String get accKindMakeup => 'Make-up';

  @override
  String get accKindNails => 'Nägel';

  @override
  String get accKindOther => 'Weiteres Accessoire';

  @override
  String get accKindScarf => 'Schal';

  @override
  String get accKindTie => 'Krawatte';

  @override
  String get accKindWatch => 'Uhr';

  @override
  String get accOwned => 'In deinem Schrank';

  @override
  String get accOwnedNone =>
      'In deinem Schrank gibt es keine sauberen Accessoires.';

  @override
  String get accSuggestionBadge => 'Idee';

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
  String get analyzeAddToList => 'Zur Einkaufsliste hinzufügen';

  @override
  String get analyzeBudgetLimit => 'Dein Budgetlimit';

  @override
  String get analyzeBudgetNoPrice =>
      'Kein Preis eingegeben – das Budget wurde nicht berechnet. Preise werden nie geschätzt.';

  @override
  String analyzeBudgetOver(Object over, Object total) {
    return 'Budget überschritten: Zusammen mit deiner Liste sind es $total, also $over über deinem Limit.';
  }

  @override
  String analyzeBudgetProjected(Object total) {
    return 'Damit beträgt deine offene Einkaufsliste insgesamt $total.';
  }

  @override
  String analyzeBudgetWithin(Object limit, Object total) {
    return 'Zusammen mit deiner Liste sind es $total – innerhalb deines Limits von $limit.';
  }

  @override
  String get analyzeCategory => 'Kategorie';

  @override
  String get analyzeColor => 'Farbe';

  @override
  String get analyzeColorNothingToCompare =>
      'Es gibt keine sauberen ergänzenden Teile mit Farbangabe zum Vergleichen.';

  @override
  String analyzeColorResult(Object ok, Object total) {
    return 'Nach den Farbregeln passt es zu $ok von $total sauberen ergänzenden Teilen.';
  }

  @override
  String get analyzeColorUnknown =>
      'Keine Farbe gewählt – die Farbharmonie wurde nicht berechnet.';

  @override
  String analyzeDataUsed(Object count) {
    return 'Verwendete Daten: Kategorie, Farbe und Jahreszeit der $count sauberen, aktiven Teile in deinem Kleiderschrank sowie deine Eingaben. Es gelten dieselben Regeln wie bei den Outfitvorschlägen.';
  }

  @override
  String get analyzeIntro =>
      'Beschreibe das Teil, das du kaufen möchtest, und sieh, wie es zu den echten Teilen in deinem Kleiderschrank passt. Wir berechnen keine Gesamtpunktzahl, sondern zeigen nur die einzelnen Bestandteile.';

  @override
  String get analyzeKindNeed => 'Du hast es als Bedarf markiert.';

  @override
  String get analyzeKindWant =>
      'Du hast es als Wunsch markiert – kein Grund zur Eile.';

  @override
  String get analyzeLink => 'Produktlink';

  @override
  String get analyzeLinkInvalid =>
      'Du kannst nur einen gültigen Link eingeben, der mit https:// beginnt.';

  @override
  String get analyzeLinkNote =>
      'Der Link wird nur als Notiz gespeichert. Produktdetails, Preis und Verfügbarkeit werden nicht über den Link abgerufen oder geprüft – gib die Angaben selbst ein.';

  @override
  String get analyzeNameRequired =>
      'Gib einen Namen ein, um es zur Liste hinzuzufügen.';

  @override
  String analyzeOutfits(Object count, Object seasons) {
    return 'Für $seasons ermöglicht dieses Teil $count neue gültige Outfits.';
  }

  @override
  String analyzeOutfitsCapped(Object count, Object seasons) {
    return 'Für $seasons ermöglicht dieses Teil mindestens $count neue gültige Outfits (Zählung hier beendet).';
  }

  @override
  String get analyzePattern => 'Muster';

  @override
  String get analyzePhotoAdd => 'Foto hinzufügen (optional)';

  @override
  String get analyzePhotoChange => 'Foto ändern';

  @override
  String get analyzePhotoNote =>
      'Das Foto wird nur auf diesem Gerät für Farbvorschläge verwendet und beim Verlassen der Analyse gelöscht. Kategorie und Farbe werden nicht automatisch erkannt – du wählst sie aus.';

  @override
  String get analyzePhotoSuggested =>
      'Aus dem Foto vorgeschlagene Farben (zum Bestätigen tippen):';

  @override
  String get analyzePickCategory =>
      'Wähle zuerst eine Kategorie, um die Analyse zu sehen.';

  @override
  String get analyzePreview => 'Beispiel-Outfits mit diesem Teil';

  @override
  String analyzePreviewItem(Object n) {
    return 'Beispiel-Outfit $n';
  }

  @override
  String get analyzePreviewNone =>
      'Mit diesem Teil lässt sich gerade kein gültiges Outfit zusammenstellen:';

  @override
  String get analyzeResults => 'Passt zum Kleiderschrank';

  @override
  String get analyzeSeasons => 'Jahreszeiten';

  @override
  String analyzeSimilar(Object count) {
    return 'Ähnliche Teile ($count)';
  }

  @override
  String get analyzeSimilarNote =>
      'Die Ähnlichkeit ist ein Vorschlag nach Kategorie, Farbe und Muster – sie bedeutet nicht, dass die Teile identisch sind.';

  @override
  String analyzeSlotCount(Object count, Object slot) {
    return 'Du hast bereits $count Teile der Art $slot für diese Jahreszeiten.';
  }

  @override
  String analyzeSlotGap(Object slot) {
    return 'Du hast für diese Jahreszeiten keine Teile der Art $slot; dieses Teil schließt eine Lücke.';
  }

  @override
  String get analyzeUpdateItem => 'Listeneintrag aktualisieren';

  @override
  String get appCompany => 'Magic Lumos Software';

  @override
  String get appName => 'ClosetNexa';

  @override
  String get appNameShort => 'ClosetNexa';

  @override
  String get appSlogan => 'Dein Kleiderschrank. Dein Stil. Deine Welt.';

  @override
  String get archiveAdd => 'Archivieren';

  @override
  String archiveDone(Object count) {
    return '$count Teile archiviert.';
  }

  @override
  String get archiveEmpty => 'Keine archivierte Kleidung.';

  @override
  String get archiveIntro =>
      'Lege Kleidung außerhalb der Saison oder derzeit Ungenutztes ins Archiv. Nichts wird gelöscht; frühere Outfits bleiben erhalten, archivierte Teile fehlen nur in Vorschlägen und aktiven Statistiken.';

  @override
  String get archiveNote =>
      'Teile ohne Saisonangabe gelten als ganzjährig und erscheinen nicht im Saisonvorschlag.';

  @override
  String get archiveReason => 'Archivgrund';

  @override
  String get archiveReasonDisposal => 'Weggegeben / verkauft';

  @override
  String get archiveReasonInactive => 'Inaktiv (derzeit ungenutzt)';

  @override
  String get archiveReasonOther => 'Sonstiges';

  @override
  String get archiveReasonSeason => 'Außerhalb der Saison';

  @override
  String get archiveRestore => 'Wiederherstellen';

  @override
  String archiveRestored(Object count) {
    return '$count Teile wiederhergestellt.';
  }

  @override
  String archiveSeasonBody(Object count) {
    return '$count Teile sind nicht für diese Saison markiert. Du kannst sie prüfen und archivieren.';
  }

  @override
  String get archiveSeasonNone =>
      'Keine Teile sind als außerhalb der Saison markiert.';

  @override
  String get archiveSeasonReview => 'Prüfen';

  @override
  String archiveSeasonTitle(Object season) {
    return 'Saisonarchiv ($season)';
  }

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
  String get calendarReminderTime => 'Erinnerungszeit';

  @override
  String get calendarReminderTitle => 'Heutiges Outfit';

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
  String capsuleColors(Object count) {
    return 'Farbfamilien-Vielfalt: $count';
  }

  @override
  String get capsuleDeleteBody =>
      'Die Capsule wird gelöscht; die Kleidung bleibt in deinem Schrank.';

  @override
  String get capsuleEmpty => 'Noch keine Capsule.';

  @override
  String get capsuleIntro =>
      'Stelle eine Capsule aus wenigen Teilen zusammen; die App zählt die echten gültigen Outfits daraus.';

  @override
  String capsuleMissing(Object list) {
    return 'Es fehlt: $list';
  }

  @override
  String get capsuleName => 'Name der Capsule';

  @override
  String get capsuleNameHint => 'z. B. Herbst Büro';

  @override
  String get capsuleNew => 'Neue Capsule';

  @override
  String get capsuleNoPieces => 'Noch keine Teile ausgewählt.';

  @override
  String capsuleOutfits(Object count) {
    return '$count gültige Outfits';
  }

  @override
  String capsuleOutfitsCapped(Object count) {
    return 'Mindestens $count gültige Outfits';
  }

  @override
  String capsulePerPiece(Object value) {
    return 'Outfits pro Teil: $value';
  }

  @override
  String get capsulePick => 'Teile für die Capsule wählen';

  @override
  String capsulePieces(Object count) {
    return 'Teile ($count)';
  }

  @override
  String get capsuleRuleNote =>
      'Gezählt wird nach derselben Regel wie bei den Vorschlägen: (Oberteil + Unterteil oder Einteiler) + Schuhe mit passenden Farben. Sauber/schmutzig zählt bei der Planung nicht.';

  @override
  String capsuleSeasons(Object list) {
    return 'Jahreszeiten mit gültigen Outfits: $list';
  }

  @override
  String capsuleSummary(Object outfits, Object pieces, Object target) {
    return '$pieces Teile · $outfits Outfits · Ziel $target';
  }

  @override
  String get capsuleTarget => 'Ziel-Anzahl Outfits';

  @override
  String capsuleTargetMet(Object target) {
    return 'Ziel von $target Outfits erreicht.';
  }

  @override
  String capsuleTargetMissing(Object left, Object target) {
    return 'Ziel $target; es fehlen $left Outfits.';
  }

  @override
  String get care2ActionDone => 'Gereinigt';

  @override
  String get care2ActionDryClean => 'Chemische Reinigung';

  @override
  String get care2ActionIron => 'Gebügelt';

  @override
  String get care2ActionRepair => 'Zur Reparatur';

  @override
  String get care2ActionRepaired => 'Von der Reparatur zurück';

  @override
  String get care2ActionWash => 'In die Wäsche';

  @override
  String get care2Applied => 'Pflege gespeichert.';

  @override
  String get care2GroupBleach => 'Bleichen';

  @override
  String get care2GroupDry => 'Trocknen';

  @override
  String get care2GroupIron => 'Bügeln';

  @override
  String get care2GroupPro => 'Professionelle Reinigung';

  @override
  String get care2GroupWash => 'Waschen';

  @override
  String get care2Intro =>
      'Erfasse Waschen, chemische Reinigung, Bügeln und Reparaturen. Die Status folgen denselben Regeln wie die Basispflege.';

  @override
  String get care2Label => 'Pflegeetikett';

  @override
  String get care2LabelNote =>
      'Pflegeetiketten werden nicht automatisch gelesen; wähle die Symbole wie auf dem Etikett. Die Herstellerangaben haben immer Vorrang.';

  @override
  String get care2NoLabel => 'Kein Pflegeetikett eingetragen';

  @override
  String get care2NotAllowed =>
      'Diese Aktion ist im aktuellen Status nicht möglich.';

  @override
  String get care2Note => 'Pflegehinweis';

  @override
  String get care2NoteHelp =>
      'Hier kannst du zusätzliche Hinweise vom Etikett eintragen.';

  @override
  String get care2SymbolBleachOk => 'Bleichen erlaubt';

  @override
  String get care2SymbolDryClean => 'Chemisch reinigen';

  @override
  String get care2SymbolFlatDry => 'Liegend trocknen';

  @override
  String get care2SymbolHandWash => 'Handwäsche';

  @override
  String get care2SymbolIronHigh => 'Bügeln, hohe Stufe';

  @override
  String get care2SymbolIronLow => 'Bügeln, niedrige Stufe';

  @override
  String get care2SymbolIronMedium => 'Bügeln, mittlere Stufe';

  @override
  String get care2SymbolLineDry => 'Hängend trocknen';

  @override
  String get care2SymbolNoBleach => 'Nicht bleichen';

  @override
  String get care2SymbolNoDryClean => 'Nicht chemisch reinigen';

  @override
  String get care2SymbolNoIron => 'Nicht bügeln';

  @override
  String get care2SymbolNoTumble => 'Nicht im Trockner';

  @override
  String get care2SymbolNoWash => 'Nicht waschen';

  @override
  String get care2SymbolTumbleLow => 'Trockner, niedrige Temperatur';

  @override
  String get care2SymbolTumbleNormal => 'Trockner';

  @override
  String get care2SymbolWash30 => 'Waschen bei 30 °C';

  @override
  String get care2SymbolWash40 => 'Waschen bei 40 °C';

  @override
  String get care2SymbolWash60 => 'Waschen bei 60 °C';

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
  String get challengeAbandon => 'Aufgeben';

  @override
  String get challengeActive => 'Laufende Aufgaben';

  @override
  String get challengeAvailable => 'Aufgabe starten';

  @override
  String get challengeFewPiecesDesc =>
      'Wähle 3–10 Teile; trage an 5 der nächsten 7 Tage nur diese.';

  @override
  String get challengeFewPiecesMin => 'Bitte wähle mindestens 3 Teile.';

  @override
  String get challengeFewPiecesPick => '3–10 Teile wählen';

  @override
  String get challengeFewPiecesTitle => 'Eine Woche mit wenigen Teilen';

  @override
  String get challengeForgottenDesc =>
      'Trage innerhalb von 14 Tagen ein Teil, das du seit 90 Tagen nicht getragen hast.';

  @override
  String get challengeForgottenNone =>
      'Kein Teil ist seit 90 Tagen ungetragen; diese Aufgabe ist gerade nicht nötig.';

  @override
  String get challengeForgottenTitle => 'Vergessenes Teil';

  @override
  String get challengeHistory => 'Frühere Aufgaben';

  @override
  String get challengeIntro =>
      'Optionale Entdecker-Aufgaben helfen dir, deine Kleidung neu zu entdecken. Der Fortschritt stammt nur aus echten Trage-Einträgen; keine Aufgabe erfordert Einkäufe.';

  @override
  String get challengeNoShoppingDesc =>
      '7 Tage lang keinen Kleidungskauf erfassen. Ein Teil mit Kaufdatum oder ein als „gekauft“ markierter Einkaufseintrag beendet die Aufgabe.';

  @override
  String get challengeNoShoppingTitle => 'Woche ohne Einkäufe';

  @override
  String get challengeNote =>
      'Der Fortschritt aktualisiert sich, wenn du im Kalender „getragen“ bestätigst oder einen Eintrag hinzufügst.';

  @override
  String challengeProgress(Object progress, Object target) {
    return 'Fortschritt: $progress/$target';
  }

  @override
  String get challengeSevenDaysDesc =>
      'Trage innerhalb von 14 Tagen an 7 verschiedenen Tagen jeweils ein anderes Outfit.';

  @override
  String get challengeSevenDaysTitle => '7 verschiedene Tage';

  @override
  String get challengeStart => 'Starten';

  @override
  String get challengeStarted => 'Aufgabe gestartet.';

  @override
  String get challengeStateAbandoned => 'Aufgegeben';

  @override
  String get challengeStateActive => 'Läuft';

  @override
  String get challengeStateCompleted => 'Geschafft';

  @override
  String get challengeStateExpired => 'Zeit abgelaufen';

  @override
  String get challengeStateFailed => 'Nicht geschafft';

  @override
  String get chatBubbleLocal => 'Lokaler Vorschlag';

  @override
  String get chatClearBody =>
      'Der gesamte Chatverlauf auf diesem Gerät wird dauerhaft gelöscht.';

  @override
  String get chatClearConfirm => 'Löschen';

  @override
  String get chatClearTitle => 'Chat löschen';

  @override
  String get chatConsentNotSent =>
      'Nicht gesendet: Fotos, Notizen, Preise, Standort.';

  @override
  String get chatConsentSent =>
      'Gesendet werden: deine Anfrage sowie ID, Kategorie, Farbe, Saison, Muster und Material deiner Kleidung.';

  @override
  String get chatConsentTitle => 'KI-Stilassistent erlauben';

  @override
  String get chatConsentTraining =>
      'Deine Daten werden nicht für Modelltraining oder Analysen verwendet.';

  @override
  String get chatConsentVoice =>
      'Bei Sprachanfragen wird nur der von dir bestätigte Text gesendet, kein Audio.';

  @override
  String chatDropped(Object n) {
    return '$n vorgeschlagene Teile, die nicht in deinem Kleiderschrank sind, wurden ausgeblendet.';
  }

  @override
  String get chatFallbackInvalid =>
      'Die KI konnte keine gültige Antwort geben; kein Kontingent verbraucht. Unten siehst du Vorschläge der Geräte-Engine.';

  @override
  String get chatFallbackNoConsent =>
      'Die KI-Erlaubnis ist aus. Die Geräte-Engine wurde verwendet; nichts wurde gesendet.';

  @override
  String get chatFallbackNotConfigured =>
      'Der KI-Stilassistent ist in dieser Version nicht auf dem Server eingerichtet. Die Geräte-Engine wurde verwendet.';

  @override
  String get chatFallbackOffline =>
      'Keine Verbindung. Die Geräte-Engine wurde verwendet.';

  @override
  String get chatFallbackQuota =>
      'Dein KI-Kontingent ist aufgebraucht. Bis zur Erneuerung wird die Geräte-Engine verwendet.';

  @override
  String get chatFallbackRate =>
      'Zu viele Anfragen; versuche es gleich noch einmal. Vorerst lokale Vorschläge:';

  @override
  String get chatFallbackSignedOut =>
      'Für den KI-Assistenten musst du dich anmelden. Die Geräte-Engine wurde verwendet.';

  @override
  String get chatFallbackUnavailable =>
      'Die KI ist vorübergehend nicht verfügbar. Die Geräte-Engine wurde verwendet.';

  @override
  String get chatHint =>
      'Z. B. was ziehe ich morgen zur Schule mit meiner schwarzen Hose an?';

  @override
  String get chatListening =>
      'Höre zu… du kannst den Text vor dem Senden bearbeiten';

  @override
  String get chatLocalEmpty =>
      'Nicht genug saubere Teile im Kleiderschrank für einen Vorschlag.';

  @override
  String get chatLocalMore => 'In erweiterten Vorschlägen öffnen';

  @override
  String get chatLocalNote =>
      'Die KI kann nur echte Teile aus deinem Kleiderschrank vorschlagen. Was du nicht besitzt, wird separat als \"nicht in deinem Kleiderschrank\" angezeigt.';

  @override
  String get chatLocalTitle => 'Von der Geräte-Engine';

  @override
  String get chatMicStart => 'Sprachanfrage';

  @override
  String get chatMicStop => 'Zuhören beenden';

  @override
  String get chatMicUnavailable =>
      'Mikrofonzugriff verweigert oder keine Spracherkennung verfügbar. Du kannst weiter tippen.';

  @override
  String get chatMissingBadge => 'Nicht vorhanden';

  @override
  String get chatMissingNote =>
      'Das sind nur Ideen; sie sind nicht in deinem Kleiderschrank.';

  @override
  String get chatMissingTitle =>
      'Ideen, die nicht in deinem Kleiderschrank sind';

  @override
  String chatOutfit(Object n) {
    return 'Outfit $n';
  }

  @override
  String get chatSend => 'Senden';

  @override
  String get chatSignIn =>
      'Der KI-Stilassistent braucht ein Konto. Ohne Anmeldung kannst du die Geräte-Engine nutzen.';

  @override
  String get cloudErrorAlreadyMember =>
      'Du bist bereits Mitglied dieser Familie.';

  @override
  String get cloudErrorFamilyFull =>
      'Diese Gruppe ist voll; es können keine weiteren Mitglieder beitreten.';

  @override
  String get cloudErrorGeneric =>
      'Etwas ist schiefgelaufen. Bitte versuche es später erneut.';

  @override
  String get cloudErrorInvitationExpired =>
      'Diese Einladung ist abgelaufen. Bitte um eine neue.';

  @override
  String get cloudErrorInvitationInvalid =>
      'Die Einladung ist ungültig oder wurde widerrufen.';

  @override
  String get cloudErrorNotAllowed => 'Dafür hast du keine Berechtigung.';

  @override
  String get cloudErrorNotConfigured =>
      'Dieser Cloud-Dienst ist derzeit nicht verfügbar: Er ist auf dem Server noch nicht eingerichtet.';

  @override
  String get cloudErrorOffline =>
      'Keine Verbindung möglich. Prüfe dein Internet und versuche es erneut.';

  @override
  String get cloudErrorQuota =>
      'Nutzungslimit erreicht. Versuche es später erneut.';

  @override
  String get cloudErrorSignIn =>
      'Dafür musst du dich mit deinem Konto anmelden.';

  @override
  String get cloudErrorTooManyFamilies =>
      'Du kannst höchstens 3 Gruppen erstellen.';

  @override
  String get cloudErrorTransferFirst =>
      'Übertrage die Inhaberschaft an ein anderes Mitglied, bevor du gehst.';

  @override
  String get cloudNeedAccount =>
      'Melde dich mit deinem Konto an, um dies zu nutzen. Als Gast bleiben deine Daten nur auf diesem Gerät.';

  @override
  String get cloudUnavailableTitle => 'Derzeit nicht verfügbar';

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
  String get coloranAddManual => 'Farben wählen';

  @override
  String get coloranAdded => 'Zur Palette hinzugefügt.';

  @override
  String get coloranAlready => 'Diese Farbe ist schon in deiner Palette.';

  @override
  String get coloranDecodeFailed => 'Das Foto konnte nicht geöffnet werden.';

  @override
  String get coloranIntro =>
      'Stelle eine persönliche Palette aus Farben zusammen, die du magst. Sie dient als Lieblingsfarben in Vorschlägen und Analysen.';

  @override
  String coloranNearest(Object name) {
    return 'Nächste Farbe: $name';
  }

  @override
  String get coloranNoInference =>
      'Das Foto ist freiwillig, wird nur auf deinem Gerät verarbeitet und nicht gespeichert. Die App zieht keine Schlüsse über Gesicht, Haut oder Herkunft; die Palette bestimmst du.';

  @override
  String get coloranPalette => 'Meine Palette';

  @override
  String get coloranPaletteEmpty =>
      'Deine Palette ist leer. Füge unten Farben hinzu.';

  @override
  String get coloranPhoto => 'Farbe aus einem Foto übernehmen (optional)';

  @override
  String get coloranPhotoHelp =>
      'Wähle ein Foto und tippe auf die Stelle mit der gewünschten Farbe, z. B. einen Stoff, den du magst.';

  @override
  String get coloranPick => 'Foto auswählen';

  @override
  String get coloranPickOther => 'Anderes Foto auswählen';

  @override
  String get coloranTapHint =>
      'Tippe auf das Foto, um eine Farbe zu übernehmen.';

  @override
  String get coloranUncertain =>
      'Die Probe ist evtl. ungleichmäßig oder das Licht zu schwach/stark; prüfe das Ergebnis.';

  @override
  String get coloranUncertainty =>
      'Farben auf Fotos können je nach Licht, Kamera und Weißabgleich anders wirken als in echt; die Probe ist daher nur ein Vorschlag.';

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
  String get commonPremiumBadge => 'Premium';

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
  String get commonUnavailableShort => 'Inaktiv';

  @override
  String get commonUndo => 'Rückgängig';

  @override
  String get commonUnknown => 'Unbekannt';

  @override
  String get commonYes => 'Ja';

  @override
  String get consentOff => 'Aus — nichts wird gesendet';

  @override
  String get consentOn => 'An';

  @override
  String get consentRevokeNote =>
      'Du kannst das jederzeit ausschalten; danach startet keine neue Anfrage.';

  @override
  String get consentSignInAction => 'Anmelden';

  @override
  String get consentSignInTitle => 'Konto erforderlich';

  @override
  String get coupleCreate => 'Paargruppe erstellen';

  @override
  String get coupleCreated =>
      'Paargruppe erstellt. Lade jetzt deine:n Partner:in ein.';

  @override
  String get coupleIntro =>
      'Zwei Erwachsene können farblich und stilistisch abgestimmte Outfits sehen, indem sie ausgewählte Teile teilen. Beide müssen getrennt zustimmen.';

  @override
  String get coupleInviteAction => 'Partner:in einladen';

  @override
  String get coupleInviteTitle => 'Partner-Einladung';

  @override
  String get coupleLeave => 'Paargruppe verlassen';

  @override
  String get coupleLeaveBody =>
      'Wenn du gehst, endet das Teilen sofort und deine geteilten Teile werden gelöscht.';

  @override
  String get coupleMyConsent => 'Ich stimme dem Teilen als Paar zu';

  @override
  String get coupleMyConsentHelp =>
      'Wenn du deine Zustimmung zurückziehst, endet das Teilen sofort und deine geteilten Teile werden gelöscht.';

  @override
  String get coupleNoteAdults => 'Teilen als Paar ist nur für zwei Erwachsene.';

  @override
  String get coupleNoteRevoke =>
      'Der Zugriff endet sofort, wenn eine:r von euch die Zustimmung zurückzieht oder geht.';

  @override
  String couplePairMine(Object items) {
    return 'Du: $items';
  }

  @override
  String couplePairPartner(Object items) {
    return 'Partner:in: $items';
  }

  @override
  String get couplePartnerConsentNo =>
      'Deine Partnerin/dein Partner hat noch nicht zugestimmt.';

  @override
  String get couplePartnerConsentYes =>
      'Deine Partnerin/dein Partner hat zugestimmt.';

  @override
  String couplePartnerShared(Object n) {
    return 'Von Partner:in geteilte Teile: $n';
  }

  @override
  String get coupleShareEmpty =>
      'In deinem Kleiderschrank gibt es keine Teile zum Teilen.';

  @override
  String get coupleShareTitle => 'Teile, die du teilst';

  @override
  String get coupleShareWhat =>
      'Geteilt werden nur Name, Art, Farbe, Saison und Anlass. Fotos, Preise, Marken und Notizen nicht.';

  @override
  String get coupleStatusClosed =>
      'Teilen ist geschlossen: Beide Zustimmungen sind nötig.';

  @override
  String get coupleStatusOpen => 'Teilen ist aktiv';

  @override
  String get coupleSuggestAction => 'Passende Outfits vorschlagen';

  @override
  String get coupleSuggestNone =>
      'Mit den geteilten Teilen lässt sich gerade kein gültiges, passendes Outfit-Paar bilden.';

  @override
  String get coupleSuggestTitle => 'Zusammen passende Outfits';

  @override
  String get coupleUnnamed => 'Teil ohne Namen';

  @override
  String get coupleWaitingPartner => 'Warten auf deine:n Partner:in';

  @override
  String get dailyAlternatives => 'Alternativen';

  @override
  String get dailyAlternativesNote =>
      'Wählst du eine Alternative, wirst du vor dem Ersetzen des aktuellen Plans gefragt.';

  @override
  String get dailyDirtyMessage =>
      'Ausgewählte Teile werden als schmutzig markiert und erst nach dem Waschen wieder vorgeschlagen. Du kannst auch keines wählen.';

  @override
  String get dailyDirtyTitle => 'Welche Teile müssen gewaschen werden?';

  @override
  String get dailyNoPlan =>
      'Für diesen Tag gibt es keinen Plan; du kannst einen der Vorschläge unten planen.';

  @override
  String get dailyNotifBody =>
      'Sieh dir den heutigen Plan und die Vorschläge an.';

  @override
  String get dailyNotifTitle => 'Was ziehe ich heute an?';

  @override
  String get dailyOpenDay => 'Tag öffnen';

  @override
  String get dailyPlan => 'Plan für den Tag';

  @override
  String get dailyReminder => 'Morgenerinnerung';

  @override
  String dailyReminderAt(Object time) {
    return 'Gegen $time';
  }

  @override
  String get dailyReminderDenied =>
      'Benachrichtigungen sind nicht erlaubt; Vorschläge siehst du weiterhin in der App.';

  @override
  String get dailyReminderNote =>
      'Die Erinnerung wird bei jedem Öffnen der App für den nächsten Morgen neu gestellt. Wegen Akku- und Systemgrenzen kann sie einige Minuten später kommen.';

  @override
  String get dailyReminderOff => 'Aus';

  @override
  String get dailyReminderSet => 'Morgenerinnerung eingestellt';

  @override
  String get dailyReminderTime => 'Erinnerungszeit';

  @override
  String get dailyReminderToggle => 'Jeden Morgen erinnern';

  @override
  String get dailyShowAlternatives => 'Alternativen zeigen';

  @override
  String get dailySuggestions => 'Vorschläge';

  @override
  String get dailyTomorrow => 'Morgen';

  @override
  String get dailyWeatherConcern =>
      'Dieser Plan passt womöglich nicht ideal zum eingetragenen Wetter. Nichts wurde geändert; sieh dir bei Bedarf Alternativen an.';

  @override
  String get disposalAdd => 'Zu einer Liste hinzufügen';

  @override
  String get disposalDoneBody =>
      'Das Teil wird als „weggegeben / verkauft“ archiviert. Frühere Outfits und Statistiken bleiben erhalten.';

  @override
  String get disposalDoneRepairBody =>
      'Das Teil wird als von der Reparatur zurück markiert und auf sauber gesetzt.';

  @override
  String get disposalEmpty => 'Deine Listen sind leer.';

  @override
  String get disposalHistory => 'Verlauf';

  @override
  String get disposalHistoryEmpty => 'Noch keine Einträge.';

  @override
  String get disposalKindDiscard => 'Recyceln / entsorgen';

  @override
  String get disposalKindDonate => 'Spenden';

  @override
  String get disposalKindRepair => 'Reparieren';

  @override
  String get disposalKindSell => 'Verkaufen';

  @override
  String get disposalListed => 'Zur Liste hinzugefügt.';

  @override
  String get disposalLists => 'Spenden-, Verkaufs- und Reparaturlisten';

  @override
  String get disposalMarkDone => 'Als erledigt markieren';

  @override
  String get disposalNoPlatform =>
      'Es gibt keine Anbindung an Verkaufsplattformen, Zahlung oder Versand; die Listen dienen nur deiner Übersicht.';

  @override
  String get disposalStatusCancelled => 'Abgebrochen';

  @override
  String get disposalStatusDone => 'Erledigt';

  @override
  String get disposalStatusListed => 'Auf der Liste';

  @override
  String get eventsAnniversary => 'Jahrestag';

  @override
  String get eventsAnniversaryHint =>
      'Elegant und persönlich; deine Lieblingsteile zuerst.';

  @override
  String get eventsBirthday => 'Geburtstag';

  @override
  String get eventsBirthdayHint =>
      'Lässig, aber gepflegt; ein guter Tag für Farbe.';

  @override
  String get eventsDressActive => 'Sportlich';

  @override
  String get eventsDressCasual => 'Lässig';

  @override
  String get eventsDressFormal => 'Formell';

  @override
  String get eventsDressSmart => 'Elegant';

  @override
  String get eventsEngagement => 'Verlobung';

  @override
  String get eventsEngagementHint =>
      'Formell wie bei einer Hochzeit; gepflegte, elegante Teile.';

  @override
  String get eventsGraduation => 'Abschlussfeier';

  @override
  String get eventsGraduationHint =>
      'Elegant, aber bequem; achte auf die Schuhe, du stehst viel.';

  @override
  String get eventsIntro =>
      'Wähle einen Anlass, und passende Outfits zum Dresscode werden aus deinem Schrank vorgeschlagen. Zuerst wählst du das Datum.';

  @override
  String get eventsJobInterview => 'Vorstellungsgespräch';

  @override
  String get eventsJobInterviewHint =>
      'Schlicht und elegant; Hemden, Hosen und Blazer zuerst.';

  @override
  String get eventsNote =>
      'Dresscodes sind allgemeine Hinweise; der Wunsch der Gastgeber geht immer vor.';

  @override
  String get eventsPickDate => 'Datum des Anlasses';

  @override
  String get eventsSchoolWork => 'Schule / Arbeit';

  @override
  String get eventsSchoolWorkHint =>
      'Ordentlich und bequem; für die Arbeit markierte Teile zuerst.';

  @override
  String get eventsTitle => 'Besonderer Anlass';

  @override
  String get eventsWedding => 'Hochzeit';

  @override
  String get eventsWeddingHint =>
      'Formelle Teile zuerst; Sneaker, Shorts und T-Shirts fallen weg.';

  @override
  String familyCardTitle(Object n) {
    return 'Familien-Kleiderschrank · $n Mitglieder';
  }

  @override
  String get familyChildren =>
      'Kinderprofile gibt es in dieser Version nicht. Soziales Teilen, Körperfotos und virtuelle Anprobe werden für Kinder nie aktiviert.';

  @override
  String get familyCreate => 'Familiengruppe erstellen';

  @override
  String get familyCreated => 'Familiengruppe erstellt.';

  @override
  String get familyEmpty => 'Du bist noch in keiner Familiengruppe.';

  @override
  String get familyInviteAction => 'Mitglied einladen';

  @override
  String get familyInviteBody =>
      'Teile diesen Link nur mit der Person, die du einladen möchtest. Er gilt 7 Tage und kann einmal verwendet werden.';

  @override
  String get familyInviteCopy => 'Kopieren';

  @override
  String familyInviteExpires(Object time) {
    return 'Gültig bis: $time';
  }

  @override
  String get familyInviteRevoke => 'Einladung widerrufen';

  @override
  String get familyInviteRevoked => 'Einladung widerrufen.';

  @override
  String get familyInviteShare => 'Teilen';

  @override
  String familyInviteShareText(Object link) {
    return 'Meine ClosetNexa-Einladung: $link';
  }

  @override
  String get familyInviteTitle => 'Einladungslink';

  @override
  String get familyInviteViewer => 'Betrachter einladen';

  @override
  String get familyJoinAction => 'Beitreten';

  @override
  String get familyJoinField => 'Einladungslink oder -code';

  @override
  String get familyJoinHint => 'Füge den Link ein, den du bekommen hast';

  @override
  String get familyJoinTitle => 'Mit Einladung beitreten';

  @override
  String get familyJoined => 'Du bist der Gruppe beigetreten.';

  @override
  String get familyLabelTitle => 'Name auf diesem Gerät';

  @override
  String get familyLeave => 'Gruppe verlassen';

  @override
  String get familyLeaveBody =>
      'Wenn du gehst, werden deine geteilten Teile aus der Gruppe entfernt. Dein eigener Kleiderschrank bleibt bei dir.';

  @override
  String get familyLeaveDeleteBody =>
      'Du bist das einzige Mitglied; wenn du gehst, werden die Gruppe und ihre Freigaben gelöscht.';

  @override
  String get familyLeft => 'Du hast die Gruppe verlassen.';

  @override
  String familyMemberAnon(Object id) {
    return 'Mitglied $id';
  }

  @override
  String familyMyRole(Object role) {
    return 'Deine Rolle: $role';
  }

  @override
  String get familyNoContacts =>
      'Auf deine Kontakte wird nie zugegriffen; Einladungen funktionieren nur über einen Link, den du teilst.';

  @override
  String get familyOwnership =>
      'Jedes Mitglied besitzt seinen eigenen Kleiderschrank. Nur die Teile, die du auswählst, werden geteilt; Freigaben werden gelöscht, wenn der Zugriff entfernt wird.';

  @override
  String get familyRemoveAction => 'Aus Gruppe entfernen';

  @override
  String get familyRemoveBody =>
      'Dieses Mitglied verliert den Zugriff und seine geteilten Teile werden aus der Gruppe entfernt.';

  @override
  String get familyRemoveTitle => 'Mitglied entfernen?';

  @override
  String get familyRemoved => 'Mitglied entfernt.';

  @override
  String get familyRoleAdmin => 'Admin';

  @override
  String get familyRoleMember => 'Mitglied';

  @override
  String get familyRoleOwner => 'Inhaber';

  @override
  String get familyRoleViewer => 'Betrachter';

  @override
  String get familyTransferAction => 'Inhaberschaft übertragen';

  @override
  String get familyTransferBody =>
      'Dieses Mitglied wird Inhaber der Gruppe; du wirst Admin.';

  @override
  String get familyTransferTitle => 'Inhaberschaft übertragen?';

  @override
  String get familyYou => 'Du';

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
  String get featureShoppingAdd => 'Zur Liste hinzufügen';

  @override
  String get featureShoppingAnalyze => 'Vor dem Kauf prüfen';

  @override
  String get featureShoppingAnalyzeDesc =>
      'Sieh vor dem Kauf, wie viele Outfits ein Teil mit deinem Schrank ergibt.';

  @override
  String get featureShoppingDesc => 'Plane Bedarf und Wünsche.';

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
  String get featureStyleWorldDesc =>
      'Teile Outfits, lass dich inspirieren und style Looks mit deinem Schrank nach.';

  @override
  String get featureStyleWorldFollowing => 'Abonniert';

  @override
  String get featureStyleWorldFollowingDesc =>
      'Beiträge von Personen, denen du folgst.';

  @override
  String get featureStyleWorldGlobal => 'Globale Entdecken-Einstellungen';

  @override
  String get featureStyleWorldGlobalDesc =>
      'Wähle lokale oder globale Trends nach Land, Saison und Währung.';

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
  String get garment2Location => 'Ort (Schrank/Wohnung/Lager)';

  @override
  String get garment2Material => 'Material';

  @override
  String get garment2MaterialHint => 'z. B. Baumwolle, Wolle, Leinen';

  @override
  String get garment2SizeSystem => 'Größensystem (optional)';

  @override
  String get healthCOutfits => 'Outfit-Potenzial';

  @override
  String get healthCUnique => 'Einzigartigkeit';

  @override
  String get healthCUsage => 'Nutzung';

  @override
  String get healthCVariety => 'Vielfalt';

  @override
  String healthDOutfits(Object count, Object full) {
    return '$count gültige Outfits (ab $full volle Punktzahl)';
  }

  @override
  String healthDUnique(Object dupes) {
    return '$dupes fast gleiche Teile (gleiche Art, Farbe und Muster)';
  }

  @override
  String healthDUsage(Object active, Object worn) {
    return '$worn von $active aktiven Teilen in den letzten 90 Tagen getragen.';
  }

  @override
  String healthDUsageInsufficient(
    Object days,
    Object minDays,
    Object minWears,
    Object wears,
  ) {
    return 'Zu wenig Daten: $days Tage Verlauf, $wears Einträge (nötig: mindestens $minDays Tage und $minWears Einträge).';
  }

  @override
  String healthDVariety(Object families, Object slots) {
    return 'Grundbereiche: $slots/4 · Farbfamilien: $families';
  }

  @override
  String get healthFormula =>
      'Formel: 100 × (0,40 Nutzung + 0,20 Vielfalt + 0,25 Outfits + 0,15 Einzigartigkeit). Bestandteile ohne genug Daten werden ausgelassen und die Gewichte neu skaliert.';

  @override
  String healthNotEnough(Object count, Object min) {
    return 'Für einen Wert sind mindestens $min aktive Teile nötig (aktuell $count).';
  }

  @override
  String get healthNotPerson =>
      'Dieser Wert misst nur, wie gut dein Kleiderschrank funktioniert; er bewertet nie dich, deinen Körper oder dein Aussehen.';

  @override
  String get healthPartial =>
      'Die Nutzungsdaten reichen nicht; der Wert basiert auf den übrigen Bestandteilen.';

  @override
  String healthScoreLabel(Object score) {
    return 'Gesundheitswert $score von 100';
  }

  @override
  String get healthTitle => 'Kleiderschrank-Gesundheitswert';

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
  String importApply(Object count) {
    return '$count Einträge importieren';
  }

  @override
  String importDone(Object count) {
    return 'Import abgeschlossen: $count Einträge hinzugefügt.';
  }

  @override
  String get importErrorFormat =>
      'Diese Datei hat nicht das Exportformat dieser App.';

  @override
  String get importErrorNewer =>
      'Die Datei stammt aus einer neueren App-Version. Bitte aktualisiere zuerst die App.';

  @override
  String get importErrorNotJson => 'Die Datei ist kein gültiges JSON.';

  @override
  String get importErrorRead => 'Die Datei konnte nicht gelesen werden.';

  @override
  String get importIntro =>
      'Importiere eine Exportdatei (JSON) aus dieser App. Bereits vorhandene Einträge werden nicht doppelt angelegt.';

  @override
  String get importInvalid => 'Diese Datei kann nicht importiert werden';

  @override
  String importMissingPhotos(Object count) {
    return '$count Fotos wurden auf diesem Gerät nicht gefunden; diese Teile werden ohne Foto angelegt.';
  }

  @override
  String get importNothing => 'Keine neuen Einträge';

  @override
  String get importOnDevice => 'Exporte auf diesem Gerät';

  @override
  String get importPhotosNote =>
      'Fotos sind nicht in der Exportdatei enthalten. Fehlt ein Foto auf diesem Gerät, wird das Teil ohne Foto angelegt. Erinnerungen werden nicht neu erstellt; Import aus anderen Apps oder Websites gibt es nicht.';

  @override
  String get importPickFile => 'Datei auswählen';

  @override
  String importPreview(Object source) {
    return 'Vorschau: $source';
  }

  @override
  String get importRemindersNote =>
      'Plan-Erinnerungen werden nicht importiert; stelle sie bei Bedarf im Kalender neu ein.';

  @override
  String importSkipped(Object count) {
    return '$count Einträge waren schon vorhanden und wurden übersprungen.';
  }

  @override
  String get importTGarments => 'Kleidung';

  @override
  String get importTLocations => 'Orte';

  @override
  String get importTOther => 'Weitere Einträge';

  @override
  String get importTOutfits => 'Outfits';

  @override
  String get importTPlans => 'Kalenderpläne';

  @override
  String get importTShopping => 'Einkaufseinträge';

  @override
  String get importTWears => 'Trage-Einträge';

  @override
  String get inspoAddPiece => 'Teil hinzufügen';

  @override
  String get inspoCategoryOnly =>
      'Nur nach Kategorie zugeordnet, da keine Farbe angegeben wurde.';

  @override
  String get inspoConfirmPiece => 'Teil bestätigen';

  @override
  String get inspoDoIHave => 'Habe ich diesen Look im Kleiderschrank?';

  @override
  String get inspoEdit => 'Inspiration bearbeiten';

  @override
  String get inspoEmptyBody =>
      'Füge ein Foto oder einen Screenshot eines Looks hinzu, der dir gefällt, und markiere die Teile – wir prüfen, ob du ähnliche im Kleiderschrank hast.';

  @override
  String get inspoEmptyError =>
      'Füge ein Foto, eine Notiz oder mindestens ein Teil hinzu.';

  @override
  String get inspoEmptyTitle => 'Deine Inspirationswand ist leer';

  @override
  String inspoHaveCount(Object have, Object total) {
    return 'Ähnliches für $have von $total Teilen';
  }

  @override
  String get inspoLink => 'Quelllink';

  @override
  String inspoMissing(Object count) {
    return 'Fehlende Teile ($count)';
  }

  @override
  String get inspoMissingToShopping =>
      'Fehlende Teile zur Wunschliste hinzufügen';

  @override
  String get inspoNew => 'Inspiration hinzufügen';

  @override
  String get inspoNoPieces => 'Keine Teile markiert';

  @override
  String get inspoNoPiecesHelp =>
      'Markiere zuerst die Teile im Bild, um zu vergleichen.';

  @override
  String get inspoNotFound =>
      'Diese Inspiration wurde nicht gefunden oder gelöscht.';

  @override
  String get inspoNote => 'Notiz';

  @override
  String get inspoPhotoAdd => 'Foto oder Screenshot hinzufügen';

  @override
  String get inspoPhotoChange => 'Foto ändern';

  @override
  String get inspoPhotoNote =>
      'Das Foto wird nur auf diesem Gerät gespeichert. Speichere Bilder anderer nur zur persönlichen Inspiration.';

  @override
  String get inspoPieces => 'Teile im Bild';

  @override
  String get inspoPiecesNote =>
      'Die App erkennt Teile nicht automatisch. Du markierst die Teile, die du siehst, mit Kategorie und Farbe.';

  @override
  String get inspoResultComplete => 'Du hast für jedes Teil etwas Ähnliches.';

  @override
  String inspoResultPartial(Object have, Object total) {
    return 'Du hast für $have von $total Teilen etwas Ähnliches.';
  }

  @override
  String get inspoShoppingNote => 'Von der Inspirationswand hinzugefügt';

  @override
  String get inspoUntitled => 'Inspiration';

  @override
  String get journalAdd => 'Zum Tagebuch hinzufügen';

  @override
  String get journalDeleteMessage =>
      'Der Eintrag und sein Foto werden von diesem Gerät gelöscht.';

  @override
  String get journalDeleteTitle => 'Eintrag löschen?';

  @override
  String get journalEmptyMessage =>
      'Halte getragene Outfits mit Fotos und Notizen fest.';

  @override
  String get journalEmptyTitle => 'Dein Tagebuch ist leer';

  @override
  String get journalFilterNone => 'Keine Einträge passen zu diesem Filter.';

  @override
  String get journalFilterPhoto => 'Mit Foto';

  @override
  String get journalNeedContent =>
      'Füge ein Outfit, ein Foto oder eine Notiz hinzu.';

  @override
  String get journalOutfitOptional => 'Outfit wählen (optional)';

  @override
  String get journalPhotoCamera => 'Mit der Kamera';

  @override
  String get journalPhotoConfirmMessage =>
      'Das Foto wird nur in deinem Tagebuch auf diesem Gerät gespeichert.';

  @override
  String get journalPhotoConfirmTitle => 'Dieses Foto hinzufügen?';

  @override
  String get journalPhotoFailed =>
      'Das Foto konnte nicht verarbeitet werden. Versuche ein anderes.';

  @override
  String get journalPhotoGallery => 'Aus der Galerie';

  @override
  String get journalPhotoNote =>
      'Nur das ausgewählte Bild wird verwendet; der System-Fotoauswähler wird genutzt, ohne Galeriezugriff.';

  @override
  String get journalPrivate =>
      'Dein Tagebuch ist privat: Es bleibt auf diesem Gerät und wird nicht geteilt.';

  @override
  String get locationsAdd => 'Ort hinzufügen';

  @override
  String get locationsAll => 'Alle';

  @override
  String get locationsAssign => 'Kleidung hierher verschieben';

  @override
  String locationsAssignTitle(Object name) {
    return 'Nach $name verschieben';
  }

  @override
  String locationsAssigned(Object count) {
    return '$count Teile verschoben.';
  }

  @override
  String get locationsDefault => 'Standard';

  @override
  String locationsDeleteBody(Object count, Object target) {
    return 'Die $count Teile hier werden nach „$target“ verschoben.';
  }

  @override
  String get locationsDeleteTitle => 'Ort löschen?';

  @override
  String locationsDeleted(Object count) {
    return 'Ort gelöscht, $count Teile verschoben.';
  }

  @override
  String get locationsIntro =>
      'Ordne deine Kleidung nach Schrank, Wohnung und Lager. Wenn du einen Ort löschst, wandern seine Teile in den Standardschrank; es wird nichts gelöscht.';

  @override
  String get locationsKindCloset => 'Kleiderschrank';

  @override
  String get locationsKindHome => 'Andere Wohnung';

  @override
  String get locationsKindStorage => 'Lager';

  @override
  String get locationsMoveDown => 'Nach unten';

  @override
  String get locationsMoveUp => 'Nach oben';

  @override
  String get locationsName => 'Name des Orts';

  @override
  String get locationsShowInWardrobe => 'Im Kleiderschrank zeigen';

  @override
  String get moodBold => 'Mutig';

  @override
  String get moodBoldDesc => 'Kräftige Farben und Muster.';

  @override
  String get moodClassic => 'Klassisch';

  @override
  String get moodClassicDesc => 'Neutrale Farben und elegante Teile.';

  @override
  String get moodEnergetic => 'Energiegeladen';

  @override
  String get moodEnergeticDesc => 'Lebhafte, kräftige Farben.';

  @override
  String get moodIntro =>
      'Wie möchtest du dich heute fühlen? Deine Wahl lenkt die Vorschläge und ordnet dich nicht ein.';

  @override
  String get moodMinimal => 'Minimalistisch';

  @override
  String get moodMinimalDesc => 'Schlicht, neutral und reduziert.';

  @override
  String get moodNote =>
      'Die Stimmung vergibt nur Punkte nach Farben und Teilearten.';

  @override
  String get moodRelaxed => 'Entspannt';

  @override
  String get moodRelaxedDesc => 'Lässige, bequeme Teile.';

  @override
  String get moodRomantic => 'Romantisch';

  @override
  String get moodRomanticDesc =>
      'Zarte Töne, Blumenmuster und fließende Teile.';

  @override
  String get moodSporty => 'Sportlich';

  @override
  String get moodSportyDesc => 'Teile mit Bewegungsfreiheit.';

  @override
  String get moodTitle => 'Stimmung';

  @override
  String get notifChannelReminders => 'Erinnerungen';

  @override
  String get notifChannelRemindersDesc =>
      'Erinnerungen an Outfit-Pläne und den Tagesstil';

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
  String get optimizeDays => 'Tage';

  @override
  String optimizeInsufficient(Object days, Object threshold) {
    return 'Dein Verlauf umfasst $days Tage – für eine Schwelle von $threshold Tagen noch zu wenig. Die Ergebnisse sind nicht eindeutig.';
  }

  @override
  String get optimizeIntro =>
      'Sieh anhand deiner echten Trage-Einträge, was du lange nicht getragen hast, und setze es bei Bedarf auf eine Spenden-, Verkaufs- oder Reparaturliste.';

  @override
  String optimizeLastWorn(Object date, Object days) {
    return 'Zuletzt getragen: $date (vor $days Tagen)';
  }

  @override
  String optimizeNeverWorn(Object days) {
    return 'Nie als getragen erfasst · seit $days Tagen im Schrank';
  }

  @override
  String get optimizeNotAnOrder =>
      'Das sind nur Vorschläge; du musst nichts löschen oder kaufen.';

  @override
  String optimizeThreshold(Object days) {
    return '$days Tage';
  }

  @override
  String get optimizeThresholdCustom => 'Eigener Zeitraum';

  @override
  String optimizeTooNew(Object count) {
    return '$count neuere Teile werden noch nicht bewertet.';
  }

  @override
  String optimizeUnusedSummary(Object count, Object days) {
    return 'Seit $days Tagen nicht getragen: $count Teile.';
  }

  @override
  String get optimizeUnusedTitle => 'Ungenutzte Kleidung';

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
  String get outfitsEmptyFavTitle => 'Keine Lieblingsoutfits';

  @override
  String get outfitsEmptyMessage =>
      'Erstelle dein erstes Outfit aus deinem Schrank oder hol dir einen Vorschlag.';

  @override
  String get outfitsEmptyTitle => 'Noch keine Outfits';

  @override
  String get outfitsModes => 'Outfit-Modi';

  @override
  String get outfitsMoreModes => 'Weitere Outfit-Tools';

  @override
  String get outfitsSaved => 'Gespeicherte Outfits';

  @override
  String get packingEssCharger => 'Ladegerät';

  @override
  String get packingEssGloves => 'Handschuhe';

  @override
  String get packingEssRainLayer => 'Regenjacke';

  @override
  String get packingEssSleepwear => 'Schlafkleidung';

  @override
  String get packingEssSocks => 'Socken (Paar)';

  @override
  String get packingEssSwimwear => 'Badebekleidung';

  @override
  String get packingEssThermal => 'Thermounterwäsche';

  @override
  String get packingEssToiletries => 'Kulturbeutel';

  @override
  String get packingEssUmbrella => 'Regenschirm';

  @override
  String get packingEssUnderwear => 'Unterwäsche';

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
  String get pickerEmpty => 'Keine Kleidungsstücke zur Auswahl.';

  @override
  String pickerMax(Object count) {
    return 'Du kannst höchstens $count Teile auswählen.';
  }

  @override
  String pickerSelected(Object count) {
    return '$count ausgewählt';
  }

  @override
  String get pollAnonymous => 'Anonyme Abstimmung';

  @override
  String get pollAnonymousHelp =>
      'Wenn aktiv, siehst auch du nicht, wer wofür gestimmt hat; nur Summen werden angezeigt.';

  @override
  String get pollAnonymousOn => 'Diese Abstimmung ist anonym.';

  @override
  String get pollClose => 'Abstimmung jetzt beenden';

  @override
  String get pollClosed => 'Abstimmung beendet';

  @override
  String get pollCreate => 'Abstimmung starten';

  @override
  String get pollCreated => 'Abstimmung gestartet.';

  @override
  String pollDays(Object n) {
    return '$n Tage';
  }

  @override
  String get pollDelete => 'Abstimmung löschen';

  @override
  String get pollDeleteBody =>
      'Die Abstimmung und ihre Ergebnisse werden dauerhaft gelöscht.';

  @override
  String get pollDuration => 'Dauer';

  @override
  String get pollErrorDuration => 'Die Dauer muss kürzer als 14 Tage sein.';

  @override
  String get pollErrorInvitees =>
      'Lade mindestens eine Person ein (höchstens 50).';

  @override
  String get pollErrorOptions => 'Wähle 2 bis 4 Outfits.';

  @override
  String get pollErrorTitle => 'Gib einen Titel ein (höchstens 120 Zeichen).';

  @override
  String get pollIntro =>
      'Wähle 2–4 deiner Outfits und lass Familienmitglieder abstimmen, welches du trägst. Jede Person stimmt einmal ab.';

  @override
  String get pollInvited => 'Abstimmungen, zu denen du eingeladen bist';

  @override
  String get pollInvitedEmpty => 'Du wurdest zu keiner Abstimmung eingeladen.';

  @override
  String get pollInvitees => 'Wer soll abstimmen?';

  @override
  String get pollMine => 'Deine Abstimmungen';

  @override
  String get pollMineEmpty => 'Du hast noch keine Abstimmung gestartet.';

  @override
  String get pollNeedOutfits =>
      'Für eine Abstimmung brauchst du mindestens 2 gespeicherte Outfits.';

  @override
  String get pollNew => 'Neue Abstimmung';

  @override
  String get pollNoPeople =>
      'Keine Familienmitglieder zum Einladen. Füge zuerst jemanden unter Profil > Familie hinzu.';

  @override
  String get pollNoPhotos =>
      'Der Abstimmung werden keine Fotos hinzugefügt; nur Outfit- und Teilenamen werden geteilt.';

  @override
  String pollOpenUntil(Object time) {
    return 'Offen bis $time';
  }

  @override
  String get pollPickOutfits => 'Outfits wählen (2–4)';

  @override
  String get pollResultsPending =>
      'Die Ergebnisse werden vom Server berechnet, wenn die Abstimmung endet.';

  @override
  String pollResultsTotal(Object n) {
    return 'Stimmen insgesamt: $n';
  }

  @override
  String get pollTitle => 'Frage';

  @override
  String get pollVote => 'Dafür stimmen';

  @override
  String get pollVoted => 'Deine Stimme wurde gespeichert.';

  @override
  String pollVotes(Object n) {
    return '$n Stimmen';
  }

  @override
  String get pollYourVote => 'Deine Stimme';

  @override
  String get premiumActivated =>
      'Premium wurde vom Server bestätigt und ist aktiv.';

  @override
  String get premiumBuy => 'Abonnieren';

  @override
  String get premiumErrNetwork =>
      'Keine Verbindung; der Kauf wird später bestätigt.';

  @override
  String get premiumErrNotConfigured =>
      'Die Abo-Bestätigung ist in dieser Version nicht auf dem Server eingerichtet.';

  @override
  String get premiumErrOtherAccount =>
      'Dieser Kauf ist mit einem anderen Konto verknüpft.';

  @override
  String get premiumErrSignIn =>
      'Melde dich an, um zu kaufen oder wiederherzustellen.';

  @override
  String get premiumErrStore =>
      'Der Store-Vorgang konnte nicht abgeschlossen werden.';

  @override
  String get premiumErrUnknownProduct => 'Dieses Produkt ist nicht bekannt.';

  @override
  String get premiumErrVerify =>
      'Der Kauf konnte nicht bestätigt werden; Premium wurde nicht aktiviert. Der Store sendet ihn erneut.';

  @override
  String get premiumFreeForever =>
      'Kleidung und Outfits hinzufügen, Kalender, Basisstatistik, Einkaufsliste und alle Funktionen auf dem Gerät sind kostenlos und unbegrenzt.';

  @override
  String get premiumManage => 'Abo verwalten / kündigen';

  @override
  String get premiumNotActive =>
      'Der Kauf wurde gespeichert, das Abo ist aber gerade nicht aktiv.';

  @override
  String get premiumNoteAdult =>
      'Käufe erfolgen nur über das Konto eines Erwachsenen.';

  @override
  String get premiumNoteData =>
      'Endet Premium, werden deine Daten nicht gelöscht; du kannst sie ansehen und exportieren, nur neue kostenpflichtige Aktionen stoppen.';

  @override
  String get premiumNoteNoAds => 'Die App enthält keine Werbung.';

  @override
  String get premiumPending =>
      'Deine Zahlung steht aus. Premium wird erst nach Bestätigung durch den Store aktiviert.';

  @override
  String get premiumRestore => 'Käufe wiederherstellen';

  @override
  String get premiumRestored => 'Dein Abostatus wurde vom Server aktualisiert.';

  @override
  String get premiumSignIn =>
      'Für ein Abo brauchst du ein Konto. Als Gast kannst du alle kostenlosen Funktionen weiter nutzen.';

  @override
  String get premiumStatusActive => 'Premium ist aktiv';

  @override
  String get premiumStatusFree => 'Kostenloser Plan';

  @override
  String get premiumStoreTerms =>
      'Preis, Testzeitraum und Verlängerung zeigt der Store auf dem Zahlungsbildschirm. Du kannst jederzeit im Store kündigen.';

  @override
  String get premiumStoreUnavailable =>
      'Abo-Produkte können gerade nicht aus dem Store geladen werden oder sind in dieser Version nicht eingerichtet. Kein Preis, kein Kauf möglich.';

  @override
  String get premiumTableChat => 'KI-Stilchat';

  @override
  String get premiumTableFree => 'Kostenlos';

  @override
  String premiumTableLimits(Object d, Object m) {
    return '$d/Tag · $m/Monat';
  }

  @override
  String get premiumTableLocal => 'Funktionen auf dem Gerät';

  @override
  String get premiumTableNote =>
      'Serverlimits kommen aus der Serverkonfiguration und können sich ändern; dein aktuelles Restkontingent steht bei jeder Funktion.';

  @override
  String get premiumTablePremium => 'Premium';

  @override
  String get premiumTableRecognition => 'Kleidungserkennung auf dem Server';

  @override
  String get premiumTableTryOn => 'Virtuelle Anprobe';

  @override
  String get premiumTableUnlimitedLocal => 'Kostenlos';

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
  String quotaDay(Object n) {
    return 'Heute noch $n';
  }

  @override
  String quotaMonth(Object n) {
    return 'Diesen Monat noch $n';
  }

  @override
  String quotaReset(Object date) {
    return 'Erneuerung: $date';
  }

  @override
  String get quotaUnknown => 'Restkontingent noch unbekannt';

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
  String get settingsLanguageSystem => 'Gerätesprache';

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
  String get sizesAddBrand => 'Größe hinzufügen';

  @override
  String get sizesBrand => 'Marke';

  @override
  String get sizesCategory => 'Kategorie';

  @override
  String get sizesFit => 'Wie saß es?';

  @override
  String get sizesFitGood => 'Passt gut';

  @override
  String get sizesFitLarge => 'Zu groß';

  @override
  String get sizesFitSmall => 'Zu klein';

  @override
  String get sizesHistory => 'Größenverlauf nach Marke / Kategorie';

  @override
  String get sizesHistoryEmpty => 'Noch keine Einträge.';

  @override
  String get sizesIntro =>
      'Speichere deinen Größenverlauf und bei Bedarf deine Maße. Die Daten bleiben auf diesem Gerät.';

  @override
  String get sizesInvalid => 'Gib einen gültigen Wert ein.';

  @override
  String get sizesMChest => 'Brustumfang';

  @override
  String get sizesMFoot => 'Fußlänge';

  @override
  String get sizesMHeight => 'Körpergröße';

  @override
  String get sizesMHips => 'Hüftumfang';

  @override
  String get sizesMInseam => 'Innenbeinlänge';

  @override
  String get sizesMShoulder => 'Schulterbreite';

  @override
  String get sizesMWaist => 'Taillenumfang';

  @override
  String get sizesMeasurements => 'Maße';

  @override
  String get sizesMeasurementsOptional =>
      'Ganz freiwillig; du kannst sie jederzeit löschen.';

  @override
  String get sizesNoGuarantee =>
      'Dieser Ratgeber zeigt nur deinen eigenen Verlauf; für die Größe eines gekauften Teils gibt es keine Garantie. Marken fallen unterschiedlich aus.';

  @override
  String get sizesNotSet => 'Nicht angegeben';

  @override
  String get sizesSize => 'Größe';

  @override
  String get sizesSizeHint => 'z. B. M, 38, 42';

  @override
  String get sizesSystem => 'Größensystem';

  @override
  String get sizesUsual => 'Deine übliche Größe';

  @override
  String get sizesUsualNone =>
      'Füge Größen mit Kategorie und „passt gut“ hinzu, um hier eine Übersicht zu sehen.';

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
  String get stats2ByCategory => 'Getragen nach Art';

  @override
  String get stats2ByColor => 'Getragen nach Farbfamilie';

  @override
  String get stats2CostPerWear => 'Kosten pro Tragen';

  @override
  String stats2CpwAvg(Object value) {
    return 'Durchschnitt: $value';
  }

  @override
  String get stats2CpwNone =>
      'Dafür brauchst du Teile mit Preis, die mindestens einmal getragen wurden.';

  @override
  String stats2CpwNote(Object priced, Object total) {
    return 'Bei $priced von $total Teilen ist der Preis bekannt; nur diese zählen.';
  }

  @override
  String get stats2DataNote =>
      'Alle Zahlen stammen nur aus deinen echten Einträgen auf diesem Gerät; keine Schätzungen oder Beispieldaten.';

  @override
  String get stats2Monthly => 'Monatlich getragen (letzte 12 Monate)';

  @override
  String get stats2MostUsed => 'Am häufigsten getragen';

  @override
  String get stats2NoWears =>
      'Noch keine Trage-Einträge. Sie erscheinen, sobald du im Kalender ein Outfit als getragen bestätigst.';

  @override
  String get stats2Yearly => 'Jährlich getragen';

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
  String get style2AvoidedColors => 'Farben, die du meidest';

  @override
  String get style2AvoidedColorsHint =>
      'Teile in diesen Farben werden bei strengen Regeln nicht vorgeschlagen und verlieren bei flexiblen Regeln Punkte.';

  @override
  String get style2AvoidedMaterials => 'Materialien, die du meidest';

  @override
  String get style2City => 'Deine Stadt';

  @override
  String get style2CityHint =>
      'Wird als Standardstadt für manuelles Wetter genutzt; keine Standortberechtigung nötig.';

  @override
  String get style2EditBasic => 'Stile und Lieblingsfarben bearbeiten';

  @override
  String get style2FavMaterials => 'Materialien, die du magst';

  @override
  String get style2Intro =>
      'Lege fest, wie Vorschläge entstehen. Deine Einstellungen bleiben auf diesem Gerät und lassen sich jederzeit zurücksetzen.';

  @override
  String get style2Learning => 'Lernen';

  @override
  String style2LearningCount(Object n) {
    return 'Gespeichertes Feedback: $n';
  }

  @override
  String get style2LearningDesc =>
      'Nur ausdrücklich gegebene Bewertungen werden genutzt; ausgeschaltet wird kein Feedback gespeichert.';

  @override
  String get style2LearningToggle => 'Aus meinem Feedback lernen';

  @override
  String get style2LengthUnit => 'Länge';

  @override
  String get style2MaterialCashmere => 'Kaschmir';

  @override
  String get style2MaterialCotton => 'Baumwolle';

  @override
  String get style2MaterialDenim => 'Denim';

  @override
  String get style2MaterialFleece => 'Fleece';

  @override
  String get style2MaterialKnit => 'Strick';

  @override
  String get style2MaterialLeather => 'Leder';

  @override
  String get style2MaterialLinen => 'Leinen';

  @override
  String get style2MaterialNylon => 'Nylon';

  @override
  String get style2MaterialPolyester => 'Polyester';

  @override
  String get style2MaterialSilk => 'Seide';

  @override
  String get style2MaterialSuede => 'Wildleder';

  @override
  String get style2MaterialSyntheticLeather => 'Kunstleder';

  @override
  String get style2MaterialViscose => 'Viskose';

  @override
  String get style2MaterialWool => 'Wolle';

  @override
  String get style2MaterialsNote =>
      'Das Material wird nur genutzt, wenn es beim Teil eingetragen ist.';

  @override
  String get style2Reset => 'Gelerntes zurücksetzen';

  @override
  String get style2ResetConfirm => 'Zurücksetzen';

  @override
  String get style2ResetDone => 'Gelerntes zurückgesetzt';

  @override
  String get style2ResetMessage =>
      'Alle deine Bewertungen werden gelöscht. Vorlieben und Outfits bleiben erhalten.';

  @override
  String get style2SizeSystem => 'Größensystem';

  @override
  String get style2Strictness => 'Regel-Flexibilität';

  @override
  String get style2StrictnessRelaxed => 'Flexibel';

  @override
  String get style2StrictnessRelaxedDesc =>
      'Diese Regeln senken nur die Punktzahl; du siehst mehr und mutigere Outfits.';

  @override
  String get style2StrictnessStrict => 'Streng';

  @override
  String get style2StrictnessStrictDesc =>
      'Farbharmonie, Anlass und Gemiedenes sind feste Regeln.';

  @override
  String get style2TempUnit => 'Temperatur';

  @override
  String get style2UnitC => '°C';

  @override
  String get style2UnitCm => 'cm';

  @override
  String get style2UnitF => '°F';

  @override
  String get style2UnitIn => 'Zoll';

  @override
  String get style2UnitKg => 'kg';

  @override
  String get style2UnitLb => 'lb';

  @override
  String get style2Units => 'Größensystem und Einheiten';

  @override
  String get style2WeightUnit => 'Gewicht';

  @override
  String get suggest2Disclaimer =>
      'Die Punktzahl zeigt, wie gut das Outfit zu den Regeln passt; sie bewertet nie dich oder dein Aussehen. Die letzte Entscheidung liegt immer bei dir.';

  @override
  String get suggest2Dislike => 'Gefällt mir nicht';

  @override
  String get suggest2FeedbackDisliked =>
      'Danke; dieses Outfit wird nicht mehr vorgeschlagen.';

  @override
  String get suggest2FeedbackLearningOff =>
      'Lernen ist aus; das Feedback wurde nicht gespeichert. Du kannst es im Stilprofil einschalten.';

  @override
  String get suggest2FeedbackLiked =>
      'Danke; ähnliche Vorschläge werden höher eingestuft.';

  @override
  String get suggest2Intro =>
      'Vorschläge entstehen auf diesem Gerät aus den sauberen Teilen deines Kleiderschranks und werden nach klaren Regeln für Wetter, Anlass, Stimmung und deine Vorlieben bewertet. Du kannst Teile fixieren und einzelne Teile tauschen.';

  @override
  String get suggest2Like => 'Gefällt mir';

  @override
  String get suggest2Lock => 'Dieses Teil fixieren';

  @override
  String get suggest2LockPick => 'Teil auswählen, das du tragen willst';

  @override
  String get suggest2Locked => 'Fixierte Teile';

  @override
  String suggest2MissingFiltered(Object slot) {
    return 'Nach deinen Vorlieben und Regeln bleibt kein Teil übrig: $slot. Im Stilprofil kannst du die Regeln lockern.';
  }

  @override
  String get suggest2MissingLockBodyConflict =>
      'Ein Einteiler kann nicht zusammen mit Ober- oder Unterteil fixiert werden.';

  @override
  String suggest2MissingLockConflict(Object slot) {
    return 'Zwei Teile können nicht im selben Platz fixiert werden: $slot.';
  }

  @override
  String get suggest2MissingNoMore =>
      'Es gibt keine weiteren gültigen Outfits.';

  @override
  String get suggest2More => 'Andere Vorschläge zeigen';

  @override
  String suggest2OneFiveCount(Object n) {
    return '$n verschiedene Outfits';
  }

  @override
  String get suggest2OneFiveFewer =>
      'So viele gültige Outfits ergeben sich aus deinen sauberen, passenden Teilen.';

  @override
  String get suggest2OneFiveIntro =>
      'Wähle ein Teil, und bis zu fünf verschiedene Outfits werden darum zusammengestellt. Gibt es nicht genug gültige, werden weniger gezeigt.';

  @override
  String get suggest2OneFivePick => 'Teil auswählen';

  @override
  String get suggest2ReasonColor => 'Farben';

  @override
  String get suggest2ReasonComfort => 'Nicht bequem';

  @override
  String get suggest2ReasonOccasion => 'Passt nicht zum Anlass';

  @override
  String get suggest2ReasonOther => 'Sonstiges';

  @override
  String get suggest2ReasonStyle => 'Nicht mein Stil';

  @override
  String get suggest2ReasonTitle => 'Warum nicht?';

  @override
  String get suggest2ReasonWeather => 'Passt nicht zum Wetter';

  @override
  String get suggest2RefreshIntro =>
      'Behalte die Basis eines früheren Outfits und sieh Alternativen für Schuhe, Oberbekleidung und Accessoires.';

  @override
  String get suggest2RefreshNone =>
      'Keine passende saubere Alternative für diesen Platz.';

  @override
  String get suggest2RefreshSaveVariant => 'Variante speichern';

  @override
  String get suggest2ReplaceIntro =>
      'Tausche ein einzelnes Teil in einem gespeicherten Outfit; die anderen bleiben und Alternativen werden neu bewertet.';

  @override
  String get suggest2ReplaceNone =>
      'Keine andere saubere Option passt zu den übrigen Teilen.';

  @override
  String get suggest2ReplacePiece => 'Dieses Teil tauschen';

  @override
  String get suggest2ReplaceRemoved =>
      'Dieses Outfit enthält ein Teil, das nicht mehr im Schrank ist; bearbeite zuerst das Outfit.';

  @override
  String get suggest2ReplaceResult => 'Neues Outfit';

  @override
  String get suggest2ReplaceSaveNew => 'Als neues Outfit speichern';

  @override
  String suggest2ReplaceTitle(Object slot) {
    return 'Alternativen: $slot';
  }

  @override
  String get suggest2ReplaceUpdate => 'Dieses Outfit aktualisieren';

  @override
  String get suggest2ReplaceUpdateMsg =>
      'Die Teile des Outfits ändern sich. Frühere Kalenderpläne behalten ihre gespeicherte Ansicht.';

  @override
  String get suggest2ReplaceWhich => 'Welches Teil möchtest du tauschen?';

  @override
  String get suggest2Restart => 'Von vorn';

  @override
  String get suggest2ScoreAvoidedColor =>
      'Enthält eine Farbe, die du meidest (flexible Regel).';

  @override
  String get suggest2ScoreAvoidedColorLocked =>
      'Das fixierte Teil hat eine Farbe, die du meidest.';

  @override
  String get suggest2ScoreAvoidedMaterial =>
      'Enthält ein Material, das du meidest (flexible Regel).';

  @override
  String suggest2ScoreDressCode(Object code, Object event) {
    return '$event · Dresscode: $code.';
  }

  @override
  String get suggest2ScoreFavColor => 'Enthält deine Lieblingsfarben.';

  @override
  String get suggest2ScoreFavMaterial => 'Materialien, die du magst.';

  @override
  String get suggest2ScoreFavorites => 'Enthält deine Lieblingsteile.';

  @override
  String suggest2ScoreLabel(Object score) {
    return 'Punkte $score';
  }

  @override
  String get suggest2ScoreLearned =>
      'Anhand deiner früheren Bewertungen angepasst.';

  @override
  String get suggest2ScoreLikedBefore =>
      'Dieses Outfit hat dir schon gefallen.';

  @override
  String suggest2ScoreMood(Object mood) {
    return 'Passt zur gewählten Stimmung: $mood.';
  }

  @override
  String get suggest2ScoreNote =>
      'Die Punktzahl ist nur die Summe der obigen Bestandteile; nichts ist zufällig.';

  @override
  String suggest2ScoreOccasionMismatch(Object occasion) {
    return 'Einige Teile sind nicht für $occasion markiert.';
  }

  @override
  String get suggest2ScoreRecentRepeat =>
      'Dieses Set wurde kürzlich vorgeschlagen oder gespeichert.';

  @override
  String suggest2ScoreRotation(Object n) {
    return 'Die Teile wurden insgesamt $n-mal getragen; seltener getragene kommen zuerst.';
  }

  @override
  String get suggest2ScoreStyle => 'Passt zu den Stilen in deinem Profil.';

  @override
  String get suggest2ScoreWeatherHeavy => 'Schwere Teile bei heißem Wetter.';

  @override
  String get suggest2ScoreWeatherLight => 'Leichte Teile für heißes Wetter.';

  @override
  String get suggest2ScoreWeatherNoOuter =>
      'Keine Oberbekleidung bei kühlem oder kaltem Wetter.';

  @override
  String get suggest2ScoreWeatherOuter =>
      'Mit Oberbekleidung für kühles oder kaltes Wetter.';

  @override
  String get suggest2ScoreWeatherWarm => 'Warme Teile für kaltes Wetter.';

  @override
  String get suggest2ScoreWeatherWetBad => 'Schuhe nicht für Nässe geeignet.';

  @override
  String get suggest2ScoreWeatherWetGood =>
      'Teile, die für Nässe geeignet sind.';

  @override
  String get suggest2ScoreWeatherWindy =>
      'Teile, die bei Wind flattern können.';

  @override
  String get suggest2Unlock => 'Fixierung lösen';

  @override
  String suggest2ValidCount(Object n) {
    return '$n gültige Outfits';
  }

  @override
  String get suggest2WarnNoOuter =>
      'Es ist kalt, aber keine passende saubere Oberbekleidung ist verfügbar.';

  @override
  String get suggest2WhyScore => 'Warum diese Punktzahl?';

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
  String get supportNotConfigured =>
      'Für diese Version ist noch keine Support-E-Mail-Adresse hinterlegt. Nutze den Entwicklerkontakt auf der Store-Seite der App.';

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
  String syncBytes(Object size) {
    return 'Von diesem Gerät gesendete Daten: $size';
  }

  @override
  String get syncConflictApply => 'Auswahl übernehmen';

  @override
  String syncConflictCloud(Object v) {
    return 'Cloud: $v';
  }

  @override
  String get syncConflictDeleted =>
      'Löschung (auf einem Gerät gelöscht, auf einem anderen geändert)';

  @override
  String syncConflictDevice(Object v) {
    return 'Dieses Gerät: $v';
  }

  @override
  String syncConflictItem(Object name) {
    return 'Konflikt: $name';
  }

  @override
  String get syncConflictsTitle =>
      'Konflikte, die auf deine Entscheidung warten';

  @override
  String get syncConsentBody =>
      'Wenn du das aktivierst, werden deine Kleidungs-, Outfit-, Kalender-, Listen- und Einstellungsdaten in deinem Konto gesichert und mit deinen anderen Geräten synchronisiert. Diese Daten gehen nicht an KI oder Analysen. Du kannst es jederzeit ausschalten.';

  @override
  String get syncConsentTitle => 'Cloud-Sicherung';

  @override
  String get syncConsentToggle => 'In meinem Konto sichern und synchronisieren';

  @override
  String get syncErrorWifiRequired =>
      '„Nur WLAN“ ist aktiv und gerade gibt es keine WLAN-Verbindung.';

  @override
  String get syncGateNoConsent =>
      'Aktiviere zuerst die Zustimmung zur Cloud-Sicherung, um zu synchronisieren.';

  @override
  String syncLast(Object time) {
    return 'Letzte Synchronisierung: $time';
  }

  @override
  String get syncNever => 'Noch nicht synchronisiert.';

  @override
  String get syncNoteFairUse =>
      'Die Basissicherung ist kostenlos. Wird das Fair-Use-Limit überschritten, werden lokale Daten nicht gelöscht; nur neue Uploads stoppen.';

  @override
  String get syncNoteOffKeepsLocal =>
      'Wenn du die Sicherung ausschaltest, startet keine neue Synchronisierung; die Daten auf diesem Gerät bleiben erhalten.';

  @override
  String get syncNotePhotos =>
      'In dieser Version bleiben Kleidungsfotos nur auf diesem Gerät; in der Cloud werden die Angaben zu den Teilen gesichert.';

  @override
  String get syncNow => 'Jetzt synchronisieren';

  @override
  String syncQueue(Object failed, Object pending) {
    return 'Ausstehend: $pending · Fehlgeschlagen: $failed';
  }

  @override
  String syncReport(
    Object conflicts,
    Object merged,
    Object pulled,
    Object pushed,
  ) {
    return 'Letzter Lauf: $pushed gesendet, $pulled empfangen, $merged zusammengeführt, $conflicts Konflikte';
  }

  @override
  String get syncWifiOnly => 'Nur über WLAN synchronisieren';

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
  String get travelAddItem => 'Eintrag hinzufügen';

  @override
  String travelChecklist(Object packed, Object total) {
    return 'Packliste ($packed/$total)';
  }

  @override
  String get travelCreatePlan => 'Speichern und Plan erstellen';

  @override
  String travelDays(Object count) {
    return '$count Tage';
  }

  @override
  String get travelDecrease => 'Verringern';

  @override
  String get travelDestination => 'Zielort';

  @override
  String get travelEdit => 'Reise bearbeiten';

  @override
  String get travelEmptyBody =>
      'Füge eine Reise hinzu – wir planen Outfits für jeden Tag und eine Packliste aus den sauberen Teilen in deinem Kleiderschrank.';

  @override
  String get travelEmptyTitle => 'Noch keine Reisen';

  @override
  String get travelEvents => 'Aktivitäten';

  @override
  String get travelFewPieces => 'Abwechslung mit weniger Teilen';

  @override
  String get travelFewPiecesHelp =>
      'Wenn aktiv, werden dieselben Teile an verschiedenen Tagen wiederverwendet; wenn aus, werden möglichst viele verschiedene Teile gewählt.';

  @override
  String get travelGarmentRemoved => 'Gelöschtes Teil';

  @override
  String get travelIncrease => 'Erhöhen';

  @override
  String get travelItemName => 'Name';

  @override
  String get travelKind => 'Reiseart';

  @override
  String get travelKindBeach => 'Strand';

  @override
  String get travelKindBusiness => 'Geschäftlich';

  @override
  String get travelKindCamping => 'Camping';

  @override
  String get travelKindCity => 'Stadt';

  @override
  String get travelKindSki => 'Ski';

  @override
  String get travelLaundry => 'Waschmöglichkeit vorhanden';

  @override
  String travelLaundryHelp(Object days) {
    return 'Outfits wiederholen sich höchstens alle $days Tage.';
  }

  @override
  String get travelLimitInvalid => 'Gib ein gültiges Gewicht ein.';

  @override
  String get travelLuggageLimit => 'Gepäcklimit (kg)';

  @override
  String get travelLuggageLimitNote =>
      'Gib das Limit selbst ein – Airline-Regeln sind nicht in der App enthalten und werden nie geschätzt.';

  @override
  String get travelMaxTemp => 'Höchstwert °C';

  @override
  String get travelMinTemp => 'Tiefstwert °C';

  @override
  String travelMissingAdded(Object count) {
    return '$count Einträge zur Einkaufsliste hinzugefügt.';
  }

  @override
  String get travelMissingTitle =>
      'Fehlende Teile: keine passenden sauberen Teile im Kleiderschrank';

  @override
  String get travelMissingToShopping => 'Zur Einkaufsliste hinzufügen';

  @override
  String get travelName => 'Name der Reise';

  @override
  String get travelNew => 'Neue Reise';

  @override
  String get travelNoWeather =>
      'Keine Wetterbedingungen eingegeben – der Plan basiert auf Datum und Reiseart.';

  @override
  String get travelNotFound =>
      'Diese Reise wurde nicht gefunden oder gelöscht.';

  @override
  String get travelPacked => 'Eingepackt';

  @override
  String get travelPast => 'Vergangene Reisen';

  @override
  String get travelPlan => 'Outfits Tag für Tag';

  @override
  String get travelPlanNone =>
      'Es konnte kein Plan erstellt werden. Prüfe die fehlenden Teile oder ob deine Kleidung sauber ist.';

  @override
  String get travelQuantity => 'Anzahl';

  @override
  String get travelRain => 'Regen erwartet';

  @override
  String get travelRegenerate => 'Plan neu erstellen';

  @override
  String get travelRegenerated =>
      'Der Plan wurde anhand deines aktuellen Kleiderschranks neu erstellt.';

  @override
  String get travelReturn => 'Rückkehr: Getragenes markieren';

  @override
  String travelReturnConfirm(Object count) {
    return 'Rückkehr abschließen ($count schmutzig)';
  }

  @override
  String travelReturnDone(Object count) {
    return '$count Teile als schmutzig markiert.';
  }

  @override
  String get travelReturnIntro =>
      'Wähle die Teile, die du auf der Reise getragen hast. Nur die ausgewählten werden als schmutzig markiert; der Rest bleibt unverändert.';

  @override
  String get travelReturnNothing =>
      'Im Gepäck sind keine Teile aus deinem Kleiderschrank.';

  @override
  String get travelReturned => 'Zurück';

  @override
  String travelReturnedNote(Object count) {
    return 'Du bist von dieser Reise zurück; $count Teile wurden als getragen markiert.';
  }

  @override
  String get travelSetWeight => 'Gewicht eingeben';

  @override
  String get travelShare => 'Teilen';

  @override
  String get travelShareChecklist => 'Packliste:';

  @override
  String get travelShareCopy => 'Kopieren';

  @override
  String get travelShareNote =>
      'Nur der folgende Text wird geteilt, keine Fotos.';

  @override
  String get travelSharePreview => 'Vorschau zum Teilen';

  @override
  String get travelTempInvalid =>
      'Gib eine ganze Zahl zwischen -50 und 60 ein.';

  @override
  String get travelUpcoming => 'Geplant';

  @override
  String get travelWeather => 'Wetterbedingungen';

  @override
  String get travelWeatherManual =>
      'Es ist kein Wetterdienst verbunden. Du kannst die erwarteten Bedingungen selbst eingeben; leer gelassen werden Datum und Reiseart verwendet.';

  @override
  String travelWeatherSummary(Object max, Object min, Object season) {
    return 'Deine Angaben: $min…$max °C. Planungsjahreszeit: $season.';
  }

  @override
  String get travelWeight => 'Gepäckgewicht';

  @override
  String get travelWeightBlankUnknown => 'Leer lassen, wenn du es nicht weißt.';

  @override
  String get travelWeightG => 'Gewicht (g)';

  @override
  String travelWeightKnown(Object kg) {
    return 'Eingegebene Gewichte: $kg kg';
  }

  @override
  String travelWeightMissing(Object count, Object total) {
    return 'Bei $count von $total Einträgen fehlt das Gewicht – die tatsächliche Summe kann höher sein.';
  }

  @override
  String get travelWeightNote =>
      'Das Gewicht wird nur aus deinen Angaben berechnet; den Koffer selbst kannst du als eigenen Eintrag hinzufügen.';

  @override
  String travelWeightOver(Object limit) {
    return 'Die eingegebenen Gewichte überschreiten dein Limit von $limit kg.';
  }

  @override
  String travelWeightUncertain(Object limit) {
    return 'Die eingegebenen Gewichte liegen unter deinem Limit von $limit kg, aber wegen fehlender Gewichte ist das Ergebnis unsicher.';
  }

  @override
  String get travelWeightUnknown => 'kein Gewicht angegeben';

  @override
  String travelWeightWithin(Object limit) {
    return 'Alle Gewichte eingegeben – die Summe liegt innerhalb deines Limits von $limit kg.';
  }

  @override
  String get travelWind => 'Wind erwartet';

  @override
  String get tryonCancel => 'Abbrechen';

  @override
  String get tryonConsentDelete =>
      'Du kannst Eingabefoto und Ergebnis jederzeit löschen.';

  @override
  String get tryonConsentTitle => 'Foto-Upload für virtuelle Anprobe erlauben';

  @override
  String get tryonConsentTraining =>
      'Dein Foto wird nicht für Modelltraining oder Analysen verwendet.';

  @override
  String get tryonConsentUpload =>
      'Das gewählte Foto wird nur in den geschützten Bereich deines Kontos hochgeladen und an den Anprobe-Anbieter gesendet.';

  @override
  String get tryonCost =>
      'Jede Anprobe verbraucht 1 Guthaben. Schlägt sie fehl, läuft ab oder wird abgebrochen, wird es erstattet.';

  @override
  String get tryonDelete => 'Ergebnis löschen';

  @override
  String get tryonErrChild =>
      'Virtuelle Anprobe ist für Kinderprofile deaktiviert.';

  @override
  String get tryonErrConsent => 'Schalte zuerst die Anprobe-Erlaubnis ein.';

  @override
  String get tryonErrGarment =>
      'Dieses Teil ist nicht in deiner Cloud-Sicherung. Aktiviere zuerst die Cloud-Sicherung und synchronisiere.';

  @override
  String get tryonErrGeneric =>
      'Die Anprobe konnte nicht starten. Kein Guthaben verbraucht.';

  @override
  String get tryonErrNetwork => 'Keine Verbindung. Kein Guthaben verbraucht.';

  @override
  String get tryonErrNotConfigured =>
      'In dieser Version ist kein Anprobe-Anbieter eingerichtet. Kein Auftrag, kein Guthaben verbraucht, das Foto wurde gelöscht.';

  @override
  String get tryonErrQuota => 'Deine Anprobe-Guthaben sind aufgebraucht.';

  @override
  String get tryonErrSignIn => 'Melde dich für die virtuelle Anprobe an.';

  @override
  String get tryonErrUpload =>
      'Das Foto konnte nicht hochgeladen werden. Kein Guthaben verbraucht.';

  @override
  String get tryonFailedNote =>
      'Der Auftrag ist fehlgeschlagen; dein Guthaben wird erstattet.';

  @override
  String get tryonGarmentCloudNote =>
      'Der Server akzeptiert nur deine eigenen Teile aus der Cloud-Sicherung.';

  @override
  String get tryonGarmentPick => 'Teil auswählen';

  @override
  String get tryonGarmentTitle => 'Anzuprobierendes Teil';

  @override
  String get tryonPhotoChange => 'Foto ändern';

  @override
  String get tryonPhotoOwnConfirm =>
      'Dieses Foto zeigt mich; ich verwende kein fremdes Foto ohne Erlaubnis.';

  @override
  String get tryonPhotoPick => 'Eigenes Foto wählen';

  @override
  String get tryonPhotoTitle => 'Dein Foto';

  @override
  String get tryonRefunded => 'Dein Guthaben wurde erstattet.';

  @override
  String tryonRetentionDays(Object n) {
    return 'Foto und Ergebnis werden nach $n Tagen automatisch gelöscht.';
  }

  @override
  String get tryonSignIn => 'Die virtuelle Anprobe braucht ein Konto.';

  @override
  String get tryonStart => 'Anprobe starten';

  @override
  String get tryonStatusCancelled => 'Abgebrochen';

  @override
  String get tryonStatusDone => 'Fertig';

  @override
  String get tryonStatusFailed => 'Fehlgeschlagen';

  @override
  String get tryonStatusQueued => 'In der Warteschlange';

  @override
  String get tryonStatusRunning => 'Wird verarbeitet';

  @override
  String get tryonStatusUnknown => 'Status unbekannt';

  @override
  String get tryonWarnChild =>
      'Körperfotos und virtuelle Anprobe sind für Kinderprofile deaktiviert.';

  @override
  String get tryonWarnNoScore =>
      'Es gibt keine Bewertung von Körper, Aussehen oder Attraktivität.';

  @override
  String get tryonWarnOwnPhoto =>
      'Nutze nur dein eigenes Foto; lade keine fremden Fotos ohne Erlaubnis hoch.';

  @override
  String get tryonWarnRetention =>
      'Hochgeladenes Foto und Ergebnis werden begrenzt gespeichert und dann automatisch gelöscht; du kannst sie vorher selbst löschen.';

  @override
  String get tryonWarnSimulation =>
      'Das Ergebnis ist eine visuelle Simulation, keine Garantie für Größe oder Passform.';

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
  String get weatherAltNote =>
      'Bevor der aktuelle Plan ersetzt wird, wirst du um Bestätigung gebeten.';

  @override
  String get weatherAltTitle => 'Alternative Outfits';

  @override
  String get weatherCalendarIntro =>
      'Trage die Bedingungen für die nächsten 7 Tage ein. Passt ein geplantes Outfit nicht zum Wetter, wird eine Alternative vorgeschlagen; dein Plan ändert sich nie ohne deine Zustimmung.';

  @override
  String get weatherCity => 'Stadt';

  @override
  String get weatherDialogHint =>
      'Gespeichert wird nur, was du einträgst; es ist keine Vorhersage. Leere Felder werden ignoriert.';

  @override
  String get weatherDialogTitle => 'Wetterbedingungen';

  @override
  String get weatherEnter => 'Eintragen';

  @override
  String get weatherInvalid => 'Gib einen gültigen Wert ein.';

  @override
  String get weatherNoAlt =>
      'Keine passende Alternative für diese Bedingungen.';

  @override
  String get weatherNoProvider =>
      'In dieser Version gibt es keine Live-Vorhersage; du trägst die Bedingungen ein, und die Vorschläge richten sich danach.';

  @override
  String get weatherNotSet => 'Kein Wetter eingetragen';

  @override
  String get weatherPlanOk =>
      'Das geplante Outfit passt zu diesen Bedingungen.';

  @override
  String get weatherPrecip => 'Niederschlag';

  @override
  String get weatherPrecipNone => 'Kein Niederschlag';

  @override
  String get weatherPrecipRain => 'Regen';

  @override
  String get weatherPrecipSnow => 'Schnee';

  @override
  String weatherSourceManual(Object time) {
    return 'Manuell eingetragen · $time';
  }

  @override
  String weatherSourceManualPlace(Object place, Object time) {
    return '$place · manuell eingetragen · $time';
  }

  @override
  String get weatherSuggestAlt => 'Wettergerechte Alternative vorschlagen';

  @override
  String get weatherTempC => 'Temperatur (°C)';

  @override
  String get weatherTempF => 'Temperatur (°F)';

  @override
  String get weatherWind => 'Wind (km/h)';

  @override
  String weatherWindValue(Object v) {
    return 'Wind $v km/h';
  }

  @override
  String weekApplied(Object n, Object s) {
    return '$n Tage geplant, $s übersprungen.';
  }

  @override
  String weekApply(Object n) {
    return 'Die $n gewählten Tage planen';
  }

  @override
  String get weekApplyNote =>
      'Nur angehakte freie Tage werden geplant; inzwischen geplante Tage werden übersprungen.';

  @override
  String get weekEditDay => 'Diesen Tag bearbeiten';

  @override
  String get weekIntro =>
      'Erhalte mit einem Tipp Vorschläge für freie Tage; dieselben Teile werden möglichst nicht wiederholt. Geplante Tage bleiben unverändert.';

  @override
  String get weekNext => 'Nächste Woche';

  @override
  String get weekNoProposal => 'Kein gültiges Outfit für diesen Tag.';

  @override
  String get weekOther => 'Andere';

  @override
  String weekOutfitName(Object date) {
    return 'Plan · $date';
  }

  @override
  String get weekPast => 'Vergangener Tag';

  @override
  String get weekPropose => 'Für freie Tage vorschlagen';

  @override
  String get weekReplaceConfirm => 'Ersetzen';

  @override
  String weekReplaceMessage(Object date) {
    return 'Für $date gibt es bereits einen Plan. Durch das neue Outfit ersetzen?';
  }

  @override
  String get weekReplaceTitle => 'Plan ersetzen?';

  @override
  String get weekRepropose => 'Erneut vorschlagen';

  @override
  String get weekThis => 'Diese Woche';
}
