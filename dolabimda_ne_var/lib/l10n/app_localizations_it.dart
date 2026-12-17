// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get accountDelete => 'Elimina account';

  @override
  String get accountDeleteBody =>
      'Il tuo account e i dati identificativi vengono eliminati definitivamente. Puoi anche scegliere di eliminare i dati locali su questo dispositivo.';

  @override
  String get accountDeleteConfirm =>
      'Il tuo account verrà eliminato definitivamente. L\'operazione non può essere annullata.';

  @override
  String get accountDeleted => 'Account eliminato';

  @override
  String get accountDeletedLocalQuestion =>
      'Eliminare anche i dati locali di questo account su questo dispositivo?';

  @override
  String get accountGuestBody =>
      'Stai usando l\'app come ospite. Con un account puoi trasferire il tuo armadio in sicurezza; in questa versione i dati restano comunque sul tuo dispositivo.';

  @override
  String get accountReauthBody =>
      'Per la tua sicurezza, inserisci di nuovo la password.';

  @override
  String get accountReauthTitle => 'Conferma la tua identità';

  @override
  String get accountResetPassword => 'Invia link per reimpostare la password';

  @override
  String get accountSignOut => 'Esci';

  @override
  String get accountSignOutBody =>
      'Dopo l\'uscita, il tuo armadio resta su questo dispositivo collegato al tuo account e ricompare quando accedi di nuovo. Passi alla modalità ospite; gli altri account non possono vedere questi dati.';

  @override
  String get accountSignOutDeleteLocal =>
      'Elimina anche i dati di questo account su questo dispositivo';

  @override
  String get accountSignedOut => 'Disconnessione effettuata.';

  @override
  String get accountVerified => 'Email verificata';

  @override
  String get appCompany => 'Magic Lumos Software';

  @override
  String get appName => 'ClosetNexa';

  @override
  String get appNameShort => 'ClosetNexa';

  @override
  String get appSlogan => 'Il tuo armadio. Il tuo stile. Il tuo mondo.';

  @override
  String get authEmail => 'Email';

  @override
  String get authErrorAccountExistsWithDifferentCredential =>
      'Questa email è registrata con un altro metodo di accesso. Usa quel metodo.';

  @override
  String get authErrorCancelled => 'L\'operazione è stata annullata.';

  @override
  String get authErrorEmailInUse =>
      'Esiste già un account con questa email. Prova ad accedere.';

  @override
  String get authErrorGoogleFailed =>
      'Impossibile completare l\'accesso con Google. Riprova o usa l\'email.';

  @override
  String get authErrorInvalidEmail => 'Inserisci un indirizzo email valido.';

  @override
  String get authErrorNetwork =>
      'Nessuna connessione a internet. Controlla la connessione e riprova.';

  @override
  String get authErrorNotConfigured =>
      'Il servizio account non è configurato in questa build. Puoi usare l\'app come ospite.';

  @override
  String get authErrorNotVerified =>
      'La tua email non è ancora verificata. Controlla la posta in arrivo (e la cartella spam).';

  @override
  String get authErrorRequiresRecentLogin =>
      'Per la tua sicurezza, accedi di nuovo prima di questa operazione.';

  @override
  String get authErrorTooManyRequests => 'Troppi tentativi. Riprova più tardi.';

  @override
  String get authErrorUnknown =>
      'Si è verificato un errore imprevisto. Riprova.';

  @override
  String get authErrorUserDisabled => 'Questo account è stato disattivato.';

  @override
  String get authErrorUserNotFound =>
      'Nessun account trovato per questa email.';

  @override
  String get authErrorWeakPassword =>
      'La password deve avere almeno 8 caratteri, con una lettera e un numero.';

  @override
  String get authErrorWrongCredentials => 'Email o password errate.';

  @override
  String get authForgot => 'Password dimenticata';

  @override
  String get authGoogle => 'Continua con Google';

  @override
  String get authHaveAccount => 'Hai un account? Accedi';

  @override
  String get authHidePassword => 'Nascondi password';

  @override
  String get authMigrateBody =>
      'Hai capi, outfit e piani salvati come ospite su questo dispositivo. Vuoi trasferirli su questo account? Le foto identiche non verranno duplicate.';

  @override
  String authMigrateDone(Object count) {
    return 'Trasferimento completato ($count elementi).';
  }

  @override
  String get authMigrateFailed =>
      'Trasferimento non riuscito; nessun dato è stato modificato.';

  @override
  String get authMigrateKeep => 'Tieni separati';

  @override
  String get authMigrateTitle => 'Trasferire l\'armadio ospite?';

  @override
  String get authMigrateTransfer => 'Trasferisci';

  @override
  String get authName => 'Nome';

  @override
  String get authNoAccount => 'Non hai un account? Registrati';

  @override
  String get authOr => 'oppure';

  @override
  String get authPassword => 'Password';

  @override
  String get authPasswordConfirm => 'Conferma password';

  @override
  String get authPasswordMismatch => 'Le password non corrispondono.';

  @override
  String get authPasswordRule =>
      'Almeno 8 caratteri, con una lettera e un numero.';

  @override
  String get authResetBody =>
      'Inserisci la tua email; se hai un account ti invieremo un link per reimpostare la password.';

  @override
  String get authResetSend => 'Invia link';

  @override
  String get authResetSent =>
      'Se esiste un account, è stato inviato un link di reimpostazione all\'email.';

  @override
  String get authShowPassword => 'Mostra password';

  @override
  String get authSignUpPrivacyNote =>
      'Il tuo account serve solo a verificare la tua identità. In questa versione il tuo armadio resta su questo dispositivo e non viene caricato.';

  @override
  String authVerifyBody(Object email) {
    return 'Abbiamo inviato un link di verifica a $email. Dopo averlo aperto, tocca il pulsante qui sotto.';
  }

  @override
  String get authVerifyCheck => 'Ho verificato';

  @override
  String get authVerifyLater => 'Più tardi';

  @override
  String get authVerifyLaterNote =>
      'Puoi usare il tuo armadio senza verifica; completala più tardi dal Profilo.';

  @override
  String get authVerifyOk => 'La tua email è verificata.';

  @override
  String get authVerifyResend => 'Reinvia link';

  @override
  String authVerifyResendWait(Object s) {
    return 'Reinvia tra ${s}s';
  }

  @override
  String get authVerifySent => 'Email di verifica inviata.';

  @override
  String get calendarChangeOutfit => 'Cambia outfit';

  @override
  String get calendarConfirmWorn => 'Conferma come indossato';

  @override
  String get calendarDayEmpty => 'Nessun piano per questo giorno';

  @override
  String get calendarInvalidDate => 'La data non è valida.';

  @override
  String get calendarMonth => 'Mese';

  @override
  String get calendarMore => 'Altri strumenti del calendario';

  @override
  String get calendarNext => 'Successivo';

  @override
  String get calendarNoPlan => 'Nessun piano';

  @override
  String get calendarOpenToday => 'Piano di oggi';

  @override
  String get calendarOutfitRemoved =>
      'Questo outfit è stato eliminato; viene mostrata la copia salvata.';

  @override
  String get calendarPickOutfit => 'Scegli un outfit salvato';

  @override
  String calendarPlannedFor(Object date) {
    return 'Pianificato per $date';
  }

  @override
  String get calendarPrevious => 'Precedente';

  @override
  String get calendarReminder => 'Promemoria del piano';

  @override
  String calendarReminderAt(Object time) {
    return 'Impostato per le $time';
  }

  @override
  String calendarReminderBody(Object name) {
    return 'Il tuo outfit pianificato: $name';
  }

  @override
  String get calendarReminderHint =>
      'Facoltativo; attivandolo verrà chiesto il permesso per le notifiche.';

  @override
  String get calendarReminderPast =>
      'Non puoi impostare un promemoria per un orario passato.';

  @override
  String get calendarReminderPermission =>
      'I promemoria richiedono il permesso per le notifiche. Puoi concederlo nelle impostazioni del dispositivo; senza, non verrà inviata alcuna notifica.';

  @override
  String get calendarReminderSet => 'Promemoria impostato';

  @override
  String get calendarReminderTitle => 'L\'outfit di oggi';

  @override
  String get calendarReminderTime => 'Orario promemoria';

  @override
  String get calendarRemovePlan => 'Rimuovi piano';

  @override
  String get calendarRemovePlanMessage =>
      'Il piano di questo giorno verrà rimosso. L\'outfit non viene eliminato.';

  @override
  String get calendarRemovePlanWornMessage =>
      'Rimuovendo il piano annulli anche gli utilizzi registrati per questo giorno.';

  @override
  String get calendarStatusPlanned => 'Pianificato';

  @override
  String get calendarStatusWorn => 'Indossato';

  @override
  String get calendarUndoWorn => 'Annulla conferma di utilizzo';

  @override
  String get calendarWeek => 'Settimana';

  @override
  String get calendarWornDone =>
      'Segnato come indossato; conteggi di utilizzo aggiornati.';

  @override
  String get calendarWornFuture =>
      'Potrai confermarlo come indossato quando arriverà il giorno.';

  @override
  String get calendarWornLocked =>
      'Un piano indossato non può essere modificato; annulla prima la conferma.';

  @override
  String get catAccessories => 'Altri accessori';

  @override
  String get catBags => 'Borse';

  @override
  String get catBelts => 'Cinture';

  @override
  String get catBottoms => 'Pantaloni e gonne';

  @override
  String get catBottomsJeans => 'Jeans';

  @override
  String get catBottomsLeggings => 'Leggings';

  @override
  String get catBottomsShorts => 'Shorts';

  @override
  String get catBottomsTrousers => 'Pantaloni';

  @override
  String get catDresses => 'Abiti';

  @override
  String get catJewelry => 'Gioielli';

  @override
  String get catJumpsuits => 'Jumpsuit';

  @override
  String get catOuterwear => 'Capispalla';

  @override
  String get catOuterwearBlazer => 'Blazer';

  @override
  String get catOuterwearCoat => 'Cappotto';

  @override
  String get catOuterwearJacket => 'Giacca';

  @override
  String get catOuterwearTrench => 'Trench';

  @override
  String get catScarves => 'Sciarpe';

  @override
  String get catShoes => 'Scarpe';

  @override
  String get catShoesBoots => 'Stivali';

  @override
  String get catShoesFlats => 'Ballerine';

  @override
  String get catShoesHeels => 'Tacchi';

  @override
  String get catShoesLoafers => 'Mocassini';

  @override
  String get catShoesSandals => 'Sandali';

  @override
  String get catShoesSneakers => 'Sneakers';

  @override
  String get catSkirts => 'Gonne';

  @override
  String get catSuits => 'Completi';

  @override
  String get catTies => 'Cravatte';

  @override
  String get catTops => 'Top';

  @override
  String get catTopsBlouse => 'Camicetta';

  @override
  String get catTopsCardigan => 'Cardigan';

  @override
  String get catTopsShirt => 'Camicia';

  @override
  String get catTopsSweater => 'Maglione';

  @override
  String get catTopsTshirt => 'T-shirt';

  @override
  String get catWatches => 'Orologi';

  @override
  String get colorBeige => 'Beige';

  @override
  String get colorBlack => 'Nero';

  @override
  String get colorBlue => 'Blu';

  @override
  String get colorBrown => 'Marrone';

  @override
  String get colorBurgundy => 'Bordeaux';

  @override
  String get colorCamel => 'Cammello';

  @override
  String get colorCharcoal => 'Antracite';

  @override
  String get colorCobalt => 'Blu cobalto';

  @override
  String get colorCopper => 'Rame';

  @override
  String get colorCoral => 'Corallo';

  @override
  String get colorCream => 'Panna';

  @override
  String get colorDenim => 'Blu denim';

  @override
  String get colorEmerald => 'Smeraldo';

  @override
  String get colorFuchsia => 'Fucsia';

  @override
  String get colorGold => 'Oro';

  @override
  String get colorGreen => 'Verde';

  @override
  String get colorGrey => 'Grigio';

  @override
  String get colorIndigo => 'Indaco';

  @override
  String get colorKhaki => 'Kaki';

  @override
  String get colorLavender => 'Lavanda';

  @override
  String get colorLightblue => 'Azzurro';

  @override
  String get colorLightgrey => 'Grigio chiaro';

  @override
  String get colorLilac => 'Lilla';

  @override
  String get colorMint => 'Menta';

  @override
  String get colorMustard => 'Senape';

  @override
  String get colorNavy => 'Blu navy';

  @override
  String get colorOlive => 'Verde oliva';

  @override
  String get colorOrange => 'Arancione';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorPowderpink => 'Rosa cipria';

  @override
  String get colorPurple => 'Viola';

  @override
  String get colorRed => 'Rosso';

  @override
  String get colorSalmon => 'Salmone';

  @override
  String get colorSilver => 'Argento';

  @override
  String get colorTaupe => 'Tortora';

  @override
  String get colorTeal => 'Verde petrolio';

  @override
  String get colorTerracotta => 'Terracotta';

  @override
  String get colorTurquoise => 'Turchese';

  @override
  String get colorWhite => 'Bianco';

  @override
  String get colorYellow => 'Giallo';

  @override
  String get colorfamilyBlue => 'Blu';

  @override
  String get colorfamilyBrown => 'Marroni';

  @override
  String get colorfamilyGreen => 'Verdi';

  @override
  String get colorfamilyNeutral => 'Neutri';

  @override
  String get colorfamilyOrange => 'Arancioni';

  @override
  String get colorfamilyPink => 'Rosa';

  @override
  String get colorfamilyPurple => 'Viola';

  @override
  String get colorfamilyRed => 'Rossi';

  @override
  String get colorfamilyYellow => 'Gialli';

  @override
  String get comingSoonBody =>
      'Questa funzione sarà disponibile in un prossimo aggiornamento.';

  @override
  String get comingSoonInterest => 'Mi interessa';

  @override
  String get comingSoonInterestHint =>
      'Questa scelta viene salvata solo su questo dispositivo e non viene inviata altrove.';

  @override
  String get comingSoonInterestRemovedSnack => 'Interesse rimosso.';

  @override
  String get comingSoonInterestSaved => 'Interesse salvato';

  @override
  String get comingSoonInterestSnack =>
      'Il tuo interesse è stato salvato su questo dispositivo.';

  @override
  String get comingSoonLabel => 'In arrivo';

  @override
  String get commonAdd => 'Aggiungi';

  @override
  String get commonApply => 'Applica';

  @override
  String get commonBack => 'Indietro';

  @override
  String get commonCancel => 'Annulla';

  @override
  String get commonClear => 'Cancella';

  @override
  String get commonClose => 'Chiudi';

  @override
  String get commonComingSoon => 'In arrivo';

  @override
  String get commonContinue => 'Continua';

  @override
  String get commonDelete => 'Elimina';

  @override
  String get commonDeleted => 'Eliminato';

  @override
  String get commonDone => 'Fatto';

  @override
  String get commonEdit => 'Modifica';

  @override
  String get commonFavorite => 'Preferito';

  @override
  String get commonFavorites => 'Preferiti';

  @override
  String get commonFilter => 'Filtra';

  @override
  String get commonLoading => 'Caricamento';

  @override
  String get commonNo => 'No';

  @override
  String get commonNone => 'Nessuno';

  @override
  String get commonNotCalculable => 'Non ancora calcolabile';

  @override
  String get commonNotifications => 'Notifiche';

  @override
  String get commonOptional => 'Facoltativo';

  @override
  String get commonRequired => 'Campo obbligatorio';

  @override
  String get commonRetry => 'Riprova';

  @override
  String get commonSave => 'Salva';

  @override
  String get commonSaved => 'Salvato';

  @override
  String get commonSearch => 'Cerca';

  @override
  String get commonSeeAll => 'Vedi tutto';

  @override
  String get commonSkip => 'Salta';

  @override
  String get commonToday => 'Oggi';

  @override
  String get commonUndo => 'Annulla';

  @override
  String get commonUnknown => 'Sconosciuto';

  @override
  String get commonYes => 'Sì';

  @override
  String get featureAuthReset => 'Reimposta password';

  @override
  String get featureAuthSignIn => 'Accedi';

  @override
  String get featureAuthSignUp => 'Registrati';

  @override
  String get featureAuthVerify => 'Verifica email';

  @override
  String get featureCalendar => 'Calendario';

  @override
  String get featureCalendarDay => 'Piano del giorno';

  @override
  String get featureCalendarJournal => 'Diario di stile';

  @override
  String get featureCalendarJournalDesc =>
      'Registra cosa hai indossato con note e foto.';

  @override
  String get featureCalendarWeather => 'Meteo';

  @override
  String get featureCalendarWeatherDesc =>
      'Vedi i tuoi piani insieme alle previsioni.';

  @override
  String get featureCalendarWeekPlan => 'Piano settimanale';

  @override
  String get featureCalendarWeekPlanDesc =>
      'Pianifica gli outfit di tutta la settimana in una volta.';

  @override
  String get featureDailyStyle => 'Stile del giorno';

  @override
  String get featureDailyStyleDesc =>
      'Ogni mattina un suggerimento personale dal tuo armadio.';

  @override
  String get featureInspiration => 'Bacheca ispirazioni';

  @override
  String get featureInspirationDesc =>
      'Raccogli i look che ami e abbinali al tuo armadio.';

  @override
  String get featureNotifications => 'Centro notifiche';

  @override
  String get featureOnboarding => 'Introduzione';

  @override
  String get featureOnboardingStyle => 'Preferenze di stile';

  @override
  String get featureOutfitDetail => 'Dettagli outfit';

  @override
  String get featureOutfitEdit => 'Modifica outfit';

  @override
  String get featureOutfitsAccessories => 'Idee accessori';

  @override
  String get featureOutfitsAccessoriesDesc =>
      'Trova gli accessori che completano il tuo outfit.';

  @override
  String get featureOutfitsCouple => 'Outfit di coppia';

  @override
  String get featureOutfitsCoupleDesc => 'Pianificate insieme look coordinati.';

  @override
  String get featureOutfitsCreate => 'Crea outfit';

  @override
  String get featureOutfitsMood => 'Per umore';

  @override
  String get featureOutfitsMoodDesc =>
      'Idee outfit in sintonia con il tuo umore di oggi.';

  @override
  String get featureOutfitsOneFive => '1 capo, 5 outfit';

  @override
  String get featureOutfitsOneFiveDesc =>
      'Scopri cinque outfit diversi attorno a un solo capo.';

  @override
  String get featureOutfitsPoll => 'Sondaggio outfit';

  @override
  String get featureOutfitsPollDesc =>
      'Chiedi agli amici quale dovresti indossare.';

  @override
  String get featureOutfitsRecreate => 'Ricrea un look';

  @override
  String get featureOutfitsRecreateDesc =>
      'Ricrea un look che ami con il tuo armadio.';

  @override
  String get featureOutfitsRefresh => 'Rinnova outfit';

  @override
  String get featureOutfitsRefreshDesc =>
      'Nuovi tocchi agli outfit che indossi spesso.';

  @override
  String get featureOutfitsReplace => 'Sostituisci un capo';

  @override
  String get featureOutfitsReplaceDesc =>
      'Trova un\'alternativa adatta per un capo.';

  @override
  String get featureOutfitsSuggestAdvanced => 'In base al meteo';

  @override
  String get featureOutfitsSuggestAdvancedDesc =>
      'Suggerimenti che imparano da meteo, eventi e preferenze.';

  @override
  String get featureOutfitsSuggestBasic => 'Outfit smart';

  @override
  String get featureOutfitsSuggestBasicDesc =>
      'Idee basate su regole dal tuo armadio';

  @override
  String get featureOutfitsTryOn => 'Prova virtuale';

  @override
  String get featureOutfitsTryOnDesc =>
      'Guarda un outfit su di te prima di indossarlo.';

  @override
  String get featureProfileAccount => 'Account';

  @override
  String get featureProfileAppearance => 'Tema e aspetto';

  @override
  String get featureProfileColorAnalysis => 'Analisi del colore';

  @override
  String get featureProfileColorAnalysisDesc =>
      'Scopri la palette di colori che ti dona di più.';

  @override
  String get featureProfileFamily => 'Famiglia';

  @override
  String get featureProfileFamilyDesc =>
      'Gestisci gli armadi dei familiari in modo separato e sicuro.';

  @override
  String get featureProfilePermissions => 'Autorizzazioni';

  @override
  String get featureProfilePremium => 'Premium';

  @override
  String get featureProfilePremiumDesc =>
      'Quota extra per IA avanzata e analisi intensive.';

  @override
  String get featureProfilePrivacy => 'Privacy e dati';

  @override
  String get featureProfileSettings => 'Impostazioni';

  @override
  String get featureProfileSizes => 'Le mie taglie';

  @override
  String get featureProfileSizesDesc =>
      'Conserva le tue misure e le taglie per marca.';

  @override
  String get featureProfileStatsAdvanced => 'Punteggio salute armadio';

  @override
  String get featureProfileStatsAdvancedDesc =>
      'Misura l\'equilibrio e l\'efficienza d\'uso del tuo armadio.';

  @override
  String get featureProfileStatsBasic => 'Analisi armadio';

  @override
  String get featureProfileStatsBasicDesc => 'Riepilogo di utilizzo e costi';

  @override
  String get featureProfileStyleAdvanced => 'Profilo di stile avanzato';

  @override
  String get featureProfileStyleAdvancedDesc =>
      'Suggerimenti più precisi in base a fisico, colori e preferenze di stile.';

  @override
  String get featureProfileStyleBasic => 'Il mio profilo di stile';

  @override
  String get featureProfileSupport => 'Assistenza';

  @override
  String get featureProfileSync => 'Sincronizzazione cloud';

  @override
  String get featureProfileSyncDesc =>
      'Sincronizza il tuo armadio tra i dispositivi in sicurezza.';

  @override
  String get featureShopping => 'Lista acquisti';

  @override
  String get featureShoppingDesc => 'Pianifica necessità e desideri.';

  @override
  String get featureShoppingAdd => 'Aggiungi alla lista';

  @override
  String get featureShoppingAnalyze => 'Analizza prima di comprare';

  @override
  String get featureShoppingAnalyzeDesc =>
      'Scopri quanti outfit creerebbe un capo con il tuo armadio prima di comprarlo.';

  @override
  String get featureShoppingItem => 'Elemento della lista';

  @override
  String get featureSpecialEvents => 'Eventi speciali';

  @override
  String get featureSpecialEventsDesc =>
      'Pianifica outfit per matrimoni, riunioni e altri eventi.';

  @override
  String get featureStyleChat => 'Assistente di stile';

  @override
  String get featureStyleChatDesc =>
      'Chiedi per iscritto o a voce e ricevi risposte basate sul tuo armadio.';

  @override
  String get featureStyleWorldDesc =>
      'Condividi outfit, lasciati ispirare e ricrea look con il tuo armadio.';

  @override
  String get featureStyleWorldAdvice => 'Consigli di stile';

  @override
  String get featureStyleWorldAdviceDesc =>
      'Chiedi un parere alla community in modo moderato.';

  @override
  String get featureStyleWorldAffiliate => 'Link ai prodotti';

  @override
  String get featureStyleWorldAffiliateDesc =>
      'Link ai prodotti nei post, chiaramente dichiarati.';

  @override
  String get featureStyleWorldBadges => 'Badge';

  @override
  String get featureStyleWorldBadgesDesc =>
      'Ottieni badge per i tuoi contributi.';

  @override
  String get featureStyleWorldBattles => 'Outfit a confronto';

  @override
  String get featureStyleWorldBattlesDesc =>
      'Due outfit a confronto: decide la community.';

  @override
  String get featureStyleWorldBrands => 'Profili dei brand';

  @override
  String get featureStyleWorldBrandsDesc => 'Esplora le collezioni dei brand.';

  @override
  String get featureStyleWorldBudget => 'Adatta a budget e stile';

  @override
  String get featureStyleWorldBudgetDesc =>
      'Adatta un look al tuo budget e al tuo stile.';

  @override
  String get featureStyleWorldChallenges => 'Sfide';

  @override
  String get featureStyleWorldChallengesDesc =>
      'Partecipa a sfide di stile a tema.';

  @override
  String get featureStyleWorldClubs => 'Club di stile';

  @override
  String get featureStyleWorldClubsDesc => 'Community con interessi comuni.';

  @override
  String get featureStyleWorldCollab => 'Outfit a due';

  @override
  String get featureStyleWorldCollabDesc =>
      'Crea un outfit insieme a un amico.';

  @override
  String get featureStyleWorldCollections => 'Collezioni';

  @override
  String get featureStyleWorldCollectionsDesc =>
      'Salva gli outfit che ami in collezioni.';

  @override
  String get featureStyleWorldCreator => 'Statistiche creator';

  @override
  String get featureStyleWorldCreatorDesc =>
      'Vedi copertura e interazioni dei tuoi post.';

  @override
  String get featureStyleWorldFollowing => 'Seguiti';

  @override
  String get featureStyleWorldFollowingDesc => 'Post delle persone che segui.';

  @override
  String get featureStyleWorldLineage => 'Genealogia dell\'outfit';

  @override
  String get featureStyleWorldLineageDesc =>
      'Scopri come un outfit è stato reinterpretato.';

  @override
  String get featureStyleWorldPost => 'Post';

  @override
  String get featureStyleWorldPostDesc =>
      'Dettagli dell\'outfit, capi e commenti.';

  @override
  String get featureStyleWorldPrivacy => 'Privacy social';

  @override
  String get featureStyleWorldPrivacyDesc => 'Decidi tu chi può vederti.';

  @override
  String get featureStyleWorldPublish => 'Pubblica';

  @override
  String get featureStyleWorldPublishDesc =>
      'Condividi il tuo outfit in sicurezza, solo con i dettagli che scegli.';

  @override
  String get featureStyleWorldRemix => 'Remix';

  @override
  String get featureStyleWorldRemixDesc =>
      'Reinterpreta un post con il tuo armadio.';

  @override
  String get featureStyleWorldReport => 'Segnala e blocca';

  @override
  String get featureStyleWorldReportDesc =>
      'Segnala contenuti inappropriati e blocca persone.';

  @override
  String get featureStyleWorldSearch => 'Cerca in Esplora';

  @override
  String get featureStyleWorldSearchDesc =>
      'Cerca outfit per colore, stile e budget.';

  @override
  String get featureStyleWorldTrends => 'Tendenze';

  @override
  String get featureStyleWorldTrendsDesc =>
      'Gli stili più in vista della community.';

  @override
  String get featureStyleWorldTryOn => 'Prova un post';

  @override
  String get featureStyleWorldTryOnDesc =>
      'Guarda virtualmente su di te un look che ti piace.';

  @override
  String get featureStyleWorldUser => 'Profilo utente';

  @override
  String get featureStyleWorldUserDesc =>
      'Post, collezioni e liste di follower.';

  @override
  String get featureStyleWorldWardrobeMatch => 'Esplora col mio armadio';

  @override
  String get featureStyleWorldWardrobeMatchDesc =>
      'Vedi i post che puoi ricreare con i capi che possiedi.';

  @override
  String get featureTravel => 'Valigia';

  @override
  String get featureTravelDesc =>
      'Crea una lista per la valigia in base alla durata del viaggio.';

  @override
  String get featureWardrobeAdd => 'Aggiungi capo';

  @override
  String get featureWardrobeAddDesc => 'Aggiungi velocemente con una foto';

  @override
  String get featureWardrobeArchive => 'Archivio';

  @override
  String get featureWardrobeArchiveDesc =>
      'Gestisci in un archivio separato i capi che non usi più.';

  @override
  String get featureWardrobeBatch => 'Aggiunta multipla';

  @override
  String get featureWardrobeCapsule => 'Guardaroba capsule';

  @override
  String get featureWardrobeCapsuleDesc =>
      'Crea una piccola selezione che genera tanti outfit.';

  @override
  String get featureWardrobeCareAdvanced => 'Cura avanzata';

  @override
  String get featureWardrobeCareAdvancedDesc =>
      'Istruzioni di lavaggio e promemoria per la cura.';

  @override
  String get featureWardrobeCareBasic => 'Cura e bucato';

  @override
  String get featureWardrobeChallenges => 'Sfide dell\'armadio';

  @override
  String get featureWardrobeChallengesDesc =>
      'Sfide divertenti per indossare i capi dimenticati.';

  @override
  String get featureWardrobeFilter => 'Filtri';

  @override
  String get featureWardrobeImport => 'Importa';

  @override
  String get featureWardrobeImportDesc =>
      'Importa il tuo armadio da altre fonti.';

  @override
  String get featureWardrobeItem => 'Dettagli capo';

  @override
  String get featureWardrobeItemEdit => 'Modifica capo';

  @override
  String get featureWardrobeLocations => 'Posizioni armadio';

  @override
  String get featureWardrobeLocationsDesc =>
      'Gestisci separatamente più armadi e posizioni.';

  @override
  String get featureWardrobeOptimize => 'Ottimizza armadio';

  @override
  String get featureWardrobeOptimizeDesc =>
      'Scopri i capi poco usati e quelli mancanti.';

  @override
  String get featureWelcomeAuth => 'Ti diamo il benvenuto';

  @override
  String get featureWelcomeLanguage => 'Lingua';

  @override
  String get homeDayNone => 'Nessun piano';

  @override
  String get homeGreeting => 'Cosa mi metto oggi?';

  @override
  String get homeGuideBody => 'Il tuo armadio è vuoto. Iniziamo in tre passi:';

  @override
  String get homeGuideStep1 => 'Aggiungi il primo capo';

  @override
  String get homeGuideStep1Desc => 'Scatta una foto o scegli dalla galleria.';

  @override
  String get homeGuideStep2 => 'Aggiungine più insieme';

  @override
  String get homeGuideStep2Desc => 'Elabora più foto in una volta.';

  @override
  String get homeGuideStep3 => 'Crea il primo outfit';

  @override
  String get homeGuideStep3Desc =>
      'Abbina i capi e pianificali nel calendario.';

  @override
  String get homeGuideTitle => 'Per iniziare';

  @override
  String get homeOutfitUnnamed => 'Outfit senza nome';

  @override
  String get homePlanToday => 'Pianifica oggi';

  @override
  String get homePlanned => 'Pianificato';

  @override
  String get homeQuickAdd => 'Aggiunta rapida';

  @override
  String get homeTodayNone => 'Nessun outfit pianificato per oggi.';

  @override
  String get homeTodayOutfit => 'Outfit di oggi';

  @override
  String get homeTools => 'Strumenti';

  @override
  String homeUnread(Object count) {
    return '$count notifiche non lette';
  }

  @override
  String get homeWeek => 'Questa settimana';

  @override
  String homeWeekSummary(Object planned, Object worn) {
    return '$planned giorni pianificati, $worn indossati';
  }

  @override
  String get homeWorn => 'Indossato';

  @override
  String get notifClear => 'Cancella tutto';

  @override
  String get notifClearConfirm =>
      'Tutte le notifiche verranno rimosse da questo dispositivo.';

  @override
  String get notifEmptyBody =>
      'Qui compaiono i promemoria dei piani e i messaggi dell\'app. Non inviamo nulla senza il tuo consenso alle notifiche.';

  @override
  String get notifEmptyTitle => 'Nessuna notifica';

  @override
  String get notifMarkAllRead => 'Segna tutte come lette';

  @override
  String get notifMenu => 'Opzioni notifiche';

  @override
  String get notifReminderSettings => 'Impostazioni promemoria';

  @override
  String get occasionDaily => 'Quotidiano';

  @override
  String get occasionHome => 'Casa';

  @override
  String get occasionSpecial => 'Occasione speciale';

  @override
  String get occasionSport => 'Sport';

  @override
  String get occasionWork => 'Lavoro';

  @override
  String get onbAuthGuest => 'Continua come ospite';

  @override
  String get onbAuthGuestNote =>
      'In modalità ospite il tuo armadio è salvato solo su questo dispositivo. Se in seguito crei un account, puoi trasferirlo in sicurezza.';

  @override
  String get onbAuthSubtitle =>
      'L\'iscrizione è gratuita. Puoi anche usare l\'app senza account.';

  @override
  String get onbAuthTitle => 'Ti diamo il benvenuto!';

  @override
  String get onbGenderFemale => 'Donna';

  @override
  String get onbGenderMale => 'Uomo';

  @override
  String get onbGenderNeutral => 'Neutro';

  @override
  String get onbGenderNone => 'Preferisco non dirlo';

  @override
  String get onbLanguageSubtitle =>
      'Puoi cambiarla in seguito nelle Impostazioni.';

  @override
  String get onbLanguageTitle => 'Scegli la lingua';

  @override
  String get onbPage1Body =>
      'Aggiungi i vestiti con una foto e organizzali per categoria, colore e stato.';

  @override
  String get onbPage1Title => 'Il tuo armadio in tasca';

  @override
  String get onbPage2Body =>
      'Abbina i capi da solo o ricevi suggerimenti basati su regole comprensibili.';

  @override
  String get onbPage2Title => 'Crea i tuoi outfit';

  @override
  String get onbPage3Body =>
      'Pianifica gli outfit nel calendario, conferma quando li indossi e vedi l\'uso reale.';

  @override
  String get onbPage3Title => 'Pianifica la settimana';

  @override
  String onbPageOf(Object n, Object total) {
    return 'Pagina $n di $total';
  }

  @override
  String get onbStart => 'Iniziamo';

  @override
  String get onbStyleGender => 'Genere (facoltativo)';

  @override
  String get onbStyleGenderNote =>
      'Suggerisce solo un aspetto predefinito. Nessuna categoria viene mai nascosta; puoi cambiare l\'aspetto in qualsiasi momento.';

  @override
  String get onbStyleIntro =>
      'Tutto questo è facoltativo e salvato solo su questo dispositivo. Serve a personalizzare suggerimenti e aspetto per te.';

  @override
  String get outfitAddAccessory => 'Aggiungi accessorio';

  @override
  String get outfitChoose => 'Scegli un capo';

  @override
  String get outfitCopy => 'Copia';

  @override
  String get outfitDeleteMessage =>
      'I tuoi capi restano nell\'armadio. I piani passati nel calendario vengono mantenuti.';

  @override
  String get outfitDeleteTitle => 'Eliminare l\'outfit?';

  @override
  String get outfitHistory => 'Cronologia utilizzi';

  @override
  String get outfitHistoryEmpty =>
      'Questo outfit non è ancora stato indossato.';

  @override
  String get outfitModeOnePiece => 'Capo unico';

  @override
  String get outfitModeSeparates => 'Sopra + sotto';

  @override
  String get outfitMore => 'Altre azioni';

  @override
  String get outfitMoveDown => 'Sposta giù';

  @override
  String get outfitMoveUp => 'Sposta su';

  @override
  String get outfitName => 'Nome dell\'outfit';

  @override
  String get outfitNameHint => 'es. Lunedì in ufficio';

  @override
  String get outfitNoAccessories => 'Nessun accessorio aggiunto (facoltativo).';

  @override
  String get outfitNotFound => 'Outfit non trovato';

  @override
  String get outfitNote => 'Nota';

  @override
  String get outfitPickGarment => 'Scegli un capo';

  @override
  String get outfitPickerEmpty => 'Nessun capo per questa posizione';

  @override
  String get outfitPickerEmptyHint =>
      'Aggiungi capi al tuo armadio o mostra tutte le categorie.';

  @override
  String get outfitPickerShowAll => 'Mostra tutte le categorie';

  @override
  String get outfitPieces => 'Capi';

  @override
  String outfitPiecesCount(Object count) {
    return '$count capi';
  }

  @override
  String get outfitPlanToCalendar => 'Pianifica nel calendario';

  @override
  String get outfitRemovedFromCloset => 'Rimosso dall\'armadio';

  @override
  String get outfitSaved => 'Outfit salvato';

  @override
  String get outfitUnnamedGarment => 'Capo senza nome';

  @override
  String get outfitUntitled => 'Outfit senza nome';

  @override
  String get outfitValidationDuplicate =>
      'Lo stesso capo non può essere usato due volte.';

  @override
  String get outfitValidationNeedBase =>
      'Scegli un capo sopra e uno sotto, oppure un capo unico (abito, tuta, completo).';

  @override
  String get outfitValidationNeedBottom =>
      'Hai scelto un capo sopra; scegli anche un capo sotto.';

  @override
  String get outfitValidationNeedTop =>
      'Hai scelto un capo sotto; scegli anche un capo sopra.';

  @override
  String outfitWarningNotClean(Object items) {
    return 'Questi capi non sono pronti da indossare ora: $items. Puoi comunque salvare.';
  }

  @override
  String get outfitWornToday => 'Indossato oggi';

  @override
  String get outfitWornTodayDone => 'Registrato come indossato oggi';

  @override
  String get outfitWornTodayUndo => 'Indossato oggi · annulla';

  @override
  String get outfitsEmptyMessage =>
      'Crea il tuo primo outfit dal tuo armadio o ricevi un suggerimento.';

  @override
  String get outfitsEmptyTitle => 'Ancora nessun outfit';

  @override
  String get outfitsEmptyFavTitle => 'Nessun outfit preferito';

  @override
  String get outfitsModes => 'Modalità outfit';

  @override
  String get outfitsMoreModes => 'Altri strumenti outfit';

  @override
  String get outfitsSaved => 'Outfit salvati';

  @override
  String get patternChecked => 'A quadri';

  @override
  String get patternDotted => 'A pois';

  @override
  String get patternFloral => 'Floreale';

  @override
  String get patternOther => 'Altro';

  @override
  String get patternPrinted => 'Stampato';

  @override
  String get patternSolid => 'Tinta unita';

  @override
  String get patternStriped => 'A righe';

  @override
  String get permCamera => 'Fotocamera';

  @override
  String get permCameraBody =>
      'Richiesta solo quando scegli di scattare una foto a un capo.';

  @override
  String get permGranted => 'Consentito';

  @override
  String get permIntro =>
      'I permessi vengono richiesti solo quando usi la funzione correlata e puoi modificarli in qualsiasi momento nelle impostazioni di sistema.';

  @override
  String get permLocation => 'Posizione';

  @override
  String get permLocationBody =>
      'Il permesso di posizione non è usato in questa versione.';

  @override
  String get permNotGranted => 'Non consentito';

  @override
  String get permNotifications => 'Notifiche';

  @override
  String get permNotificationsBody =>
      'Richieste solo quando attivi i promemoria dei piani.';

  @override
  String get permPhotos => 'Selettore foto';

  @override
  String get permPhotosBody =>
      'Viene usato il selettore foto di sistema; non è richiesto l\'accesso all\'intera galleria. Solo le foto che selezioni vengono copiate nell\'app.';

  @override
  String get privacyAccountBody =>
      'Se crei un account, solo i dati di identità (email, stato di verifica) sono conservati nel servizio di autenticazione (Firebase Authentication). In modalità ospite non viene inviato nulla a un server.';

  @override
  String get privacyAccountTitle => 'Dati dell\'account';

  @override
  String get privacyAiBody =>
      'Le tue foto e il tuo armadio non vengono mai inviati a servizi di IA o strumenti di analisi. I suggerimenti di colore e categoria funzionano sul dispositivo. Le funzioni cloud e IA richiederanno in futuro il tuo consenso separato.';

  @override
  String get privacyAiTitle => 'IA e analisi';

  @override
  String get privacyDeleteLocal => 'Elimina dati locali';

  @override
  String get privacyDeleteLocalBody =>
      'Vengono eliminati tutti i capi, le foto, gli outfit, i piani e le liste del profilo attivo su questo dispositivo. Il tuo account non viene eliminato.';

  @override
  String get privacyDeleteLocalConfirm =>
      'L\'operazione non può essere annullata. Potresti voler esportare prima i tuoi dati.';

  @override
  String get privacyDeleteLocalDone => 'Dati locali eliminati.';

  @override
  String get privacyExport => 'Esporta i miei dati';

  @override
  String get privacyExportBody =>
      'Tutti i tuoi dati vengono preparati come file JSON leggibile e si apre il menu di condivisione.';

  @override
  String get privacyExportFailed => 'Impossibile creare l\'esportazione.';

  @override
  String get privacyExportPhotos => 'Includi foto';

  @override
  String get privacyExportReady => 'Il file di esportazione è pronto.';

  @override
  String get privacyExportSubject => 'ClosetNexa – esportazione dati';

  @override
  String get privacyFullPolicy => 'Informativa sulla privacy completa';

  @override
  String get privacyPhotosBody =>
      'Le foto sono conservate nella cartella privata dell\'app; i dati di posizione (EXIF) vengono rimossi al salvataggio. Non è richiesto l\'accesso generale alla galleria; vengono usate solo le foto che scegli.';

  @override
  String get privacyPhotosTitle => 'Foto';

  @override
  String get privacyRightsBody =>
      'Puoi esportare i tuoi dati, eliminare i dati locali su questo dispositivo ed eliminare definitivamente il tuo account.';

  @override
  String get privacyRightsTitle => 'Il controllo è tuo';

  @override
  String get privacyWhereBody =>
      'In questa versione armadio, outfit, piani, lista della spesa e preferenze di stile sono salvati solo su questo dispositivo. Non c\'è ancora la sincronizzazione cloud.';

  @override
  String get privacyWhereTitle => 'Dove sono i tuoi dati?';

  @override
  String get profileFavoriteColors => 'Colori preferiti';

  @override
  String get profileGuest => 'Ospite';

  @override
  String get profileGuestNote => 'I tuoi dati sono solo su questo dispositivo.';

  @override
  String get profileNotVerified => 'Email non verificata';

  @override
  String get profileSectionAccount => 'Account';

  @override
  String get profileSectionAnalysis => 'Statistiche';

  @override
  String get profileSectionFamily => 'Famiglia';

  @override
  String get profileSectionPremium => 'Premium';

  @override
  String get profileSectionPrivacy => 'Privacy e permessi';

  @override
  String get profileSectionSettings => 'Impostazioni';

  @override
  String get profileSectionStyle => 'Stile';

  @override
  String get profileSectionSupport => 'Supporto';

  @override
  String get profileSignedIn => 'Accesso effettuato';

  @override
  String get profileSizeBottom => 'Taglia parte inferiore';

  @override
  String get profileSizeBottomHelp =>
      'Per ciò che indossi sotto la vita: pantaloni, jeans, gonne e shorts. Per i jeans puoi indicare vita/lunghezza (30/32).';

  @override
  String get profileSizeBottomHint => 'es. M, 38 o 30/32';

  @override
  String get profileSizeShoe => 'Numero di scarpe';

  @override
  String get profileSizeShoeHelp =>
      'Il tuo numero per scarpe, stivali e sneaker.';

  @override
  String get profileSizeShoeHint => 'es. 38 o 42,5';

  @override
  String get profileSizeTop => 'Taglia parte superiore';

  @override
  String get profileSizeTopHelp =>
      'Per ciò che indossi sopra la vita: T-shirt, camicie, bluse, maglioni, giacche e cappotti.';

  @override
  String get profileSizeTopHint => 'es. M o 44';

  @override
  String get profileSizes => 'Taglie';

  @override
  String get profileStyleTags => 'Il mio stile';

  @override
  String get profileTagBohemian => 'Boho';

  @override
  String get profileTagBusiness => 'Business';

  @override
  String get profileTagCasual => 'Casual';

  @override
  String get profileTagClassic => 'Classico';

  @override
  String get profileTagElegant => 'Elegante';

  @override
  String get profileTagMinimal => 'Minimal';

  @override
  String get profileTagRomantic => 'Romantico';

  @override
  String get profileTagSporty => 'Sportivo';

  @override
  String get profileTagStreetwear => 'Streetwear';

  @override
  String get profileTagVintage => 'Vintage';

  @override
  String get ruleAccessoryAdded =>
      'È stato aggiunto un accessorio che mantiene l\'armonia dei colori.';

  @override
  String get ruleAlreadySaved => 'Già salvato';

  @override
  String get ruleAnchor => 'Include il tuo capo fisso.';

  @override
  String get ruleClean => 'Tutti i capi sono puliti e pronti da indossare.';

  @override
  String get ruleColorAllNeutral =>
      'I colori tutti neutri stanno sempre bene insieme.';

  @override
  String get ruleColorAnalogous =>
      'Colori vicini (analoghi) sulla ruota dei colori.';

  @override
  String get ruleColorClash => 'Questi due colori d\'accento stonano.';

  @override
  String get ruleColorComplementary =>
      'Colori opposti (complementari) sulla ruota dei colori.';

  @override
  String get ruleColorMonochromeWithNeutrals =>
      'Una famiglia di colore bilanciata con i neutri.';

  @override
  String get ruleColorTooMany => 'Più di due colori d\'accento.';

  @override
  String get ruleFresh => 'Non hai ancora indossato questi capi.';

  @override
  String ruleMissingAnchorNotClean(Object status) {
    return 'Il tuo capo fisso non è pronto da indossare ($status).';
  }

  @override
  String get ruleMissingAnchorUnavailable =>
      'Il tuo capo fisso non è più nel tuo armadio.';

  @override
  String get ruleMissingBase =>
      'Serve un capo sopra + sotto pulito o un capo unico.';

  @override
  String get ruleMissingColor =>
      'Ci sono capi adatti, ma i loro colori non formano un outfit armonioso.';

  @override
  String ruleMissingDirty(Object slot) {
    return 'Tutti i capi sono sporchi, in lavatrice o in riparazione: $slot.';
  }

  @override
  String ruleMissingNone(Object slot) {
    return 'Nessun capo nel tuo armadio: $slot.';
  }

  @override
  String ruleMissingOccasion(Object slot) {
    return 'Nessun capo per l\'occasione scelta: $slot.';
  }

  @override
  String get ruleMissingRepeat =>
      'Ogni outfit possibile è stato indossato negli ultimi 7 giorni.';

  @override
  String ruleMissingSeason(Object season, Object slot) {
    return 'Nessun capo adatto per $season: $slot.';
  }

  @override
  String ruleOccasion(Object occasion) {
    return 'Adatto all\'occasione scelta: $occasion.';
  }

  @override
  String ruleOuterColdSeason(Object season) {
    return 'Capospalla aggiunto per $season.';
  }

  @override
  String ruleSeason(Object season) {
    return 'Capi adatti per $season.';
  }

  @override
  String get seasonAutumn => 'Autunno';

  @override
  String get seasonSpring => 'Primavera';

  @override
  String get seasonSummer => 'Estate';

  @override
  String get seasonWinter => 'Inverno';

  @override
  String get settingsCurrency => 'Valuta';

  @override
  String get settingsCurrencyDefault => 'Valuta predefinita';

  @override
  String get settingsDensity => 'Densità';

  @override
  String get settingsDensityDetailed => 'Dettagliata';

  @override
  String get settingsDensityDetailedDesc =>
      'Immagini ricche, schede descrittive e sottocategorie.';

  @override
  String get settingsDensitySimple => 'Semplice';

  @override
  String get settingsDensitySimpleDesc => 'Azioni rapide e riepiloghi brevi.';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsLook => 'Profilo estetico';

  @override
  String get settingsLookFeminine => 'Raffinato (cipria e champagne)';

  @override
  String get settingsLookMasculine => 'Pulito (blu navy e antracite)';

  @override
  String get settingsLookNeutral => 'Neutro';

  @override
  String get settingsLookNote =>
      'Il profilo cambia solo colori e densità del layout. Tutte le categorie e funzioni sono uguali in ogni profilo.';

  @override
  String get settingsPreview => 'Anteprima';

  @override
  String get settingsReducedMotion => 'Riduci movimento';

  @override
  String get settingsReducedMotionDesc =>
      'Disattiva le animazioni di transizione.';

  @override
  String get settingsReminderDenied =>
      'Permesso notifiche non concesso; i promemoria restano disattivati. Puoi consentirlo nelle impostazioni di sistema.';

  @override
  String get settingsReminderDesc =>
      'Notifica locale nei giorni pianificati. Il permesso per le notifiche viene richiesto quando la attivi.';

  @override
  String get settingsReminderEnable => 'Promemoria piani';

  @override
  String get settingsReminderTime => 'Orario predefinito';

  @override
  String get settingsReminders => 'Promemoria';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeDark => 'Scuro';

  @override
  String get settingsThemeLight => 'Chiaro';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get shopActions => 'Azioni';

  @override
  String shopBought(Object count) {
    return 'Acquistati ($count)';
  }

  @override
  String get shopBudget => 'Budget acquisti';

  @override
  String get shopBudgetEmpty => 'Non c\'è più niente da comprare nella lista.';

  @override
  String get shopBudgetNoPrices =>
      'Nessun prezzo inserito per gli articoli da comprare; impossibile calcolare il totale.';

  @override
  String shopBudgetUnknown(Object count) {
    return '$count articoli senza prezzo non sono inclusi.';
  }

  @override
  String get shopCategory => 'Categoria';

  @override
  String get shopCurrency => 'Valuta';

  @override
  String get shopEmptyBody =>
      'Aggiungi bisogni e desideri per fare acquisti più consapevoli.';

  @override
  String get shopEmptyTitle => 'La tua lista è vuota';

  @override
  String get shopEstPrice => 'Prezzo stimato';

  @override
  String get shopKindNeed => 'Bisogno';

  @override
  String get shopKindWant => 'Desiderio';

  @override
  String get shopMarkBought => 'Segna come acquistato';

  @override
  String get shopName => 'Cosa comprare?';

  @override
  String get shopNotFound => 'Questo articolo della lista non è stato trovato.';

  @override
  String get shopNote => 'Nota';

  @override
  String get shopPriceInvalid => 'Inserisci un importo valido (es. 1299,90).';

  @override
  String get shopPriceUnknown => 'Prezzo sconosciuto';

  @override
  String get shopPriority => 'Priorità';

  @override
  String get shopPriority1 => 'Alta';

  @override
  String get shopPriority2 => 'Media';

  @override
  String get shopPriority3 => 'Bassa';

  @override
  String shopToBuy(Object count) {
    return 'Da comprare ($count)';
  }

  @override
  String get shopToCloset => 'Sposta nell\'armadio';

  @override
  String get shopTransferred => 'Spostato nell\'armadio';

  @override
  String get slotAccessory => 'Accessorio';

  @override
  String get slotBottom => 'Sotto';

  @override
  String get slotOnePiece => 'Capo unico';

  @override
  String get slotOuter => 'Capospalla';

  @override
  String get slotShoes => 'Scarpe';

  @override
  String get slotTop => 'Sopra';

  @override
  String get stateErrorMessage => 'Impossibile completare l\'azione. Riprova.';

  @override
  String get stateErrorTitle => 'Qualcosa è andato storto';

  @override
  String get stateNotFoundMessage => 'La pagina che cerchi non esiste.';

  @override
  String get stateNotFoundTitle => 'Pagina non trovata';

  @override
  String get stateOfflineMessage =>
      'Armadio e outfit funzionano anche offline. Le azioni sull\'account richiedono una connessione.';

  @override
  String get stateOfflineTitle => 'Nessuna connessione internet';

  @override
  String get statePermissionAllow => 'Consenti';

  @override
  String get statePermissionTitle => 'Permesso necessario';

  @override
  String get stateUnavailableMessage =>
      'Questa sezione ha un problema tecnico. I tuoi dati sono al sicuro; riprova più tardi.';

  @override
  String get stateUnavailableTitle => 'Temporaneamente non disponibile';

  @override
  String get statsAvgCpw => 'Media';

  @override
  String get statsByCategory => 'Per categoria';

  @override
  String get statsByStatus => 'Stato';

  @override
  String get statsCost => 'Costo d\'acquisto noto';

  @override
  String get statsCostPerWear => 'Costo per utilizzo';

  @override
  String get statsCpwNote =>
      'Sono inclusi solo i capi con prezzo noto indossati almeno una volta.';

  @override
  String get statsEmptyBody =>
      'Man mano che aggiungi capi e confermi cosa indossi, qui appariranno statistiche reali.';

  @override
  String get statsEmptyTitle => 'Ancora nessun dato';

  @override
  String get statsKnownCost => 'Totale';

  @override
  String get statsLeastWorn => 'Meno indossati';

  @override
  String get statsMostWorn => 'Più indossati';

  @override
  String get statsNeverWorn => 'Mai indossati';

  @override
  String statsPricedItems(Object count, Object total) {
    return 'Prezzo noto per $count capi su $total.';
  }

  @override
  String get statsStyle => 'Il mio profilo di stile';

  @override
  String get statsStyleEmpty => 'Non hai ancora aggiunto preferenze di stile.';

  @override
  String get statsTotal => 'Capi totali';

  @override
  String get statsTotalWears => 'Utilizzi registrati';

  @override
  String get statsUsage => 'Utilizzo';

  @override
  String statsWears(Object count) {
    return '$count volte';
  }

  @override
  String get statusClean => 'Pulito';

  @override
  String get statusDirty => 'Sporco';

  @override
  String get statusLaundry => 'In lavaggio';

  @override
  String get statusRepair => 'In riparazione';

  @override
  String get suggestAdvancedModes => 'Modalità avanzate';

  @override
  String get suggestAnchorClear => 'Rimuovi capo fisso';

  @override
  String get suggestAnchorPick => 'Scegli un capo fisso';

  @override
  String suggestAnchorWith(Object name) {
    return 'Fisso: $name';
  }

  @override
  String suggestCandidate(Object n) {
    return 'Proposta $n';
  }

  @override
  String suggestDefaultName(Object date) {
    return 'Proposta · $date';
  }

  @override
  String get suggestDisclaimer =>
      'Le proposte non sono consigli di stile definitivi; la scelta finale è sempre tua.';

  @override
  String get suggestEmptyMessage =>
      'Aggiungi almeno un capo sopra, un capo sotto (o un capo intero) e delle scarpe.';

  @override
  String get suggestEmptyTitle => 'Il tuo armadio è vuoto';

  @override
  String get suggestInsufficientTitle =>
      'Al momento non è possibile creare un outfit valido';

  @override
  String get suggestIntro =>
      'Le proposte vengono create solo su questo dispositivo, dai capi puliti del tuo armadio, con regole trasparenti. Per salvarle serve la tua conferma.';

  @override
  String get suggestOccasion => 'Occasione';

  @override
  String get suggestOccasionAny => 'Qualsiasi';

  @override
  String get suggestPlan => 'Pianifica per questa data';

  @override
  String get suggestResults => 'Proposte';

  @override
  String get suggestSave => 'Salva come outfit';

  @override
  String get suggestSeason => 'Stagione';

  @override
  String get suggestView => 'Visualizza';

  @override
  String get suggestWhy => 'Perché questo outfit?';

  @override
  String get supportFaq => 'Domande frequenti';

  @override
  String get supportFaqA1 =>
      'In questa versione il tuo armadio e le foto sono salvati solo sul tuo dispositivo. Con un account, sul server vengono conservati solo i tuoi dati identificativi.';

  @override
  String get supportFaqA2 =>
      'La sincronizzazione cloud arriverà in un prossimo aggiornamento. Per ora puoi esportare i tuoi dati dalla schermata Privacy.';

  @override
  String get supportFaqA3 =>
      'Sul dispositivo, con regole comprensibili basate su stagione, abbinamento dei colori, categoria e pulizia del capo. Nessun punteggio casuale.';

  @override
  String get supportFaqA4 => 'No. L\'app è gratuita e senza pubblicità.';

  @override
  String get supportFaqQ1 => 'Dove sono salvati i miei dati?';

  @override
  String get supportFaqQ2 =>
      'Se cambio telefono, il mio armadio verrà trasferito?';

  @override
  String get supportFaqQ3 => 'Come vengono create le proposte di outfit?';

  @override
  String get supportFaqQ4 => 'L\'app è a pagamento?';

  @override
  String get supportIntro =>
      'Scrivici un\'e-mail per domande, suggerimenti o per segnalare un problema.';

  @override
  String get supportNoMailApp => 'Impossibile aprire un\'app di posta.';

  @override
  String supportVersion(Object v) {
    return 'Versione: $v';
  }

  @override
  String get swAffiliateDisclosure =>
      'Questo post contiene link a prodotti; il creator potrebbe ricevere una commissione.';

  @override
  String get swBrandPlaceholderBody =>
      'Qui appariranno i profili verificati dei brand.';

  @override
  String get swBrandPlaceholderTitle => 'Spazio brand';

  @override
  String get swBrandUnknown => 'Brand non specificato';

  @override
  String get swComment => 'Commenta';

  @override
  String get swFieldBrand => 'Brand';

  @override
  String get swFieldPhoto => 'Foto';

  @override
  String get swFieldPrice => 'Prezzo';

  @override
  String get swFieldSize => 'Taglia';

  @override
  String get swFollow => 'Segui';

  @override
  String get swItems => 'Capi';

  @override
  String get swLike => 'Mi piace';

  @override
  String get swPriceUnknown => 'Prezzo non condiviso';

  @override
  String get swPublishButton => 'Pubblica';

  @override
  String get swPublishCopyNotice =>
      'I post pubblici possono essere copiati da altri. Il tuo armadio, le taglie e i dati della famiglia restano privati per impostazione predefinita; viene condivisa solo una copia dei campi che scegli.';

  @override
  String get swPublishFields => 'Dettagli da condividere';

  @override
  String get swPublishTitle => 'Condividi il tuo outfit';

  @override
  String get swRecreateCta => 'Ricrealo col mio armadio';

  @override
  String get swReport => 'Segnala';

  @override
  String get swSave => 'Salva';

  @override
  String get swShare => 'Condividi';

  @override
  String get swSizeUnknown => 'Taglia non specificata';

  @override
  String get swTabExplore => 'Esplora';

  @override
  String get swTotalPrice => 'Prezzo totale';

  @override
  String get tabHome => 'Home';

  @override
  String get tabOutfits => 'Outfit';

  @override
  String get tabProfile => 'Profilo';

  @override
  String get tabStyleWorld => 'Mondo Stile';

  @override
  String get tabWardrobe => 'Armadio';

  @override
  String get wardrobeAddBatchHint => 'Aggiungi più foto insieme';

  @override
  String get wardrobeAddCamera => 'Scatta foto';

  @override
  String get wardrobeAddChooseSource => 'Come vuoi aggiungerlo?';

  @override
  String get wardrobeAddGallery => 'Scegli dalla galleria';

  @override
  String get wardrobeAddNoPhoto => 'Salva senza foto';

  @override
  String get wardrobeAddNoPhotoHint => 'Puoi aggiungere una foto più tardi';

  @override
  String get wardrobeAddNoPhotoSelected =>
      'Capo senza foto: verrà mostrata l\'icona della categoria.';

  @override
  String get wardrobeAddPrivacyNote =>
      'Le foto vengono elaborate e salvate sul tuo dispositivo; i dati di posizione vengono rimossi e nulla viene caricato.';

  @override
  String get wardrobeArchive => 'Archivia';

  @override
  String get wardrobeArchived => 'Archiviato';

  @override
  String get wardrobeArchivedNote =>
      'Questo capo è archiviato; non compare nell\'elenco né nelle proposte.';

  @override
  String get wardrobeBatchCancelAll => 'Annulla tutti i rimanenti';

  @override
  String get wardrobeBatchCancelAllMessage =>
      'Tutte le foto non salvate verranno rimosse dalla coda. I capi salvati restano nel tuo armadio.';

  @override
  String get wardrobeBatchClearFinished => 'Rimuovi i completati dall\'elenco';

  @override
  String get wardrobeBatchEmpty => 'Nessuna foto in coda';

  @override
  String get wardrobeBatchIntro =>
      'Scegli più foto. Ognuna diventa un capo separato; puoi controllarlo, modificarlo o saltarlo prima di salvare.';

  @override
  String wardrobeBatchNeedsCategory(Object count) {
    return '$count capi richiedono una categoria.';
  }

  @override
  String get wardrobeBatchNoCategory => 'Nessuna categoria scelta';

  @override
  String get wardrobeBatchPick => 'Scegli foto';

  @override
  String wardrobeBatchProgress(Object done, Object total) {
    return '$done / $total foto elaborate';
  }

  @override
  String wardrobeBatchSaveReady(Object count) {
    return 'Salva i capi pronti ($count)';
  }

  @override
  String wardrobeBatchSaved(Object count, Object failed) {
    return '$count capi salvati, $failed non riusciti.';
  }

  @override
  String get wardrobeBatchStatusDuplicate => 'Già nel tuo armadio; saltato';

  @override
  String get wardrobeBatchStatusFailed => 'Impossibile elaborare';

  @override
  String get wardrobeBatchStatusNeedsCategory => 'Scegli una categoria';

  @override
  String get wardrobeBatchStatusPending => 'Elaborazione…';

  @override
  String get wardrobeBatchStatusReady => 'Pronto da salvare';

  @override
  String get wardrobeBatchStatusSaved => 'Salvato';

  @override
  String get wardrobeBatchStatusSkipped => 'Saltato';

  @override
  String get wardrobeBgFailed =>
      'Impossibile rimuovere lo sfondo; la foto originale viene mantenuta.';

  @override
  String get wardrobeBgHint =>
      'Avviene sul tuo dispositivo; se il risultato non ti piace, disattivalo per tornare indietro.';

  @override
  String get wardrobeBgRemove => 'Rimuovi sfondo';

  @override
  String get wardrobeBgUnavailable => 'Non disponibile su questo dispositivo.';

  @override
  String get wardrobeBgWorking => 'Rimozione sfondo';

  @override
  String get wardrobeCareAllClean => 'Segna tutto pulito';

  @override
  String get wardrobeCareAllToLaundry => 'Metti tutto a lavare';

  @override
  String wardrobeCareBulkDone(Object count) {
    return '$count capi aggiornati.';
  }

  @override
  String get wardrobeCareGroupEmpty => 'Nessun capo in questo gruppo.';

  @override
  String get wardrobeCareIntro =>
      'Tieni traccia qui dei capi sporchi, in lavaggio o in riparazione. Nelle proposte di outfit si usano solo capi puliti.';

  @override
  String get wardrobeCareNoEvents => 'Ancora nessuna attività di cura.';

  @override
  String get wardrobeCareRecent => 'Attività di cura recenti';

  @override
  String get wardrobeCategoryAll => 'Tutti';

  @override
  String get wardrobeCategoryName => 'Nome categoria';

  @override
  String get wardrobeCategoryNew => 'Nuova categoria';

  @override
  String get wardrobeCategorySlot => 'Posizione nell\'outfit';

  @override
  String get wardrobeCategoryUnknown => 'Senza categoria';

  @override
  String wardrobeCount(Object count) {
    return '$count capi';
  }

  @override
  String get wardrobeDefaultName => 'Il mio armadio principale';

  @override
  String get wardrobeDeleteMessage =>
      'Il capo e la sua foto verranno eliminati da questo dispositivo.';

  @override
  String wardrobeDeleteMessageUsed(Object count) {
    return 'Questo capo è usato in $count outfit. La cronologia degli outfit viene mantenuta; lì comparirà come \"eliminato\".';
  }

  @override
  String get wardrobeDeleteTitle => 'Eliminare questo capo?';

  @override
  String get wardrobeDeletedItem => 'Capo eliminato';

  @override
  String get wardrobeDetailChangeStatus => 'Cambia stato';

  @override
  String get wardrobeDetailCreateOutfit => 'Crea un outfit con questo capo';

  @override
  String get wardrobeDetailInfo => 'Informazioni';

  @override
  String get wardrobeDetailNeverWorn => 'Non ancora registrato come indossato.';

  @override
  String get wardrobeDetailSuggest => 'Proponi outfit con questo capo';

  @override
  String get wardrobeDetailWearCount => 'Volte indossato';

  @override
  String get wardrobeDetailWearHistory => 'Cronologia utilizzi';

  @override
  String get wardrobeEmptyMessage =>
      'Il tuo armadio è vuoto. I tuoi vestiti sono salvati solo su questo dispositivo.';

  @override
  String get wardrobeEmptyStep1 =>
      'Scatta una foto di un capo o sceglila dalla galleria.';

  @override
  String get wardrobeEmptyStep2 =>
      'Scegli la categoria; se vuoi, aggiungi colore, stagione e altro.';

  @override
  String get wardrobeEmptyStep3 =>
      'Dopo qualche capo, crea outfit o ricevi proposte.';

  @override
  String get wardrobeEmptyTitle => 'Inizia a creare il tuo armadio';

  @override
  String get wardrobeFavoriteAdd => 'Aggiungi ai preferiti';

  @override
  String get wardrobeFavoriteRemove => 'Rimuovi dai preferiti';

  @override
  String get wardrobeFilterClearAll => 'Cancella filtri';

  @override
  String get wardrobeFilterColorFamily => 'Famiglia di colore';

  @override
  String get wardrobeFilterFavoritesOnly => 'Solo preferiti';

  @override
  String get wardrobeFilterIncludeArchived => 'Includi archiviati';

  @override
  String get wardrobeFilterSort => 'Ordina per';

  @override
  String get wardrobeFormBrand => 'Brand';

  @override
  String get wardrobeFormCategory => 'Categoria';

  @override
  String get wardrobeFormCategoryRequired => 'Scegli una categoria.';

  @override
  String get wardrobeFormColors => 'Colori';

  @override
  String get wardrobeFormCurrency => 'Valuta';

  @override
  String get wardrobeFormDetails => 'Dettagli';

  @override
  String get wardrobeFormLocation => 'Posizione (dove nell\'armadio?)';

  @override
  String get wardrobeFormLocationHint => 'es. Ripiano alto';

  @override
  String get wardrobeFormName => 'Nome';

  @override
  String get wardrobeFormNameHint => 'es. Camicia di lino blu';

  @override
  String get wardrobeFormNote => 'Nota';

  @override
  String get wardrobeFormOccasions => 'Occasione';

  @override
  String get wardrobeFormPattern => 'Fantasia';

  @override
  String get wardrobeFormPrice => 'Prezzo d\'acquisto';

  @override
  String get wardrobeFormPriceInvalid =>
      'Inserisci un importo valido (es. 249,90).';

  @override
  String get wardrobeFormPurchaseDate => 'Data d\'acquisto';

  @override
  String get wardrobeFormPurchaseDateNone => 'Non impostata';

  @override
  String get wardrobeFormSeasons => 'Stagione';

  @override
  String get wardrobeFormSeasonsHint =>
      'Se non ne selezioni nessuna, vale per tutte le stagioni.';

  @override
  String get wardrobeFormSize => 'Taglia';

  @override
  String get wardrobeFormStatus => 'Stato';

  @override
  String get wardrobeFormSubcategory => 'Sottocategoria';

  @override
  String get wardrobeFormType => 'Tipo';

  @override
  String get wardrobeMore => 'Altre opzioni';

  @override
  String get wardrobeNoMatchMessage =>
      'Prova a modificare la ricerca o i filtri.';

  @override
  String get wardrobeNoMatchTitle => 'Nessun capo corrispondente';

  @override
  String get wardrobeNotFound => 'Capo non trovato';

  @override
  String get wardrobeNotFoundMessage =>
      'Questo capo è stato eliminato o non appartiene a questo account.';

  @override
  String get wardrobePhotoCameraFailed =>
      'Impossibile aprire la fotocamera. Puoi controllare l\'autorizzazione nelle impostazioni.';

  @override
  String get wardrobePhotoCrop => 'Ritaglia / ruota';

  @override
  String get wardrobePhotoCropFailed =>
      'Impossibile aprire la schermata di ritaglio.';

  @override
  String get wardrobePhotoPickFailed =>
      'Impossibile selezionare la foto. Riprova.';

  @override
  String get wardrobePhotoPreview => 'Anteprima foto';

  @override
  String get wardrobePhotoProcessFailed =>
      'Impossibile elaborare questa foto. Provane un\'altra.';

  @override
  String get wardrobePhotoProcessing => 'Preparazione foto';

  @override
  String get wardrobePhotoRequired =>
      'Scegli una foto o seleziona il salvataggio senza foto.';

  @override
  String get wardrobeSearchHint => 'Cerca nome, brand o nota';

  @override
  String get wardrobeSelectorLabel => 'Selettore armadio';

  @override
  String get wardrobeSortLeastWorn => 'Meno indossati';

  @override
  String get wardrobeSortMostWorn => 'Più indossati';

  @override
  String get wardrobeSortName => 'Per nome';

  @override
  String get wardrobeSortNewest => 'Più recenti';

  @override
  String get wardrobeSortOldest => 'Meno recenti';

  @override
  String wardrobeStatusChanged(Object status) {
    return 'Stato: $status';
  }

  @override
  String get wardrobeStatusInvalid =>
      'Questo cambio di stato non è consentito.';

  @override
  String wardrobeStatusMoveTo(Object status) {
    return 'Segna come $status';
  }

  @override
  String get wardrobeSuggestCategory =>
      'Categoria suggerita (tocca per confermare):';

  @override
  String get wardrobeSuggestColors => 'Colori rilevati nella foto:';

  @override
  String get wardrobeSuggestNone =>
      'Impossibile suggerire una categoria dalla foto; sceglila tu.';

  @override
  String get wardrobeTools => 'Strumenti armadio';

  @override
  String get wardrobeUnarchive => 'Ripristina dall\'archivio';

  @override
  String get settingsLanguageSystem => 'Lingua del dispositivo';
}
