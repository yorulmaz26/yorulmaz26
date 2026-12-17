// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get accAddToOutfit => 'Ajouter à la tenue';

  @override
  String get accAdded => 'Accessoire ajouté à la tenue';

  @override
  String get accColorCheck => 'Vérifie l\'accord des couleurs';

  @override
  String get accColorOk => 'Les couleurs s\'accordent';

  @override
  String get accIdeaHair =>
      'Une coiffure simple ou attachée assortie à la tenue.';

  @override
  String get accIdeaMakeup =>
      'Une teinte lèvres ou yeux proche de la couleur d\'accent.';

  @override
  String get accIdeaNails =>
      'Un vernis qui reprend la couleur d\'accent, ou neutre.';

  @override
  String accIdeaWithColor(Object color) {
    return 'Une pièce $color pourrait compléter la tenue.';
  }

  @override
  String get accIdeas => 'Idées (pas dans ta garde-robe)';

  @override
  String get accIdeasNote =>
      'Ce ne sont que des idées, pas des conseils d\'achat.';

  @override
  String get accIntro =>
      'Choisis une tenue pour voir les accessoires assortis de ta garde-robe et, à part, des idées que tu ne possèdes pas. Les accessoires sont pour tout le monde.';

  @override
  String get accKindBag => 'Sac';

  @override
  String get accKindBelt => 'Ceinture';

  @override
  String get accKindHair => 'Cheveux';

  @override
  String get accKindJewelry => 'Bijoux';

  @override
  String get accKindMakeup => 'Maquillage';

  @override
  String get accKindNails => 'Ongles';

  @override
  String get accKindOther => 'Autre accessoire';

  @override
  String get accKindScarf => 'Écharpe';

  @override
  String get accKindTie => 'Cravate';

  @override
  String get accKindWatch => 'Montre';

  @override
  String get accOwned => 'Dans ta garde-robe';

  @override
  String get accOwnedNone =>
      'Ta garde-robe ne contient aucun accessoire propre.';

  @override
  String get accSuggestionBadge => 'Idée';

  @override
  String get accountDelete => 'Supprimer le compte';

  @override
  String get accountDeleteBody =>
      'Votre compte et vos données d\'identité sont supprimés définitivement. Vous pouvez aussi supprimer les données locales.';

  @override
  String get accountDeleteConfirm =>
      'Votre compte sera supprimé définitivement. Action irréversible.';

  @override
  String get accountDeleted => 'Compte supprimé';

  @override
  String get accountDeletedLocalQuestion =>
      'Supprimer aussi les données locales de ce compte ?';

  @override
  String get accountGuestBody =>
      'Vous utilisez l\'app en invité. Avec un compte, vous pourrez transférer votre placard ; les données restent sur l\'appareil dans cette version.';

  @override
  String get accountReauthBody =>
      'Pour votre sécurité, saisissez à nouveau votre mot de passe.';

  @override
  String get accountReauthTitle => 'Confirmez votre identité';

  @override
  String get accountResetPassword => 'Envoyer un lien de réinitialisation';

  @override
  String get accountSignOut => 'Se déconnecter';

  @override
  String get accountSignOutBody =>
      'Après déconnexion, votre placard reste sur l\'appareil, lié à votre compte, et réapparaît à la reconnexion. Vous passez en mode invité ; les autres comptes ne voient pas ces données.';

  @override
  String get accountSignOutDeleteLocal =>
      'Supprimer aussi les données de ce compte sur l\'appareil';

  @override
  String get accountSignedOut => 'Déconnecté.';

  @override
  String get accountVerified => 'E-mail vérifié';

  @override
  String get analyzeAddToList => 'Ajouter à la liste de courses';

  @override
  String get analyzeBudgetLimit => 'Ta limite de budget';

  @override
  String get analyzeBudgetNoPrice =>
      'Aucun prix saisi : le budget n\'a pas été calculé. Les prix ne sont jamais estimés.';

  @override
  String analyzeBudgetOver(Object over, Object total) {
    return 'Budget dépassé : avec ta liste, le total est de $total, soit $over au-dessus de ta limite.';
  }

  @override
  String analyzeBudgetProjected(Object total) {
    return 'Avec cela, ta liste de courses ouverte atteint $total.';
  }

  @override
  String analyzeBudgetWithin(Object limit, Object total) {
    return 'Avec ta liste, le total est de $total, dans ta limite de $limit.';
  }

  @override
  String get analyzeCategory => 'Catégorie';

  @override
  String get analyzeColor => 'Couleur';

  @override
  String get analyzeColorNothingToCompare =>
      'Aucune pièce propre complémentaire avec une couleur à comparer.';

  @override
  String analyzeColorResult(Object ok, Object total) {
    return 'Selon les règles de couleur, elle s’accorde avec $ok pièces propres complémentaires sur $total.';
  }

  @override
  String get analyzeColorUnknown =>
      'Aucune couleur choisie : l’harmonie des couleurs n’a pas été calculée.';

  @override
  String analyzeDataUsed(Object count) {
    return 'Données utilisées : catégorie, couleur et saison des $count pièces propres et actives de ta garde-robe, plus ce que tu as saisi. Les règles sont les mêmes que pour les suggestions de tenues.';
  }

  @override
  String get analyzeIntro =>
      'Décris la pièce que tu envisages d\'acheter et découvre comment elle s\'accorde avec les vraies pièces de ta garde-robe. Nous ne donnons pas de note unique, seulement les éléments du calcul.';

  @override
  String get analyzeKindNeed => 'Tu l\'as marqué comme un besoin.';

  @override
  String get analyzeKindWant =>
      'Tu l\'as marqué comme une envie : rien ne presse.';

  @override
  String get analyzeLink => 'Lien du produit';

  @override
  String get analyzeLinkInvalid =>
      'Tu ne peux saisir qu’un lien valide commençant par https://.';

  @override
  String get analyzeLinkNote =>
      'Le lien est seulement enregistré comme note. Les détails du produit, le prix et le stock ne sont ni récupérés ni vérifiés depuis le lien : saisis les informations toi-même.';

  @override
  String get analyzeNameRequired => 'Saisis un nom pour l’ajouter à la liste.';

  @override
  String analyzeOutfits(Object count, Object seasons) {
    return 'Pour $seasons, cette pièce permet $count nouvelles tenues valides.';
  }

  @override
  String analyzeOutfitsCapped(Object count, Object seasons) {
    return 'Pour $seasons, cette pièce permet au moins $count nouvelles tenues valides (le comptage s’arrête ici).';
  }

  @override
  String get analyzePattern => 'Motif';

  @override
  String get analyzePhotoAdd => 'Ajouter une photo (facultatif)';

  @override
  String get analyzePhotoChange => 'Changer la photo';

  @override
  String get analyzePhotoNote =>
      'La photo sert uniquement à suggérer des couleurs sur cet appareil et elle est supprimée quand tu quittes l\'analyse. La catégorie et la couleur ne sont pas détectées automatiquement : c\'est toi qui les choisis.';

  @override
  String get analyzePhotoSuggested =>
      'Couleurs suggérées par la photo (touche pour confirmer) :';

  @override
  String get analyzePickCategory =>
      'Choisis d\'abord une catégorie pour voir l\'analyse.';

  @override
  String get analyzePreview => 'Exemples de tenues avec cette pièce';

  @override
  String analyzePreviewItem(Object n) {
    return 'Tenue d’exemple $n';
  }

  @override
  String get analyzePreviewNone =>
      'Aucune tenue valide ne peut être créée avec cette pièce pour le moment :';

  @override
  String get analyzeResults => 'Compatibilité avec la garde-robe';

  @override
  String get analyzeSeasons => 'Saisons';

  @override
  String analyzeSimilar(Object count) {
    return 'Pièces similaires ($count)';
  }

  @override
  String get analyzeSimilarNote =>
      'La similarité est une suggestion basée sur la catégorie, la couleur et le motif : cela ne veut pas dire que les pièces sont identiques.';

  @override
  String analyzeSlotCount(Object count, Object slot) {
    return 'Tu as déjà $count pièces $slot pour ces saisons.';
  }

  @override
  String analyzeSlotGap(Object slot) {
    return 'Tu n\'as aucune pièce $slot pour ces saisons : cette pièce comble un manque.';
  }

  @override
  String get analyzeUpdateItem => 'Mettre à jour l\'article de la liste';

  @override
  String get appCompany => 'Magic Lumos Software';

  @override
  String get appName => 'ClosetNexa';

  @override
  String get appNameShort => 'ClosetNexa';

  @override
  String get appSlogan => 'Ta garde-robe. Ton style. Ton monde.';

  @override
  String get archiveAdd => 'Archiver';

  @override
  String archiveDone(Object count) {
    return '$count vêtement(s) archivé(s).';
  }

  @override
  String get archiveEmpty => 'Aucun vêtement archivé.';

  @override
  String get archiveIntro =>
      'Archive les vêtements hors saison ou inutilisés pour l’instant. Rien n’est supprimé : tes tenues passées restent intactes et ces pièces sont exclues des suggestions et statistiques actives.';

  @override
  String get archiveNote =>
      'Les vêtements sans saison comptent comme toutes saisons et ne figurent pas dans la suggestion saisonnière.';

  @override
  String get archiveReason => 'Motif d’archivage';

  @override
  String get archiveReasonDisposal => 'Donné / vendu';

  @override
  String get archiveReasonInactive => 'Inactif (pas utilisé pour l’instant)';

  @override
  String get archiveReasonOther => 'Autre';

  @override
  String get archiveReasonSeason => 'Hors saison';

  @override
  String get archiveRestore => 'Restaurer';

  @override
  String archiveRestored(Object count) {
    return '$count vêtement(s) restauré(s).';
  }

  @override
  String archiveSeasonBody(Object count) {
    return '$count vêtements ne sont pas marqués pour cette saison. Tu peux les revoir et les archiver si tu veux.';
  }

  @override
  String get archiveSeasonNone => 'Aucun vêtement n’est marqué hors saison.';

  @override
  String get archiveSeasonReview => 'Revoir';

  @override
  String archiveSeasonTitle(Object season) {
    return 'Archive saisonnière ($season)';
  }

  @override
  String get authEmail => 'E-mail';

  @override
  String get authErrorAccountExistsWithDifferentCredential =>
      'Cet e-mail est associé à une autre méthode de connexion. Utilisez-la.';

  @override
  String get authErrorCancelled => 'L\'action a été annulée.';

  @override
  String get authErrorEmailInUse =>
      'Un compte existe déjà avec cet e-mail. Essayez de vous connecter.';

  @override
  String get authErrorGoogleFailed =>
      'La connexion Google a échoué. Réessayez ou utilisez l\'e-mail.';

  @override
  String get authErrorInvalidEmail => 'Saisissez une adresse e-mail valide.';

  @override
  String get authErrorNetwork =>
      'Pas de connexion Internet. Vérifiez la connexion et réessayez.';

  @override
  String get authErrorNotConfigured =>
      'Le service de compte n\'est pas configuré dans cette version. Vous pouvez utiliser l\'app en invité.';

  @override
  String get authErrorNotVerified =>
      'Votre e-mail n\'est pas encore vérifié. Consultez votre boîte (et les spams).';

  @override
  String get authErrorRequiresRecentLogin =>
      'Pour votre sécurité, reconnectez-vous avant cette action.';

  @override
  String get authErrorTooManyRequests =>
      'Trop de tentatives. Réessayez plus tard.';

  @override
  String get authErrorUnknown =>
      'Une erreur inattendue s\'est produite. Veuillez réessayer.';

  @override
  String get authErrorUserDisabled => 'Ce compte a été désactivé.';

  @override
  String get authErrorUserNotFound => 'Aucun compte trouvé pour cet e-mail.';

  @override
  String get authErrorWeakPassword =>
      'Le mot de passe doit comporter au moins 8 caractères, une lettre et un chiffre.';

  @override
  String get authErrorWrongCredentials => 'E-mail ou mot de passe incorrect.';

  @override
  String get authForgot => 'Mot de passe oublié';

  @override
  String get authGoogle => 'Continuer avec Google';

  @override
  String get authHaveAccount => 'Déjà un compte ? Se connecter';

  @override
  String get authHidePassword => 'Masquer le mot de passe';

  @override
  String get authMigrateBody =>
      'Des vêtements, tenues et plans enregistrés en invité existent sur cet appareil. Les transférer vers ce compte ? Les photos identiques ne seront pas dupliquées.';

  @override
  String authMigrateDone(Object count) {
    return 'Transfert terminé ($count vêtements).';
  }

  @override
  String get authMigrateFailed =>
      'Échec du transfert ; aucune donnée n\'a été modifiée.';

  @override
  String get authMigrateKeep => 'Garder séparé';

  @override
  String get authMigrateTitle => 'Transférer le placard invité ?';

  @override
  String get authMigrateTransfer => 'Transférer';

  @override
  String get authName => 'Nom';

  @override
  String get authNoAccount => 'Pas de compte ? S\'inscrire';

  @override
  String get authOr => 'ou';

  @override
  String get authPassword => 'Mot de passe';

  @override
  String get authPasswordConfirm => 'Confirmer le mot de passe';

  @override
  String get authPasswordMismatch => 'Les mots de passe ne correspondent pas.';

  @override
  String get authPasswordRule =>
      'Au moins 8 caractères, avec une lettre et un chiffre.';

  @override
  String get authResetBody =>
      'Saisissez votre e-mail ; si un compte existe, nous enverrons un lien.';

  @override
  String get authResetSend => 'Envoyer le lien';

  @override
  String get authResetSent =>
      'Si un compte existe, un lien a été envoyé à l\'e-mail.';

  @override
  String get authShowPassword => 'Afficher le mot de passe';

  @override
  String get authSignUpPrivacyNote =>
      'Le compte sert uniquement à vérifier votre identité. Dans cette version, votre placard reste sur l\'appareil.';

  @override
  String authVerifyBody(Object email) {
    return 'Nous avons envoyé un lien de vérification à $email. Après avoir cliqué dessus, touchez le bouton ci-dessous.';
  }

  @override
  String get authVerifyCheck => 'J\'ai vérifié';

  @override
  String get authVerifyLater => 'Plus tard';

  @override
  String get authVerifyLaterNote =>
      'Vous pouvez utiliser votre placard sans vérifier ; terminez plus tard depuis le profil.';

  @override
  String get authVerifyOk => 'Votre e-mail est vérifié.';

  @override
  String get authVerifyResend => 'Renvoyer le lien';

  @override
  String authVerifyResendWait(Object s) {
    return 'Renvoyer dans $s s';
  }

  @override
  String get authVerifySent => 'E-mail de vérification envoyé.';

  @override
  String get calendarChangeOutfit => 'Changer de tenue';

  @override
  String get calendarConfirmWorn => 'Confirmer comme portée';

  @override
  String get calendarDayEmpty => 'Aucun plan pour ce jour';

  @override
  String get calendarInvalidDate => 'La date n\'est pas valide.';

  @override
  String get calendarMonth => 'Mois';

  @override
  String get calendarMore => 'Autres outils du calendrier';

  @override
  String get calendarNext => 'Suivant';

  @override
  String get calendarNoPlan => 'Aucun plan';

  @override
  String get calendarOpenToday => 'Plan du jour';

  @override
  String get calendarOutfitRemoved =>
      'Cette tenue a été supprimée ; aperçu enregistré affiché.';

  @override
  String get calendarPickOutfit => 'Choisir une tenue enregistrée';

  @override
  String calendarPlannedFor(Object date) {
    return 'Planifiée pour le $date';
  }

  @override
  String get calendarPrevious => 'Précédent';

  @override
  String get calendarReminder => 'Rappel du plan';

  @override
  String calendarReminderAt(Object time) {
    return 'Programmé à $time';
  }

  @override
  String calendarReminderBody(Object name) {
    return 'Votre tenue prévue : $name';
  }

  @override
  String get calendarReminderHint =>
      'Facultatif ; l\'activation demande l\'autorisation des notifications.';

  @override
  String get calendarReminderPast =>
      'Impossible de programmer un rappel dans le passé.';

  @override
  String get calendarReminderPermission =>
      'Les rappels nécessitent l\'autorisation des notifications, à activer dans les réglages ; sans elle, rien n\'est envoyé.';

  @override
  String get calendarReminderSet => 'Rappel programmé';

  @override
  String get calendarReminderTime => 'Heure du rappel';

  @override
  String get calendarReminderTitle => 'Tenue du jour';

  @override
  String get calendarRemovePlan => 'Supprimer le plan';

  @override
  String get calendarRemovePlanMessage =>
      'Le plan de ce jour sera supprimé. La tenue est conservée.';

  @override
  String get calendarRemovePlanWornMessage =>
      'La suppression annule aussi les ports enregistrés ce jour.';

  @override
  String get calendarStatusPlanned => 'Planifiée';

  @override
  String get calendarStatusWorn => 'Portée';

  @override
  String get calendarUndoWorn => 'Annuler la confirmation';

  @override
  String get calendarWeek => 'Semaine';

  @override
  String get calendarWornDone => 'Marquée comme portée ; compteurs mis à jour.';

  @override
  String get calendarWornFuture =>
      'La confirmation sera possible le jour venu.';

  @override
  String get calendarWornLocked =>
      'Un plan porté ne peut être modifié ; annulez d\'abord la confirmation.';

  @override
  String capsuleColors(Object count) {
    return 'Variété de familles de couleurs : $count';
  }

  @override
  String get capsuleDeleteBody =>
      'La capsule est supprimée ; ses vêtements restent dans ta garde-robe.';

  @override
  String get capsuleEmpty => 'Aucune capsule pour l’instant.';

  @override
  String get capsuleIntro =>
      'Crée une capsule de quelques pièces ; l’appli compte les tenues valides réelles qu’elles permettent.';

  @override
  String capsuleMissing(Object list) {
    return 'Manque : $list';
  }

  @override
  String get capsuleName => 'Nom de la capsule';

  @override
  String get capsuleNameHint => 'ex. Bureau automne';

  @override
  String get capsuleNew => 'Nouvelle capsule';

  @override
  String get capsuleNoPieces => 'Aucune pièce sélectionnée.';

  @override
  String capsuleOutfits(Object count) {
    return '$count tenues valides';
  }

  @override
  String capsuleOutfitsCapped(Object count) {
    return 'Au moins $count tenues valides';
  }

  @override
  String capsulePerPiece(Object value) {
    return 'Tenues par pièce : $value';
  }

  @override
  String get capsulePick => 'Choisir les pièces de la capsule';

  @override
  String capsulePieces(Object count) {
    return 'Pièces ($count)';
  }

  @override
  String get capsuleRuleNote =>
      'Le comptage suit la même règle que les suggestions : (haut + bas ou pièce unique) + chaussures, couleurs assorties. L’état propre/sale n’est pas pris en compte.';

  @override
  String capsuleSeasons(Object list) {
    return 'Saisons avec tenues valides : $list';
  }

  @override
  String capsuleSummary(Object outfits, Object pieces, Object target) {
    return '$pieces pièces · $outfits tenues · objectif $target';
  }

  @override
  String get capsuleTarget => 'Nombre de tenues visé';

  @override
  String capsuleTargetMet(Object target) {
    return 'Objectif de $target tenues atteint.';
  }

  @override
  String capsuleTargetMissing(Object left, Object target) {
    return 'Objectif $target ; il manque $left tenues.';
  }

  @override
  String get care2ActionDone => 'Nettoyé';

  @override
  String get care2ActionDryClean => 'Au pressing';

  @override
  String get care2ActionIron => 'Repassé';

  @override
  String get care2ActionRepair => 'Envoyer en réparation';

  @override
  String get care2ActionRepaired => 'Retour de réparation';

  @override
  String get care2ActionWash => 'Mettre au lavage';

  @override
  String get care2Applied => 'Entretien enregistré.';

  @override
  String get care2GroupBleach => 'Blanchiment';

  @override
  String get care2GroupDry => 'Séchage';

  @override
  String get care2GroupIron => 'Repassage';

  @override
  String get care2GroupPro => 'Nettoyage professionnel';

  @override
  String get care2GroupWash => 'Lavage';

  @override
  String get care2Intro =>
      'Note lavages, nettoyages à sec, repassages et réparations. Les statuts suivent les mêmes règles que l’entretien de base.';

  @override
  String get care2Label => 'Étiquette d’entretien';

  @override
  String get care2LabelNote =>
      'Les étiquettes ne sont pas lues automatiquement ; choisis les symboles comme sur l’étiquette. Les instructions du fabricant priment toujours.';

  @override
  String get care2NoLabel => 'Aucune étiquette saisie';

  @override
  String get care2NotAllowed =>
      'Cette action n’est pas possible dans l’état actuel du vêtement.';

  @override
  String get care2Note => 'Note d’entretien';

  @override
  String get care2NoteHelp =>
      'Tu peux ajouter ici toute consigne supplémentaire de l’étiquette.';

  @override
  String get care2SymbolBleachOk => 'Blanchiment autorisé';

  @override
  String get care2SymbolDryClean => 'Nettoyage à sec';

  @override
  String get care2SymbolFlatDry => 'Séchage à plat';

  @override
  String get care2SymbolHandWash => 'Lavage à la main';

  @override
  String get care2SymbolIronHigh => 'Repassage chaud';

  @override
  String get care2SymbolIronLow => 'Repassage doux';

  @override
  String get care2SymbolIronMedium => 'Repassage moyen';

  @override
  String get care2SymbolLineDry => 'Séchage sur fil';

  @override
  String get care2SymbolNoBleach => 'Ne pas blanchir';

  @override
  String get care2SymbolNoDryClean => 'Pas de nettoyage à sec';

  @override
  String get care2SymbolNoIron => 'Ne pas repasser';

  @override
  String get care2SymbolNoTumble => 'Pas de sèche-linge';

  @override
  String get care2SymbolNoWash => 'Ne pas laver';

  @override
  String get care2SymbolTumbleLow => 'Sèche-linge basse température';

  @override
  String get care2SymbolTumbleNormal => 'Sèche-linge';

  @override
  String get care2SymbolWash30 => 'Lavage à 30 °C';

  @override
  String get care2SymbolWash40 => 'Lavage à 40 °C';

  @override
  String get care2SymbolWash60 => 'Lavage à 60 °C';

  @override
  String get catAccessories => 'Autres accessoires';

  @override
  String get catBags => 'Sacs';

  @override
  String get catBelts => 'Ceintures';

  @override
  String get catBottoms => 'Bas';

  @override
  String get catBottomsJeans => 'Jean';

  @override
  String get catBottomsLeggings => 'Legging';

  @override
  String get catBottomsShorts => 'Short';

  @override
  String get catBottomsTrousers => 'Pantalon';

  @override
  String get catDresses => 'Robes';

  @override
  String get catJewelry => 'Bijoux';

  @override
  String get catJumpsuits => 'Combinaisons';

  @override
  String get catOuterwear => 'Vêtements d\'extérieur';

  @override
  String get catOuterwearBlazer => 'Blazer';

  @override
  String get catOuterwearCoat => 'Manteau';

  @override
  String get catOuterwearJacket => 'Veste';

  @override
  String get catOuterwearTrench => 'Trench';

  @override
  String get catScarves => 'Écharpes';

  @override
  String get catShoes => 'Chaussures';

  @override
  String get catShoesBoots => 'Bottes';

  @override
  String get catShoesFlats => 'Ballerines';

  @override
  String get catShoesHeels => 'Talons';

  @override
  String get catShoesLoafers => 'Mocassins';

  @override
  String get catShoesSandals => 'Sandales';

  @override
  String get catShoesSneakers => 'Baskets';

  @override
  String get catSkirts => 'Jupes';

  @override
  String get catSuits => 'Costumes';

  @override
  String get catTies => 'Cravates';

  @override
  String get catTops => 'Hauts';

  @override
  String get catTopsBlouse => 'Chemisier';

  @override
  String get catTopsCardigan => 'Cardigan';

  @override
  String get catTopsShirt => 'Chemise';

  @override
  String get catTopsSweater => 'Pull';

  @override
  String get catTopsTshirt => 'T-shirt';

  @override
  String get catWatches => 'Montres';

  @override
  String get challengeAbandon => 'Abandonner';

  @override
  String get challengeActive => 'Défis en cours';

  @override
  String get challengeAvailable => 'Lancer un défi';

  @override
  String get challengeFewPiecesDesc =>
      'Choisis 3 à 10 pièces ; pendant 5 des 7 prochains jours, porte uniquement celles-ci.';

  @override
  String get challengeFewPiecesMin => 'Choisis au moins 3 pièces.';

  @override
  String get challengeFewPiecesPick => 'Choisis 3 à 10 pièces';

  @override
  String get challengeFewPiecesTitle => 'Une semaine avec peu de pièces';

  @override
  String get challengeForgottenDesc =>
      'En 14 jours, porte une pièce que tu n’as pas mise depuis 90 jours.';

  @override
  String get challengeForgottenNone =>
      'Aucune pièce non portée depuis 90 jours : ce défi n’est pas utile pour l’instant.';

  @override
  String get challengeForgottenTitle => 'Pièce oubliée';

  @override
  String get challengeHistory => 'Défis passés';

  @override
  String get challengeIntro =>
      'Des défis facultatifs pour redécouvrir ce que tu possèdes. La progression vient uniquement des ports réellement enregistrés ; aucun défi n’exige d’achat.';

  @override
  String get challengeNoShoppingDesc =>
      'Pas de nouvel achat de vêtement enregistré pendant 7 jours. Un vêtement avec date d’achat ou un article de liste marqué « acheté » met fin au défi.';

  @override
  String get challengeNoShoppingTitle => 'Semaine sans achats';

  @override
  String get challengeNote =>
      'La progression se met à jour quand tu confirmes une tenue portée dans le calendrier ou enregistres un port.';

  @override
  String challengeProgress(Object progress, Object target) {
    return 'Progression : $progress/$target';
  }

  @override
  String get challengeSevenDaysDesc =>
      'En 14 jours, porte une tenue différente sur 7 jours distincts.';

  @override
  String get challengeSevenDaysTitle => '7 jours différents';

  @override
  String get challengeStart => 'Lancer';

  @override
  String get challengeStarted => 'Défi lancé.';

  @override
  String get challengeStateAbandoned => 'Abandonné';

  @override
  String get challengeStateActive => 'En cours';

  @override
  String get challengeStateCompleted => 'Réussi';

  @override
  String get challengeStateExpired => 'Temps écoulé';

  @override
  String get challengeStateFailed => 'Non réussi';

  @override
  String get chatBubbleLocal => 'Suggestion locale';

  @override
  String get chatClearBody =>
      'Tout l\'historique de discussion sur cet appareil est définitivement supprimé.';

  @override
  String get chatClearConfirm => 'Supprimer';

  @override
  String get chatClearTitle => 'Supprimer la discussion';

  @override
  String get chatConsentNotSent =>
      'Non envoyés : photos, notes, prix, position.';

  @override
  String get chatConsentSent =>
      'Envoyés : ta demande et l\'identifiant, la catégorie, la couleur, la saison, le motif et la matière de tes vêtements.';

  @override
  String get chatConsentTitle => 'Autoriser l\'assistant de style IA';

  @override
  String get chatConsentTraining =>
      'Tes données ne servent ni à entraîner des modèles ni à l\'analyse.';

  @override
  String get chatConsentVoice =>
      'Pour les demandes vocales, seul le texte que tu confirmes est envoyé ; aucun audio.';

  @override
  String chatDropped(Object n) {
    return '$n articles suggérés absents de ta garde-robe ont été masqués.';
  }

  @override
  String get chatFallbackInvalid =>
      'L\'IA n\'a pas pu donner de réponse valide ; aucun quota utilisé. Voici les suggestions du moteur de l\'appareil.';

  @override
  String get chatFallbackNoConsent =>
      'L\'autorisation IA est désactivée. Le moteur de l\'appareil a été utilisé ; rien n\'a été envoyé.';

  @override
  String get chatFallbackNotConfigured =>
      'L\'assistant de style IA n\'est pas configuré sur le serveur dans cette version. Le moteur de l\'appareil a été utilisé.';

  @override
  String get chatFallbackOffline =>
      'Pas de connexion. Le moteur de l\'appareil a été utilisé.';

  @override
  String get chatFallbackQuota =>
      'Ton quota IA est épuisé. Jusqu\'au renouvellement, le moteur de l\'appareil est utilisé.';

  @override
  String get chatFallbackRate =>
      'Trop de demandes ; réessaie dans un instant. Suggestions locales pour l\'instant :';

  @override
  String get chatFallbackSignedOut =>
      'L\'assistant IA nécessite une connexion. Le moteur de l\'appareil a été utilisé.';

  @override
  String get chatFallbackUnavailable =>
      'L\'IA est temporairement indisponible. Le moteur de l\'appareil a été utilisé.';

  @override
  String get chatHint =>
      'Ex. que mettre demain à l\'école avec mon pantalon noir ?';

  @override
  String get chatListening =>
      'Écoute… tu peux modifier le texte avant l\'envoi';

  @override
  String get chatLocalEmpty =>
      'Pas assez de vêtements propres dans ta garde-robe pour une suggestion.';

  @override
  String get chatLocalMore => 'Ouvrir dans les suggestions avancées';

  @override
  String get chatLocalNote =>
      'L\'IA ne peut suggérer que des vêtements réels de ta garde-robe. Ce que tu ne possèdes pas est affiché à part comme \"pas dans ta garde-robe\".';

  @override
  String get chatLocalTitle => 'Depuis le moteur de l\'appareil';

  @override
  String get chatMicStart => 'Demande vocale';

  @override
  String get chatMicStop => 'Arrêter l\'écoute';

  @override
  String get chatMicUnavailable =>
      'Autorisation du micro refusée ou reconnaissance vocale indisponible. Tu peux continuer à écrire.';

  @override
  String get chatMissingBadge => 'Non possédé';

  @override
  String get chatMissingNote =>
      'Ce ne sont que des idées ; elles ne sont pas dans ta garde-robe.';

  @override
  String get chatMissingTitle => 'Idées absentes de ta garde-robe';

  @override
  String chatOutfit(Object n) {
    return 'Tenue $n';
  }

  @override
  String get chatSend => 'Envoyer';

  @override
  String get chatSignIn =>
      'L\'assistant de style IA nécessite un compte. Sans connexion, tu peux utiliser le moteur de l\'appareil.';

  @override
  String get cloudErrorAlreadyMember => 'Tu fais déjà partie de cette famille.';

  @override
  String get cloudErrorFamilyFull =>
      'Ce groupe est complet ; aucun membre ne peut s’ajouter.';

  @override
  String get cloudErrorGeneric =>
      'Un problème est survenu. Réessaie plus tard.';

  @override
  String get cloudErrorInvitationExpired =>
      'Cette invitation a expiré. Demande-en une nouvelle.';

  @override
  String get cloudErrorInvitationInvalid =>
      'L’invitation est invalide ou a été révoquée.';

  @override
  String get cloudErrorNotAllowed => 'Tu n’as pas l’autorisation pour cela.';

  @override
  String get cloudErrorNotConfigured =>
      'Ce service cloud est indisponible : il n’est pas encore configuré sur le serveur.';

  @override
  String get cloudErrorOffline =>
      'Connexion impossible. Vérifie ta connexion et réessaie.';

  @override
  String get cloudErrorQuota =>
      'Limite d’utilisation atteinte. Réessaie plus tard.';

  @override
  String get cloudErrorSignIn =>
      'Pour cela, tu dois te connecter à ton compte.';

  @override
  String get cloudErrorTooManyFamilies => 'Tu peux créer 3 groupes au maximum.';

  @override
  String get cloudErrorTransferFirst =>
      'Transfère la propriété à un autre membre avant de partir.';

  @override
  String get cloudNeedAccount =>
      'Connecte-toi à ton compte pour utiliser cette fonction. En invité, tes données restent sur cet appareil.';

  @override
  String get cloudUnavailableTitle => 'Indisponible pour le moment';

  @override
  String get colorBeige => 'Beige';

  @override
  String get colorBlack => 'Noir';

  @override
  String get colorBlue => 'Bleu';

  @override
  String get colorBrown => 'Marron';

  @override
  String get colorBurgundy => 'Bordeaux';

  @override
  String get colorCamel => 'Camel';

  @override
  String get colorCharcoal => 'Anthracite';

  @override
  String get colorCobalt => 'Bleu cobalt';

  @override
  String get colorCopper => 'Cuivre';

  @override
  String get colorCoral => 'Corail';

  @override
  String get colorCream => 'Crème';

  @override
  String get colorDenim => 'Bleu denim';

  @override
  String get colorEmerald => 'Émeraude';

  @override
  String get colorFuchsia => 'Fuchsia';

  @override
  String get colorGold => 'Doré';

  @override
  String get colorGreen => 'Vert';

  @override
  String get colorGrey => 'Gris';

  @override
  String get colorIndigo => 'Indigo';

  @override
  String get colorKhaki => 'Kaki';

  @override
  String get colorLavender => 'Lavande';

  @override
  String get colorLightblue => 'Bleu clair';

  @override
  String get colorLightgrey => 'Gris clair';

  @override
  String get colorLilac => 'Lilas';

  @override
  String get colorMint => 'Menthe';

  @override
  String get colorMustard => 'Moutarde';

  @override
  String get colorNavy => 'Bleu marine';

  @override
  String get colorOlive => 'Olive';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorPink => 'Rose';

  @override
  String get colorPowderpink => 'Rose poudré';

  @override
  String get colorPurple => 'Violet';

  @override
  String get colorRed => 'Rouge';

  @override
  String get colorSalmon => 'Saumon';

  @override
  String get colorSilver => 'Argenté';

  @override
  String get colorTaupe => 'Taupe';

  @override
  String get colorTeal => 'Bleu canard';

  @override
  String get colorTerracotta => 'Terracotta';

  @override
  String get colorTurquoise => 'Turquoise';

  @override
  String get colorWhite => 'Blanc';

  @override
  String get colorYellow => 'Jaune';

  @override
  String get coloranAddManual => 'Choisir des couleurs';

  @override
  String get coloranAdded => 'Ajouté à la palette.';

  @override
  String get coloranAlready => 'Cette couleur est déjà dans ta palette.';

  @override
  String get coloranDecodeFailed => 'Impossible d’ouvrir la photo.';

  @override
  String get coloranIntro =>
      'Crée une palette personnelle avec les couleurs que tu aimes. Elle sert de couleurs préférées dans les suggestions et analyses.';

  @override
  String coloranNearest(Object name) {
    return 'Couleur la plus proche : $name';
  }

  @override
  String get coloranNoInference =>
      'La photo est facultative, traitée uniquement sur ton appareil et non enregistrée. L’appli ne tire aucune conclusion sur ton visage, ta peau ou tes origines ; c’est toi qui choisis la palette.';

  @override
  String get coloranPalette => 'Ma palette';

  @override
  String get coloranPaletteEmpty =>
      'Ta palette est vide. Ajoute des couleurs ci-dessous.';

  @override
  String get coloranPhoto => 'Prélever une couleur sur une photo (facultatif)';

  @override
  String get coloranPhotoHelp =>
      'Choisis une photo et touche l’endroit dont tu veux la couleur, par exemple un tissu que tu aimes.';

  @override
  String get coloranPick => 'Choisir une photo';

  @override
  String get coloranPickOther => 'Choisir une autre photo';

  @override
  String get coloranTapHint => 'Touche la photo pour prélever une couleur.';

  @override
  String get coloranUncertain =>
      'L’échantillon est peut-être irrégulier ou la lumière trop faible/forte ; vérifie le résultat.';

  @override
  String get coloranUncertainty =>
      'Selon la lumière, l’appareil photo et la balance des blancs, une couleur peut paraître différente en photo ; l’échantillon n’est qu’une suggestion.';

  @override
  String get colorfamilyBlue => 'Bleus';

  @override
  String get colorfamilyBrown => 'Marrons';

  @override
  String get colorfamilyGreen => 'Verts';

  @override
  String get colorfamilyNeutral => 'Neutre';

  @override
  String get colorfamilyOrange => 'Oranges';

  @override
  String get colorfamilyPink => 'Roses';

  @override
  String get colorfamilyPurple => 'Violets';

  @override
  String get colorfamilyRed => 'Rouges';

  @override
  String get colorfamilyYellow => 'Jaunes';

  @override
  String get comingSoonBody =>
      'Cette fonctionnalité sera disponible dans une prochaine mise à jour.';

  @override
  String get comingSoonInterest => 'Ça m\'intéresse';

  @override
  String get comingSoonInterestHint =>
      'Ce choix est stocké uniquement sur cet appareil et n\'est envoyé nulle part.';

  @override
  String get comingSoonInterestRemovedSnack => 'Intérêt retiré.';

  @override
  String get comingSoonInterestSaved => 'Intérêt enregistré';

  @override
  String get comingSoonInterestSnack =>
      'Votre intérêt a été enregistré sur cet appareil.';

  @override
  String get comingSoonLabel => 'Bientôt disponible';

  @override
  String get commonAdd => 'Ajouter';

  @override
  String get commonApply => 'Appliquer';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonClear => 'Effacer';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonComingSoon => 'Bientôt';

  @override
  String get commonContinue => 'Continuer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonDeleted => 'Supprimé';

  @override
  String get commonDone => 'Terminé';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonFavorite => 'Favori';

  @override
  String get commonFavorites => 'Favoris';

  @override
  String get commonFilter => 'Filtrer';

  @override
  String get commonLoading => 'Chargement';

  @override
  String get commonNo => 'Non';

  @override
  String get commonNone => 'Aucun';

  @override
  String get commonNotCalculable => 'Pas encore calculable';

  @override
  String get commonNotifications => 'Notifications';

  @override
  String get commonOptional => 'Facultatif';

  @override
  String get commonPremiumBadge => 'Premium';

  @override
  String get commonRequired => 'Champ obligatoire';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonSaved => 'Enregistré';

  @override
  String get commonSearch => 'Rechercher';

  @override
  String get commonSeeAll => 'Tout voir';

  @override
  String get commonSkip => 'Passer';

  @override
  String get commonToday => 'Aujourd\'hui';

  @override
  String get commonUnavailableShort => 'Indisponible';

  @override
  String get commonUndo => 'Annuler';

  @override
  String get commonUnknown => 'Inconnu';

  @override
  String get commonYes => 'Oui';

  @override
  String get consentOff => 'Désactivé — rien n\'est envoyé';

  @override
  String get consentOn => 'Activé';

  @override
  String get consentRevokeNote =>
      'Tu peux le désactiver à tout moment ; aucune nouvelle demande ne démarre ensuite.';

  @override
  String get consentSignInAction => 'Se connecter';

  @override
  String get consentSignInTitle => 'Compte requis';

  @override
  String get coupleCreate => 'Créer un groupe couple';

  @override
  String get coupleCreated =>
      'Groupe couple créé. Invite maintenant ton/ta partenaire.';

  @override
  String get coupleIntro =>
      'Deux adultes peuvent voir des tenues assorties en couleur et en style en partageant les articles de leur choix. Chacun doit donner son accord.';

  @override
  String get coupleInviteAction => 'Inviter ton/ta partenaire';

  @override
  String get coupleInviteTitle => 'Invitation du/de la partenaire';

  @override
  String get coupleLeave => 'Quitter le groupe couple';

  @override
  String get coupleLeaveBody =>
      'Si tu pars, le partage se ferme immédiatement et tes articles partagés sont supprimés.';

  @override
  String get coupleMyConsent => 'J’accepte le partage en couple';

  @override
  String get coupleMyConsentHelp =>
      'Si tu retires ton accord, le partage se ferme et tes articles partagés sont supprimés.';

  @override
  String get coupleNoteAdults =>
      'Le partage en couple est réservé à deux adultes.';

  @override
  String get coupleNoteRevoke =>
      'L’accès se ferme dès que l’un de vous retire son accord ou part.';

  @override
  String couplePairMine(Object items) {
    return 'Toi : $items';
  }

  @override
  String couplePairPartner(Object items) {
    return 'Ton/ta partenaire : $items';
  }

  @override
  String get couplePartnerConsentNo =>
      'Ton/ta partenaire n’a pas encore donné son accord.';

  @override
  String get couplePartnerConsentYes => 'Ton/ta partenaire a donné son accord.';

  @override
  String couplePartnerShared(Object n) {
    return 'Articles partagés par ton/ta partenaire : $n';
  }

  @override
  String get coupleShareEmpty =>
      'Ta garde-robe ne contient aucun article à partager.';

  @override
  String get coupleShareTitle => 'Articles que tu partages';

  @override
  String get coupleShareWhat =>
      'Seuls le nom, le type, la couleur, la saison et l’occasion sont partagés. Pas les photos, prix, marques ni notes.';

  @override
  String get coupleStatusClosed =>
      'Partage fermé : les deux accords sont nécessaires.';

  @override
  String get coupleStatusOpen => 'Partage ouvert';

  @override
  String get coupleSuggestAction => 'Suggérer des tenues assorties';

  @override
  String get coupleSuggestNone =>
      'Aucune paire de tenues assorties valide n’est possible avec les articles partagés pour le moment.';

  @override
  String get coupleSuggestTitle => 'Tenues assorties ensemble';

  @override
  String get coupleUnnamed => 'Article sans nom';

  @override
  String get coupleWaitingPartner => 'En attente de ton/ta partenaire';

  @override
  String get dailyAlternatives => 'Alternatives';

  @override
  String get dailyAlternativesNote =>
      'Si tu choisis une alternative, ton accord sera demandé avant de remplacer le plan actuel.';

  @override
  String get dailyDirtyMessage =>
      'Les pièces choisies sont marquées sales et ne seront plus proposées avant d\'être propres. Tu peux n\'en choisir aucune.';

  @override
  String get dailyDirtyTitle => 'Quelles pièces faut-il laver ?';

  @override
  String get dailyNoPlan =>
      'Aucun plan pour ce jour ; tu peux planifier une des suggestions ci-dessous.';

  @override
  String get dailyNotifBody =>
      'Jette un œil au plan et aux suggestions du jour.';

  @override
  String get dailyNotifTitle => 'Que porter aujourd\'hui ?';

  @override
  String get dailyOpenDay => 'Ouvrir le jour';

  @override
  String get dailyPlan => 'Plan du jour';

  @override
  String get dailyReminder => 'Rappel du matin';

  @override
  String dailyReminderAt(Object time) {
    return 'Vers $time';
  }

  @override
  String get dailyReminderDenied =>
      'Les notifications ne sont pas autorisées ; tu peux toujours voir les suggestions dans l\'app.';

  @override
  String get dailyReminderNote =>
      'Le rappel est reprogrammé pour le lendemain matin à chaque ouverture de l\'app. Il peut arriver avec quelques minutes de retard à cause des limites de batterie et du système.';

  @override
  String get dailyReminderOff => 'Désactivé';

  @override
  String get dailyReminderSet => 'Rappel du matin activé';

  @override
  String get dailyReminderTime => 'Heure du rappel';

  @override
  String get dailyReminderToggle => 'Me le rappeler chaque matin';

  @override
  String get dailyShowAlternatives => 'Voir des alternatives';

  @override
  String get dailySuggestions => 'Suggestions';

  @override
  String get dailyTomorrow => 'Demain';

  @override
  String get dailyWeatherConcern =>
      'Ce plan n\'est peut-être pas idéal pour la météo saisie. Rien n\'a changé ; consulte les alternatives si tu veux.';

  @override
  String get disposalAdd => 'Ajouter à une liste';

  @override
  String get disposalDoneBody =>
      'Le vêtement est archivé comme « donné / vendu ». Tes tenues et statistiques passées sont conservées.';

  @override
  String get disposalDoneRepairBody =>
      'Le vêtement est marqué comme revenu de réparation et passe à propre.';

  @override
  String get disposalEmpty => 'Tes listes sont vides.';

  @override
  String get disposalHistory => 'Historique';

  @override
  String get disposalHistoryEmpty => 'Aucun enregistrement pour l’instant.';

  @override
  String get disposalKindDiscard => 'Recycler / jeter';

  @override
  String get disposalKindDonate => 'Donner';

  @override
  String get disposalKindRepair => 'Faire réparer';

  @override
  String get disposalKindSell => 'Vendre';

  @override
  String get disposalListed => 'Ajouté à la liste.';

  @override
  String get disposalLists => 'Listes don / vente / réparation';

  @override
  String get disposalMarkDone => 'Marquer comme terminé';

  @override
  String get disposalNoPlatform =>
      'Aucune plateforme de vente, de paiement ni d’expédition n’est intégrée ; les listes servent uniquement à ton suivi.';

  @override
  String get disposalStatusCancelled => 'Annulé';

  @override
  String get disposalStatusDone => 'Terminé';

  @override
  String get disposalStatusListed => 'Dans la liste';

  @override
  String get eventsAnniversary => 'Anniversaire de couple';

  @override
  String get eventsAnniversaryHint =>
      'Chic et personnel ; tes pièces préférées passent en premier.';

  @override
  String get eventsBirthday => 'Anniversaire';

  @override
  String get eventsBirthdayHint =>
      'Décontracté mais soigné ; une bonne journée pour la couleur.';

  @override
  String get eventsDressActive => 'Sportif';

  @override
  String get eventsDressCasual => 'Décontracté';

  @override
  String get eventsDressFormal => 'Habillé';

  @override
  String get eventsDressSmart => 'Chic';

  @override
  String get eventsEngagement => 'Fiançailles';

  @override
  String get eventsEngagementHint =>
      'Un code habillé proche du mariage ; des pièces soignées et élégantes.';

  @override
  String get eventsGraduation => 'Remise de diplôme';

  @override
  String get eventsGraduationHint =>
      'Chic mais confortable ; attention aux chaussures, tu seras souvent debout.';

  @override
  String get eventsIntro =>
      'Choisis une occasion : des tenues adaptées au code vestimentaire te sont proposées à partir de ta garde-robe. Tu choisis d\'abord la date.';

  @override
  String get eventsJobInterview => 'Entretien d\'embauche';

  @override
  String get eventsJobInterviewHint =>
      'Sobre et chic ; chemises, pantalons et blazers passent en premier.';

  @override
  String get eventsNote =>
      'Les codes vestimentaires sont des repères généraux ; la demande de l\'hôte prime toujours.';

  @override
  String get eventsPickDate => 'Date de l\'événement';

  @override
  String get eventsSchoolWork => 'École / travail';

  @override
  String get eventsSchoolWorkHint =>
      'Soigné et confortable ; les pièces marquées pour le travail passent en premier.';

  @override
  String get eventsTitle => 'Occasion spéciale';

  @override
  String get eventsWedding => 'Mariage';

  @override
  String get eventsWeddingHint =>
      'Les pièces habillées passent en premier ; baskets, shorts et t-shirts sont exclus.';

  @override
  String familyCardTitle(Object n) {
    return 'Garde-robe familiale · $n membres';
  }

  @override
  String get familyChildren =>
      'Les profils enfants ne sont pas disponibles dans cette version. Le partage social, les photos du corps et l’essayage virtuel ne sont jamais activés pour les enfants.';

  @override
  String get familyCreate => 'Créer un groupe famille';

  @override
  String get familyCreated => 'Groupe famille créé.';

  @override
  String get familyEmpty => 'Tu ne fais encore partie d’aucun groupe famille.';

  @override
  String get familyInviteAction => 'Inviter un membre';

  @override
  String get familyInviteBody =>
      'Partage ce lien uniquement avec la personne que tu veux inviter. Il est valable 7 jours et utilisable une seule fois.';

  @override
  String get familyInviteCopy => 'Copier';

  @override
  String familyInviteExpires(Object time) {
    return 'Expire le : $time';
  }

  @override
  String get familyInviteRevoke => 'Révoquer l’invitation';

  @override
  String get familyInviteRevoked => 'Invitation révoquée.';

  @override
  String get familyInviteShare => 'Partager';

  @override
  String familyInviteShareText(Object link) {
    return 'Mon invitation ClosetNexa : $link';
  }

  @override
  String get familyInviteTitle => 'Lien d’invitation';

  @override
  String get familyInviteViewer => 'Inviter un lecteur';

  @override
  String get familyJoinAction => 'Rejoindre';

  @override
  String get familyJoinField => 'Lien ou code d’invitation';

  @override
  String get familyJoinHint => 'Colle le lien que tu as reçu';

  @override
  String get familyJoinTitle => 'Rejoindre avec une invitation';

  @override
  String get familyJoined => 'Tu as rejoint le groupe.';

  @override
  String get familyLabelTitle => 'Nom affiché sur cet appareil';

  @override
  String get familyLeave => 'Quitter le groupe';

  @override
  String get familyLeaveBody =>
      'Si tu pars, les articles que tu as partagés sont retirés du groupe. Ta propre garde-robe reste à toi.';

  @override
  String get familyLeaveDeleteBody =>
      'Tu es le seul membre ; si tu pars, le groupe et ses partages sont supprimés.';

  @override
  String get familyLeft => 'Tu as quitté le groupe.';

  @override
  String familyMemberAnon(Object id) {
    return 'Membre $id';
  }

  @override
  String familyMyRole(Object role) {
    return 'Ton rôle : $role';
  }

  @override
  String get familyNoContacts =>
      'Tes contacts ne sont jamais consultés ; les invitations passent uniquement par un lien que tu partages.';

  @override
  String get familyOwnership =>
      'Chaque membre possède sa propre garde-robe. Seuls les articles que tu choisis sont partagés ; les partages sont supprimés quand l’accès est retiré.';

  @override
  String get familyRemoveAction => 'Retirer du groupe';

  @override
  String get familyRemoveBody =>
      'Ce membre perd l’accès et les articles qu’il a partagés sont retirés du groupe.';

  @override
  String get familyRemoveTitle => 'Retirer le membre ?';

  @override
  String get familyRemoved => 'Membre retiré.';

  @override
  String get familyRoleAdmin => 'Administrateur';

  @override
  String get familyRoleMember => 'Membre';

  @override
  String get familyRoleOwner => 'Propriétaire';

  @override
  String get familyRoleViewer => 'Lecteur';

  @override
  String get familyTransferAction => 'Transférer la propriété';

  @override
  String get familyTransferBody =>
      'Ce membre devient propriétaire du groupe ; tu deviens administrateur.';

  @override
  String get familyTransferTitle => 'Transférer la propriété ?';

  @override
  String get familyYou => 'Toi';

  @override
  String get featureAuthReset => 'Réinitialiser le mot de passe';

  @override
  String get featureAuthSignIn => 'Se connecter';

  @override
  String get featureAuthSignUp => 'S\'inscrire';

  @override
  String get featureAuthVerify => 'Vérification de l\'e-mail';

  @override
  String get featureCalendar => 'Calendrier';

  @override
  String get featureCalendarDay => 'Plan du jour';

  @override
  String get featureCalendarJournal => 'Journal de style';

  @override
  String get featureCalendarJournalDesc =>
      'Notez vos tenues avec notes et photos.';

  @override
  String get featureCalendarWeather => 'Météo';

  @override
  String get featureCalendarWeatherDesc =>
      'Voyez vos plans avec les prévisions météo.';

  @override
  String get featureCalendarWeekPlan => 'Plan hebdomadaire';

  @override
  String get featureCalendarWeekPlanDesc =>
      'Planifiez toutes les tenues de la semaine en une fois.';

  @override
  String get featureDailyStyle => 'Style du jour';

  @override
  String get featureDailyStyleDesc =>
      'Chaque matin, une suggestion personnelle tirée de votre placard.';

  @override
  String get featureInspiration => 'Tableau d\'inspiration';

  @override
  String get featureInspirationDesc =>
      'Rassemblez les looks que vous aimez et associez-les à votre placard.';

  @override
  String get featureNotifications => 'Centre de notifications';

  @override
  String get featureOnboarding => 'Présentation';

  @override
  String get featureOnboardingStyle => 'Préférences de style';

  @override
  String get featureOutfitDetail => 'Détails de la tenue';

  @override
  String get featureOutfitEdit => 'Modifier la tenue';

  @override
  String get featureOutfitsAccessories => 'Idées d\'accessoires';

  @override
  String get featureOutfitsAccessoriesDesc =>
      'Trouvez les accessoires qui complètent votre tenue.';

  @override
  String get featureOutfitsCouple => 'Tenues en duo';

  @override
  String get featureOutfitsCoupleDesc =>
      'Planifiez des looks assortis ensemble.';

  @override
  String get featureOutfitsCreate => 'Créer une tenue';

  @override
  String get featureOutfitsMood => 'Selon l\'humeur';

  @override
  String get featureOutfitsMoodDesc =>
      'Des idées de tenues selon votre humeur.';

  @override
  String get featureOutfitsOneFive => '1 pièce, 5 tenues';

  @override
  String get featureOutfitsOneFiveDesc =>
      'Découvrez cinq tenues autour d\'une pièce.';

  @override
  String get featureOutfitsPoll => 'Sondage de tenue';

  @override
  String get featureOutfitsPollDesc => 'Demandez à vos amis laquelle porter.';

  @override
  String get featureOutfitsRecreate => 'Recréer un look';

  @override
  String get featureOutfitsRecreateDesc =>
      'Recréez un look avec votre propre placard.';

  @override
  String get featureOutfitsRefresh => 'Rafraîchir les tenues';

  @override
  String get featureOutfitsRefreshDesc =>
      'De nouvelles touches pour vos tenues fréquentes.';

  @override
  String get featureOutfitsReplace => 'Remplacer une pièce';

  @override
  String get featureOutfitsReplaceDesc =>
      'Trouvez une alternative adaptée à une pièce.';

  @override
  String get featureOutfitsSuggestAdvanced => 'Selon la météo';

  @override
  String get featureOutfitsSuggestAdvancedDesc =>
      'Suggestions qui apprennent de la météo, des événements et de vos goûts.';

  @override
  String get featureOutfitsSuggestBasic => 'Tenue intelligente';

  @override
  String get featureOutfitsSuggestBasicDesc => 'Idées fondées sur des règles';

  @override
  String get featureOutfitsTryOn => 'Essayage virtuel';

  @override
  String get featureOutfitsTryOnDesc =>
      'Voyez une tenue sur vous avant de la porter.';

  @override
  String get featureProfileAccount => 'Compte';

  @override
  String get featureProfileAppearance => 'Thème & apparence';

  @override
  String get featureProfileColorAnalysis => 'Analyse des couleurs';

  @override
  String get featureProfileColorAnalysisDesc =>
      'Découvrez la palette qui vous va le mieux.';

  @override
  String get featureProfileFamily => 'Famille';

  @override
  String get featureProfileFamilyDesc =>
      'Gérez les placards de la famille séparément et en sécurité.';

  @override
  String get featureProfilePermissions => 'Autorisations';

  @override
  String get featureProfilePremium => 'Premium';

  @override
  String get featureProfilePremiumDesc =>
      'Quota supplémentaire pour l\'IA avancée et les analyses.';

  @override
  String get featureProfilePrivacy => 'Confidentialité & données';

  @override
  String get featureProfileSettings => 'Paramètres';

  @override
  String get featureProfileSizes => 'Mes tailles';

  @override
  String get featureProfileSizesDesc =>
      'Conservez mesures et tailles par marque.';

  @override
  String get featureProfileStatsAdvanced => 'Score de santé du placard';

  @override
  String get featureProfileStatsAdvancedDesc =>
      'Mesurez l\'équilibre et l\'efficacité de votre placard.';

  @override
  String get featureProfileStatsBasic => 'Analyse du placard';

  @override
  String get featureProfileStatsBasicDesc => 'Usage et coûts';

  @override
  String get featureProfileStyleAdvanced => 'Profil de style avancé';

  @override
  String get featureProfileStyleAdvancedDesc =>
      'Des suggestions plus précises selon silhouette, couleurs et style.';

  @override
  String get featureProfileStyleBasic => 'Mon profil de style';

  @override
  String get featureProfileSupport => 'Assistance';

  @override
  String get featureProfileSync => 'Synchronisation cloud';

  @override
  String get featureProfileSyncDesc =>
      'Synchronisez votre placard entre appareils en toute sécurité.';

  @override
  String get featureShopping => 'Liste d\'achats';

  @override
  String get featureShoppingAdd => 'Ajouter à la liste';

  @override
  String get featureShoppingAnalyze => 'Analyser avant d\'acheter';

  @override
  String get featureShoppingAnalyzeDesc =>
      'Voyez combien de tenues un article créerait avec votre placard avant l\'achat.';

  @override
  String get featureShoppingDesc => 'Planifiez besoins et envies.';

  @override
  String get featureShoppingItem => 'Élément de liste';

  @override
  String get featureSpecialEvents => 'Événements spéciaux';

  @override
  String get featureSpecialEventsDesc =>
      'Planifiez vos tenues pour mariages, réunions et autres événements.';

  @override
  String get featureStyleChat => 'Assistant style';

  @override
  String get featureStyleChatDesc =>
      'Posez vos questions à l\'écrit ou à la voix, réponses selon votre placard.';

  @override
  String get featureStyleWorldAdvice => 'Conseils de style';

  @override
  String get featureStyleWorldAdviceDesc =>
      'Demandez l\'avis de la communauté, de façon modérée.';

  @override
  String get featureStyleWorldAffiliate => 'Liens produits';

  @override
  String get featureStyleWorldAffiliateDesc =>
      'Liens clairement signalés vers les produits des publications.';

  @override
  String get featureStyleWorldBadges => 'Badges';

  @override
  String get featureStyleWorldBadgesDesc =>
      'Gagnez des badges pour vos contributions.';

  @override
  String get featureStyleWorldBattles => 'Duels de tenues';

  @override
  String get featureStyleWorldBattlesDesc =>
      'Deux tenues s\'affrontent ; la communauté décide.';

  @override
  String get featureStyleWorldBrands => 'Profils de marques';

  @override
  String get featureStyleWorldBrandsDesc =>
      'Découvrez les collections des marques.';

  @override
  String get featureStyleWorldBudget => 'Adapter budget & style';

  @override
  String get featureStyleWorldBudgetDesc =>
      'Adaptez un look à votre budget et style.';

  @override
  String get featureStyleWorldChallenges => 'Défis';

  @override
  String get featureStyleWorldChallengesDesc =>
      'Participez à des défis de style thématiques.';

  @override
  String get featureStyleWorldClubs => 'Clubs de style';

  @override
  String get featureStyleWorldClubsDesc => 'Communautés aux intérêts communs.';

  @override
  String get featureStyleWorldCollab => 'Tenue collaborative';

  @override
  String get featureStyleWorldCollabDesc => 'Créez une tenue avec un ami.';

  @override
  String get featureStyleWorldCollections => 'Collections';

  @override
  String get featureStyleWorldCollectionsDesc =>
      'Enregistrez vos tenues préférées en collections.';

  @override
  String get featureStyleWorldCreator => 'Statistiques créateur';

  @override
  String get featureStyleWorldCreatorDesc =>
      'Voyez la portée et l\'engagement de vos publications.';

  @override
  String get featureStyleWorldDesc =>
      'Partagez vos tenues, inspirez-vous et recréez des looks avec votre placard.';

  @override
  String get featureStyleWorldFollowing => 'Abonnements';

  @override
  String get featureStyleWorldFollowingDesc =>
      'Publications des personnes suivies.';

  @override
  String get featureStyleWorldGlobal => 'Paramètres d\'exploration mondiale';

  @override
  String get featureStyleWorldGlobalDesc =>
      'Choisis des tendances locales ou mondiales par pays, saison et devise.';

  @override
  String get featureStyleWorldLineage => 'Généalogie de tenue';

  @override
  String get featureStyleWorldLineageDesc =>
      'Suivez comment une tenue a été réinterprétée.';

  @override
  String get featureStyleWorldPost => 'Publication';

  @override
  String get featureStyleWorldPostDesc => 'Détails, pièces et commentaires.';

  @override
  String get featureStyleWorldPrivacy => 'Confidentialité sociale';

  @override
  String get featureStyleWorldPrivacyDesc => 'Vous décidez qui peut vous voir.';

  @override
  String get featureStyleWorldPublish => 'Publier';

  @override
  String get featureStyleWorldPublishDesc =>
      'Partagez votre tenue en toute sécurité avec les infos choisies.';

  @override
  String get featureStyleWorldRemix => 'Remix';

  @override
  String get featureStyleWorldRemixDesc =>
      'Réinterprétez une publication avec votre placard.';

  @override
  String get featureStyleWorldReport => 'Signaler & bloquer';

  @override
  String get featureStyleWorldReportDesc =>
      'Signalez les contenus inappropriés et bloquez des personnes.';

  @override
  String get featureStyleWorldSearch => 'Recherche';

  @override
  String get featureStyleWorldSearchDesc =>
      'Cherchez des tenues par couleur, style et budget.';

  @override
  String get featureStyleWorldTrends => 'Tendances';

  @override
  String get featureStyleWorldTrendsDesc =>
      'Les styles phares de la communauté.';

  @override
  String get featureStyleWorldTryOn => 'Essayer une publication';

  @override
  String get featureStyleWorldTryOnDesc =>
      'Voyez virtuellement un look sur vous.';

  @override
  String get featureStyleWorldUser => 'Profil utilisateur';

  @override
  String get featureStyleWorldUserDesc =>
      'Publications, collections et abonnés.';

  @override
  String get featureStyleWorldWardrobeMatch => 'Explorer avec mon placard';

  @override
  String get featureStyleWorldWardrobeMatchDesc =>
      'Voyez les publications réalisables avec vos pièces.';

  @override
  String get featureTravel => 'Valise';

  @override
  String get featureTravelDesc =>
      'Créez une liste de valise selon la durée du voyage.';

  @override
  String get featureWardrobeAdd => 'Ajouter un vêtement';

  @override
  String get featureWardrobeAddDesc => 'Ajout rapide par photo';

  @override
  String get featureWardrobeArchive => 'Archives';

  @override
  String get featureWardrobeArchiveDesc =>
      'Gérez les pièces inutilisées dans des archives séparées.';

  @override
  String get featureWardrobeBatch => 'Ajout groupé';

  @override
  String get featureWardrobeCapsule => 'Garde-robe capsule';

  @override
  String get featureWardrobeCapsuleDesc =>
      'Composez une petite sélection pour de nombreuses tenues.';

  @override
  String get featureWardrobeCareAdvanced => 'Entretien avancé';

  @override
  String get featureWardrobeCareAdvancedDesc =>
      'Consignes de lavage et rappels d\'entretien.';

  @override
  String get featureWardrobeCareBasic => 'Entretien & lessive';

  @override
  String get featureWardrobeChallenges => 'Défis placard';

  @override
  String get featureWardrobeChallengesDesc =>
      'Des défis ludiques pour porter les pièces oubliées.';

  @override
  String get featureWardrobeFilter => 'Filtres';

  @override
  String get featureWardrobeImport => 'Importer';

  @override
  String get featureWardrobeImportDesc =>
      'Importez votre placard depuis d\'autres sources.';

  @override
  String get featureWardrobeItem => 'Détails du vêtement';

  @override
  String get featureWardrobeItemEdit => 'Modifier le vêtement';

  @override
  String get featureWardrobeLocations => 'Emplacements';

  @override
  String get featureWardrobeLocationsDesc =>
      'Gérez plusieurs placards et lieux séparément.';

  @override
  String get featureWardrobeOptimize => 'Optimisation du placard';

  @override
  String get featureWardrobeOptimizeDesc =>
      'Découvrez les pièces peu portées et manquantes.';

  @override
  String get featureWelcomeAuth => 'Bienvenue';

  @override
  String get featureWelcomeLanguage => 'Langue';

  @override
  String get garment2Location => 'Emplacement (armoire/logement/rangement)';

  @override
  String get garment2Material => 'Matière';

  @override
  String get garment2MaterialHint => 'ex. coton, laine, lin';

  @override
  String get garment2SizeSystem => 'Système de tailles (facultatif)';

  @override
  String get healthCOutfits => 'Potentiel de tenues';

  @override
  String get healthCUnique => 'Unicité';

  @override
  String get healthCUsage => 'Utilisation';

  @override
  String get healthCVariety => 'Variété';

  @override
  String healthDOutfits(Object count, Object full) {
    return '$count tenues valides ($full ou plus = score maximal)';
  }

  @override
  String healthDUnique(Object dupes) {
    return '$dupes pièces presque identiques (même type, couleur et motif)';
  }

  @override
  String healthDUsage(Object active, Object worn) {
    return '$worn pièces actives sur $active portées ces 90 derniers jours.';
  }

  @override
  String healthDUsageInsufficient(
    Object days,
    Object minDays,
    Object minWears,
    Object wears,
  ) {
    return 'Données insuffisantes : $days jours d’historique, $wears enregistrements (il faut au moins $minDays jours et $minWears enregistrements).';
  }

  @override
  String healthDVariety(Object families, Object slots) {
    return 'Catégories de base : $slots/4 · familles de couleurs : $families';
  }

  @override
  String get healthFormula =>
      'Formule : 100 × (0,40 Utilisation + 0,20 Variété + 0,25 Tenues + 0,15 Unicité). Les composantes sans données suffisantes sont exclues et les poids réajustés.';

  @override
  String healthNotEnough(Object count, Object min) {
    return 'Il faut au moins $min pièces actives pour un score (actuellement $count).';
  }

  @override
  String get healthNotPerson =>
      'Ce score mesure uniquement le côté pratique de ta garde-robe ; il ne note jamais ta personne, ton corps ni ton apparence.';

  @override
  String get healthPartial =>
      'Les données d’utilisation sont insuffisantes ; le score repose sur les autres composantes.';

  @override
  String healthScoreLabel(Object score) {
    return 'Score de santé $score sur 100';
  }

  @override
  String get healthTitle => 'Score de santé de la garde-robe';

  @override
  String get homeDayNone => 'Aucun plan';

  @override
  String get homeGreeting => 'Que porter aujourd\'hui ?';

  @override
  String get homeGuideBody =>
      'Votre placard est vide. Commençons en trois étapes :';

  @override
  String get homeGuideStep1 => 'Ajoutez votre premier vêtement';

  @override
  String get homeGuideStep1Desc =>
      'Prenez une photo ou choisissez dans la galerie.';

  @override
  String get homeGuideStep2 => 'Ajoutez-en plusieurs';

  @override
  String get homeGuideStep2Desc => 'Traitez plusieurs photos d\'un coup.';

  @override
  String get homeGuideStep3 => 'Créez votre première tenue';

  @override
  String get homeGuideStep3Desc => 'Associez des pièces et planifiez-les.';

  @override
  String get homeGuideTitle => 'Pour commencer';

  @override
  String get homeOutfitUnnamed => 'Tenue sans nom';

  @override
  String get homePlanToday => 'Planifier aujourd\'hui';

  @override
  String get homePlanned => 'Prévu';

  @override
  String get homeQuickAdd => 'Ajout rapide';

  @override
  String get homeTodayNone => 'Aucune tenue prévue aujourd\'hui.';

  @override
  String get homeTodayOutfit => 'Tenue du jour';

  @override
  String get homeTools => 'Outils';

  @override
  String homeUnread(Object count) {
    return '$count notifications non lues';
  }

  @override
  String get homeWeek => 'Cette semaine';

  @override
  String homeWeekSummary(Object planned, Object worn) {
    return '$planned jours prévus, $worn portés';
  }

  @override
  String get homeWorn => 'Porté';

  @override
  String importApply(Object count) {
    return 'Importer $count éléments';
  }

  @override
  String importDone(Object count) {
    return 'Import terminé : $count éléments ajoutés.';
  }

  @override
  String get importErrorFormat =>
      'Ce fichier n’est pas au format d’export de l’appli.';

  @override
  String get importErrorNewer =>
      'Le fichier provient d’une version plus récente de l’appli. Mets d’abord l’appli à jour.';

  @override
  String get importErrorNotJson => 'Le fichier n’est pas un JSON valide.';

  @override
  String get importErrorRead => 'Le fichier n’a pas pu être lu.';

  @override
  String get importIntro =>
      'Importe un fichier d’export (JSON) créé par cette appli. Les éléments déjà présents ne sont pas ajoutés deux fois.';

  @override
  String get importInvalid => 'Ce fichier ne peut pas être importé';

  @override
  String importMissingPhotos(Object count) {
    return '$count photos introuvables sur cet appareil ; ces vêtements sont ajoutés sans photo.';
  }

  @override
  String get importNothing => 'Aucun nouvel élément à ajouter';

  @override
  String get importOnDevice => 'Exports sur cet appareil';

  @override
  String get importPhotosNote =>
      'Les photos ne sont pas incluses dans le fichier d’export. Si une photo n’est pas sur cet appareil, le vêtement est ajouté sans photo. Les rappels ne sont pas recréés ; l’import depuis d’autres applis ou sites n’est pas pris en charge.';

  @override
  String get importPickFile => 'Choisir un fichier';

  @override
  String importPreview(Object source) {
    return 'Aperçu : $source';
  }

  @override
  String get importRemindersNote =>
      'Les rappels ne sont pas importés ; reprogramme-les dans le calendrier si besoin.';

  @override
  String importSkipped(Object count) {
    return '$count éléments existaient déjà et ont été ignorés.';
  }

  @override
  String get importTGarments => 'Vêtements';

  @override
  String get importTLocations => 'Emplacements';

  @override
  String get importTOther => 'Autres éléments';

  @override
  String get importTOutfits => 'Tenues';

  @override
  String get importTPlans => 'Planning';

  @override
  String get importTShopping => 'Articles de la liste';

  @override
  String get importTWears => 'Ports enregistrés';

  @override
  String get inspoAddPiece => 'Ajouter une pièce';

  @override
  String get inspoCategoryOnly =>
      'Correspondance par catégorie uniquement, car aucune couleur n’a été indiquée.';

  @override
  String get inspoConfirmPiece => 'Confirmer la pièce';

  @override
  String get inspoDoIHave => 'Ai-je ce look dans ma garde-robe ?';

  @override
  String get inspoEdit => 'Modifier l’inspiration';

  @override
  String get inspoEmptyBody =>
      'Ajoute une photo ou une capture d’écran d’un look qui te plaît et indique les pièces : nous verrons si ta garde-robe en contient de similaires.';

  @override
  String get inspoEmptyError =>
      'Ajoute une photo, une note ou au moins une pièce.';

  @override
  String get inspoEmptyTitle => 'Ton tableau d’inspiration est vide';

  @override
  String inspoHaveCount(Object have, Object total) {
    return 'Similaires pour $have pièces sur $total';
  }

  @override
  String get inspoLink => 'Lien source';

  @override
  String inspoMissing(Object count) {
    return 'Pièces manquantes ($count)';
  }

  @override
  String get inspoMissingToShopping =>
      'Ajouter les pièces manquantes à la liste d’envies';

  @override
  String get inspoNew => 'Ajouter une inspiration';

  @override
  String get inspoNoPieces => 'Aucune pièce indiquée';

  @override
  String get inspoNoPiecesHelp =>
      'Indique d’abord les pièces de l’image pour comparer.';

  @override
  String get inspoNotFound =>
      'Cette inspiration est introuvable ou a été supprimée.';

  @override
  String get inspoNote => 'Note';

  @override
  String get inspoPhotoAdd => 'Ajouter une photo ou une capture d’écran';

  @override
  String get inspoPhotoChange => 'Changer la photo';

  @override
  String get inspoPhotoNote =>
      'La photo est enregistrée uniquement sur cet appareil. N’enregistre les images d’autres personnes que pour ton inspiration personnelle.';

  @override
  String get inspoPieces => 'Pièces sur l’image';

  @override
  String get inspoPiecesNote =>
      'L’appli ne reconnaît pas automatiquement les pièces. C’est toi qui indiques celles que tu vois, avec catégorie et couleur.';

  @override
  String get inspoResultComplete =>
      'Tu as une pièce similaire pour chaque élément.';

  @override
  String inspoResultPartial(Object have, Object total) {
    return 'Tu as quelque chose de similaire pour $have pièces sur $total.';
  }

  @override
  String get inspoShoppingNote => 'Ajouté depuis le tableau d’inspiration';

  @override
  String get inspoUntitled => 'Inspiration';

  @override
  String get journalAdd => 'Ajouter au journal';

  @override
  String get journalDeleteMessage =>
      'L\'entrée et sa photo sont supprimées de cet appareil.';

  @override
  String get journalDeleteTitle => 'Supprimer cette entrée ?';

  @override
  String get journalEmptyMessage =>
      'Garde une trace des tenues portées avec photos et notes.';

  @override
  String get journalEmptyTitle => 'Ton journal est vide';

  @override
  String get journalFilterNone => 'Aucune entrée ne correspond à ce filtre.';

  @override
  String get journalFilterPhoto => 'Avec photo';

  @override
  String get journalNeedContent => 'Ajoute une tenue, une photo ou une note.';

  @override
  String get journalOutfitOptional => 'Choisir une tenue (facultatif)';

  @override
  String get journalPhotoCamera => 'Avec l\'appareil photo';

  @override
  String get journalPhotoConfirmMessage =>
      'La photo est enregistrée uniquement dans ton journal sur cet appareil.';

  @override
  String get journalPhotoConfirmTitle => 'Ajouter cette photo ?';

  @override
  String get journalPhotoFailed =>
      'La photo n\'a pas pu être traitée. Essaie-en une autre.';

  @override
  String get journalPhotoGallery => 'Depuis la galerie';

  @override
  String get journalPhotoNote =>
      'Seule l\'image choisie est utilisée ; le sélecteur de photos du système est utilisé, sans accès à la galerie.';

  @override
  String get journalPrivate =>
      'Ton journal est privé : il reste sur cet appareil et n\'est pas partagé.';

  @override
  String get locationsAdd => 'Ajouter un emplacement';

  @override
  String get locationsAll => 'Tous';

  @override
  String get locationsAssign => 'Déplacer des vêtements ici';

  @override
  String locationsAssignTitle(Object name) {
    return 'Déplacer vers $name';
  }

  @override
  String locationsAssigned(Object count) {
    return '$count vêtement(s) déplacé(s).';
  }

  @override
  String get locationsDefault => 'par défaut';

  @override
  String locationsDeleteBody(Object count, Object target) {
    return 'Les $count vêtements ici seront déplacés vers « $target ».';
  }

  @override
  String get locationsDeleteTitle => 'Supprimer l’emplacement ?';

  @override
  String locationsDeleted(Object count) {
    return 'Emplacement supprimé, $count vêtement(s) déplacé(s).';
  }

  @override
  String get locationsIntro =>
      'Range tes vêtements par armoire, logement et rangement. Si tu supprimes un emplacement, son contenu passe dans l’armoire par défaut ; aucun vêtement n’est supprimé.';

  @override
  String get locationsKindCloset => 'Armoire';

  @override
  String get locationsKindHome => 'Autre logement';

  @override
  String get locationsKindStorage => 'Rangement';

  @override
  String get locationsMoveDown => 'Descendre';

  @override
  String get locationsMoveUp => 'Monter';

  @override
  String get locationsName => 'Nom de l’emplacement';

  @override
  String get locationsShowInWardrobe => 'Afficher dans la garde-robe';

  @override
  String get moodBold => 'Audacieux';

  @override
  String get moodBoldDesc => 'Couleurs et motifs forts.';

  @override
  String get moodClassic => 'Classique';

  @override
  String get moodClassicDesc => 'Couleurs neutres et pièces habillées.';

  @override
  String get moodEnergetic => 'Énergique';

  @override
  String get moodEnergeticDesc => 'Des couleurs vives et éclatantes.';

  @override
  String get moodIntro =>
      'Comment veux-tu te sentir aujourd\'hui ? Ton choix oriente les suggestions, sans t\'étiqueter.';

  @override
  String get moodMinimal => 'Minimaliste';

  @override
  String get moodMinimalDesc => 'Uni, neutre et épuré.';

  @override
  String get moodNote =>
      'L\'humeur ajoute seulement des points selon les couleurs et les types de pièces.';

  @override
  String get moodRelaxed => 'Détendu';

  @override
  String get moodRelaxedDesc => 'Des pièces décontractées et confortables.';

  @override
  String get moodRomantic => 'Romantique';

  @override
  String get moodRomanticDesc => 'Tons doux, motifs fleuris et pièces fluides.';

  @override
  String get moodSporty => 'Sportif';

  @override
  String get moodSportyDesc => 'Des pièces qui laissent bouger.';

  @override
  String get moodTitle => 'Humeur';

  @override
  String get notifChannelReminders => 'Rappels';

  @override
  String get notifChannelRemindersDesc =>
      'Rappels de tenues planifiées et de style du jour';

  @override
  String get notifClear => 'Tout effacer';

  @override
  String get notifClearConfirm =>
      'Toutes les notifications seront supprimées de cet appareil.';

  @override
  String get notifEmptyBody =>
      'Les rappels et messages de l\'app apparaissent ici. Rien n\'est envoyé sans votre autorisation.';

  @override
  String get notifEmptyTitle => 'Aucune notification';

  @override
  String get notifMarkAllRead => 'Tout marquer comme lu';

  @override
  String get notifMenu => 'Options de notification';

  @override
  String get notifReminderSettings => 'Réglages des rappels';

  @override
  String get occasionDaily => 'Quotidien';

  @override
  String get occasionHome => 'Maison';

  @override
  String get occasionSpecial => 'Occasion spéciale';

  @override
  String get occasionSport => 'Sport';

  @override
  String get occasionWork => 'Travail';

  @override
  String get onbAuthGuest => 'Continuer en invité';

  @override
  String get onbAuthGuestNote =>
      'En mode invité, votre placard est stocké uniquement sur cet appareil. Vous pourrez le transférer en créant un compte plus tard.';

  @override
  String get onbAuthSubtitle =>
      'L\'inscription est gratuite. Vous pouvez aussi utiliser l\'app sans compte.';

  @override
  String get onbAuthTitle => 'Bienvenue !';

  @override
  String get onbGenderFemale => 'Femme';

  @override
  String get onbGenderMale => 'Homme';

  @override
  String get onbGenderNeutral => 'Neutre';

  @override
  String get onbGenderNone => 'Je préfère ne pas répondre';

  @override
  String get onbLanguageSubtitle =>
      'Vous pourrez la modifier plus tard dans les paramètres.';

  @override
  String get onbLanguageTitle => 'Choisissez votre langue';

  @override
  String get onbPage1Body =>
      'Ajoutez vos vêtements en photo et classez-les par catégorie, couleur et état.';

  @override
  String get onbPage1Title => 'Votre placard dans la poche';

  @override
  String get onbPage2Body =>
      'Associez vous-même les pièces ou obtenez des suggestions selon des règles claires.';

  @override
  String get onbPage2Title => 'Créez vos tenues';

  @override
  String get onbPage3Body =>
      'Planifiez vos tenues, confirmez quand vous les portez et voyez votre usage réel.';

  @override
  String get onbPage3Title => 'Planifiez votre semaine';

  @override
  String onbPageOf(Object n, Object total) {
    return 'Page $n sur $total';
  }

  @override
  String get onbStart => 'Commencer';

  @override
  String get onbStyleGender => 'Genre (facultatif)';

  @override
  String get onbStyleGenderNote =>
      'Propose seulement une apparence par défaut. Aucune catégorie n\'est masquée ; modifiable à tout moment.';

  @override
  String get onbStyleIntro =>
      'Tout est facultatif et stocké uniquement sur cet appareil. Cela sert à adapter les suggestions et l\'apparence.';

  @override
  String get optimizeDays => 'jours';

  @override
  String optimizeInsufficient(Object days, Object threshold) {
    return 'Ton historique couvre $days jours, pas encore assez pour un seuil de $threshold jours. Les résultats ne sont pas certains.';
  }

  @override
  String get optimizeIntro =>
      'Vois les vêtements que tu n’as pas portés depuis longtemps, d’après tes vrais enregistrements, et ajoute-les si tu veux à une liste don, vente ou réparation.';

  @override
  String optimizeLastWorn(Object date, Object days) {
    return 'Dernier port : $date (il y a $days jours)';
  }

  @override
  String optimizeNeverWorn(Object days) {
    return 'Aucun port enregistré · dans ta garde-robe depuis $days jours';
  }

  @override
  String get optimizeNotAnOrder =>
      'Ce ne sont que des suggestions : tu n’as rien à supprimer ni à acheter.';

  @override
  String optimizeThreshold(Object days) {
    return '$days jours';
  }

  @override
  String get optimizeThresholdCustom => 'Personnalisé';

  @override
  String optimizeTooNew(Object count) {
    return '$count pièces récentes ne sont pas encore évaluées.';
  }

  @override
  String optimizeUnusedSummary(Object count, Object days) {
    return 'Non portés depuis $days jours : $count pièces.';
  }

  @override
  String get optimizeUnusedTitle => 'Vêtements non portés';

  @override
  String get outfitAddAccessory => 'Ajouter un accessoire';

  @override
  String get outfitChoose => 'Choisir une pièce';

  @override
  String get outfitCopy => 'Copier';

  @override
  String get outfitDeleteMessage =>
      'Vos pièces restent dans le placard. Les plans passés sont conservés.';

  @override
  String get outfitDeleteTitle => 'Supprimer la tenue ?';

  @override
  String get outfitHistory => 'Historique de port';

  @override
  String get outfitHistoryEmpty => 'Cette tenue n\'a pas encore été portée.';

  @override
  String get outfitModeOnePiece => 'Pièce unique';

  @override
  String get outfitModeSeparates => 'Haut + bas';

  @override
  String get outfitMore => 'Plus d\'actions';

  @override
  String get outfitMoveDown => 'Descendre';

  @override
  String get outfitMoveUp => 'Monter';

  @override
  String get outfitName => 'Nom de la tenue';

  @override
  String get outfitNameHint => 'ex. Lundi au bureau';

  @override
  String get outfitNoAccessories => 'Aucun accessoire (facultatif).';

  @override
  String get outfitNotFound => 'Tenue introuvable';

  @override
  String get outfitNote => 'Note';

  @override
  String get outfitPickGarment => 'Choisir une pièce';

  @override
  String get outfitPickerEmpty => 'Aucune pièce pour cet emplacement';

  @override
  String get outfitPickerEmptyHint =>
      'Ajoutez des pièces ou affichez toutes les catégories.';

  @override
  String get outfitPickerShowAll => 'Afficher toutes les catégories';

  @override
  String get outfitPieces => 'Pièces';

  @override
  String outfitPiecesCount(Object count) {
    return '$count pièces';
  }

  @override
  String get outfitPlanToCalendar => 'Planifier';

  @override
  String get outfitRemovedFromCloset => 'Retirée du placard';

  @override
  String get outfitSaved => 'Tenue enregistrée';

  @override
  String get outfitUnnamedGarment => 'Pièce sans nom';

  @override
  String get outfitUntitled => 'Tenue sans nom';

  @override
  String get outfitValidationDuplicate =>
      'La même pièce ne peut pas être utilisée deux fois.';

  @override
  String get outfitValidationNeedBase =>
      'Choisissez un haut et un bas, ou une pièce unique (robe, combinaison, costume).';

  @override
  String get outfitValidationNeedBottom =>
      'Un haut est choisi ; choisissez aussi un bas.';

  @override
  String get outfitValidationNeedTop =>
      'Un bas est choisi ; choisissez aussi un haut.';

  @override
  String outfitWarningNotClean(Object items) {
    return 'Ces pièces ne sont pas prêtes à porter : $items. Vous pouvez quand même enregistrer.';
  }

  @override
  String get outfitWornToday => 'Portée aujourd\'hui';

  @override
  String get outfitWornTodayDone => 'Enregistrée comme portée aujourd\'hui';

  @override
  String get outfitWornTodayUndo => 'Portée aujourd\'hui · annuler';

  @override
  String get outfitsEmptyFavTitle => 'Aucune tenue favorite';

  @override
  String get outfitsEmptyMessage =>
      'Créez votre première tenue avec votre placard ou demandez une suggestion.';

  @override
  String get outfitsEmptyTitle => 'Aucune tenue pour l\'instant';

  @override
  String get outfitsModes => 'Modes de tenue';

  @override
  String get outfitsMoreModes => 'Autres outils de tenue';

  @override
  String get outfitsSaved => 'Tenues enregistrées';

  @override
  String get packingEssCharger => 'Chargeur';

  @override
  String get packingEssGloves => 'Gants';

  @override
  String get packingEssRainLayer => 'Veste de pluie';

  @override
  String get packingEssSleepwear => 'Pyjama';

  @override
  String get packingEssSocks => 'Chaussettes (paires)';

  @override
  String get packingEssSwimwear => 'Maillot de bain';

  @override
  String get packingEssThermal => 'Sous-couche thermique';

  @override
  String get packingEssToiletries => 'Trousse de toilette';

  @override
  String get packingEssUmbrella => 'Parapluie';

  @override
  String get packingEssUnderwear => 'Sous-vêtements';

  @override
  String get patternChecked => 'À carreaux';

  @override
  String get patternDotted => 'À pois';

  @override
  String get patternFloral => 'Fleuri';

  @override
  String get patternOther => 'Autre';

  @override
  String get patternPrinted => 'Imprimé';

  @override
  String get patternSolid => 'Uni';

  @override
  String get patternStriped => 'Rayé';

  @override
  String get permCamera => 'Appareil photo';

  @override
  String get permCameraBody =>
      'Demandée uniquement pour photographier un vêtement.';

  @override
  String get permGranted => 'Autorisé';

  @override
  String get permIntro =>
      'Les autorisations ne sont demandées qu\'à l\'usage de la fonction et modifiables à tout moment.';

  @override
  String get permLocation => 'Localisation';

  @override
  String get permLocationBody =>
      'La localisation n\'est pas utilisée dans cette version.';

  @override
  String get permNotGranted => 'Non autorisé';

  @override
  String get permNotifications => 'Notifications';

  @override
  String get permNotificationsBody =>
      'Demandée uniquement à l\'activation des rappels.';

  @override
  String get permPhotos => 'Sélecteur de photos';

  @override
  String get permPhotosBody =>
      'Le sélecteur système est utilisé ; aucun accès complet à la galerie. Seules les photos choisies sont copiées.';

  @override
  String get pickerEmpty => 'Aucun vêtement à choisir.';

  @override
  String pickerMax(Object count) {
    return 'Tu peux sélectionner jusqu’à $count pièces.';
  }

  @override
  String pickerSelected(Object count) {
    return '$count sélectionné(s)';
  }

  @override
  String get pollAnonymous => 'Vote anonyme';

  @override
  String get pollAnonymousHelp =>
      'Si activé, même toi ne vois pas qui a voté quoi ; seuls les totaux s’affichent.';

  @override
  String get pollAnonymousOn => 'Ce sondage est anonyme.';

  @override
  String get pollClose => 'Terminer le sondage maintenant';

  @override
  String get pollClosed => 'Sondage terminé';

  @override
  String get pollCreate => 'Lancer le sondage';

  @override
  String get pollCreated => 'Sondage lancé.';

  @override
  String pollDays(Object n) {
    return '$n jours';
  }

  @override
  String get pollDelete => 'Supprimer le sondage';

  @override
  String get pollDeleteBody =>
      'Le sondage et ses résultats sont supprimés définitivement.';

  @override
  String get pollDuration => 'Durée';

  @override
  String get pollErrorDuration => 'La durée doit être inférieure à 14 jours.';

  @override
  String get pollErrorInvitees => 'Invite au moins une personne (50 maximum).';

  @override
  String get pollErrorOptions => 'Choisis entre 2 et 4 tenues.';

  @override
  String get pollErrorTitle => 'Saisis un titre (120 caractères maximum).';

  @override
  String get pollIntro =>
      'Choisis 2 à 4 tenues et laisse les membres de ta famille voter pour celle à porter. Chacun vote une fois.';

  @override
  String get pollInvited => 'Sondages auxquels tu es invité';

  @override
  String get pollInvitedEmpty => 'Aucun sondage ne t’a invité.';

  @override
  String get pollInvitees => 'Qui doit voter ?';

  @override
  String get pollMine => 'Tes sondages';

  @override
  String get pollMineEmpty => 'Tu n’as pas encore lancé de sondage.';

  @override
  String get pollNeedOutfits =>
      'Il te faut au moins 2 tenues enregistrées pour un sondage.';

  @override
  String get pollNew => 'Nouveau sondage';

  @override
  String get pollNoPeople =>
      'Aucun membre de la famille à inviter. Ajoute d’abord quelqu’un dans Profil > Famille.';

  @override
  String get pollNoPhotos =>
      'Aucune photo n’est ajoutée au sondage ; seuls les noms des tenues et des articles sont partagés.';

  @override
  String pollOpenUntil(Object time) {
    return 'Ouvert jusqu’au $time';
  }

  @override
  String get pollPickOutfits => 'Choisis les tenues (2–4)';

  @override
  String get pollResultsPending =>
      'Les résultats sont calculés par le serveur à la fin du sondage.';

  @override
  String pollResultsTotal(Object n) {
    return 'Total des votes : $n';
  }

  @override
  String get pollTitle => 'Question';

  @override
  String get pollVote => 'Voter pour celle-ci';

  @override
  String get pollVoted => 'Ton vote a été enregistré.';

  @override
  String pollVotes(Object n) {
    return '$n votes';
  }

  @override
  String get pollYourVote => 'Ton vote';

  @override
  String get premiumActivated =>
      'Premium a été vérifié par le serveur et est actif.';

  @override
  String get premiumBuy => 'S\'abonner';

  @override
  String get premiumErrNetwork =>
      'Pas de connexion ; l\'achat sera vérifié plus tard.';

  @override
  String get premiumErrNotConfigured =>
      'La vérification d\'abonnement n\'est pas configurée sur le serveur dans cette version.';

  @override
  String get premiumErrOtherAccount => 'Cet achat est lié à un autre compte.';

  @override
  String get premiumErrSignIn => 'Connecte-toi pour acheter ou restaurer.';

  @override
  String get premiumErrStore => 'La transaction du store n\'a pas pu aboutir.';

  @override
  String get premiumErrUnknownProduct => 'Ce produit n\'est pas reconnu.';

  @override
  String get premiumErrVerify =>
      'L\'achat n\'a pas pu être vérifié ; Premium n\'est pas activé. Le store le renverra.';

  @override
  String get premiumFreeForever =>
      'Ajouter vêtements et tenues, le calendrier, les statistiques de base, la liste d\'achats et toutes les fonctions sur l\'appareil sont gratuits et illimités.';

  @override
  String get premiumManage => 'Gérer / résilier l\'abonnement';

  @override
  String get premiumNotActive =>
      'L\'achat est enregistré mais l\'abonnement n\'est pas actif pour le moment.';

  @override
  String get premiumNoteAdult =>
      'Les achats se font uniquement via le compte d\'un adulte.';

  @override
  String get premiumNoteData =>
      'Si Premium se termine, tes données ne sont pas supprimées ; tu peux les voir et les exporter, seules les nouvelles actions payantes s\'arrêtent.';

  @override
  String get premiumNoteNoAds => 'L\'application ne contient pas de publicité.';

  @override
  String get premiumPending =>
      'Ton paiement est en attente. Premium ne s\'activera pas avant la confirmation du store.';

  @override
  String get premiumRestore => 'Restaurer les achats';

  @override
  String get premiumRestored =>
      'Ton statut d\'abonnement a été actualisé depuis le serveur.';

  @override
  String get premiumSignIn =>
      'S\'abonner nécessite un compte. En invité, tu peux continuer à utiliser toutes les fonctions gratuites.';

  @override
  String get premiumStatusActive => 'Premium actif';

  @override
  String get premiumStatusFree => 'Offre gratuite';

  @override
  String get premiumStoreTerms =>
      'Le prix, la période d\'essai et le renouvellement sont affichés par le store à l\'écran de paiement. Tu peux résilier à tout moment dans le store.';

  @override
  String get premiumStoreUnavailable =>
      'Les abonnements ne peuvent pas être chargés depuis le store pour le moment ou ne sont pas configurés dans cette version. Aucun prix affiché, aucun achat possible.';

  @override
  String get premiumTableChat => 'Discussion de style IA';

  @override
  String get premiumTableFree => 'Gratuit';

  @override
  String premiumTableLimits(Object d, Object m) {
    return '$d/jour · $m/mois';
  }

  @override
  String get premiumTableLocal => 'Fonctions sur l\'appareil';

  @override
  String get premiumTableNote =>
      'Les limites serveur viennent de sa configuration et peuvent changer ; ton quota restant est affiché dans chaque fonction.';

  @override
  String get premiumTablePremium => 'Premium';

  @override
  String get premiumTableRecognition =>
      'Reconnaissance des vêtements sur le serveur';

  @override
  String get premiumTableTryOn => 'Essayage virtuel';

  @override
  String get premiumTableUnlimitedLocal => 'Gratuit';

  @override
  String get privacyAccountBody =>
      'Avec un compte, seules les données d\'identité (e-mail, statut de vérification) sont conservées par le service d\'authentification (Firebase Authentication). En invité, rien n\'est envoyé.';

  @override
  String get privacyAccountTitle => 'Données du compte';

  @override
  String get privacyAiBody =>
      'Vos photos et votre placard ne sont envoyés à aucun service d\'IA ni outil d\'analyse. Les suggestions sont calculées sur l\'appareil. Le cloud et l\'IA nécessiteront plus tard un consentement séparé.';

  @override
  String get privacyAiTitle => 'IA et analytique';

  @override
  String get privacyDeleteLocal => 'Supprimer les données locales';

  @override
  String get privacyDeleteLocalBody =>
      'Tous les vêtements, photos, tenues, plans et listes du profil actif sur cet appareil sont supprimés. Le compte n\'est pas supprimé.';

  @override
  String get privacyDeleteLocalConfirm =>
      'Action irréversible. Vous pouvez d\'abord exporter vos données.';

  @override
  String get privacyDeleteLocalDone => 'Données locales supprimées.';

  @override
  String get privacyExport => 'Exporter mes données';

  @override
  String get privacyExportBody =>
      'Toutes vos données sont préparées en fichier JSON lisible et le menu de partage s\'ouvre.';

  @override
  String get privacyExportFailed => 'L\'export n\'a pas pu être créé.';

  @override
  String get privacyExportPhotos => 'Inclure les photos';

  @override
  String get privacyExportReady => 'Le fichier d\'export est prêt.';

  @override
  String get privacyExportSubject => 'Export de données';

  @override
  String get privacyFullPolicy => 'Politique de confidentialité complète';

  @override
  String get privacyPhotosBody =>
      'Les photos sont dans le dossier privé de l\'app ; la localisation (EXIF) est supprimée. Aucun accès général à la galerie ; seules les photos choisies sont utilisées.';

  @override
  String get privacyPhotosTitle => 'Photos';

  @override
  String get privacyRightsBody =>
      'Vous pouvez exporter vos données, supprimer les données locales et supprimer définitivement votre compte.';

  @override
  String get privacyRightsTitle => 'Vous gardez le contrôle';

  @override
  String get privacyWhereBody =>
      'Dans cette version, placard, tenues, plans, liste d\'achats et préférences sont stockés uniquement sur cet appareil. Pas encore de synchronisation cloud.';

  @override
  String get privacyWhereTitle => 'Où sont vos données ?';

  @override
  String get profileFavoriteColors => 'Couleurs préférées';

  @override
  String get profileGuest => 'Invité';

  @override
  String get profileGuestNote =>
      'Vos données sont uniquement sur cet appareil.';

  @override
  String get profileNotVerified => 'E-mail non vérifié';

  @override
  String get profileSectionAccount => 'Compte';

  @override
  String get profileSectionAnalysis => 'Analyse';

  @override
  String get profileSectionFamily => 'Famille';

  @override
  String get profileSectionPremium => 'Premium';

  @override
  String get profileSectionPrivacy => 'Confidentialité & autorisations';

  @override
  String get profileSectionSettings => 'Paramètres';

  @override
  String get profileSectionStyle => 'Style';

  @override
  String get profileSectionSupport => 'Assistance';

  @override
  String get profileSignedIn => 'Connecté';

  @override
  String get profileSizeBottom => 'Taille bas';

  @override
  String get profileSizeBottomHelp =>
      'Pour ce que tu portes sous la taille : pantalons, jeans, jupes et shorts. Pour un jean : tour de taille/longueur (30/32).';

  @override
  String get profileSizeBottomHint => 'ex. : M, 38 ou 30/32';

  @override
  String get profileSizeShoe => 'Pointure';

  @override
  String get profileSizeShoeHelp =>
      'Ta pointure pour chaussures, bottes et baskets.';

  @override
  String get profileSizeShoeHint => 'ex. : 38 ou 42,5';

  @override
  String get profileSizeTop => 'Taille haut';

  @override
  String get profileSizeTopHelp =>
      'Pour ce que tu portes au-dessus de la taille : t-shirts, chemises, blouses, pulls, vestes et manteaux.';

  @override
  String get profileSizeTopHint => 'ex. : M ou 38';

  @override
  String get profileSizes => 'Tailles';

  @override
  String get profileStyleTags => 'Mon style';

  @override
  String get profileTagBohemian => 'Bohème';

  @override
  String get profileTagBusiness => 'Professionnel';

  @override
  String get profileTagCasual => 'Décontracté';

  @override
  String get profileTagClassic => 'Classique';

  @override
  String get profileTagElegant => 'Élégant';

  @override
  String get profileTagMinimal => 'Minimaliste';

  @override
  String get profileTagRomantic => 'Romantique';

  @override
  String get profileTagSporty => 'Sportif';

  @override
  String get profileTagStreetwear => 'Streetwear';

  @override
  String get profileTagVintage => 'Vintage';

  @override
  String quotaDay(Object n) {
    return '$n restants aujourd\'hui';
  }

  @override
  String quotaMonth(Object n) {
    return '$n restants ce mois-ci';
  }

  @override
  String quotaReset(Object date) {
    return 'Renouvellement : $date';
  }

  @override
  String get quotaUnknown => 'Quota restant encore inconnu';

  @override
  String get ruleAccessoryAdded => 'Un accessoire assorti a été ajouté.';

  @override
  String get ruleAlreadySaved => 'Déjà enregistrée';

  @override
  String get ruleAnchor => 'Inclut votre pièce fixe.';

  @override
  String get ruleClean => 'Toutes les pièces sont propres et prêtes.';

  @override
  String get ruleColorAllNeutral =>
      'Les couleurs neutres s\'accordent toujours.';

  @override
  String get ruleColorAnalogous =>
      'Couleurs voisines (analogues) sur le cercle chromatique.';

  @override
  String get ruleColorClash => 'Ces deux couleurs d\'accent jurent.';

  @override
  String get ruleColorComplementary => 'Couleurs opposées (complémentaires).';

  @override
  String get ruleColorMonochromeWithNeutrals =>
      'Une famille de couleurs équilibrée par des neutres.';

  @override
  String get ruleColorTooMany => 'Plus de deux couleurs d\'accent.';

  @override
  String get ruleFresh => 'Vous n\'avez encore jamais porté ces pièces.';

  @override
  String ruleMissingAnchorNotClean(Object status) {
    return 'Votre pièce fixe n\'est pas prête ($status).';
  }

  @override
  String get ruleMissingAnchorUnavailable =>
      'Votre pièce fixe n\'est plus dans le placard.';

  @override
  String get ruleMissingBase =>
      'Il faut un haut + bas propres ou une pièce unique.';

  @override
  String get ruleMissingColor =>
      'Des pièces existent, mais leurs couleurs ne s\'accordent pas.';

  @override
  String ruleMissingDirty(Object slot) {
    return 'Toutes les pièces sont sales, au lavage ou en réparation : $slot.';
  }

  @override
  String ruleMissingNone(Object slot) {
    return 'Aucune pièce dans le placard : $slot.';
  }

  @override
  String ruleMissingOccasion(Object slot) {
    return 'Aucune pièce pour l\'occasion choisie : $slot.';
  }

  @override
  String get ruleMissingRepeat =>
      'Toutes les tenues possibles ont été portées ces 7 derniers jours.';

  @override
  String ruleMissingSeason(Object season, Object slot) {
    return 'Aucune pièce adaptée à $season : $slot.';
  }

  @override
  String ruleOccasion(Object occasion) {
    return 'Adaptée à l\'occasion : $occasion.';
  }

  @override
  String ruleOuterColdSeason(Object season) {
    return 'Vêtement d\'extérieur ajouté pour : $season.';
  }

  @override
  String ruleSeason(Object season) {
    return 'Pièces adaptées à : $season.';
  }

  @override
  String get seasonAutumn => 'Automne';

  @override
  String get seasonSpring => 'Printemps';

  @override
  String get seasonSummer => 'Été';

  @override
  String get seasonWinter => 'Hiver';

  @override
  String get settingsCurrency => 'Devise';

  @override
  String get settingsCurrencyDefault => 'Devise par défaut';

  @override
  String get settingsDensity => 'Densité';

  @override
  String get settingsDensityDetailed => 'Détaillé';

  @override
  String get settingsDensityDetailedDesc =>
      'Visuels riches, cartes descriptives et sous-catégories.';

  @override
  String get settingsDensitySimple => 'Simple';

  @override
  String get settingsDensitySimpleDesc => 'Actions rapides et résumés courts.';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageSystem => 'Langue de l’appareil';

  @override
  String get settingsLook => 'Profil d\'apparence';

  @override
  String get settingsLookFeminine => 'Gracieux (poudre & champagne)';

  @override
  String get settingsLookMasculine => 'Épuré (marine & anthracite)';

  @override
  String get settingsLookNeutral => 'Neutre';

  @override
  String get settingsLookNote =>
      'L\'apparence ne change que les couleurs et la densité. Catégories et fonctions restent identiques.';

  @override
  String get settingsPreview => 'Aperçu';

  @override
  String get settingsReducedMotion => 'Réduire les animations';

  @override
  String get settingsReducedMotionDesc =>
      'Désactive les animations de transition.';

  @override
  String get settingsReminderDenied =>
      'Autorisation refusée ; les rappels restent désactivés. Autorisez-les dans les réglages système.';

  @override
  String get settingsReminderDesc =>
      'Notification locale les jours planifiés. L\'autorisation est demandée à l\'activation.';

  @override
  String get settingsReminderEnable => 'Rappels de plan';

  @override
  String get settingsReminderTime => 'Heure par défaut';

  @override
  String get settingsReminders => 'Rappels';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeSystem => 'Système';

  @override
  String get shopActions => 'Actions';

  @override
  String shopBought(Object count) {
    return 'Achetés ($count)';
  }

  @override
  String get shopBudget => 'Budget d\'achats';

  @override
  String get shopBudgetEmpty => 'Plus rien à acheter dans la liste.';

  @override
  String get shopBudgetNoPrices =>
      'Aucun prix saisi ; le total ne peut pas être calculé.';

  @override
  String shopBudgetUnknown(Object count) {
    return '$count articles sans prix ne sont pas inclus.';
  }

  @override
  String get shopCategory => 'Catégorie';

  @override
  String get shopCurrency => 'Devise';

  @override
  String get shopEmptyBody =>
      'Ajoutez besoins et envies pour acheter plus consciemment.';

  @override
  String get shopEmptyTitle => 'Votre liste est vide';

  @override
  String get shopEstPrice => 'Prix estimé';

  @override
  String get shopKindNeed => 'Besoin';

  @override
  String get shopKindWant => 'Envie';

  @override
  String get shopMarkBought => 'Marquer comme acheté';

  @override
  String get shopName => 'Quoi acheter ?';

  @override
  String get shopNotFound => 'Cet élément est introuvable.';

  @override
  String get shopNote => 'Note';

  @override
  String get shopPriceInvalid => 'Saisissez un montant valide (ex. 1299,90).';

  @override
  String get shopPriceUnknown => 'Prix inconnu';

  @override
  String get shopPriority => 'Priorité';

  @override
  String get shopPriority1 => 'Haute';

  @override
  String get shopPriority2 => 'Moyenne';

  @override
  String get shopPriority3 => 'Basse';

  @override
  String shopToBuy(Object count) {
    return 'À acheter ($count)';
  }

  @override
  String get shopToCloset => 'Ajouter au placard';

  @override
  String get shopTransferred => 'Ajouté au placard';

  @override
  String get sizesAddBrand => 'Ajouter une taille';

  @override
  String get sizesBrand => 'Marque';

  @override
  String get sizesCategory => 'Catégorie';

  @override
  String get sizesFit => 'Comment ça taillait ?';

  @override
  String get sizesFitGood => 'Bien ajusté';

  @override
  String get sizesFitLarge => 'Trop grand';

  @override
  String get sizesFitSmall => 'Trop petit';

  @override
  String get sizesHistory => 'Historique des tailles par marque / catégorie';

  @override
  String get sizesHistoryEmpty => 'Aucune entrée pour l’instant.';

  @override
  String get sizesIntro =>
      'Enregistre ton historique de tailles et, si tu veux, tes mensurations. Les données restent sur cet appareil.';

  @override
  String get sizesInvalid => 'Saisis une valeur valide.';

  @override
  String get sizesMChest => 'Tour de poitrine';

  @override
  String get sizesMFoot => 'Longueur du pied';

  @override
  String get sizesMHeight => 'Taille (hauteur)';

  @override
  String get sizesMHips => 'Tour de hanches';

  @override
  String get sizesMInseam => 'Entrejambe';

  @override
  String get sizesMShoulder => 'Largeur d’épaules';

  @override
  String get sizesMWaist => 'Tour de taille';

  @override
  String get sizesMeasurements => 'Mensurations';

  @override
  String get sizesMeasurementsOptional =>
      'Entièrement facultatives ; tu peux les supprimer à tout moment.';

  @override
  String get sizesNoGuarantee =>
      'Ce guide montre uniquement ton historique ; il ne garantit pas la taille d’un article acheté. Les marques taillent différemment.';

  @override
  String get sizesNotSet => 'Non renseignée';

  @override
  String get sizesSize => 'Taille';

  @override
  String get sizesSizeHint => 'ex. M, 38, 42';

  @override
  String get sizesSystem => 'Système de tailles';

  @override
  String get sizesUsual => 'Ta taille habituelle';

  @override
  String get sizesUsualNone =>
      'Ajoute des tailles avec une catégorie marquées « bien ajusté » pour voir un résumé ici.';

  @override
  String get slotAccessory => 'Accessoire';

  @override
  String get slotBottom => 'Bas';

  @override
  String get slotOnePiece => 'Une pièce';

  @override
  String get slotOuter => 'Couche extérieure';

  @override
  String get slotShoes => 'Chaussures';

  @override
  String get slotTop => 'Haut';

  @override
  String get stateErrorMessage =>
      'L\'action n\'a pas pu être effectuée. Veuillez réessayer.';

  @override
  String get stateErrorTitle => 'Un problème est survenu';

  @override
  String get stateNotFoundMessage => 'La page recherchée n\'existe pas.';

  @override
  String get stateNotFoundTitle => 'Page introuvable';

  @override
  String get stateOfflineMessage =>
      'Votre placard et vos tenues fonctionnent hors ligne. Les actions de compte nécessitent une connexion.';

  @override
  String get stateOfflineTitle => 'Pas de connexion Internet';

  @override
  String get statePermissionAllow => 'Autoriser';

  @override
  String get statePermissionTitle => 'Autorisation requise';

  @override
  String get stateUnavailableMessage =>
      'Cette section rencontre un problème technique. Vos données sont en sécurité ; réessayez plus tard.';

  @override
  String get stateUnavailableTitle => 'Temporairement indisponible';

  @override
  String get stats2ByCategory => 'Ports par type';

  @override
  String get stats2ByColor => 'Ports par famille de couleur';

  @override
  String get stats2CostPerWear => 'Coût par port';

  @override
  String stats2CpwAvg(Object value) {
    return 'Moyenne : $value';
  }

  @override
  String get stats2CpwNone =>
      'Il faut des vêtements avec un prix, portés au moins une fois.';

  @override
  String stats2CpwNote(Object priced, Object total) {
    return 'Le prix est connu pour $priced pièces sur $total ; seules celles-ci comptent.';
  }

  @override
  String get stats2DataNote =>
      'Tous les chiffres proviennent uniquement de tes vrais enregistrements sur cet appareil ; aucune estimation ni donnée fictive.';

  @override
  String get stats2Monthly => 'Ports mensuels (12 derniers mois)';

  @override
  String get stats2MostUsed => 'Les plus portés';

  @override
  String get stats2NoWears =>
      'Aucun port enregistré pour l’instant. Ils apparaîtront ici quand tu confirmeras une tenue portée dans le calendrier.';

  @override
  String get stats2Yearly => 'Ports annuels';

  @override
  String get statsAvgCpw => 'Moyenne';

  @override
  String get statsByCategory => 'Par catégorie';

  @override
  String get statsByStatus => 'État';

  @override
  String get statsCost => 'Coût d\'achat connu';

  @override
  String get statsCostPerWear => 'Coût par port';

  @override
  String get statsCpwNote =>
      'Seuls les vêtements au prix connu et portés au moins une fois sont inclus.';

  @override
  String get statsEmptyBody =>
      'En ajoutant des vêtements et en confirmant vos tenues, de vraies statistiques apparaîtront ici.';

  @override
  String get statsEmptyTitle => 'Pas encore de données';

  @override
  String get statsKnownCost => 'Total';

  @override
  String get statsLeastWorn => 'Les moins portés';

  @override
  String get statsMostWorn => 'Les plus portés';

  @override
  String get statsNeverWorn => 'Jamais porté';

  @override
  String statsPricedItems(Object count, Object total) {
    return 'Prix connu pour $count sur $total vêtements.';
  }

  @override
  String get statsStyle => 'Mon profil de style';

  @override
  String get statsStyleEmpty =>
      'Vous n\'avez pas encore ajouté de préférences.';

  @override
  String get statsTotal => 'Total des vêtements';

  @override
  String get statsTotalWears => 'Ports enregistrés';

  @override
  String get statsUsage => 'Utilisation';

  @override
  String statsWears(Object count) {
    return '$count fois';
  }

  @override
  String get statusClean => 'Propre';

  @override
  String get statusDirty => 'Sale';

  @override
  String get statusLaundry => 'Au lavage';

  @override
  String get statusRepair => 'En réparation';

  @override
  String get style2AvoidedColors => 'Couleurs que tu évites';

  @override
  String get style2AvoidedColorsHint =>
      'Les pièces de ces couleurs ne sont pas proposées en règles strictes et perdent des points en règles souples.';

  @override
  String get style2AvoidedMaterials => 'Matières que tu évites';

  @override
  String get style2City => 'Ta ville';

  @override
  String get style2CityHint =>
      'Utilisée comme ville par défaut pour la météo manuelle ; aucune autorisation de localisation n\'est demandée.';

  @override
  String get style2EditBasic => 'Modifier les styles et couleurs préférées';

  @override
  String get style2FavMaterials => 'Matières que tu aimes';

  @override
  String get style2Intro =>
      'Décide comment les suggestions sont créées. Tes réglages restent sur cet appareil et peuvent être réinitialisés à tout moment.';

  @override
  String get style2Learning => 'Apprentissage';

  @override
  String style2LearningCount(Object n) {
    return 'Avis enregistrés : $n';
  }

  @override
  String get style2LearningDesc =>
      'Seuls les avis que tu donnes explicitement sont utilisés ; désactivé, aucun avis n\'est enregistré.';

  @override
  String get style2LearningToggle => 'Apprendre de mes avis';

  @override
  String get style2LengthUnit => 'Longueur';

  @override
  String get style2MaterialCashmere => 'Cachemire';

  @override
  String get style2MaterialCotton => 'Coton';

  @override
  String get style2MaterialDenim => 'Denim';

  @override
  String get style2MaterialFleece => 'Polaire';

  @override
  String get style2MaterialKnit => 'Maille';

  @override
  String get style2MaterialLeather => 'Cuir';

  @override
  String get style2MaterialLinen => 'Lin';

  @override
  String get style2MaterialNylon => 'Nylon';

  @override
  String get style2MaterialPolyester => 'Polyester';

  @override
  String get style2MaterialSilk => 'Soie';

  @override
  String get style2MaterialSuede => 'Daim';

  @override
  String get style2MaterialSyntheticLeather => 'Simili cuir';

  @override
  String get style2MaterialViscose => 'Viscose';

  @override
  String get style2MaterialWool => 'Laine';

  @override
  String get style2MaterialsNote =>
      'La matière n\'est utilisée que si elle a été indiquée pour la pièce.';

  @override
  String get style2Reset => 'Réinitialiser l\'apprentissage';

  @override
  String get style2ResetConfirm => 'Réinitialiser';

  @override
  String get style2ResetDone => 'Apprentissage réinitialisé';

  @override
  String get style2ResetMessage =>
      'Tous tes avis sont supprimés. Tes préférences et tenues sont conservées.';

  @override
  String get style2SizeSystem => 'Système de tailles';

  @override
  String get style2Strictness => 'Souplesse des règles';

  @override
  String get style2StrictnessRelaxed => 'Souples';

  @override
  String get style2StrictnessRelaxedDesc =>
      'Ces règles baissent seulement le score ; tu verras plus de tenues, plus audacieuses.';

  @override
  String get style2StrictnessStrict => 'Strictes';

  @override
  String get style2StrictnessStrictDesc =>
      'L\'harmonie des couleurs, l\'occasion et ce que tu évites sont des règles fermes.';

  @override
  String get style2TempUnit => 'Température';

  @override
  String get style2UnitC => '°C';

  @override
  String get style2UnitCm => 'cm';

  @override
  String get style2UnitF => '°F';

  @override
  String get style2UnitIn => 'pouces';

  @override
  String get style2UnitKg => 'kg';

  @override
  String get style2UnitLb => 'lb';

  @override
  String get style2Units => 'Système de tailles et unités';

  @override
  String get style2WeightUnit => 'Poids';

  @override
  String get suggest2Disclaimer =>
      'Le score indique dans quelle mesure la tenue respecte les règles ; il ne juge jamais ta personne ni ton apparence. La décision finale t\'appartient toujours.';

  @override
  String get suggest2Dislike => 'Pas pour moi';

  @override
  String get suggest2FeedbackDisliked =>
      'Merci ; cette tenue ne sera plus proposée.';

  @override
  String get suggest2FeedbackLearningOff =>
      'L\'apprentissage est désactivé ; l\'avis n\'a pas été enregistré. Tu peux l\'activer dans ton profil de style.';

  @override
  String get suggest2FeedbackLiked =>
      'Merci ; les suggestions similaires seront mieux classées.';

  @override
  String get suggest2Intro =>
      'Les suggestions sont créées sur cet appareil à partir des vêtements propres de ta garde-robe et notées selon des règles claires : météo, occasion, humeur et préférences. Tu peux verrouiller des pièces et en remplacer une seule.';

  @override
  String get suggest2Like => 'J\'aime';

  @override
  String get suggest2Lock => 'Verrouiller cette pièce';

  @override
  String get suggest2LockPick => 'Choisis une pièce à porter';

  @override
  String get suggest2Locked => 'Pièces verrouillées';

  @override
  String suggest2MissingFiltered(Object slot) {
    return 'Aucune pièce ne reste après tes préférences et règles : $slot. Tu peux assouplir les règles dans ton profil de style.';
  }

  @override
  String get suggest2MissingLockBodyConflict =>
      'Une pièce unique ne peut pas être verrouillée avec un haut ou un bas.';

  @override
  String suggest2MissingLockConflict(Object slot) {
    return 'Impossible de verrouiller deux pièces au même emplacement : $slot.';
  }

  @override
  String get suggest2MissingNoMore =>
      'Il n\'y a plus d\'autres tenues valides à afficher.';

  @override
  String get suggest2More => 'Afficher d\'autres suggestions';

  @override
  String suggest2OneFiveCount(Object n) {
    return '$n tenues différentes';
  }

  @override
  String get suggest2OneFiveFewer =>
      'Voici le nombre de tenues valides possibles avec tes pièces propres et assorties.';

  @override
  String get suggest2OneFiveIntro =>
      'Choisis une pièce : jusqu\'à cinq tenues différentes sont créées autour d\'elle. S\'il n\'y en a pas assez de valides, moins sont affichées.';

  @override
  String get suggest2OneFivePick => 'Choisir une pièce';

  @override
  String get suggest2ReasonColor => 'Couleurs';

  @override
  String get suggest2ReasonComfort => 'Pas confortable';

  @override
  String get suggest2ReasonOccasion => 'Ne convient pas à l\'occasion';

  @override
  String get suggest2ReasonOther => 'Autre';

  @override
  String get suggest2ReasonStyle => 'Pas mon style';

  @override
  String get suggest2ReasonTitle => 'Pourquoi pas ?';

  @override
  String get suggest2ReasonWeather => 'Ne convient pas à la météo';

  @override
  String get suggest2RefreshIntro =>
      'Garde la base d\'une tenue passée et vois des alternatives pour les chaussures, l\'extérieur et les accessoires.';

  @override
  String get suggest2RefreshNone =>
      'Aucune alternative propre et assortie pour cet emplacement.';

  @override
  String get suggest2RefreshSaveVariant => 'Enregistrer la variante';

  @override
  String get suggest2ReplaceIntro =>
      'Remplace une seule pièce d\'une tenue enregistrée ; les autres restent et les alternatives sont réévaluées.';

  @override
  String get suggest2ReplaceNone =>
      'Aucune autre option propre ne va avec les autres pièces.';

  @override
  String get suggest2ReplacePiece => 'Remplacer cette pièce';

  @override
  String get suggest2ReplaceRemoved =>
      'Cette tenue contient une pièce qui n\'est plus dans ta garde-robe ; modifie d\'abord la tenue.';

  @override
  String get suggest2ReplaceResult => 'Nouvelle tenue';

  @override
  String get suggest2ReplaceSaveNew => 'Enregistrer comme nouvelle tenue';

  @override
  String suggest2ReplaceTitle(Object slot) {
    return 'Alternatives : $slot';
  }

  @override
  String get suggest2ReplaceUpdate => 'Mettre à jour cette tenue';

  @override
  String get suggest2ReplaceUpdateMsg =>
      'Les pièces de la tenue vont changer. Les plans passés du calendrier gardent leur vue enregistrée.';

  @override
  String get suggest2ReplaceWhich => 'Quelle pièce veux-tu remplacer ?';

  @override
  String get suggest2Restart => 'Recommencer';

  @override
  String get suggest2ScoreAvoidedColor =>
      'Contient une couleur que tu évites (règle souple).';

  @override
  String get suggest2ScoreAvoidedColorLocked =>
      'La pièce verrouillée est d\'une couleur que tu évites.';

  @override
  String get suggest2ScoreAvoidedMaterial =>
      'Contient une matière que tu évites (règle souple).';

  @override
  String suggest2ScoreDressCode(Object code, Object event) {
    return '$event · code vestimentaire : $code.';
  }

  @override
  String get suggest2ScoreFavColor => 'Contient tes couleurs préférées.';

  @override
  String get suggest2ScoreFavMaterial => 'Des matières que tu aimes.';

  @override
  String get suggest2ScoreFavorites => 'Contient tes pièces préférées.';

  @override
  String suggest2ScoreLabel(Object score) {
    return 'Score $score';
  }

  @override
  String get suggest2ScoreLearned => 'Ajusté selon tes avis précédents.';

  @override
  String get suggest2ScoreLikedBefore => 'Tu as déjà aimé cette tenue.';

  @override
  String suggest2ScoreMood(Object mood) {
    return 'Correspond à l\'humeur choisie : $mood.';
  }

  @override
  String get suggest2ScoreNote =>
      'Le score est uniquement la somme des éléments ci-dessus ; rien n\'est aléatoire.';

  @override
  String suggest2ScoreOccasionMismatch(Object occasion) {
    return 'Certaines pièces ne sont pas indiquées pour $occasion.';
  }

  @override
  String get suggest2ScoreRecentRepeat =>
      'Cet ensemble a été proposé ou enregistré récemment.';

  @override
  String suggest2ScoreRotation(Object n) {
    return 'Les pièces ont été portées $n fois au total ; les moins portées passent en premier.';
  }

  @override
  String get suggest2ScoreStyle => 'Correspond aux styles de ton profil.';

  @override
  String get suggest2ScoreWeatherHeavy =>
      'Des pièces épaisses par temps chaud.';

  @override
  String get suggest2ScoreWeatherLight => 'Des pièces légères pour la chaleur.';

  @override
  String get suggest2ScoreWeatherNoOuter =>
      'Pas de vêtement d\'extérieur par temps frais ou froid.';

  @override
  String get suggest2ScoreWeatherOuter =>
      'Avec un vêtement d\'extérieur pour le temps frais ou froid.';

  @override
  String get suggest2ScoreWeatherWarm => 'Des pièces chaudes pour le froid.';

  @override
  String get suggest2ScoreWeatherWetBad =>
      'Chaussures peu adaptées à la pluie.';

  @override
  String get suggest2ScoreWeatherWetGood => 'Des pièces adaptées à la pluie.';

  @override
  String get suggest2ScoreWeatherWindy =>
      'Des pièces qui peuvent s\'envoler avec le vent.';

  @override
  String get suggest2Unlock => 'Déverrouiller';

  @override
  String suggest2ValidCount(Object n) {
    return '$n tenues valides';
  }

  @override
  String get suggest2WarnNoOuter =>
      'Il fait froid, mais aucun vêtement d\'extérieur propre ne convient.';

  @override
  String get suggest2WhyScore => 'Pourquoi ce score ?';

  @override
  String get suggestAdvancedModes => 'Modes avancés';

  @override
  String get suggestAnchorClear => 'Retirer la pièce fixe';

  @override
  String get suggestAnchorPick => 'Choisir une pièce fixe';

  @override
  String suggestAnchorWith(Object name) {
    return 'Fixe : $name';
  }

  @override
  String suggestCandidate(Object n) {
    return 'Suggestion $n';
  }

  @override
  String suggestDefaultName(Object date) {
    return 'Suggestion · $date';
  }

  @override
  String get suggestDisclaimer =>
      'Les suggestions ne sont pas des conseils définitifs ; le choix final vous appartient.';

  @override
  String get suggestEmptyMessage =>
      'Ajoutez au moins un haut, un bas (ou une pièce unique) et des chaussures.';

  @override
  String get suggestEmptyTitle => 'Votre placard est vide';

  @override
  String get suggestInsufficientTitle =>
      'Impossible de composer une tenue valide pour le moment';

  @override
  String get suggestIntro =>
      'Les suggestions sont créées uniquement sur cet appareil, à partir des pièces propres et de règles transparentes. L\'enregistrement nécessite votre accord.';

  @override
  String get suggestOccasion => 'Occasion';

  @override
  String get suggestOccasionAny => 'Peu importe';

  @override
  String get suggestPlan => 'Planifier à cette date';

  @override
  String get suggestResults => 'Suggestions';

  @override
  String get suggestSave => 'Enregistrer comme tenue';

  @override
  String get suggestSeason => 'Saison';

  @override
  String get suggestView => 'Voir';

  @override
  String get suggestWhy => 'Pourquoi cette tenue ?';

  @override
  String get supportFaq => 'Questions fréquentes';

  @override
  String get supportFaqA1 =>
      'Dans cette version, placard et photos restent sur l\'appareil. Avec un compte, seules vos données d\'identité sont sur le serveur.';

  @override
  String get supportFaqA2 =>
      'La synchronisation cloud arrivera dans une prochaine mise à jour. En attendant, exportez vos données depuis Confidentialité.';

  @override
  String get supportFaqA3 =>
      'Sur l\'appareil, avec des règles claires : saison, harmonie des couleurs, catégorie et propreté. Aucun score aléatoire.';

  @override
  String get supportFaqA4 => 'Non. L\'app est gratuite et sans publicité.';

  @override
  String get supportFaqQ1 => 'Où sont stockées mes données ?';

  @override
  String get supportFaqQ2 =>
      'Mon placard suivra-t-il si je change de téléphone ?';

  @override
  String get supportFaqQ3 => 'Comment sont créées les suggestions ?';

  @override
  String get supportFaqQ4 => 'L\'app est-elle payante ?';

  @override
  String get supportIntro =>
      'Écrivez-nous pour vos questions, suggestions ou problèmes.';

  @override
  String get supportNoMailApp => 'Impossible d\'ouvrir une app e-mail.';

  @override
  String get supportNotConfigured =>
      'Aucune adresse e-mail d\'assistance n\'est encore définie pour cette version. Tu peux utiliser le contact du développeur sur la page de l\'app dans le store.';

  @override
  String supportVersion(Object v) {
    return 'Version : $v';
  }

  @override
  String get swAffiliateDisclosure =>
      'Cette publication contient des liens produits ; le créateur peut toucher une commission.';

  @override
  String get swBrandPlaceholderBody =>
      'Les profils de marques vérifiés apparaîtront ici.';

  @override
  String get swBrandPlaceholderTitle => 'Espace marque';

  @override
  String get swBrandUnknown => 'Marque non précisée';

  @override
  String get swComment => 'Commenter';

  @override
  String get swFieldBrand => 'Marque';

  @override
  String get swFieldPhoto => 'Photo';

  @override
  String get swFieldPrice => 'Prix';

  @override
  String get swFieldSize => 'Taille';

  @override
  String get swFollow => 'Suivre';

  @override
  String get swItems => 'Pièces';

  @override
  String get swLike => 'J\'aime';

  @override
  String get swPriceUnknown => 'Prix non communiqué';

  @override
  String get swPublishButton => 'Publier';

  @override
  String get swPublishCopyNotice =>
      'Les publications publiques peuvent être copiées. Votre placard, vos tailles et votre famille restent privés par défaut ; seule une copie des champs choisis est partagée.';

  @override
  String get swPublishFields => 'Informations à partager';

  @override
  String get swPublishTitle => 'Partagez votre tenue';

  @override
  String get swRecreateCta => 'Créer avec mon placard';

  @override
  String get swReport => 'Signaler';

  @override
  String get swSave => 'Enregistrer';

  @override
  String get swShare => 'Partager';

  @override
  String get swSizeUnknown => 'Taille non précisée';

  @override
  String get swTabExplore => 'Explorer';

  @override
  String get swTotalPrice => 'Prix total';

  @override
  String syncBytes(Object size) {
    return 'Données envoyées depuis cet appareil : $size';
  }

  @override
  String get syncConflictApply => 'Appliquer les choix';

  @override
  String syncConflictCloud(Object v) {
    return 'Cloud : $v';
  }

  @override
  String get syncConflictDeleted =>
      'Suppression (supprimé sur un appareil, modifié sur un autre)';

  @override
  String syncConflictDevice(Object v) {
    return 'Cet appareil : $v';
  }

  @override
  String syncConflictItem(Object name) {
    return 'Conflit : $name';
  }

  @override
  String get syncConflictsTitle => 'Conflits en attente de ta décision';

  @override
  String get syncConsentBody =>
      'Si tu l’actives, tes données de vêtements, tenues, calendrier, listes et préférences sont sauvegardées sur ton compte et synchronisées avec tes autres appareils. Elles ne sont pas envoyées à l’IA ni aux statistiques. Tu peux désactiver quand tu veux.';

  @override
  String get syncConsentTitle => 'Sauvegarde cloud';

  @override
  String get syncConsentToggle => 'Sauvegarder et synchroniser sur mon compte';

  @override
  String get syncErrorWifiRequired =>
      '« Wi-Fi uniquement » est activé et il n’y a pas de Wi-Fi pour le moment.';

  @override
  String get syncGateNoConsent =>
      'Active d’abord le consentement à la sauvegarde cloud pour synchroniser.';

  @override
  String syncLast(Object time) {
    return 'Dernière synchronisation : $time';
  }

  @override
  String get syncNever => 'Pas encore synchronisé.';

  @override
  String get syncNoteFairUse =>
      'La sauvegarde de base est gratuite. Si la limite d’usage raisonnable est dépassée, tes données locales ne sont pas supprimées ; seuls les nouveaux envois s’arrêtent.';

  @override
  String get syncNoteOffKeepsLocal =>
      'Si tu désactives la sauvegarde, aucune nouvelle synchronisation ne démarre ; les données de cet appareil restent intactes.';

  @override
  String get syncNotePhotos =>
      'Dans cette version, les photos des vêtements restent sur cet appareil ; seules les informations des articles sont sauvegardées.';

  @override
  String get syncNow => 'Synchroniser maintenant';

  @override
  String syncQueue(Object failed, Object pending) {
    return 'En attente : $pending · Échecs : $failed';
  }

  @override
  String syncReport(
    Object conflicts,
    Object merged,
    Object pulled,
    Object pushed,
  ) {
    return 'Dernier passage : $pushed envoyés, $pulled reçus, $merged fusionnés, $conflicts conflits';
  }

  @override
  String get syncWifiOnly => 'Synchroniser uniquement en Wi-Fi';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabOutfits => 'Tenues';

  @override
  String get tabProfile => 'Profil';

  @override
  String get tabStyleWorld => 'Univers Style';

  @override
  String get tabWardrobe => 'Mon placard';

  @override
  String get travelAddItem => 'Ajouter un article';

  @override
  String travelChecklist(Object packed, Object total) {
    return 'Liste de bagages ($packed/$total)';
  }

  @override
  String get travelCreatePlan => 'Enregistrer et créer le plan';

  @override
  String travelDays(Object count) {
    return '$count jours';
  }

  @override
  String get travelDecrease => 'Diminuer';

  @override
  String get travelDestination => 'Ville de destination';

  @override
  String get travelEdit => 'Modifier le voyage';

  @override
  String get travelEmptyBody =>
      'Ajoute un voyage : nous préparerons des tenues jour par jour et une liste de bagages avec les pièces propres de ta garde-robe.';

  @override
  String get travelEmptyTitle => 'Aucun voyage pour le moment';

  @override
  String get travelEvents => 'Activités';

  @override
  String get travelFewPieces => 'Variété avec moins de pièces';

  @override
  String get travelFewPiecesHelp =>
      'Activé, les mêmes pièces sont réutilisées d’un jour à l’autre ; désactivé, le plus de pièces différentes possible sont choisies.';

  @override
  String get travelGarmentRemoved => 'Pièce supprimée';

  @override
  String get travelIncrease => 'Augmenter';

  @override
  String get travelItemName => 'Nom';

  @override
  String get travelKind => 'Type de voyage';

  @override
  String get travelKindBeach => 'Plage';

  @override
  String get travelKindBusiness => 'Affaires';

  @override
  String get travelKindCamping => 'Camping';

  @override
  String get travelKindCity => 'Ville';

  @override
  String get travelKindSki => 'Ski';

  @override
  String get travelLaundry => 'Possibilité de faire une lessive';

  @override
  String travelLaundryHelp(Object days) {
    return 'Les tenues se répètent au plus tous les $days jours.';
  }

  @override
  String get travelLimitInvalid => 'Saisis un poids valide.';

  @override
  String get travelLuggageLimit => 'Limite de bagage (kg)';

  @override
  String get travelLuggageLimitNote =>
      'Saisis toi-même la limite : les règles des compagnies aériennes ne sont pas incluses dans l\'appli et ne sont jamais devinées.';

  @override
  String get travelMaxTemp => 'Maximum °C';

  @override
  String get travelMinTemp => 'Minimum °C';

  @override
  String travelMissingAdded(Object count) {
    return '$count articles ajoutés à la liste de courses.';
  }

  @override
  String get travelMissingTitle =>
      'Pièces manquantes : aucune pièce propre adaptée dans ta garde-robe';

  @override
  String get travelMissingToShopping => 'Ajouter à la liste de courses';

  @override
  String get travelName => 'Nom du voyage';

  @override
  String get travelNew => 'Nouveau voyage';

  @override
  String get travelNoWeather =>
      'Aucune condition météo saisie : le plan se base sur les dates et le type de voyage.';

  @override
  String get travelNotFound => 'Ce voyage est introuvable ou a été supprimé.';

  @override
  String get travelPacked => 'Dans la valise';

  @override
  String get travelPast => 'Voyages passés';

  @override
  String get travelPlan => 'Tenues jour par jour';

  @override
  String get travelPlanNone =>
      'Impossible de créer un plan. Vérifie les pièces manquantes ou assure-toi que tes vêtements sont propres.';

  @override
  String get travelQuantity => 'Quantité';

  @override
  String get travelRain => 'Pluie prévue';

  @override
  String get travelRegenerate => 'Recréer le plan';

  @override
  String get travelRegenerated =>
      'Le plan a été recréé à partir de ta garde-robe actuelle.';

  @override
  String get travelReturn => 'Retour : marquer ce que j’ai porté';

  @override
  String travelReturnConfirm(Object count) {
    return 'Terminer le retour ($count sales)';
  }

  @override
  String travelReturnDone(Object count) {
    return '$count pièces marquées comme sales.';
  }

  @override
  String get travelReturnIntro =>
      'Sélectionne les pièces que tu as portées pendant le voyage. Seules celles-ci sont marquées comme sales ; les autres restent inchangées.';

  @override
  String get travelReturnNothing =>
      'Il n’y a aucune pièce de ta garde-robe dans les bagages.';

  @override
  String get travelReturned => 'Rentré';

  @override
  String travelReturnedNote(Object count) {
    return 'Tu es rentré de ce voyage ; $count pièces ont été marquées comme portées.';
  }

  @override
  String get travelSetWeight => 'Saisir le poids';

  @override
  String get travelShare => 'Partager';

  @override
  String get travelShareChecklist => 'Liste de bagages :';

  @override
  String get travelShareCopy => 'Copier';

  @override
  String get travelShareNote =>
      'Seul le texte ci-dessous est partagé, aucune photo.';

  @override
  String get travelSharePreview => 'Aperçu du partage';

  @override
  String get travelTempInvalid => 'Saisis un nombre entier entre -50 et 60.';

  @override
  String get travelUpcoming => 'Prévus';

  @override
  String get travelWeather => 'Conditions météo';

  @override
  String get travelWeatherManual =>
      'Aucun service météo n\'est connecté. Tu peux saisir les conditions prévues ; si tu laisses vide, les dates et le type de voyage sont utilisés.';

  @override
  String travelWeatherSummary(Object max, Object min, Object season) {
    return 'Conditions saisies : $min…$max °C. Saison du plan : $season.';
  }

  @override
  String get travelWeight => 'Poids des bagages';

  @override
  String get travelWeightBlankUnknown => 'Laisse vide si tu ne sais pas.';

  @override
  String get travelWeightG => 'Poids (g)';

  @override
  String travelWeightKnown(Object kg) {
    return 'Poids saisis : $kg kg';
  }

  @override
  String travelWeightMissing(Object count, Object total) {
    return '$count articles sur $total n’ont pas de poids : le total réel peut être plus élevé.';
  }

  @override
  String get travelWeightNote =>
      'Le poids est calculé uniquement à partir des valeurs que tu saisis ; tu peux ajouter la valise elle-même comme article séparé.';

  @override
  String travelWeightOver(Object limit) {
    return 'Les poids saisis dépassent ta limite de $limit kg.';
  }

  @override
  String travelWeightUncertain(Object limit) {
    return 'Les poids saisis sont sous ta limite de $limit kg, mais le résultat est incertain car certains poids manquent.';
  }

  @override
  String get travelWeightUnknown => 'poids non saisi';

  @override
  String travelWeightWithin(Object limit) {
    return 'Tous les poids sont saisis : le total respecte ta limite de $limit kg.';
  }

  @override
  String get travelWind => 'Vent prévu';

  @override
  String get tryonCancel => 'Annuler';

  @override
  String get tryonConsentDelete =>
      'Tu peux supprimer la photo et le résultat à tout moment.';

  @override
  String get tryonConsentTitle =>
      'Autoriser l\'envoi de photo pour l\'essayage virtuel';

  @override
  String get tryonConsentTraining =>
      'Ta photo ne sert ni à entraîner des modèles ni à l\'analyse.';

  @override
  String get tryonConsentUpload =>
      'La photo choisie est envoyée uniquement dans l\'espace sécurisé de ton compte puis au fournisseur d\'essayage.';

  @override
  String get tryonCost =>
      'Chaque essayage utilise 1 crédit. Si la tâche échoue, expire ou est annulée, le crédit est rendu.';

  @override
  String get tryonDelete => 'Supprimer le résultat';

  @override
  String get tryonErrChild =>
      'L\'essayage virtuel est désactivé pour les profils enfant.';

  @override
  String get tryonErrConsent => 'Active d\'abord l\'autorisation d\'essayage.';

  @override
  String get tryonErrGarment =>
      'Ce vêtement est absent de ta sauvegarde cloud. Active d\'abord la sauvegarde et synchronise.';

  @override
  String get tryonErrGeneric =>
      'L\'essayage n\'a pas pu démarrer. Aucun crédit utilisé.';

  @override
  String get tryonErrNetwork => 'Pas de connexion. Aucun crédit utilisé.';

  @override
  String get tryonErrNotConfigured =>
      'Aucun fournisseur d\'essayage n\'est configuré dans cette version. Aucune tâche créée, aucun crédit utilisé et la photo envoyée a été supprimée.';

  @override
  String get tryonErrQuota => 'Tes crédits d\'essayage sont épuisés.';

  @override
  String get tryonErrSignIn => 'Connecte-toi pour l\'essayage virtuel.';

  @override
  String get tryonErrUpload =>
      'La photo n\'a pas pu être envoyée. Aucun crédit utilisé.';

  @override
  String get tryonFailedNote => 'La tâche a échoué ; ton crédit est rendu.';

  @override
  String get tryonGarmentCloudNote =>
      'Le serveur n\'accepte que tes propres vêtements sauvegardés dans le cloud.';

  @override
  String get tryonGarmentPick => 'Choisir un vêtement';

  @override
  String get tryonGarmentTitle => 'Vêtement à essayer';

  @override
  String get tryonPhotoChange => 'Changer de photo';

  @override
  String get tryonPhotoOwnConfirm =>
      'Cette photo me représente ; je n\'utilise pas la photo de quelqu\'un d\'autre sans autorisation.';

  @override
  String get tryonPhotoPick => 'Choisir ta propre photo';

  @override
  String get tryonPhotoTitle => 'Ta photo';

  @override
  String get tryonRefunded => 'Ton crédit a été rendu.';

  @override
  String tryonRetentionDays(Object n) {
    return 'La photo et le résultat sont supprimés automatiquement après $n jours.';
  }

  @override
  String get tryonSignIn => 'L\'essayage virtuel nécessite un compte.';

  @override
  String get tryonStart => 'Lancer l\'essayage';

  @override
  String get tryonStatusCancelled => 'Annulé';

  @override
  String get tryonStatusDone => 'Prêt';

  @override
  String get tryonStatusFailed => 'Échec';

  @override
  String get tryonStatusQueued => 'En file d\'attente';

  @override
  String get tryonStatusRunning => 'En cours';

  @override
  String get tryonStatusUnknown => 'Statut inconnu';

  @override
  String get tryonWarnChild =>
      'Les photos du corps et l\'essayage virtuel sont désactivés pour les profils enfant.';

  @override
  String get tryonWarnNoScore =>
      'Aucun score de corps, d\'apparence ou d\'attrait n\'est produit.';

  @override
  String get tryonWarnOwnPhoto =>
      'Utilise uniquement ta propre photo ; n\'envoie pas celle de quelqu\'un d\'autre sans autorisation.';

  @override
  String get tryonWarnRetention =>
      'La photo envoyée et le résultat sont conservés un temps limité puis supprimés automatiquement ; tu peux les supprimer avant.';

  @override
  String get tryonWarnSimulation =>
      'Le résultat est une simulation visuelle, pas une garantie de taille ou de coupe.';

  @override
  String get wardrobeAddBatchHint => 'Ajouter plusieurs photos à la fois';

  @override
  String get wardrobeAddCamera => 'Prendre une photo';

  @override
  String get wardrobeAddChooseSource => 'Comment souhaitez-vous l\'ajouter ?';

  @override
  String get wardrobeAddGallery => 'Choisir dans la galerie';

  @override
  String get wardrobeAddNoPhoto => 'Enregistrer sans photo';

  @override
  String get wardrobeAddNoPhotoHint =>
      'Vous pourrez ajouter une photo plus tard';

  @override
  String get wardrobeAddNoPhotoSelected =>
      'Entrée sans photo : une icône de catégorie sera affichée.';

  @override
  String get wardrobeAddPrivacyNote =>
      'Les photos sont traitées et stockées sur votre appareil ; la localisation est supprimée et rien n\'est envoyé.';

  @override
  String get wardrobeArchive => 'Archiver';

  @override
  String get wardrobeArchived => 'Archivé';

  @override
  String get wardrobeArchivedNote =>
      'Cette pièce est archivée ; elle n\'apparaît ni dans la liste ni dans les suggestions.';

  @override
  String get wardrobeBatchCancelAll => 'Annuler toutes les restantes';

  @override
  String get wardrobeBatchCancelAllMessage =>
      'Toutes les photos non enregistrées seront retirées de la file. Les pièces enregistrées restent.';

  @override
  String get wardrobeBatchClearFinished => 'Retirer les terminées de la liste';

  @override
  String get wardrobeBatchEmpty => 'Aucune photo dans la file';

  @override
  String get wardrobeBatchIntro =>
      'Choisissez plusieurs photos. Chacune devient une pièce ; vous pouvez vérifier, modifier ou ignorer chacune avant d\'enregistrer.';

  @override
  String wardrobeBatchNeedsCategory(Object count) {
    return '$count pièces nécessitent une catégorie.';
  }

  @override
  String get wardrobeBatchNoCategory => 'Aucune catégorie choisie';

  @override
  String get wardrobeBatchPick => 'Choisir des photos';

  @override
  String wardrobeBatchProgress(Object done, Object total) {
    return '$done / $total photos traitées';
  }

  @override
  String wardrobeBatchSaveReady(Object count) {
    return 'Enregistrer les prêtes ($count)';
  }

  @override
  String wardrobeBatchSaved(Object count, Object failed) {
    return '$count pièces enregistrées, $failed en échec.';
  }

  @override
  String get wardrobeBatchStatusDuplicate =>
      'Déjà dans votre placard ; ignorée';

  @override
  String get wardrobeBatchStatusFailed => 'Échec du traitement';

  @override
  String get wardrobeBatchStatusNeedsCategory => 'Choisir une catégorie';

  @override
  String get wardrobeBatchStatusPending => 'Traitement…';

  @override
  String get wardrobeBatchStatusReady => 'Prête à enregistrer';

  @override
  String get wardrobeBatchStatusSaved => 'Enregistrée';

  @override
  String get wardrobeBatchStatusSkipped => 'Ignorée';

  @override
  String get wardrobeBgFailed =>
      'Impossible de supprimer l\'arrière-plan ; la photo originale est conservée.';

  @override
  String get wardrobeBgHint =>
      'Effectué sur votre appareil ; désactivez pour revenir en arrière.';

  @override
  String get wardrobeBgRemove => 'Supprimer l\'arrière-plan';

  @override
  String get wardrobeBgUnavailable => 'Non disponible sur cet appareil.';

  @override
  String get wardrobeBgWorking => 'Suppression de l\'arrière-plan';

  @override
  String get wardrobeCareAllClean => 'Tout est propre';

  @override
  String get wardrobeCareAllToLaundry => 'Tout mettre au lavage';

  @override
  String wardrobeCareBulkDone(Object count) {
    return '$count pièces mises à jour.';
  }

  @override
  String get wardrobeCareGroupEmpty => 'Aucune pièce dans ce groupe.';

  @override
  String get wardrobeCareIntro =>
      'Suivez ici les pièces sales, au lavage ou en réparation. Seules les pièces propres sont suggérées.';

  @override
  String get wardrobeCareNoEvents =>
      'Aucune activité d\'entretien pour l\'instant.';

  @override
  String get wardrobeCareRecent => 'Activité d\'entretien récente';

  @override
  String get wardrobeCategoryAll => 'Tout';

  @override
  String get wardrobeCategoryName => 'Nom de la catégorie';

  @override
  String get wardrobeCategoryNew => 'Nouvelle catégorie';

  @override
  String get wardrobeCategorySlot => 'Place dans la tenue';

  @override
  String get wardrobeCategoryUnknown => 'Sans catégorie';

  @override
  String wardrobeCount(Object count) {
    return '$count pièces';
  }

  @override
  String get wardrobeDefaultName => 'Mon placard principal';

  @override
  String get wardrobeDeleteMessage =>
      'La pièce et sa photo seront supprimées de cet appareil.';

  @override
  String wardrobeDeleteMessageUsed(Object count) {
    return 'Cette pièce est utilisée dans $count tenues. L\'historique est conservé ; elle y apparaîtra comme « supprimée ».';
  }

  @override
  String get wardrobeDeleteTitle => 'Supprimer cette pièce ?';

  @override
  String get wardrobeDeletedItem => 'Pièce supprimée';

  @override
  String get wardrobeDetailChangeStatus => 'Changer l\'état';

  @override
  String get wardrobeDetailCreateOutfit => 'Créer une tenue avec cette pièce';

  @override
  String get wardrobeDetailInfo => 'Informations';

  @override
  String get wardrobeDetailNeverWorn => 'Pas encore enregistrée comme portée.';

  @override
  String get wardrobeDetailSuggest => 'Suggérer des tenues avec cette pièce';

  @override
  String get wardrobeDetailWearCount => 'Nombre de ports';

  @override
  String get wardrobeDetailWearHistory => 'Historique des ports';

  @override
  String get wardrobeEmptyMessage =>
      'Votre placard est vide. Vos vêtements sont stockés uniquement sur cet appareil.';

  @override
  String get wardrobeEmptyStep1 =>
      'Photographiez un vêtement ou choisissez une photo dans la galerie.';

  @override
  String get wardrobeEmptyStep2 =>
      'Choisissez sa catégorie ; ajoutez couleur, saison, etc. si vous le souhaitez.';

  @override
  String get wardrobeEmptyStep3 =>
      'Après quelques pièces, créez des tenues ou obtenez des suggestions.';

  @override
  String get wardrobeEmptyTitle => 'Commencez votre placard';

  @override
  String get wardrobeFavoriteAdd => 'Ajouter aux favoris';

  @override
  String get wardrobeFavoriteRemove => 'Retirer des favoris';

  @override
  String get wardrobeFilterClearAll => 'Effacer les filtres';

  @override
  String get wardrobeFilterColorFamily => 'Famille de couleurs';

  @override
  String get wardrobeFilterFavoritesOnly => 'Favoris uniquement';

  @override
  String get wardrobeFilterIncludeArchived => 'Inclure les archives';

  @override
  String get wardrobeFilterSort => 'Trier par';

  @override
  String get wardrobeFormBrand => 'Marque';

  @override
  String get wardrobeFormCategory => 'Catégorie';

  @override
  String get wardrobeFormCategoryRequired => 'Veuillez choisir une catégorie.';

  @override
  String get wardrobeFormColors => 'Couleurs';

  @override
  String get wardrobeFormCurrency => 'Devise';

  @override
  String get wardrobeFormDetails => 'Détails';

  @override
  String get wardrobeFormLocation => 'Emplacement (où dans le placard ?)';

  @override
  String get wardrobeFormLocationHint => 'ex. Étagère du haut';

  @override
  String get wardrobeFormName => 'Nom';

  @override
  String get wardrobeFormNameHint => 'ex. Chemise en lin bleue';

  @override
  String get wardrobeFormNote => 'Note';

  @override
  String get wardrobeFormOccasions => 'Occasion';

  @override
  String get wardrobeFormPattern => 'Motif';

  @override
  String get wardrobeFormPrice => 'Prix d\'achat';

  @override
  String get wardrobeFormPriceInvalid =>
      'Saisissez un montant valide (ex. 249,90).';

  @override
  String get wardrobeFormPurchaseDate => 'Date d\'achat';

  @override
  String get wardrobeFormPurchaseDateNone => 'Non renseignée';

  @override
  String get wardrobeFormSeasons => 'Saison';

  @override
  String get wardrobeFormSeasonsHint =>
      'Sans sélection, la pièce est considérée toutes saisons.';

  @override
  String get wardrobeFormSize => 'Taille';

  @override
  String get wardrobeFormStatus => 'État';

  @override
  String get wardrobeFormSubcategory => 'Sous-catégorie';

  @override
  String get wardrobeFormType => 'Type';

  @override
  String get wardrobeMore => 'Plus d\'options';

  @override
  String get wardrobeNoMatchMessage =>
      'Essayez de modifier la recherche ou les filtres.';

  @override
  String get wardrobeNoMatchTitle => 'Aucune pièce correspondante';

  @override
  String get wardrobeNotFound => 'Pièce introuvable';

  @override
  String get wardrobeNotFoundMessage =>
      'Cette pièce a été supprimée ou n\'appartient pas à ce compte.';

  @override
  String get wardrobePhotoCameraFailed =>
      'Impossible d\'ouvrir l\'appareil photo. Vérifiez l\'autorisation dans les réglages.';

  @override
  String get wardrobePhotoCrop => 'Recadrer / pivoter';

  @override
  String get wardrobePhotoCropFailed => 'Impossible d\'ouvrir le recadrage.';

  @override
  String get wardrobePhotoPickFailed =>
      'Impossible de sélectionner la photo. Réessayez.';

  @override
  String get wardrobePhotoPreview => 'Aperçu de la photo';

  @override
  String get wardrobePhotoProcessFailed =>
      'Cette photo n\'a pas pu être traitée. Essayez-en une autre.';

  @override
  String get wardrobePhotoProcessing => 'Préparation de la photo';

  @override
  String get wardrobePhotoRequired =>
      'Choisissez une photo ou l\'enregistrement sans photo.';

  @override
  String get wardrobeSearchHint => 'Rechercher nom, marque ou note';

  @override
  String get wardrobeSelectorLabel => 'Sélecteur de placard';

  @override
  String get wardrobeSortLeastWorn => 'Les moins portées';

  @override
  String get wardrobeSortMostWorn => 'Les plus portées';

  @override
  String get wardrobeSortName => 'Par nom';

  @override
  String get wardrobeSortNewest => 'Plus récentes';

  @override
  String get wardrobeSortOldest => 'Plus anciennes';

  @override
  String wardrobeStatusChanged(Object status) {
    return 'État : $status';
  }

  @override
  String get wardrobeStatusInvalid =>
      'Ce changement d\'état n\'est pas autorisé.';

  @override
  String wardrobeStatusMoveTo(Object status) {
    return 'Marquer comme $status';
  }

  @override
  String get wardrobeSuggestCategory =>
      'Suggestion de catégorie (touchez pour confirmer) :';

  @override
  String get wardrobeSuggestColors => 'Couleurs détectées sur la photo :';

  @override
  String get wardrobeSuggestNone =>
      'Aucune catégorie n\'a pu être suggérée ; veuillez la choisir.';

  @override
  String get wardrobeTools => 'Outils du placard';

  @override
  String get wardrobeUnarchive => 'Désarchiver';

  @override
  String get weatherAltNote =>
      'Ta confirmation sera demandée avant de remplacer le plan actuel.';

  @override
  String get weatherAltTitle => 'Tenues alternatives';

  @override
  String get weatherCalendarIntro =>
      'Saisis les conditions des 7 prochains jours. Si une tenue prévue ne convient pas à la météo, une alternative est proposée ; ton plan ne change jamais sans ton accord.';

  @override
  String get weatherCity => 'Ville';

  @override
  String get weatherDialogHint =>
      'Seules tes saisies sont enregistrées ; ce n\'est pas une prévision. Les champs vides sont ignorés.';

  @override
  String get weatherDialogTitle => 'Conditions météo';

  @override
  String get weatherEnter => 'Saisir';

  @override
  String get weatherInvalid => 'Saisis une valeur valide.';

  @override
  String get weatherNoAlt => 'Aucune alternative adaptée à ces conditions.';

  @override
  String get weatherNoProvider =>
      'Pas de prévisions en direct dans cette version : tu saisis les conditions et les suggestions s\'y adaptent.';

  @override
  String get weatherNotSet => 'Aucune météo saisie';

  @override
  String get weatherPlanOk =>
      'La tenue prévue semble adaptée à ces conditions.';

  @override
  String get weatherPrecip => 'Précipitations';

  @override
  String get weatherPrecipNone => 'Pas de pluie';

  @override
  String get weatherPrecipRain => 'Pluie';

  @override
  String get weatherPrecipSnow => 'Neige';

  @override
  String weatherSourceManual(Object time) {
    return 'Saisi manuellement · $time';
  }

  @override
  String weatherSourceManualPlace(Object place, Object time) {
    return '$place · saisi manuellement · $time';
  }

  @override
  String get weatherSuggestAlt => 'Proposer une alternative adaptée à la météo';

  @override
  String get weatherTempC => 'Température (°C)';

  @override
  String get weatherTempF => 'Température (°F)';

  @override
  String get weatherWind => 'Vent (km/h)';

  @override
  String weatherWindValue(Object v) {
    return 'Vent $v km/h';
  }

  @override
  String weekApplied(Object n, Object s) {
    return '$n jours planifiés, $s ignorés.';
  }

  @override
  String weekApply(Object n) {
    return 'Planifier les $n jours choisis';
  }

  @override
  String get weekApplyNote =>
      'Seuls les jours libres cochés sont planifiés ; ceux planifiés entre-temps sont ignorés.';

  @override
  String get weekEditDay => 'Modifier ce jour';

  @override
  String get weekIntro =>
      'Obtiens en un geste des suggestions pour les jours libres, en évitant de répéter les mêmes pièces. Les jours déjà prévus restent tels quels.';

  @override
  String get weekNext => 'Semaine prochaine';

  @override
  String get weekNoProposal => 'Aucune tenue valide pour ce jour.';

  @override
  String get weekOther => 'Autre';

  @override
  String weekOutfitName(Object date) {
    return 'Plan · $date';
  }

  @override
  String get weekPast => 'Jour passé';

  @override
  String get weekPropose => 'Proposer pour les jours libres';

  @override
  String get weekReplaceConfirm => 'Remplacer';

  @override
  String weekReplaceMessage(Object date) {
    return 'Un plan existe déjà pour $date. Le remplacer par la nouvelle tenue ?';
  }

  @override
  String get weekReplaceTitle => 'Remplacer le plan ?';

  @override
  String get weekRepropose => 'Proposer à nouveau';

  @override
  String get weekThis => 'Cette semaine';
}
