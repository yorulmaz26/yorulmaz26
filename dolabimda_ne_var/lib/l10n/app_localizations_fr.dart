// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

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
  String get appCompany => 'Magic Lumos Software';

  @override
  String get appName => 'ClosetNexa';

  @override
  String get appNameShort => 'ClosetNexa';

  @override
  String get appSlogan => 'Ta garde-robe. Ton style. Ton monde.';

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
  String get calendarReminderTitle => 'Tenue du jour';

  @override
  String get calendarReminderTime => 'Heure du rappel';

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
  String get commonUndo => 'Annuler';

  @override
  String get commonUnknown => 'Inconnu';

  @override
  String get commonYes => 'Oui';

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
  String get featureShoppingDesc => 'Planifiez besoins et envies.';

  @override
  String get featureShoppingAdd => 'Ajouter à la liste';

  @override
  String get featureShoppingAnalyze => 'Analyser avant d\'acheter';

  @override
  String get featureShoppingAnalyzeDesc =>
      'Voyez combien de tenues un article créerait avec votre placard avant l\'achat.';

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
  String get featureStyleWorldDesc =>
      'Partagez vos tenues, inspirez-vous et recréez des looks avec votre placard.';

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
  String get featureStyleWorldFollowing => 'Abonnements';

  @override
  String get featureStyleWorldFollowingDesc =>
      'Publications des personnes suivies.';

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
  String get outfitsEmptyMessage =>
      'Créez votre première tenue avec votre placard ou demandez une suggestion.';

  @override
  String get outfitsEmptyTitle => 'Aucune tenue pour l\'instant';

  @override
  String get outfitsEmptyFavTitle => 'Aucune tenue favorite';

  @override
  String get outfitsModes => 'Modes de tenue';

  @override
  String get outfitsMoreModes => 'Autres outils de tenue';

  @override
  String get outfitsSaved => 'Tenues enregistrées';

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
  String get settingsLanguageSystem => 'Langue de l’appareil';
}
