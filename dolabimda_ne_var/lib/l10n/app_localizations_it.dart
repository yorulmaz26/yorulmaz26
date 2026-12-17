// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get accAddToOutfit => 'Aggiungi all\'outfit';

  @override
  String get accAdded => 'Accessorio aggiunto all\'outfit';

  @override
  String get accColorCheck => 'Controlla l\'abbinamento dei colori';

  @override
  String get accColorOk => 'I colori si abbinano';

  @override
  String get accIdeaHair =>
      'Un\'acconciatura semplice o raccolta adatta all\'outfit.';

  @override
  String get accIdeaMakeup =>
      'Un tono di labbra o occhi vicino al colore d\'accento.';

  @override
  String get accIdeaNails =>
      'Uno smalto che riprende il colore d\'accento, o neutro.';

  @override
  String accIdeaWithColor(Object color) {
    return 'Un capo color $color potrebbe completare l\'outfit.';
  }

  @override
  String get accIdeas => 'Idee (non nel tuo guardaroba)';

  @override
  String get accIdeasNote => 'Sono solo idee, non consigli d\'acquisto.';

  @override
  String get accIntro =>
      'Scegli un outfit per vedere gli accessori abbinabili del tuo guardaroba e, a parte, idee che non possiedi. Gli accessori sono per tutti.';

  @override
  String get accKindBag => 'Borsa';

  @override
  String get accKindBelt => 'Cintura';

  @override
  String get accKindHair => 'Capelli';

  @override
  String get accKindJewelry => 'Gioielli';

  @override
  String get accKindMakeup => 'Trucco';

  @override
  String get accKindNails => 'Unghie';

  @override
  String get accKindOther => 'Altro accessorio';

  @override
  String get accKindScarf => 'Sciarpa';

  @override
  String get accKindTie => 'Cravatta';

  @override
  String get accKindWatch => 'Orologio';

  @override
  String get accOwned => 'Nel tuo guardaroba';

  @override
  String get accOwnedNone => 'Non ci sono accessori puliti nel tuo guardaroba.';

  @override
  String get accSuggestionBadge => 'Idea';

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
  String get analyzeAddToList => 'Aggiungi alla lista della spesa';

  @override
  String get analyzeBudgetLimit => 'Il tuo limite di budget';

  @override
  String get analyzeBudgetNoPrice =>
      'Nessun prezzo inserito: il budget non è stato calcolato. I prezzi non vengono mai stimati.';

  @override
  String analyzeBudgetOver(Object over, Object total) {
    return 'Budget superato: insieme alla tua lista il totale è $total, cioè $over oltre il limite.';
  }

  @override
  String analyzeBudgetProjected(Object total) {
    return 'Con questo, la tua lista della spesa aperta arriva a $total.';
  }

  @override
  String analyzeBudgetWithin(Object limit, Object total) {
    return 'Insieme alla tua lista il totale è $total, entro il limite di $limit.';
  }

  @override
  String get analyzeCategory => 'Categoria';

  @override
  String get analyzeColor => 'Colore';

  @override
  String get analyzeColorNothingToCompare =>
      'Non ci sono capi puliti complementari con un colore da confrontare.';

  @override
  String analyzeColorResult(Object ok, Object total) {
    return 'Secondo le regole dei colori, si abbina a $ok capi puliti complementari su $total.';
  }

  @override
  String get analyzeColorUnknown =>
      'Nessun colore selezionato: l’abbinamento dei colori non è stato calcolato.';

  @override
  String analyzeDataUsed(Object count) {
    return 'Dati usati: categoria, colore e stagione dei $count capi puliti e attivi del tuo armadio, più ciò che hai inserito. Le regole sono le stesse dei suggerimenti outfit.';
  }

  @override
  String get analyzeIntro =>
      'Descrivi il capo che pensi di comprare e scopri come si abbina ai capi reali del tuo armadio. Non diamo un punteggio unico: mostriamo solo le componenti del calcolo.';

  @override
  String get analyzeKindNeed => 'L’hai segnato come necessità.';

  @override
  String get analyzeKindWant => 'L’hai segnato come desiderio: non c’è fretta.';

  @override
  String get analyzeLink => 'Link del prodotto';

  @override
  String get analyzeLinkInvalid =>
      'Puoi inserire solo un link valido che inizia con https://.';

  @override
  String get analyzeLinkNote =>
      'Il link viene salvato solo come nota. Dettagli, prezzo e disponibilità del prodotto non vengono letti né verificati dal link: inserisci i dati a mano.';

  @override
  String get analyzeNameRequired =>
      'Inserisci un nome per aggiungerlo alla lista.';

  @override
  String analyzeOutfits(Object count, Object seasons) {
    return 'Per $seasons, questo capo rende possibili $count nuovi outfit validi.';
  }

  @override
  String analyzeOutfitsCapped(Object count, Object seasons) {
    return 'Per $seasons, questo capo rende possibili almeno $count nuovi outfit validi (il conteggio si ferma qui).';
  }

  @override
  String get analyzePattern => 'Fantasia';

  @override
  String get analyzePhotoAdd => 'Aggiungi foto (facoltativa)';

  @override
  String get analyzePhotoChange => 'Cambia foto';

  @override
  String get analyzePhotoNote =>
      'La foto viene usata solo su questo dispositivo per suggerire i colori e viene eliminata quando esci dall\'analisi. Categoria e colore non vengono rilevati automaticamente: li scegli tu.';

  @override
  String get analyzePhotoSuggested =>
      'Colori suggeriti dalla foto (tocca per confermare):';

  @override
  String get analyzePickCategory =>
      'Scegli prima una categoria per vedere l\'analisi.';

  @override
  String get analyzePreview => 'Outfit di esempio con questo capo';

  @override
  String analyzePreviewItem(Object n) {
    return 'Outfit di esempio $n';
  }

  @override
  String get analyzePreviewNone =>
      'Al momento non è possibile creare un outfit valido con questo capo:';

  @override
  String get analyzeResults => 'Compatibilità con l\'armadio';

  @override
  String get analyzeSeasons => 'Stagioni';

  @override
  String analyzeSimilar(Object count) {
    return 'Capi simili ($count)';
  }

  @override
  String get analyzeSimilarNote =>
      'La somiglianza è un suggerimento basato su categoria, colore e fantasia: non significa che i capi siano identici.';

  @override
  String analyzeSlotCount(Object count, Object slot) {
    return 'Hai già $count capi $slot per queste stagioni.';
  }

  @override
  String analyzeSlotGap(Object slot) {
    return 'Non hai capi $slot per queste stagioni: questo capo colma una lacuna.';
  }

  @override
  String get analyzeUpdateItem => 'Aggiorna l\'elemento della lista';

  @override
  String get appCompany => 'Magic Lumos Software';

  @override
  String get appName => 'ClosetNexa';

  @override
  String get appNameShort => 'ClosetNexa';

  @override
  String get appSlogan => 'Il tuo armadio. Il tuo stile. Il tuo mondo.';

  @override
  String get archiveAdd => 'Archivia capi';

  @override
  String archiveDone(Object count) {
    return '$count capi archiviati.';
  }

  @override
  String get archiveEmpty => 'Nessun capo in archivio.';

  @override
  String get archiveIntro =>
      'Sposta in archivio i capi fuori stagione o che non usi ora. Non vengono eliminati: i tuoi outfit passati restano intatti e sono esclusi da suggerimenti e statistiche attive.';

  @override
  String get archiveNote =>
      'I capi senza stagione valgono per tutto l’anno e non rientrano nel suggerimento stagionale.';

  @override
  String get archiveReason => 'Motivo dell’archiviazione';

  @override
  String get archiveReasonDisposal => 'Ceduto / venduto';

  @override
  String get archiveReasonInactive => 'Inattivo (per ora non usato)';

  @override
  String get archiveReasonOther => 'Altro';

  @override
  String get archiveReasonSeason => 'Fuori stagione';

  @override
  String get archiveRestore => 'Ripristina';

  @override
  String archiveRestored(Object count) {
    return '$count capi ripristinati.';
  }

  @override
  String archiveSeasonBody(Object count) {
    return '$count capi non sono segnati per questa stagione. Se vuoi puoi rivederli e archiviarli.';
  }

  @override
  String get archiveSeasonNone => 'Nessun capo risulta fuori stagione.';

  @override
  String get archiveSeasonReview => 'Rivedi';

  @override
  String archiveSeasonTitle(Object season) {
    return 'Archivio stagionale ($season)';
  }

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
  String get calendarReminderTime => 'Orario promemoria';

  @override
  String get calendarReminderTitle => 'L\'outfit di oggi';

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
  String capsuleColors(Object count) {
    return 'Varietà di famiglie di colore: $count';
  }

  @override
  String get capsuleDeleteBody =>
      'La capsule viene eliminata; i capi restano nel tuo armadio.';

  @override
  String get capsuleEmpty => 'Ancora nessuna capsule.';

  @override
  String get capsuleIntro =>
      'Crea una capsule con pochi capi: l’app conta gli outfit validi reali che puoi comporre.';

  @override
  String capsuleMissing(Object list) {
    return 'Mancano: $list';
  }

  @override
  String get capsuleName => 'Nome della capsule';

  @override
  String get capsuleNameHint => 'es. Ufficio autunno';

  @override
  String get capsuleNew => 'Nuova capsule';

  @override
  String get capsuleNoPieces => 'Nessun capo selezionato.';

  @override
  String capsuleOutfits(Object count) {
    return '$count outfit validi';
  }

  @override
  String capsuleOutfitsCapped(Object count) {
    return 'Almeno $count outfit validi';
  }

  @override
  String capsulePerPiece(Object value) {
    return 'Outfit per capo: $value';
  }

  @override
  String get capsulePick => 'Scegli i capi della capsule';

  @override
  String capsulePieces(Object count) {
    return 'Capi ($count)';
  }

  @override
  String get capsuleRuleNote =>
      'Il conteggio segue la stessa regola dei suggerimenti: (sopra + sotto o pezzo unico) + scarpe con colori abbinati. Lo stato pulito/sporco non conta nella pianificazione.';

  @override
  String capsuleSeasons(Object list) {
    return 'Stagioni con outfit validi: $list';
  }

  @override
  String capsuleSummary(Object outfits, Object pieces, Object target) {
    return '$pieces capi · $outfits outfit · obiettivo $target';
  }

  @override
  String get capsuleTarget => 'Numero di outfit obiettivo';

  @override
  String capsuleTargetMet(Object target) {
    return 'Obiettivo di $target outfit raggiunto.';
  }

  @override
  String capsuleTargetMissing(Object left, Object target) {
    return 'Obiettivo $target; ne mancano $left.';
  }

  @override
  String get care2ActionDone => 'Pulito';

  @override
  String get care2ActionDryClean => 'In tintoria';

  @override
  String get care2ActionIron => 'Stirato';

  @override
  String get care2ActionRepair => 'Manda a riparare';

  @override
  String get care2ActionRepaired => 'Tornato dalla riparazione';

  @override
  String get care2ActionWash => 'Metti a lavare';

  @override
  String get care2Applied => 'Cura registrata.';

  @override
  String get care2GroupBleach => 'Candeggio';

  @override
  String get care2GroupDry => 'Asciugatura';

  @override
  String get care2GroupIron => 'Stiratura';

  @override
  String get care2GroupPro => 'Pulitura professionale';

  @override
  String get care2GroupWash => 'Lavaggio';

  @override
  String get care2Intro =>
      'Registra lavaggi, lavaggi a secco, stiratura e riparazioni. Gli stati seguono le stesse regole della cura di base.';

  @override
  String get care2Label => 'Etichetta di manutenzione';

  @override
  String get care2LabelNote =>
      'Le etichette non vengono lette automaticamente; scegli i simboli come sull’etichetta. Le istruzioni del produttore hanno sempre la priorità.';

  @override
  String get care2NoLabel => 'Nessuna etichetta inserita';

  @override
  String get care2NotAllowed =>
      'Questa azione non è possibile nello stato attuale del capo.';

  @override
  String get care2Note => 'Nota di manutenzione';

  @override
  String get care2NoteHelp =>
      'Puoi aggiungere eventuali istruzioni extra presenti sull’etichetta.';

  @override
  String get care2SymbolBleachOk => 'Candeggio consentito';

  @override
  String get care2SymbolDryClean => 'Lavaggio a secco';

  @override
  String get care2SymbolFlatDry => 'Asciugare in piano';

  @override
  String get care2SymbolHandWash => 'Lavaggio a mano';

  @override
  String get care2SymbolIronHigh => 'Stirare ad alta temperatura';

  @override
  String get care2SymbolIronLow => 'Stirare a bassa temperatura';

  @override
  String get care2SymbolIronMedium => 'Stirare a media temperatura';

  @override
  String get care2SymbolLineDry => 'Asciugare appeso';

  @override
  String get care2SymbolNoBleach => 'Non candeggiare';

  @override
  String get care2SymbolNoDryClean => 'Non lavare a secco';

  @override
  String get care2SymbolNoIron => 'Non stirare';

  @override
  String get care2SymbolNoTumble => 'Non usare l’asciugatrice';

  @override
  String get care2SymbolNoWash => 'Non lavare';

  @override
  String get care2SymbolTumbleLow => 'Asciugatrice a bassa temperatura';

  @override
  String get care2SymbolTumbleNormal => 'Asciugatrice';

  @override
  String get care2SymbolWash30 => 'Lavaggio a 30 °C';

  @override
  String get care2SymbolWash40 => 'Lavaggio a 40 °C';

  @override
  String get care2SymbolWash60 => 'Lavaggio a 60 °C';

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
  String get challengeAbandon => 'Abbandona';

  @override
  String get challengeActive => 'Sfide in corso';

  @override
  String get challengeAvailable => 'Inizia una sfida';

  @override
  String get challengeFewPiecesDesc =>
      'Scegli 3–10 capi; per 5 dei prossimi 7 giorni indossa solo quelli.';

  @override
  String get challengeFewPiecesMin => 'Scegli almeno 3 capi.';

  @override
  String get challengeFewPiecesPick => 'Scegli 3–10 capi';

  @override
  String get challengeFewPiecesTitle => 'Una settimana con pochi capi';

  @override
  String get challengeForgottenDesc =>
      'Entro 14 giorni indossa un capo che non usi da 90 giorni.';

  @override
  String get challengeForgottenNone =>
      'Nessun capo inutilizzato da 90 giorni: questa sfida per ora non serve.';

  @override
  String get challengeForgottenTitle => 'Capo dimenticato';

  @override
  String get challengeHistory => 'Sfide passate';

  @override
  String get challengeIntro =>
      'Sfide facoltative per riscoprire ciò che hai. I progressi derivano solo dagli utilizzi reali registrati; nessuna sfida richiede acquisti.';

  @override
  String get challengeNoShoppingDesc =>
      'Per 7 giorni nessun nuovo acquisto registrato. Un capo con data d’acquisto o una voce della spesa segnata come “acquistata” fa terminare la sfida.';

  @override
  String get challengeNoShoppingTitle => 'Settimana senza acquisti';

  @override
  String get challengeNote =>
      'I progressi si aggiornano quando confermi un outfit come indossato nel calendario o registri un utilizzo.';

  @override
  String challengeProgress(Object progress, Object target) {
    return 'Progressi: $progress/$target';
  }

  @override
  String get challengeSevenDaysDesc =>
      'Entro 14 giorni indossa un outfit diverso in 7 giorni distinti.';

  @override
  String get challengeSevenDaysTitle => '7 giorni diversi';

  @override
  String get challengeStart => 'Inizia';

  @override
  String get challengeStarted => 'Sfida iniziata.';

  @override
  String get challengeStateAbandoned => 'Abbandonata';

  @override
  String get challengeStateActive => 'In corso';

  @override
  String get challengeStateCompleted => 'Completata';

  @override
  String get challengeStateExpired => 'Tempo scaduto';

  @override
  String get challengeStateFailed => 'Non completata';

  @override
  String get chatBubbleLocal => 'Suggerimento locale';

  @override
  String get chatClearBody =>
      'Tutta la cronologia della chat su questo dispositivo viene eliminata definitivamente.';

  @override
  String get chatClearConfirm => 'Elimina';

  @override
  String get chatClearTitle => 'Elimina chat';

  @override
  String get chatConsentNotSent =>
      'Non vengono inviati: foto, note, prezzi, posizione.';

  @override
  String get chatConsentSent =>
      'Vengono inviati: la tua richiesta e ID, categoria, colore, stagione, fantasia e materiale dei tuoi capi.';

  @override
  String get chatConsentTitle => 'Consenti l\'assistente di stile AI';

  @override
  String get chatConsentTraining =>
      'I tuoi dati non vengono usati per addestrare modelli o per analisi.';

  @override
  String get chatConsentVoice =>
      'Per le richieste vocali viene inviato solo il testo che confermi; nessun audio.';

  @override
  String chatDropped(Object n) {
    return '$n capi suggeriti non presenti nel tuo armadio sono stati nascosti.';
  }

  @override
  String get chatFallbackInvalid =>
      'L\'AI non ha dato una risposta valida; nessuna quota usata. Sotto trovi i suggerimenti del motore sul dispositivo.';

  @override
  String get chatFallbackNoConsent =>
      'Il permesso AI è disattivato. È stato usato il motore sul dispositivo; nulla è stato inviato.';

  @override
  String get chatFallbackNotConfigured =>
      'L\'assistente di stile AI non è configurato sul server in questa versione. È stato usato il motore sul dispositivo.';

  @override
  String get chatFallbackOffline =>
      'Nessuna connessione. È stato usato il motore sul dispositivo.';

  @override
  String get chatFallbackQuota =>
      'La tua quota AI è esaurita. Fino al rinnovo viene usato il motore sul dispositivo.';

  @override
  String get chatFallbackRate =>
      'Troppe richieste; riprova tra poco. Per ora suggerimenti locali:';

  @override
  String get chatFallbackSignedOut =>
      'Per l\'assistente AI devi accedere. È stato usato il motore sul dispositivo.';

  @override
  String get chatFallbackUnavailable =>
      'L\'AI è temporaneamente non disponibile. È stato usato il motore sul dispositivo.';

  @override
  String get chatHint => 'Es. cosa metto domani a scuola con i pantaloni neri?';

  @override
  String get chatListening =>
      'In ascolto… puoi modificare il testo prima di inviarlo';

  @override
  String get chatLocalEmpty =>
      'Non ci sono abbastanza capi puliti nel tuo armadio per un suggerimento.';

  @override
  String get chatLocalMore => 'Apri nei suggerimenti avanzati';

  @override
  String get chatLocalNote =>
      'L\'AI può suggerire solo capi reali del tuo armadio. I suggerimenti che non possiedi sono mostrati a parte come \"non nel tuo armadio\".';

  @override
  String get chatLocalTitle => 'Dal motore sul dispositivo';

  @override
  String get chatMicStart => 'Richiesta vocale';

  @override
  String get chatMicStop => 'Interrompi l\'ascolto';

  @override
  String get chatMicUnavailable =>
      'Permesso microfono negato o riconoscimento vocale non disponibile. Puoi continuare a scrivere.';

  @override
  String get chatMissingBadge => 'Non posseduto';

  @override
  String get chatMissingNote => 'Sono solo idee; non sono nel tuo armadio.';

  @override
  String get chatMissingTitle => 'Idee non presenti nel tuo armadio';

  @override
  String chatOutfit(Object n) {
    return 'Outfit $n';
  }

  @override
  String get chatSend => 'Invia';

  @override
  String get chatSignIn =>
      'L\'assistente di stile AI richiede un account. Senza accedere puoi comunque usare il motore sul dispositivo.';

  @override
  String get cloudErrorAlreadyMember => 'Fai già parte di questa famiglia.';

  @override
  String get cloudErrorFamilyFull =>
      'Questo gruppo è al completo; non si possono aggiungere membri.';

  @override
  String get cloudErrorGeneric =>
      'Qualcosa è andato storto. Riprova più tardi.';

  @override
  String get cloudErrorInvitationExpired =>
      'L’invito è scaduto. Chiedine uno nuovo.';

  @override
  String get cloudErrorInvitationInvalid =>
      'L’invito non è valido o è stato revocato.';

  @override
  String get cloudErrorNotAllowed => 'Non hai l’autorizzazione per farlo.';

  @override
  String get cloudErrorNotConfigured =>
      'Questo servizio cloud non è disponibile: non è ancora configurato sul server.';

  @override
  String get cloudErrorOffline =>
      'Impossibile connettersi. Controlla la connessione e riprova.';

  @override
  String get cloudErrorQuota =>
      'Limite di utilizzo raggiunto. Riprova più tardi.';

  @override
  String get cloudErrorSignIn => 'Per farlo devi accedere con il tuo account.';

  @override
  String get cloudErrorTooManyFamilies => 'Puoi creare al massimo 3 gruppi.';

  @override
  String get cloudErrorTransferFirst =>
      'Prima di uscire, trasferisci la proprietà a un altro membro.';

  @override
  String get cloudNeedAccount =>
      'Per usare questa funzione accedi con il tuo account. Come ospite i tuoi dati restano solo su questo dispositivo.';

  @override
  String get cloudUnavailableTitle => 'Non disponibile al momento';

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
  String get coloranAddManual => 'Scegli i colori';

  @override
  String get coloranAdded => 'Aggiunto alla palette.';

  @override
  String get coloranAlready => 'Questo colore è già nella palette.';

  @override
  String get coloranDecodeFailed => 'Impossibile aprire la foto.';

  @override
  String get coloranIntro =>
      'Crea una palette personale con i colori che ami. Viene usata come colori preferiti nei suggerimenti e nelle analisi.';

  @override
  String coloranNearest(Object name) {
    return 'Colore più vicino: $name';
  }

  @override
  String get coloranNoInference =>
      'La foto è facoltativa, elaborata solo sul dispositivo e non salvata. L’app non fa deduzioni su viso, pelle o origini; la palette la decidi tu.';

  @override
  String get coloranPalette => 'La mia palette';

  @override
  String get coloranPaletteEmpty =>
      'La tua palette è vuota. Aggiungi colori qui sotto.';

  @override
  String get coloranPhoto => 'Campiona un colore da una foto (facoltativo)';

  @override
  String get coloranPhotoHelp =>
      'Scegli una foto e tocca il punto di cui vuoi il colore, ad esempio un tessuto che ti piace.';

  @override
  String get coloranPick => 'Scegli foto';

  @override
  String get coloranPickOther => 'Scegli un’altra foto';

  @override
  String get coloranTapHint => 'Tocca la foto per campionare un colore.';

  @override
  String get coloranUncertain =>
      'Il campione potrebbe essere disomogeneo o la luce scarsa/eccessiva; controlla il risultato.';

  @override
  String get coloranUncertainty =>
      'Nelle foto i colori possono apparire diversi dalla realtà a causa di luce, fotocamera e bilanciamento del bianco: il campione è solo un suggerimento.';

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
  String get commonPremiumBadge => 'Premium';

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
  String get commonUnavailableShort => 'Inattivo';

  @override
  String get commonUndo => 'Annulla';

  @override
  String get commonUnknown => 'Sconosciuto';

  @override
  String get commonYes => 'Sì';

  @override
  String get consentOff => 'Disattivato — nulla viene inviato';

  @override
  String get consentOn => 'Attivo';

  @override
  String get consentRevokeNote =>
      'Puoi disattivarlo in qualsiasi momento; dopo non parte nessuna nuova richiesta.';

  @override
  String get consentSignInAction => 'Accedi';

  @override
  String get consentSignInTitle => 'Account necessario';

  @override
  String get coupleCreate => 'Crea gruppo di coppia';

  @override
  String get coupleCreated =>
      'Gruppo di coppia creato. Ora invita il tuo partner.';

  @override
  String get coupleIntro =>
      'Due adulti possono vedere outfit coordinati per colore e stile condividendo i capi che scelgono. Serve il consenso separato di entrambi.';

  @override
  String get coupleInviteAction => 'Invita il tuo partner';

  @override
  String get coupleInviteTitle => 'Invito al partner';

  @override
  String get coupleLeave => 'Esci dal gruppo di coppia';

  @override
  String get coupleLeaveBody =>
      'Se esci, la condivisione si chiude subito e i capi condivisi vengono eliminati.';

  @override
  String get coupleMyConsent => 'Acconsento alla condivisione di coppia';

  @override
  String get coupleMyConsentHelp =>
      'Se ritiri il consenso, la condivisione si chiude subito e i capi condivisi vengono eliminati.';

  @override
  String get coupleNoteAdults =>
      'La condivisione di coppia è solo per due adulti.';

  @override
  String get coupleNoteRevoke =>
      'L’accesso si chiude subito quando uno dei due ritira il consenso o esce.';

  @override
  String couplePairMine(Object items) {
    return 'Tu: $items';
  }

  @override
  String couplePairPartner(Object items) {
    return 'Il tuo partner: $items';
  }

  @override
  String get couplePartnerConsentNo =>
      'Il tuo partner non ha ancora dato il consenso.';

  @override
  String get couplePartnerConsentYes => 'Il tuo partner ha dato il consenso.';

  @override
  String couplePartnerShared(Object n) {
    return 'Capi condivisi dal partner: $n';
  }

  @override
  String get coupleShareEmpty =>
      'Nel tuo guardaroba non ci sono capi da condividere.';

  @override
  String get coupleShareTitle => 'Capi che condividi';

  @override
  String get coupleShareWhat =>
      'Vengono condivisi solo nome, tipo, colore, stagione e occasione. Foto, prezzi, marche e note no.';

  @override
  String get coupleStatusClosed =>
      'Condivisione chiusa: servono entrambi i consensi.';

  @override
  String get coupleStatusOpen => 'Condivisione attiva';

  @override
  String get coupleSuggestAction => 'Suggerisci outfit coordinati';

  @override
  String get coupleSuggestNone =>
      'Al momento non è possibile creare una coppia di outfit coordinati validi con i capi condivisi.';

  @override
  String get coupleSuggestTitle => 'Outfit coordinati insieme';

  @override
  String get coupleUnnamed => 'Capo senza nome';

  @override
  String get coupleWaitingPartner => 'In attesa che il tuo partner si unisca';

  @override
  String get dailyAlternatives => 'Alternative';

  @override
  String get dailyAlternativesNote =>
      'Se scegli un\'alternativa, ti verrà chiesto prima di sostituire il piano attuale.';

  @override
  String get dailyDirtyMessage =>
      'I capi scelti vengono segnati come sporchi e non saranno suggeriti finché non sono puliti. Puoi non sceglierne nessuno.';

  @override
  String get dailyDirtyTitle => 'Quali capi vanno lavati?';

  @override
  String get dailyNoPlan =>
      'Nessun piano per questo giorno; puoi pianificare uno dei suggerimenti qui sotto.';

  @override
  String get dailyNotifBody =>
      'Dai un\'occhiata al piano e ai suggerimenti di oggi.';

  @override
  String get dailyNotifTitle => 'Cosa indosso oggi?';

  @override
  String get dailyOpenDay => 'Apri giorno';

  @override
  String get dailyPlan => 'Piano del giorno';

  @override
  String get dailyReminder => 'Promemoria mattutino';

  @override
  String dailyReminderAt(Object time) {
    return 'Verso le $time';
  }

  @override
  String get dailyReminderDenied =>
      'Notifiche non consentite; puoi comunque vedere i suggerimenti nell\'app.';

  @override
  String get dailyReminderNote =>
      'Il promemoria viene reimpostato per la mattina successiva ogni volta che apri l\'app. Può arrivare con qualche minuto di ritardo per i limiti di batteria e di sistema.';

  @override
  String get dailyReminderOff => 'Disattivato';

  @override
  String get dailyReminderSet => 'Promemoria mattutino impostato';

  @override
  String get dailyReminderTime => 'Orario del promemoria';

  @override
  String get dailyReminderToggle => 'Ricordamelo ogni mattina';

  @override
  String get dailyShowAlternatives => 'Mostra alternative';

  @override
  String get dailySuggestions => 'Suggerimenti';

  @override
  String get dailyTomorrow => 'Domani';

  @override
  String get dailyWeatherConcern =>
      'Questo piano potrebbe non essere ideale per il meteo inserito. Non è cambiato nulla; se vuoi guarda le alternative.';

  @override
  String get disposalAdd => 'Aggiungi a una lista';

  @override
  String get disposalDoneBody =>
      'Il capo viene archiviato come “ceduto / venduto”. Outfit e statistiche passati restano.';

  @override
  String get disposalDoneRepairBody =>
      'Il capo viene segnato come tornato dalla riparazione e impostato come pulito.';

  @override
  String get disposalEmpty => 'Le tue liste sono vuote.';

  @override
  String get disposalHistory => 'Storico delle cessioni';

  @override
  String get disposalHistoryEmpty => 'Ancora nessun record.';

  @override
  String get disposalKindDiscard => 'Ricicla / elimina';

  @override
  String get disposalKindDonate => 'Dona';

  @override
  String get disposalKindRepair => 'Ripara';

  @override
  String get disposalKindSell => 'Vendi';

  @override
  String get disposalListed => 'Aggiunto alla lista.';

  @override
  String get disposalLists => 'Liste dona / vendi / ripara';

  @override
  String get disposalMarkDone => 'Segna come completato';

  @override
  String get disposalNoPlatform =>
      'Non c’è integrazione con marketplace, pagamenti o spedizioni: le liste servono solo a te.';

  @override
  String get disposalStatusCancelled => 'Annullato';

  @override
  String get disposalStatusDone => 'Completato';

  @override
  String get disposalStatusListed => 'In lista';

  @override
  String get eventsAnniversary => 'Anniversario';

  @override
  String get eventsAnniversaryHint =>
      'Elegante e personale; prima i tuoi capi preferiti.';

  @override
  String get eventsBirthday => 'Compleanno';

  @override
  String get eventsBirthdayHint =>
      'Casual ma curato; una buona giornata per il colore.';

  @override
  String get eventsDressActive => 'Sportivo';

  @override
  String get eventsDressCasual => 'Casual';

  @override
  String get eventsDressFormal => 'Formale';

  @override
  String get eventsDressSmart => 'Elegante';

  @override
  String get eventsEngagement => 'Fidanzamento';

  @override
  String get eventsEngagementHint =>
      'Un codice formale simile al matrimonio; capi curati ed eleganti.';

  @override
  String get eventsGraduation => 'Laurea';

  @override
  String get eventsGraduationHint =>
      'Elegante ma comodo; attenzione alle scarpe, starai molto in piedi.';

  @override
  String get eventsIntro =>
      'Scegli un\'occasione e ti verranno suggeriti outfit del tuo guardaroba adatti al dress code. Prima scegli la data.';

  @override
  String get eventsJobInterview => 'Colloquio di lavoro';

  @override
  String get eventsJobInterviewHint =>
      'Semplice ed elegante; camicie, pantaloni e blazer in primo piano.';

  @override
  String get eventsNote =>
      'I dress code sono indicazioni generali; vale sempre la richiesta di chi organizza.';

  @override
  String get eventsPickDate => 'Data dell\'evento';

  @override
  String get eventsSchoolWork => 'Scuola / lavoro';

  @override
  String get eventsSchoolWorkHint =>
      'Ordinato e comodo; prima i capi indicati per il lavoro.';

  @override
  String get eventsTitle => 'Occasione speciale';

  @override
  String get eventsWedding => 'Matrimonio';

  @override
  String get eventsWeddingHint =>
      'Capi formali in primo piano; sneaker, shorts e t-shirt vengono esclusi.';

  @override
  String familyCardTitle(Object n) {
    return 'Guardaroba di famiglia · $n membri';
  }

  @override
  String get familyChildren =>
      'I profili per bambini non sono disponibili in questa versione. Condivisione social, foto del corpo e prova virtuale non sono mai attive per i bambini.';

  @override
  String get familyCreate => 'Crea gruppo famiglia';

  @override
  String get familyCreated => 'Gruppo famiglia creato.';

  @override
  String get familyEmpty => 'Non fai ancora parte di un gruppo famiglia.';

  @override
  String get familyInviteAction => 'Invita un membro';

  @override
  String get familyInviteBody =>
      'Condividi questo link solo con la persona che vuoi invitare. È valido 7 giorni e si può usare una sola volta.';

  @override
  String get familyInviteCopy => 'Copia';

  @override
  String familyInviteExpires(Object time) {
    return 'Scade: $time';
  }

  @override
  String get familyInviteRevoke => 'Revoca invito';

  @override
  String get familyInviteRevoked => 'Invito revocato.';

  @override
  String get familyInviteShare => 'Condividi';

  @override
  String familyInviteShareText(Object link) {
    return 'Il mio invito a ClosetNexa: $link';
  }

  @override
  String get familyInviteTitle => 'Link di invito';

  @override
  String get familyInviteViewer => 'Invita un osservatore';

  @override
  String get familyJoinAction => 'Unisciti';

  @override
  String get familyJoinField => 'Link o codice di invito';

  @override
  String get familyJoinHint => 'Incolla il link che hai ricevuto';

  @override
  String get familyJoinTitle => 'Unisciti con un invito';

  @override
  String get familyJoined => 'Ti sei unito al gruppo.';

  @override
  String get familyLabelTitle => 'Nome da mostrare su questo dispositivo';

  @override
  String get familyLeave => 'Esci dal gruppo';

  @override
  String get familyLeaveBody =>
      'Se esci, i capi che hai condiviso vengono rimossi dal gruppo. Il tuo guardaroba resta tuo.';

  @override
  String get familyLeaveDeleteBody =>
      'Sei l’unico membro: se esci, il gruppo e le condivisioni vengono eliminati.';

  @override
  String get familyLeft => 'Sei uscito dal gruppo.';

  @override
  String familyMemberAnon(Object id) {
    return 'Membro $id';
  }

  @override
  String familyMyRole(Object role) {
    return 'Il tuo ruolo: $role';
  }

  @override
  String get familyNoContacts =>
      'I tuoi contatti non vengono mai letti; gli inviti funzionano solo tramite un link che condividi tu.';

  @override
  String get familyOwnership =>
      'Ogni membro possiede il proprio guardaroba. Nel gruppo vengono condivisi solo i capi che scegli; le condivisioni vengono eliminate quando l’accesso viene rimosso.';

  @override
  String get familyRemoveAction => 'Rimuovi dal gruppo';

  @override
  String get familyRemoveBody =>
      'Questo membro perde l’accesso e i capi che ha condiviso vengono rimossi dal gruppo.';

  @override
  String get familyRemoveTitle => 'Rimuovere il membro?';

  @override
  String get familyRemoved => 'Membro rimosso.';

  @override
  String get familyRoleAdmin => 'Amministratore';

  @override
  String get familyRoleMember => 'Membro';

  @override
  String get familyRoleOwner => 'Proprietario';

  @override
  String get familyRoleViewer => 'Osservatore';

  @override
  String get familyTransferAction => 'Trasferisci proprietà';

  @override
  String get familyTransferBody =>
      'Questo membro diventa proprietario del gruppo; tu diventi amministratore.';

  @override
  String get familyTransferTitle => 'Trasferire la proprietà?';

  @override
  String get familyYou => 'Tu';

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
  String get featureShoppingAdd => 'Aggiungi alla lista';

  @override
  String get featureShoppingAnalyze => 'Analizza prima di comprare';

  @override
  String get featureShoppingAnalyzeDesc =>
      'Scopri quanti outfit creerebbe un capo con il tuo armadio prima di comprarlo.';

  @override
  String get featureShoppingDesc => 'Pianifica necessità e desideri.';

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
  String get featureStyleWorldDesc =>
      'Condividi outfit, lasciati ispirare e ricrea look con il tuo armadio.';

  @override
  String get featureStyleWorldFollowing => 'Seguiti';

  @override
  String get featureStyleWorldFollowingDesc => 'Post delle persone che segui.';

  @override
  String get featureStyleWorldGlobal => 'Impostazioni Esplora globale';

  @override
  String get featureStyleWorldGlobalDesc =>
      'Scegli tendenze locali o globali per paese, stagione e valuta.';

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
  String get garment2Location => 'Luogo (armadio/casa/deposito)';

  @override
  String get garment2Material => 'Materiale';

  @override
  String get garment2MaterialHint => 'es. cotone, lana, lino';

  @override
  String get garment2SizeSystem => 'Sistema taglie (facoltativo)';

  @override
  String get healthCOutfits => 'Potenziale di outfit';

  @override
  String get healthCUnique => 'Unicità';

  @override
  String get healthCUsage => 'Utilizzo';

  @override
  String get healthCVariety => 'Varietà';

  @override
  String healthDOutfits(Object count, Object full) {
    return '$count outfit validi ($full o più = punteggio pieno)';
  }

  @override
  String healthDUnique(Object dupes) {
    return '$dupes capi quasi identici (stesso tipo, colore e fantasia)';
  }

  @override
  String healthDUsage(Object active, Object worn) {
    return '$worn capi attivi su $active indossati negli ultimi 90 giorni.';
  }

  @override
  String healthDUsageInsufficient(
    Object days,
    Object minDays,
    Object minWears,
    Object wears,
  ) {
    return 'Dati insufficienti: $days giorni di storico, $wears record (servono almeno $minDays giorni e $minWears record).';
  }

  @override
  String healthDVariety(Object families, Object slots) {
    return 'Categorie base: $slots/4 · famiglie di colore: $families';
  }

  @override
  String get healthFormula =>
      'Formula: 100 × (0,40 Utilizzo + 0,20 Varietà + 0,25 Outfit + 0,15 Unicità). Le componenti senza dati sufficienti sono escluse e i pesi ricalcolati.';

  @override
  String healthNotEnough(Object count, Object min) {
    return 'Servono almeno $min capi attivi per il punteggio (ora $count).';
  }

  @override
  String get healthNotPerson =>
      'Questo punteggio misura solo la funzionalità dell’armadio; non valuta te, il tuo corpo o il tuo aspetto.';

  @override
  String get healthPartial =>
      'I dati di utilizzo sono insufficienti: il punteggio usa le altre componenti.';

  @override
  String healthScoreLabel(Object score) {
    return 'Punteggio di salute $score su 100';
  }

  @override
  String get healthTitle => 'Punteggio di salute dell’armadio';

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
  String importApply(Object count) {
    return 'Importa $count record';
  }

  @override
  String importDone(Object count) {
    return 'Importazione completata: $count record aggiunti.';
  }

  @override
  String get importErrorFormat =>
      'Questo file non è nel formato di esportazione dell’app.';

  @override
  String get importErrorNewer =>
      'Il file proviene da una versione più recente dell’app. Aggiorna prima l’app.';

  @override
  String get importErrorNotJson => 'Il file non è un JSON valido.';

  @override
  String get importErrorRead => 'Impossibile leggere il file.';

  @override
  String get importIntro =>
      'Importa un file di esportazione (JSON) creato da questa app. I record già presenti non vengono aggiunti due volte.';

  @override
  String get importInvalid => 'Impossibile importare questo file';

  @override
  String importMissingPhotos(Object count) {
    return '$count foto non trovate su questo dispositivo; i capi vengono aggiunti senza foto.';
  }

  @override
  String get importNothing => 'Nessun nuovo record da aggiungere';

  @override
  String get importOnDevice => 'Esportazioni su questo dispositivo';

  @override
  String get importPhotosNote =>
      'Le foto non sono incluse nel file di esportazione. Se una foto non è su questo dispositivo, il capo viene aggiunto senza. I promemoria non vengono ricreati; non si importa da altre app o siti.';

  @override
  String get importPickFile => 'Scegli file';

  @override
  String importPreview(Object source) {
    return 'Anteprima: $source';
  }

  @override
  String get importRemindersNote =>
      'I promemoria dei piani non vengono importati; reimpostali nel calendario se serve.';

  @override
  String importSkipped(Object count) {
    return '$count record erano già presenti e sono stati saltati.';
  }

  @override
  String get importTGarments => 'Capi';

  @override
  String get importTLocations => 'Luoghi';

  @override
  String get importTOther => 'Altri record';

  @override
  String get importTOutfits => 'Outfit';

  @override
  String get importTPlans => 'Piani del calendario';

  @override
  String get importTShopping => 'Voci della spesa';

  @override
  String get importTWears => 'Utilizzi registrati';

  @override
  String get inspoAddPiece => 'Aggiungi capo';

  @override
  String get inspoCategoryOnly =>
      'Abbinato solo per categoria perché non è stato indicato un colore.';

  @override
  String get inspoConfirmPiece => 'Conferma capo';

  @override
  String get inspoDoIHave => 'Ho questo look nel mio armadio?';

  @override
  String get inspoEdit => 'Modifica ispirazione';

  @override
  String get inspoEmptyBody =>
      'Aggiungi la foto o lo screenshot di un look che ti piace e segna i capi: vedremo se nel tuo armadio ce ne sono di simili.';

  @override
  String get inspoEmptyError => 'Aggiungi una foto, una nota o almeno un capo.';

  @override
  String get inspoEmptyTitle => 'La tua bacheca di ispirazione è vuota';

  @override
  String inspoHaveCount(Object have, Object total) {
    return 'Simili a $have capi su $total';
  }

  @override
  String get inspoLink => 'Link della fonte';

  @override
  String inspoMissing(Object count) {
    return 'Capi mancanti ($count)';
  }

  @override
  String get inspoMissingToShopping =>
      'Aggiungi i capi mancanti alla lista dei desideri';

  @override
  String get inspoNew => 'Aggiungi ispirazione';

  @override
  String get inspoNoPieces => 'Nessun capo segnato';

  @override
  String get inspoNoPiecesHelp =>
      'Segna prima i capi nell’immagine per confrontarli.';

  @override
  String get inspoNotFound =>
      'Questa ispirazione non è stata trovata o è stata eliminata.';

  @override
  String get inspoNote => 'Nota';

  @override
  String get inspoPhotoAdd => 'Aggiungi foto o screenshot';

  @override
  String get inspoPhotoChange => 'Cambia foto';

  @override
  String get inspoPhotoNote =>
      'La foto viene salvata solo su questo dispositivo. Salva immagini di altre persone solo come ispirazione personale.';

  @override
  String get inspoPieces => 'Capi nell’immagine';

  @override
  String get inspoPiecesNote =>
      'L’app non riconosce automaticamente i capi. Sei tu a segnare quelli che vedi con categoria e colore.';

  @override
  String get inspoResultComplete => 'Hai un capo simile per ogni elemento.';

  @override
  String inspoResultPartial(Object have, Object total) {
    return 'Hai qualcosa di simile per $have capi su $total.';
  }

  @override
  String get inspoShoppingNote => 'Aggiunto dalla bacheca di ispirazione';

  @override
  String get inspoUntitled => 'Ispirazione';

  @override
  String get journalAdd => 'Aggiungi al diario';

  @override
  String get journalDeleteMessage =>
      'La voce e la sua foto vengono eliminate da questo dispositivo.';

  @override
  String get journalDeleteTitle => 'Eliminare questa voce?';

  @override
  String get journalEmptyMessage =>
      'Salva gli outfit che hai indossato con foto e note.';

  @override
  String get journalEmptyTitle => 'Il tuo diario è vuoto';

  @override
  String get journalFilterNone => 'Nessuna voce corrisponde a questo filtro.';

  @override
  String get journalFilterPhoto => 'Con foto';

  @override
  String get journalNeedContent => 'Aggiungi un outfit, una foto o una nota.';

  @override
  String get journalOutfitOptional => 'Scegli un outfit (facoltativo)';

  @override
  String get journalPhotoCamera => 'Con la fotocamera';

  @override
  String get journalPhotoConfirmMessage =>
      'La foto viene salvata solo nel tuo diario su questo dispositivo.';

  @override
  String get journalPhotoConfirmTitle => 'Aggiungere questa foto?';

  @override
  String get journalPhotoFailed =>
      'Impossibile elaborare la foto. Prova con un\'altra.';

  @override
  String get journalPhotoGallery => 'Dalla galleria';

  @override
  String get journalPhotoNote =>
      'Viene usata solo l\'immagine che scegli; si usa il selettore di foto di sistema, senza accesso alla galleria.';

  @override
  String get journalPrivate =>
      'Il tuo diario è privato: resta su questo dispositivo e non viene condiviso.';

  @override
  String get locationsAdd => 'Aggiungi luogo';

  @override
  String get locationsAll => 'Tutti';

  @override
  String get locationsAssign => 'Sposta capi qui';

  @override
  String locationsAssignTitle(Object name) {
    return 'Sposta in $name';
  }

  @override
  String locationsAssigned(Object count) {
    return '$count capi spostati.';
  }

  @override
  String get locationsDefault => 'predefinito';

  @override
  String locationsDeleteBody(Object count, Object target) {
    return 'I $count capi presenti verranno spostati in “$target”.';
  }

  @override
  String get locationsDeleteTitle => 'Eliminare il luogo?';

  @override
  String locationsDeleted(Object count) {
    return 'Luogo eliminato, $count capi spostati.';
  }

  @override
  String get locationsIntro =>
      'Organizza i tuoi capi per armadio, casa e deposito. Se elimini un luogo, i capi passano all’armadio predefinito; nessun capo viene eliminato.';

  @override
  String get locationsKindCloset => 'Armadio';

  @override
  String get locationsKindHome => 'Altra casa';

  @override
  String get locationsKindStorage => 'Deposito';

  @override
  String get locationsMoveDown => 'Sposta giù';

  @override
  String get locationsMoveUp => 'Sposta su';

  @override
  String get locationsName => 'Nome del luogo';

  @override
  String get locationsShowInWardrobe => 'Mostra nell’armadio';

  @override
  String get moodBold => 'Audace';

  @override
  String get moodBoldDesc => 'Colori e fantasie decisi.';

  @override
  String get moodClassic => 'Classico';

  @override
  String get moodClassicDesc => 'Colori neutri e capi eleganti.';

  @override
  String get moodEnergetic => 'Energico';

  @override
  String get moodEnergeticDesc => 'Colori vivaci e brillanti.';

  @override
  String get moodIntro =>
      'Come vuoi sentirti oggi? La tua scelta orienta i suggerimenti, senza etichettarti.';

  @override
  String get moodMinimal => 'Minimal';

  @override
  String get moodMinimalDesc => 'Semplice, neutro ed essenziale.';

  @override
  String get moodNote =>
      'L\'umore aggiunge punti solo in base a colori e tipi di capo.';

  @override
  String get moodRelaxed => 'Rilassato';

  @override
  String get moodRelaxedDesc => 'Capi casual e comodi.';

  @override
  String get moodRomantic => 'Romantico';

  @override
  String get moodRomanticDesc =>
      'Toni delicati, fantasie floreali e capi morbidi.';

  @override
  String get moodSporty => 'Sportivo';

  @override
  String get moodSportyDesc => 'Capi che lasciano libertà di movimento.';

  @override
  String get moodTitle => 'Umore';

  @override
  String get notifChannelReminders => 'Promemoria';

  @override
  String get notifChannelRemindersDesc =>
      'Promemoria per i piani outfit e lo stile del giorno';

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
  String get optimizeDays => 'giorni';

  @override
  String optimizeInsufficient(Object days, Object threshold) {
    return 'Il tuo storico copre $days giorni, non ancora sufficienti per una soglia di $threshold giorni. I risultati non sono definitivi.';
  }

  @override
  String get optimizeIntro =>
      'Vedi i capi che non indossi da tempo, in base ai tuoi utilizzi reali, e aggiungili se vuoi a una lista da donare, vendere o riparare.';

  @override
  String optimizeLastWorn(Object date, Object days) {
    return 'Ultimo utilizzo: $date ($days giorni fa)';
  }

  @override
  String optimizeNeverWorn(Object days) {
    return 'Nessun utilizzo registrato · nell’armadio da $days giorni';
  }

  @override
  String get optimizeNotAnOrder =>
      'Sono solo suggerimenti: non devi eliminare né comprare nulla.';

  @override
  String optimizeThreshold(Object days) {
    return '$days giorni';
  }

  @override
  String get optimizeThresholdCustom => 'Personalizzato';

  @override
  String optimizeTooNew(Object count) {
    return '$count capi recenti non sono ancora valutati.';
  }

  @override
  String optimizeUnusedSummary(Object count, Object days) {
    return 'Non indossati da $days giorni: $count capi.';
  }

  @override
  String get optimizeUnusedTitle => 'Capi non usati';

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
  String get outfitsEmptyFavTitle => 'Nessun outfit preferito';

  @override
  String get outfitsEmptyMessage =>
      'Crea il tuo primo outfit dal tuo armadio o ricevi un suggerimento.';

  @override
  String get outfitsEmptyTitle => 'Ancora nessun outfit';

  @override
  String get outfitsModes => 'Modalità outfit';

  @override
  String get outfitsMoreModes => 'Altri strumenti outfit';

  @override
  String get outfitsSaved => 'Outfit salvati';

  @override
  String get packingEssCharger => 'Caricabatterie';

  @override
  String get packingEssGloves => 'Guanti';

  @override
  String get packingEssRainLayer => 'Giacca antipioggia';

  @override
  String get packingEssSleepwear => 'Pigiama';

  @override
  String get packingEssSocks => 'Calze (paia)';

  @override
  String get packingEssSwimwear => 'Costume da bagno';

  @override
  String get packingEssThermal => 'Intimo termico';

  @override
  String get packingEssToiletries => 'Beauty case';

  @override
  String get packingEssUmbrella => 'Ombrello';

  @override
  String get packingEssUnderwear => 'Biancheria intima';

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
  String get pickerEmpty => 'Nessun capo da scegliere.';

  @override
  String pickerMax(Object count) {
    return 'Puoi selezionare al massimo $count capi.';
  }

  @override
  String pickerSelected(Object count) {
    return '$count selezionati';
  }

  @override
  String get pollAnonymous => 'Voto anonimo';

  @override
  String get pollAnonymousHelp =>
      'Se attivo, neanche tu vedi chi ha votato cosa: si vedono solo i totali.';

  @override
  String get pollAnonymousOn => 'Questo sondaggio è anonimo.';

  @override
  String get pollClose => 'Chiudi ora il sondaggio';

  @override
  String get pollClosed => 'Sondaggio concluso';

  @override
  String get pollCreate => 'Avvia sondaggio';

  @override
  String get pollCreated => 'Sondaggio avviato.';

  @override
  String pollDays(Object n) {
    return '$n giorni';
  }

  @override
  String get pollDelete => 'Elimina sondaggio';

  @override
  String get pollDeleteBody =>
      'Il sondaggio e i risultati vengono eliminati definitivamente.';

  @override
  String get pollDuration => 'Durata';

  @override
  String get pollErrorDuration =>
      'La durata deve essere inferiore a 14 giorni.';

  @override
  String get pollErrorInvitees => 'Invita almeno una persona (massimo 50).';

  @override
  String get pollErrorOptions => 'Scegli da 2 a 4 outfit.';

  @override
  String get pollErrorTitle => 'Inserisci un titolo (massimo 120 caratteri).';

  @override
  String get pollIntro =>
      'Scegli da 2 a 4 outfit e lascia che i familiari votino quale indossare. Ognuno vota una volta.';

  @override
  String get pollInvited => 'Sondaggi a cui sei invitato';

  @override
  String get pollInvitedEmpty => 'Nessun sondaggio ti ha invitato.';

  @override
  String get pollInvitees => 'Chi deve votare?';

  @override
  String get pollMine => 'I tuoi sondaggi';

  @override
  String get pollMineEmpty => 'Non hai ancora avviato un sondaggio.';

  @override
  String get pollNeedOutfits =>
      'Per un sondaggio servono almeno 2 outfit salvati.';

  @override
  String get pollNew => 'Nuovo sondaggio';

  @override
  String get pollNoPeople =>
      'Nessun familiare da invitare. Aggiungi prima qualcuno in Profilo > Famiglia.';

  @override
  String get pollNoPhotos =>
      'Nel sondaggio non vengono aggiunte foto: si condividono solo i nomi di outfit e capi.';

  @override
  String pollOpenUntil(Object time) {
    return 'Aperto fino a $time';
  }

  @override
  String get pollPickOutfits => 'Scegli gli outfit (2–4)';

  @override
  String get pollResultsPending =>
      'I risultati vengono calcolati dal server alla chiusura del sondaggio.';

  @override
  String pollResultsTotal(Object n) {
    return 'Voti totali: $n';
  }

  @override
  String get pollTitle => 'Domanda';

  @override
  String get pollVote => 'Vota questo';

  @override
  String get pollVoted => 'Il tuo voto è stato registrato.';

  @override
  String pollVotes(Object n) {
    return '$n voti';
  }

  @override
  String get pollYourVote => 'Il tuo voto';

  @override
  String get premiumActivated =>
      'Premium è stato verificato dal server ed è attivo.';

  @override
  String get premiumBuy => 'Abbonati';

  @override
  String get premiumErrNetwork =>
      'Nessuna connessione; l\'acquisto verrà verificato più tardi.';

  @override
  String get premiumErrNotConfigured =>
      'La verifica dell\'abbonamento non è configurata sul server in questa versione.';

  @override
  String get premiumErrOtherAccount =>
      'Questo acquisto è collegato a un altro account.';

  @override
  String get premiumErrSignIn => 'Accedi per acquistare o ripristinare.';

  @override
  String get premiumErrStore =>
      'Impossibile completare la transazione dello store.';

  @override
  String get premiumErrUnknownProduct => 'Questo prodotto non è riconosciuto.';

  @override
  String get premiumErrVerify =>
      'Impossibile verificare l\'acquisto; Premium non attivato. Lo store lo reinvierà.';

  @override
  String get premiumFreeForever =>
      'Aggiungere capi e outfit, calendario, statistiche di base, lista della spesa e tutte le funzioni sul dispositivo sono gratuiti e illimitati.';

  @override
  String get premiumManage => 'Gestisci / annulla abbonamento';

  @override
  String get premiumNotActive =>
      'L\'acquisto è stato registrato ma l\'abbonamento non è attivo ora.';

  @override
  String get premiumNoteAdult =>
      'Gli acquisti si effettuano solo tramite l\'account di un adulto.';

  @override
  String get premiumNoteData =>
      'Se Premium termina i tuoi dati non vengono eliminati; puoi vederli ed esportarli, si fermano solo le nuove azioni a pagamento.';

  @override
  String get premiumNoteNoAds => 'Nell\'app non ci sono pubblicità.';

  @override
  String get premiumPending =>
      'Il pagamento è in sospeso. Premium non si attiva finché lo store non lo conferma.';

  @override
  String get premiumRestore => 'Ripristina acquisti';

  @override
  String get premiumRestored =>
      'Lo stato dell\'abbonamento è stato aggiornato dal server.';

  @override
  String get premiumSignIn =>
      'Per abbonarti serve un account. Come ospite puoi continuare a usare tutte le funzioni gratuite.';

  @override
  String get premiumStatusActive => 'Premium attivo';

  @override
  String get premiumStatusFree => 'Piano gratuito';

  @override
  String get premiumStoreTerms =>
      'Prezzo, periodo di prova e condizioni di rinnovo sono mostrati dallo store nella schermata di pagamento. Puoi annullare quando vuoi nello store.';

  @override
  String get premiumStoreUnavailable =>
      'Al momento non è possibile caricare gli abbonamenti dallo store o non sono configurati in questa versione. Nessun prezzo mostrato, nessun acquisto possibile.';

  @override
  String get premiumTableChat => 'Chat di stile AI';

  @override
  String get premiumTableFree => 'Gratuito';

  @override
  String premiumTableLimits(Object d, Object m) {
    return '$d/giorno · $m/mese';
  }

  @override
  String get premiumTableLocal => 'Funzioni sul dispositivo';

  @override
  String get premiumTableNote =>
      'I limiti del server dipendono dalla configurazione e possono cambiare; la quota residua è mostrata in ogni funzione.';

  @override
  String get premiumTablePremium => 'Premium';

  @override
  String get premiumTableRecognition => 'Riconoscimento capi sul server';

  @override
  String get premiumTableTryOn => 'Prova virtuale';

  @override
  String get premiumTableUnlimitedLocal => 'Gratis';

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
  String quotaDay(Object n) {
    return '$n rimasti oggi';
  }

  @override
  String quotaMonth(Object n) {
    return '$n rimasti questo mese';
  }

  @override
  String quotaReset(Object date) {
    return 'Rinnovo: $date';
  }

  @override
  String get quotaUnknown => 'Quota residua non ancora nota';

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
  String get settingsLanguageSystem => 'Lingua del dispositivo';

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
  String get sizesAddBrand => 'Aggiungi taglia';

  @override
  String get sizesBrand => 'Marca';

  @override
  String get sizesCategory => 'Categoria';

  @override
  String get sizesFit => 'Come vestiva?';

  @override
  String get sizesFitGood => 'Veste bene';

  @override
  String get sizesFitLarge => 'Grande';

  @override
  String get sizesFitSmall => 'Piccola';

  @override
  String get sizesHistory => 'Storico taglie per marca / categoria';

  @override
  String get sizesHistoryEmpty => 'Ancora nessuna voce.';

  @override
  String get sizesIntro =>
      'Salva il tuo storico taglie e, se vuoi, le tue misure. I dati restano su questo dispositivo.';

  @override
  String get sizesInvalid => 'Inserisci un valore valido.';

  @override
  String get sizesMChest => 'Torace';

  @override
  String get sizesMFoot => 'Lunghezza del piede';

  @override
  String get sizesMHeight => 'Altezza';

  @override
  String get sizesMHips => 'Fianchi';

  @override
  String get sizesMInseam => 'Cavallo interno';

  @override
  String get sizesMShoulder => 'Larghezza spalle';

  @override
  String get sizesMWaist => 'Vita';

  @override
  String get sizesMeasurements => 'Misure';

  @override
  String get sizesMeasurementsOptional =>
      'Del tutto facoltative; puoi eliminarle quando vuoi.';

  @override
  String get sizesNoGuarantee =>
      'Questa guida mostra solo il tuo storico; non garantisce la taglia di ciò che acquisterai. Le vestibilità variano tra marchi.';

  @override
  String get sizesNotSet => 'Non impostata';

  @override
  String get sizesSize => 'Taglia';

  @override
  String get sizesSizeHint => 'es. M, 38, 42';

  @override
  String get sizesSystem => 'Sistema taglie';

  @override
  String get sizesUsual => 'La tua taglia abituale';

  @override
  String get sizesUsualNone =>
      'Aggiungi taglie con una categoria segnate “veste bene” per vedere un riepilogo.';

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
  String get stats2ByCategory => 'Utilizzi per tipo';

  @override
  String get stats2ByColor => 'Utilizzi per famiglia di colore';

  @override
  String get stats2CostPerWear => 'Costo per utilizzo';

  @override
  String stats2CpwAvg(Object value) {
    return 'Media: $value';
  }

  @override
  String get stats2CpwNone =>
      'Per calcolarlo servono capi con prezzo indossati almeno una volta.';

  @override
  String stats2CpwNote(Object priced, Object total) {
    return 'Il prezzo è noto per $priced capi su $total; si contano solo quelli.';
  }

  @override
  String get stats2DataNote =>
      'Tutti i dati sono calcolati solo dai tuoi record reali su questo dispositivo; nessuna stima o dato di esempio.';

  @override
  String get stats2Monthly => 'Utilizzi mensili (ultimi 12 mesi)';

  @override
  String get stats2MostUsed => 'I più usati';

  @override
  String get stats2NoWears =>
      'Ancora nessun utilizzo. Compariranno qui quando confermi un outfit come indossato nel calendario.';

  @override
  String get stats2Yearly => 'Utilizzi annuali';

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
  String get style2AvoidedColors => 'Colori che eviti';

  @override
  String get style2AvoidedColorsHint =>
      'I capi di questi colori non vengono suggeriti con regole rigide e perdono punti con regole flessibili.';

  @override
  String get style2AvoidedMaterials => 'Materiali che eviti';

  @override
  String get style2City => 'La tua città';

  @override
  String get style2CityHint =>
      'Usata come città predefinita per il meteo manuale; nessun permesso di posizione richiesto.';

  @override
  String get style2EditBasic => 'Modifica stili e colori preferiti';

  @override
  String get style2FavMaterials => 'Materiali che ti piacciono';

  @override
  String get style2Intro =>
      'Decidi come vengono creati i suggerimenti. Le impostazioni restano su questo dispositivo e puoi azzerarle quando vuoi.';

  @override
  String get style2Learning => 'Apprendimento';

  @override
  String style2LearningCount(Object n) {
    return 'Feedback salvati: $n';
  }

  @override
  String get style2LearningDesc =>
      'Si usano solo i gradimenti che dai esplicitamente; se disattivato non viene salvato alcun feedback.';

  @override
  String get style2LearningToggle => 'Impara dal mio feedback';

  @override
  String get style2LengthUnit => 'Lunghezza';

  @override
  String get style2MaterialCashmere => 'Cashmere';

  @override
  String get style2MaterialCotton => 'Cotone';

  @override
  String get style2MaterialDenim => 'Denim';

  @override
  String get style2MaterialFleece => 'Pile';

  @override
  String get style2MaterialKnit => 'Maglia';

  @override
  String get style2MaterialLeather => 'Pelle';

  @override
  String get style2MaterialLinen => 'Lino';

  @override
  String get style2MaterialNylon => 'Nylon';

  @override
  String get style2MaterialPolyester => 'Poliestere';

  @override
  String get style2MaterialSilk => 'Seta';

  @override
  String get style2MaterialSuede => 'Scamosciato';

  @override
  String get style2MaterialSyntheticLeather => 'Similpelle';

  @override
  String get style2MaterialViscose => 'Viscosa';

  @override
  String get style2MaterialWool => 'Lana';

  @override
  String get style2MaterialsNote =>
      'Il materiale viene usato solo se è stato indicato per il capo.';

  @override
  String get style2Reset => 'Azzera ciò che è stato appreso';

  @override
  String get style2ResetConfirm => 'Azzera';

  @override
  String get style2ResetDone => 'Apprendimento azzerato';

  @override
  String get style2ResetMessage =>
      'Tutti i tuoi gradimenti vengono eliminati. Preferenze e outfit restano.';

  @override
  String get style2SizeSystem => 'Sistema taglie';

  @override
  String get style2Strictness => 'Flessibilità delle regole';

  @override
  String get style2StrictnessRelaxed => 'Flessibili';

  @override
  String get style2StrictnessRelaxedDesc =>
      'Queste regole abbassano solo il punteggio; vedrai più outfit, anche più audaci.';

  @override
  String get style2StrictnessStrict => 'Rigide';

  @override
  String get style2StrictnessStrictDesc =>
      'Armonia dei colori, occasione e ciò che eviti sono regole fisse.';

  @override
  String get style2TempUnit => 'Temperatura';

  @override
  String get style2UnitC => '°C';

  @override
  String get style2UnitCm => 'cm';

  @override
  String get style2UnitF => '°F';

  @override
  String get style2UnitIn => 'pollici';

  @override
  String get style2UnitKg => 'kg';

  @override
  String get style2UnitLb => 'lb';

  @override
  String get style2Units => 'Sistema taglie e unità';

  @override
  String get style2WeightUnit => 'Peso';

  @override
  String get suggest2Disclaimer =>
      'Il punteggio indica quanto l\'outfit rispetta le regole; non valuta mai te o il tuo aspetto. La decisione finale è sempre tua.';

  @override
  String get suggest2Dislike => 'Non mi piace';

  @override
  String get suggest2FeedbackDisliked =>
      'Grazie; questo outfit non verrà più suggerito.';

  @override
  String get suggest2FeedbackLearningOff =>
      'L\'apprendimento è disattivato; il feedback non è stato salvato. Puoi attivarlo nel profilo di stile.';

  @override
  String get suggest2FeedbackLiked =>
      'Grazie; i suggerimenti simili saranno più in alto.';

  @override
  String get suggest2Intro =>
      'I suggerimenti vengono creati su questo dispositivo con i capi puliti del tuo guardaroba e valutati con regole chiare in base a meteo, occasione, umore e preferenze. Puoi bloccare capi e sostituirne uno solo.';

  @override
  String get suggest2Like => 'Mi piace';

  @override
  String get suggest2Lock => 'Blocca questo capo';

  @override
  String get suggest2LockPick => 'Scegli un capo da indossare';

  @override
  String get suggest2Locked => 'Capi bloccati';

  @override
  String suggest2MissingFiltered(Object slot) {
    return 'Nessun capo rimasto dopo preferenze e regole: $slot. Puoi rendere le regole più flessibili nel profilo di stile.';
  }

  @override
  String get suggest2MissingLockBodyConflict =>
      'Un capo intero non può essere bloccato insieme a un top o a un pantalone.';

  @override
  String suggest2MissingLockConflict(Object slot) {
    return 'Non si possono bloccare due capi nello stesso ruolo: $slot.';
  }

  @override
  String get suggest2MissingNoMore =>
      'Non ci sono altri outfit validi da mostrare.';

  @override
  String get suggest2More => 'Mostra altri suggerimenti';

  @override
  String suggest2OneFiveCount(Object n) {
    return '$n outfit diversi';
  }

  @override
  String get suggest2OneFiveFewer =>
      'Questi sono gli outfit validi possibili con i tuoi capi puliti e abbinabili.';

  @override
  String get suggest2OneFiveIntro =>
      'Scegli un capo e verranno creati fino a cinque outfit diversi. Se non ce ne sono abbastanza validi, ne vedrai meno.';

  @override
  String get suggest2OneFivePick => 'Scegli un capo';

  @override
  String get suggest2ReasonColor => 'Colori';

  @override
  String get suggest2ReasonComfort => 'Non è comodo';

  @override
  String get suggest2ReasonOccasion => 'Non adatto all\'occasione';

  @override
  String get suggest2ReasonOther => 'Altro';

  @override
  String get suggest2ReasonStyle => 'Non è il mio stile';

  @override
  String get suggest2ReasonTitle => 'Perché no?';

  @override
  String get suggest2ReasonWeather => 'Non adatto al meteo';

  @override
  String get suggest2RefreshIntro =>
      'Mantieni la base di un outfit passato e vedi alternative per scarpe, capospalla e accessori.';

  @override
  String get suggest2RefreshNone =>
      'Nessuna alternativa pulita e abbinabile per questo ruolo.';

  @override
  String get suggest2RefreshSaveVariant => 'Salva variante';

  @override
  String get suggest2ReplaceIntro =>
      'Sostituisci un solo capo in un outfit salvato; gli altri restano e le alternative vengono rivalutate.';

  @override
  String get suggest2ReplaceNone =>
      'Nessun\'altra opzione pulita si abbina agli altri capi.';

  @override
  String get suggest2ReplacePiece => 'Sostituisci questo capo';

  @override
  String get suggest2ReplaceRemoved =>
      'Questo outfit contiene un capo non più nel guardaroba; modifica prima l\'outfit.';

  @override
  String get suggest2ReplaceResult => 'Nuovo outfit';

  @override
  String get suggest2ReplaceSaveNew => 'Salva come nuovo outfit';

  @override
  String suggest2ReplaceTitle(Object slot) {
    return 'Alternative: $slot';
  }

  @override
  String get suggest2ReplaceUpdate => 'Aggiorna questo outfit';

  @override
  String get suggest2ReplaceUpdateMsg =>
      'I capi dell\'outfit cambieranno. I piani passati nel calendario mantengono la loro vista salvata.';

  @override
  String get suggest2ReplaceWhich => 'Quale capo vuoi sostituire?';

  @override
  String get suggest2Restart => 'Ricomincia';

  @override
  String get suggest2ScoreAvoidedColor =>
      'Contiene un colore che eviti (regola flessibile).';

  @override
  String get suggest2ScoreAvoidedColorLocked =>
      'Il capo bloccato è di un colore che eviti.';

  @override
  String get suggest2ScoreAvoidedMaterial =>
      'Contiene un materiale che eviti (regola flessibile).';

  @override
  String suggest2ScoreDressCode(Object code, Object event) {
    return '$event · dress code: $code.';
  }

  @override
  String get suggest2ScoreFavColor => 'Include i tuoi colori preferiti.';

  @override
  String get suggest2ScoreFavMaterial => 'Materiali che ti piacciono.';

  @override
  String get suggest2ScoreFavorites => 'Include i tuoi capi preferiti.';

  @override
  String suggest2ScoreLabel(Object score) {
    return 'Punteggio $score';
  }

  @override
  String get suggest2ScoreLearned =>
      'Regolato in base ai tuoi gradimenti precedenti.';

  @override
  String get suggest2ScoreLikedBefore => 'Questo outfit ti è già piaciuto.';

  @override
  String suggest2ScoreMood(Object mood) {
    return 'Adatto all\'umore scelto: $mood.';
  }

  @override
  String get suggest2ScoreNote =>
      'Il punteggio è solo la somma delle voci sopra; niente è casuale.';

  @override
  String suggest2ScoreOccasionMismatch(Object occasion) {
    return 'Alcuni capi non sono indicati per $occasion.';
  }

  @override
  String get suggest2ScoreRecentRepeat =>
      'Questo set è stato suggerito o salvato di recente.';

  @override
  String suggest2ScoreRotation(Object n) {
    return 'I capi sono stati indossati $n volte in totale; quelli meno usati vengono prima.';
  }

  @override
  String get suggest2ScoreStyle => 'Adatto agli stili del tuo profilo.';

  @override
  String get suggest2ScoreWeatherHeavy => 'Ci sono capi pesanti per il caldo.';

  @override
  String get suggest2ScoreWeatherLight => 'Capi leggeri per il caldo.';

  @override
  String get suggest2ScoreWeatherNoOuter =>
      'Niente capospalla con il fresco o il freddo.';

  @override
  String get suggest2ScoreWeatherOuter =>
      'Ha un capospalla per il fresco o il freddo.';

  @override
  String get suggest2ScoreWeatherWarm => 'Capi caldi per il freddo.';

  @override
  String get suggest2ScoreWeatherWetBad => 'Scarpe non adatte alla pioggia.';

  @override
  String get suggest2ScoreWeatherWetGood => 'Capi adatti alla pioggia.';

  @override
  String get suggest2ScoreWeatherWindy =>
      'Capi che potrebbero svolazzare col vento.';

  @override
  String get suggest2Unlock => 'Sblocca';

  @override
  String suggest2ValidCount(Object n) {
    return '$n outfit validi';
  }

  @override
  String get suggest2WarnNoOuter =>
      'Fa freddo, ma non c\'è un capospalla pulito adatto.';

  @override
  String get suggest2WhyScore => 'Perché questo punteggio?';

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
  String get supportNotConfigured =>
      'Per questa build non è ancora stato impostato un indirizzo email di supporto. Puoi usare il contatto dello sviluppatore nella pagina dello store.';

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
  String get swFieldBrand => 'Marca';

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
  String syncBytes(Object size) {
    return 'Dati inviati da questo dispositivo: $size';
  }

  @override
  String get syncConflictApply => 'Applica le scelte';

  @override
  String syncConflictCloud(Object v) {
    return 'Cloud: $v';
  }

  @override
  String get syncConflictDeleted =>
      'Eliminazione (eliminato su un dispositivo, modificato su un altro)';

  @override
  String syncConflictDevice(Object v) {
    return 'Questo dispositivo: $v';
  }

  @override
  String syncConflictItem(Object name) {
    return 'Conflitto: $name';
  }

  @override
  String get syncConflictsTitle => 'Conflitti in attesa della tua scelta';

  @override
  String get syncConsentBody =>
      'Se attivi questa opzione, i dati di capi, outfit, calendario, liste e preferenze vengono salvati nel tuo account e sincronizzati con gli altri dispositivi. Questi dati non vengono inviati all’IA né all’analisi. Puoi disattivarla quando vuoi.';

  @override
  String get syncConsentTitle => 'Backup nel cloud';

  @override
  String get syncConsentToggle => 'Esegui backup e sincronizza nel mio account';

  @override
  String get syncErrorWifiRequired =>
      'È attiva l’opzione solo Wi-Fi e al momento non c’è connessione Wi-Fi.';

  @override
  String get syncGateNoConsent =>
      'Per sincronizzare attiva prima il consenso al backup nel cloud.';

  @override
  String syncLast(Object time) {
    return 'Ultima sincronizzazione: $time';
  }

  @override
  String get syncNever => 'Nessuna sincronizzazione finora.';

  @override
  String get syncNoteFairUse =>
      'Il backup di base è gratuito. Se superi il limite di uso equo, i dati locali non vengono eliminati: si interrompono solo i nuovi caricamenti.';

  @override
  String get syncNoteOffKeepsLocal =>
      'Se disattivi il backup, non partono nuove sincronizzazioni; i dati su questo dispositivo restano invariati.';

  @override
  String get syncNotePhotos =>
      'In questa versione le foto dei capi restano solo su questo dispositivo; nel cloud vengono salvati i dettagli dei capi.';

  @override
  String get syncNow => 'Sincronizza ora';

  @override
  String syncQueue(Object failed, Object pending) {
    return 'In attesa: $pending · Non riusciti: $failed';
  }

  @override
  String syncReport(
    Object conflicts,
    Object merged,
    Object pulled,
    Object pushed,
  ) {
    return 'Ultimo giro: $pushed inviati, $pulled ricevuti, $merged uniti, $conflicts conflitti';
  }

  @override
  String get syncWifiOnly => 'Sincronizza solo con Wi-Fi';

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
  String get travelAddItem => 'Aggiungi elemento';

  @override
  String travelChecklist(Object packed, Object total) {
    return 'Lista valigia ($packed/$total)';
  }

  @override
  String get travelCreatePlan => 'Salva e crea il piano';

  @override
  String travelDays(Object count) {
    return '$count giorni';
  }

  @override
  String get travelDecrease => 'Diminuisci';

  @override
  String get travelDestination => 'Città di destinazione';

  @override
  String get travelEdit => 'Modifica viaggio';

  @override
  String get travelEmptyBody =>
      'Aggiungi un viaggio: prepareremo outfit giorno per giorno e la lista della valigia con i capi puliti del tuo armadio.';

  @override
  String get travelEmptyTitle => 'Ancora nessun viaggio';

  @override
  String get travelEvents => 'Attività';

  @override
  String get travelFewPieces => 'Varietà con meno capi';

  @override
  String get travelFewPiecesHelp =>
      'Se attivo, gli stessi capi vengono riutilizzati in giorni diversi; se disattivo, si scelgono più capi diversi possibile.';

  @override
  String get travelGarmentRemoved => 'Capo eliminato';

  @override
  String get travelIncrease => 'Aumenta';

  @override
  String get travelItemName => 'Nome';

  @override
  String get travelKind => 'Tipo di viaggio';

  @override
  String get travelKindBeach => 'Mare';

  @override
  String get travelKindBusiness => 'Lavoro';

  @override
  String get travelKindCamping => 'Campeggio';

  @override
  String get travelKindCity => 'Città';

  @override
  String get travelKindSki => 'Sci';

  @override
  String get travelLaundry => 'Possibilità di fare il bucato';

  @override
  String travelLaundryHelp(Object days) {
    return 'Gli outfit si ripetono al massimo ogni $days giorni.';
  }

  @override
  String get travelLimitInvalid => 'Inserisci un peso valido.';

  @override
  String get travelLuggageLimit => 'Limite bagaglio (kg)';

  @override
  String get travelLuggageLimitNote =>
      'Inserisci tu il limite: le regole delle compagnie aeree non sono incluse nell’app e non vengono mai ipotizzate.';

  @override
  String get travelMaxTemp => 'Massima °C';

  @override
  String get travelMinTemp => 'Minima °C';

  @override
  String travelMissingAdded(Object count) {
    return '$count elementi aggiunti alla lista della spesa.';
  }

  @override
  String get travelMissingTitle =>
      'Mancano capi: nessun capo pulito adatto nel tuo armadio';

  @override
  String get travelMissingToShopping => 'Aggiungi alla lista della spesa';

  @override
  String get travelName => 'Nome del viaggio';

  @override
  String get travelNew => 'Nuovo viaggio';

  @override
  String get travelNoWeather =>
      'Nessuna condizione meteo inserita: il piano si basa su date e tipo di viaggio.';

  @override
  String get travelNotFound =>
      'Questo viaggio non è stato trovato o è stato eliminato.';

  @override
  String get travelPacked => 'In valigia';

  @override
  String get travelPast => 'Viaggi passati';

  @override
  String get travelPlan => 'Outfit giorno per giorno';

  @override
  String get travelPlanNone =>
      'Non è stato possibile creare un piano. Controlla i capi mancanti o assicurati che i vestiti siano puliti.';

  @override
  String get travelQuantity => 'Quantità';

  @override
  String get travelRain => 'Pioggia prevista';

  @override
  String get travelRegenerate => 'Ricrea il piano';

  @override
  String get travelRegenerated =>
      'Il piano è stato ricreato in base al tuo armadio attuale.';

  @override
  String get travelReturn => 'Rientro: segna cosa ho indossato';

  @override
  String travelReturnConfirm(Object count) {
    return 'Completa il rientro ($count sporchi)';
  }

  @override
  String travelReturnDone(Object count) {
    return '$count capi segnati come sporchi.';
  }

  @override
  String get travelReturnIntro =>
      'Seleziona i capi che hai indossato durante il viaggio. Solo quelli selezionati vengono segnati come sporchi; gli altri restano invariati.';

  @override
  String get travelReturnNothing =>
      'In valigia non ci sono capi del tuo armadio.';

  @override
  String get travelReturned => 'Rientrato';

  @override
  String travelReturnedNote(Object count) {
    return 'Sei rientrato da questo viaggio: $count capi sono stati segnati come indossati.';
  }

  @override
  String get travelSetWeight => 'Inserisci peso';

  @override
  String get travelShare => 'Condividi';

  @override
  String get travelShareChecklist => 'Lista valigia:';

  @override
  String get travelShareCopy => 'Copia';

  @override
  String get travelShareNote =>
      'Viene condiviso solo il testo qui sotto, nessuna foto.';

  @override
  String get travelSharePreview => 'Anteprima di condivisione';

  @override
  String get travelTempInvalid => 'Inserisci un numero intero tra -50 e 60.';

  @override
  String get travelUpcoming => 'In programma';

  @override
  String get travelWeather => 'Condizioni meteo';

  @override
  String get travelWeatherManual =>
      'Nessun servizio meteo è collegato. Puoi inserire tu le condizioni previste; se lasci vuoto, vengono usati le date e il tipo di viaggio.';

  @override
  String travelWeatherSummary(Object max, Object min, Object season) {
    return 'Condizioni inserite: $min…$max °C. Stagione del piano: $season.';
  }

  @override
  String get travelWeight => 'Peso del bagaglio';

  @override
  String get travelWeightBlankUnknown => 'Lascia vuoto se non lo sai.';

  @override
  String get travelWeightG => 'Peso (g)';

  @override
  String travelWeightKnown(Object kg) {
    return 'Pesi inseriti: $kg kg';
  }

  @override
  String travelWeightMissing(Object count, Object total) {
    return '$count elementi su $total non hanno un peso: il totale reale potrebbe essere maggiore.';
  }

  @override
  String get travelWeightNote =>
      'Il peso viene calcolato solo dai valori che inserisci; puoi aggiungere la valigia stessa come elemento separato.';

  @override
  String travelWeightOver(Object limit) {
    return 'I pesi inseriti superano il limite di $limit kg.';
  }

  @override
  String travelWeightUncertain(Object limit) {
    return 'I pesi inseriti sono sotto il limite di $limit kg, ma il risultato non è certo perché mancano alcuni pesi.';
  }

  @override
  String get travelWeightUnknown => 'peso non inserito';

  @override
  String travelWeightWithin(Object limit) {
    return 'Tutti i pesi inseriti: il totale rientra nel limite di $limit kg.';
  }

  @override
  String get travelWind => 'Vento previsto';

  @override
  String get tryonCancel => 'Annulla';

  @override
  String get tryonConsentDelete =>
      'Puoi eliminare la foto e il risultato in qualsiasi momento.';

  @override
  String get tryonConsentTitle =>
      'Consenti il caricamento di foto per la prova virtuale';

  @override
  String get tryonConsentTraining =>
      'La tua foto non viene usata per addestrare modelli o per analisi.';

  @override
  String get tryonConsentUpload =>
      'La foto scelta viene caricata solo nell\'area sicura del tuo account e inviata al fornitore della prova.';

  @override
  String get tryonCost =>
      'Ogni prova usa 1 credito. Se il lavoro fallisce, scade o viene annullato, il credito viene restituito.';

  @override
  String get tryonDelete => 'Elimina risultato';

  @override
  String get tryonErrChild =>
      'La prova virtuale è disattivata per i profili bambino.';

  @override
  String get tryonErrConsent => 'Attiva prima il permesso per la prova.';

  @override
  String get tryonErrGarment =>
      'Questo capo non è nel backup cloud. Attiva prima il backup cloud e sincronizza.';

  @override
  String get tryonErrGeneric =>
      'Impossibile avviare la prova. Nessun credito usato.';

  @override
  String get tryonErrNetwork => 'Nessuna connessione. Nessun credito usato.';

  @override
  String get tryonErrNotConfigured =>
      'Nessun fornitore di prova configurato in questa versione. Nessun lavoro creato, nessun credito usato e la foto caricata è stata eliminata.';

  @override
  String get tryonErrQuota => 'I tuoi crediti di prova sono esauriti.';

  @override
  String get tryonErrSignIn => 'Accedi per usare la prova virtuale.';

  @override
  String get tryonErrUpload =>
      'Impossibile caricare la foto. Nessun credito usato.';

  @override
  String get tryonFailedNote =>
      'Il lavoro non è riuscito; il credito viene restituito.';

  @override
  String get tryonGarmentCloudNote =>
      'Il server accetta solo i tuoi capi presenti nel backup cloud.';

  @override
  String get tryonGarmentPick => 'Scegli un capo';

  @override
  String get tryonGarmentTitle => 'Capo da provare';

  @override
  String get tryonPhotoChange => 'Cambia foto';

  @override
  String get tryonPhotoOwnConfirm =>
      'Questa foto ritrae me; non uso la foto di altri senza permesso.';

  @override
  String get tryonPhotoPick => 'Scegli una tua foto';

  @override
  String get tryonPhotoTitle => 'La tua foto';

  @override
  String get tryonRefunded => 'Il credito è stato restituito.';

  @override
  String tryonRetentionDays(Object n) {
    return 'Foto e risultato vengono eliminati automaticamente dopo $n giorni.';
  }

  @override
  String get tryonSignIn => 'La prova virtuale richiede un account.';

  @override
  String get tryonStart => 'Avvia prova';

  @override
  String get tryonStatusCancelled => 'Annullato';

  @override
  String get tryonStatusDone => 'Pronto';

  @override
  String get tryonStatusFailed => 'Non riuscito';

  @override
  String get tryonStatusQueued => 'In coda';

  @override
  String get tryonStatusRunning => 'In elaborazione';

  @override
  String get tryonStatusUnknown => 'Stato sconosciuto';

  @override
  String get tryonWarnChild =>
      'Foto del corpo e prova virtuale sono disattivate per i profili bambino.';

  @override
  String get tryonWarnNoScore =>
      'Non viene prodotto alcun punteggio su corpo, aspetto o attrattiva.';

  @override
  String get tryonWarnOwnPhoto =>
      'Usa solo una tua foto; non caricare foto di altri senza permesso.';

  @override
  String get tryonWarnRetention =>
      'Foto caricata e risultato sono conservati per un tempo limitato e poi eliminati automaticamente; puoi eliminarli prima tu.';

  @override
  String get tryonWarnSimulation =>
      'Il risultato è una simulazione visiva, non una garanzia di taglia o vestibilità.';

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
  String get wardrobeFormBrand => 'Marca';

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
  String get weatherAltNote =>
      'Ti verrà chiesta conferma prima di sostituire il piano attuale.';

  @override
  String get weatherAltTitle => 'Outfit alternativi';

  @override
  String get weatherCalendarIntro =>
      'Inserisci le condizioni per i prossimi 7 giorni. Se un outfit pianificato non è adatto al meteo, ti viene suggerita un\'alternativa; il piano non cambia senza il tuo consenso.';

  @override
  String get weatherCity => 'Città';

  @override
  String get weatherDialogHint =>
      'Viene salvato solo ciò che inserisci; non è una previsione. I campi vuoti vengono ignorati.';

  @override
  String get weatherDialogTitle => 'Condizioni meteo';

  @override
  String get weatherEnter => 'Inserisci';

  @override
  String get weatherInvalid => 'Inserisci un valore valido.';

  @override
  String get weatherNoAlt => 'Nessuna alternativa adatta a queste condizioni.';

  @override
  String get weatherNoProvider =>
      'In questa versione non c\'è una previsione in tempo reale; inserisci tu le condizioni e i suggerimenti le seguono.';

  @override
  String get weatherNotSet => 'Meteo non inserito';

  @override
  String get weatherPlanOk =>
      'L\'outfit pianificato sembra adatto a queste condizioni.';

  @override
  String get weatherPrecip => 'Precipitazioni';

  @override
  String get weatherPrecipNone => 'Niente pioggia';

  @override
  String get weatherPrecipRain => 'Pioggia';

  @override
  String get weatherPrecipSnow => 'Neve';

  @override
  String weatherSourceManual(Object time) {
    return 'Inserito a mano · $time';
  }

  @override
  String weatherSourceManualPlace(Object place, Object time) {
    return '$place · inserito a mano · $time';
  }

  @override
  String get weatherSuggestAlt => 'Suggerisci un\'alternativa adatta al meteo';

  @override
  String get weatherTempC => 'Temperatura (°C)';

  @override
  String get weatherTempF => 'Temperatura (°F)';

  @override
  String get weatherWind => 'Vento (km/h)';

  @override
  String weatherWindValue(Object v) {
    return 'Vento $v km/h';
  }

  @override
  String weekApplied(Object n, Object s) {
    return '$n giorni pianificati, $s saltati.';
  }

  @override
  String weekApply(Object n) {
    return 'Pianifica i $n giorni scelti';
  }

  @override
  String get weekApplyNote =>
      'Vengono pianificati solo i giorni liberi selezionati; quelli pianificati nel frattempo vengono saltati.';

  @override
  String get weekEditDay => 'Modifica questo giorno';

  @override
  String get weekIntro =>
      'Ottieni suggerimenti per i giorni liberi con un tocco; cerca di non ripetere gli stessi capi. I giorni già pianificati restano invariati.';

  @override
  String get weekNext => 'Settimana prossima';

  @override
  String get weekNoProposal => 'Nessun outfit valido per questo giorno.';

  @override
  String get weekOther => 'Un altro';

  @override
  String weekOutfitName(Object date) {
    return 'Piano · $date';
  }

  @override
  String get weekPast => 'Giorno passato';

  @override
  String get weekPropose => 'Suggerisci per i giorni liberi';

  @override
  String get weekReplaceConfirm => 'Sostituisci';

  @override
  String weekReplaceMessage(Object date) {
    return 'C\'è già un piano per $date. Vuoi sostituirlo con il nuovo outfit?';
  }

  @override
  String get weekReplaceTitle => 'Sostituire il piano?';

  @override
  String get weekRepropose => 'Suggerisci di nuovo';

  @override
  String get weekThis => 'Questa settimana';
}
