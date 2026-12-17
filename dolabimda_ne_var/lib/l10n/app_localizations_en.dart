// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get accAddToOutfit => 'Add to outfit';

  @override
  String get accAdded => 'Accessory added to the outfit';

  @override
  String get accColorCheck => 'Check the colour match';

  @override
  String get accColorOk => 'Colours match';

  @override
  String get accIdeaHair => 'A simple or tied-up hairstyle to suit the outfit.';

  @override
  String get accIdeaMakeup =>
      'A lip or eye shade close to the outfit\'s accent colour.';

  @override
  String get accIdeaNails =>
      'Nail polish that repeats the accent colour, or a neutral one.';

  @override
  String accIdeaWithColor(Object color) {
    return 'A piece in $color could complete the outfit.';
  }

  @override
  String get accIdeas => 'Ideas (not in your wardrobe)';

  @override
  String get accIdeasNote => 'These are only ideas, not shopping advice.';

  @override
  String get accIntro =>
      'Pick an outfit to see matching accessories from your wardrobe and, separately, ideas you don\'t own. Accessories are for everyone.';

  @override
  String get accKindBag => 'Bag';

  @override
  String get accKindBelt => 'Belt';

  @override
  String get accKindHair => 'Hair';

  @override
  String get accKindJewelry => 'Jewellery';

  @override
  String get accKindMakeup => 'Make-up';

  @override
  String get accKindNails => 'Nails';

  @override
  String get accKindOther => 'Other accessory';

  @override
  String get accKindScarf => 'Scarf';

  @override
  String get accKindTie => 'Tie';

  @override
  String get accKindWatch => 'Watch';

  @override
  String get accOwned => 'In your wardrobe';

  @override
  String get accOwnedNone => 'There are no clean accessories in your wardrobe.';

  @override
  String get accSuggestionBadge => 'Idea';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get accountDeleteBody =>
      'Your account and identity data are permanently deleted. You can also choose to delete local data on this device.';

  @override
  String get accountDeleteConfirm =>
      'Your account will be permanently deleted. This cannot be undone.';

  @override
  String get accountDeleted => 'Account deleted';

  @override
  String get accountDeletedLocalQuestion =>
      'Also delete this account\'s local data on this device?';

  @override
  String get accountGuestBody =>
      'You are using the app as a guest. With an account you can safely transfer your closet; in this version data still stays on your device.';

  @override
  String get accountReauthBody =>
      'For your security, enter your password again.';

  @override
  String get accountReauthTitle => 'Confirm it\'s you';

  @override
  String get accountResetPassword => 'Send password reset link';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutBody =>
      'After signing out, your closet stays on this device linked to your account and reappears when you sign in again. You switch to guest mode; other accounts cannot see this data.';

  @override
  String get accountSignOutDeleteLocal =>
      'Also delete this account\'s data on this device';

  @override
  String get accountSignedOut => 'Signed out.';

  @override
  String get accountVerified => 'Email verified';

  @override
  String get analyzeAddToList => 'Add to shopping list';

  @override
  String get analyzeBudgetLimit => 'Your budget limit';

  @override
  String get analyzeBudgetNoPrice =>
      'No price entered, so the budget was not calculated. Prices are never estimated.';

  @override
  String analyzeBudgetOver(Object over, Object total) {
    return 'Over budget: together with your list the total is $total, which is $over over your limit.';
  }

  @override
  String analyzeBudgetProjected(Object total) {
    return 'With this, your open shopping list totals $total.';
  }

  @override
  String analyzeBudgetWithin(Object limit, Object total) {
    return 'Together with your list the total is $total, within your $limit limit.';
  }

  @override
  String get analyzeCategory => 'Category';

  @override
  String get analyzeColor => 'Colour';

  @override
  String get analyzeColorNothingToCompare =>
      'There are no clean complementary pieces with a colour to compare with.';

  @override
  String analyzeColorResult(Object ok, Object total) {
    return 'By the colour rules, it goes with $ok of $total clean complementary pieces.';
  }

  @override
  String get analyzeColorUnknown =>
      'No colour selected, so colour harmony was not calculated.';

  @override
  String analyzeDataUsed(Object count) {
    return 'Data used: the category, colour and season of the $count clean, active pieces in your wardrobe, plus what you entered. The rules are the same as the outfit suggestions.';
  }

  @override
  String get analyzeIntro =>
      'Describe the piece you are thinking of buying and see how it works with the real pieces in your wardrobe. We never produce a single score, only the components of the calculation.';

  @override
  String get analyzeKindNeed => 'You marked this as a need.';

  @override
  String get analyzeKindWant =>
      'You marked this as a wish; there is no need to rush.';

  @override
  String get analyzeLink => 'Product link';

  @override
  String get analyzeLinkInvalid =>
      'Only a valid link starting with https:// can be entered.';

  @override
  String get analyzeLinkNote =>
      'The link is only stored as a note. Product details, price and stock are not fetched or verified from the link; enter the details manually.';

  @override
  String get analyzeNameRequired => 'Enter a name to add it to the list.';

  @override
  String analyzeOutfits(Object count, Object seasons) {
    return 'For $seasons, this piece makes $count new valid outfits possible.';
  }

  @override
  String analyzeOutfitsCapped(Object count, Object seasons) {
    return 'For $seasons, this piece makes at least $count new valid outfits possible (counting stopped here).';
  }

  @override
  String get analyzePattern => 'Pattern';

  @override
  String get analyzePhotoAdd => 'Add photo (optional)';

  @override
  String get analyzePhotoChange => 'Change photo';

  @override
  String get analyzePhotoNote =>
      'The photo is only used on this device to suggest colours and is deleted when you leave the analysis. Category and colour are not detected automatically; you choose them.';

  @override
  String get analyzePhotoSuggested =>
      'Colours suggested from the photo (tap to confirm):';

  @override
  String get analyzePickCategory =>
      'Choose a category first to see the analysis.';

  @override
  String get analyzePreview => 'Example outfits with this piece';

  @override
  String analyzePreviewItem(Object n) {
    return 'Example outfit $n';
  }

  @override
  String get analyzePreviewNone =>
      'No valid outfit can be made with this piece right now:';

  @override
  String get analyzeResults => 'Wardrobe fit';

  @override
  String get analyzeSeasons => 'Seasons';

  @override
  String analyzeSimilar(Object count) {
    return 'Similar pieces ($count)';
  }

  @override
  String get analyzeSimilarNote =>
      'Similarity is a suggestion based on category, colour and pattern; it does not mean the items are identical.';

  @override
  String analyzeSlotCount(Object count, Object slot) {
    return 'You already have $count $slot pieces for these seasons.';
  }

  @override
  String analyzeSlotGap(Object slot) {
    return 'You have no $slot pieces for these seasons; this piece fills a gap.';
  }

  @override
  String get analyzeUpdateItem => 'Update list item';

  @override
  String get appCompany => 'Magic Lumos Software';

  @override
  String get appName => 'ClosetNexa';

  @override
  String get appNameShort => 'ClosetNexa';

  @override
  String get appSlogan => 'Your Wardrobe. Your Style. Your World.';

  @override
  String get archiveAdd => 'Archive items';

  @override
  String archiveDone(Object count) {
    return '$count items archived.';
  }

  @override
  String get archiveEmpty => 'No archived clothes.';

  @override
  String get archiveIntro =>
      'Move off-season or currently unused clothes to the archive. Archived items aren’t deleted; your past outfits stay intact and they’re left out of suggestions and active stats.';

  @override
  String get archiveNote =>
      'Items without seasons count as all-season and aren’t included in the seasonal suggestion.';

  @override
  String get archiveReason => 'Archive reason';

  @override
  String get archiveReasonDisposal => 'Given away / sold';

  @override
  String get archiveReasonInactive => 'Inactive (not in use for now)';

  @override
  String get archiveReasonOther => 'Other';

  @override
  String get archiveReasonSeason => 'Off-season';

  @override
  String get archiveRestore => 'Restore';

  @override
  String archiveRestored(Object count) {
    return '$count items restored.';
  }

  @override
  String archiveSeasonBody(Object count) {
    return '$count of your items aren’t marked for this season. You can review and archive them if you like.';
  }

  @override
  String get archiveSeasonNone => 'No items are marked as off-season.';

  @override
  String get archiveSeasonReview => 'Review';

  @override
  String archiveSeasonTitle(Object season) {
    return 'Seasonal archive ($season)';
  }

  @override
  String get authEmail => 'Email';

  @override
  String get authErrorAccountExistsWithDifferentCredential =>
      'This email is registered with a different sign-in method. Use that method.';

  @override
  String get authErrorCancelled => 'The action was cancelled.';

  @override
  String get authErrorEmailInUse =>
      'An account with this email already exists. Try signing in.';

  @override
  String get authErrorGoogleFailed =>
      'Google sign-in could not be completed. Try again or use email.';

  @override
  String get authErrorInvalidEmail => 'Enter a valid email address.';

  @override
  String get authErrorNetwork =>
      'No internet connection. Check your connection and try again.';

  @override
  String get authErrorNotConfigured =>
      'The account service is not configured in this build. You can use the app as a guest.';

  @override
  String get authErrorNotVerified =>
      'Your email is not verified yet. Check your inbox (and spam folder).';

  @override
  String get authErrorRequiresRecentLogin =>
      'For your security, please sign in again before this action.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Please try again later.';

  @override
  String get authErrorUnknown =>
      'An unexpected error occurred. Please try again.';

  @override
  String get authErrorUserDisabled => 'This account has been disabled.';

  @override
  String get authErrorUserNotFound => 'No account found for this email.';

  @override
  String get authErrorWeakPassword =>
      'Password must be at least 8 characters with a letter and a number.';

  @override
  String get authErrorWrongCredentials => 'Incorrect email or password.';

  @override
  String get authForgot => 'Forgot password';

  @override
  String get authGoogle => 'Continue with Google';

  @override
  String get authHaveAccount => 'Have an account? Sign in';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authMigrateBody =>
      'You have clothes, outfits and plans saved as a guest on this device. Transfer them to this account? Identical photos won\'t be duplicated.';

  @override
  String authMigrateDone(Object count) {
    return 'Transfer complete ($count items).';
  }

  @override
  String get authMigrateFailed => 'Transfer failed; no data was changed.';

  @override
  String get authMigrateKeep => 'Keep separate';

  @override
  String get authMigrateTitle => 'Transfer guest closet?';

  @override
  String get authMigrateTransfer => 'Transfer';

  @override
  String get authName => 'Name';

  @override
  String get authNoAccount => 'No account? Sign up';

  @override
  String get authOr => 'or';

  @override
  String get authPassword => 'Password';

  @override
  String get authPasswordConfirm => 'Confirm password';

  @override
  String get authPasswordMismatch => 'Passwords do not match.';

  @override
  String get authPasswordRule =>
      'At least 8 characters, with a letter and a number.';

  @override
  String get authResetBody =>
      'Enter your email; if you have an account we will send a reset link.';

  @override
  String get authResetSend => 'Send link';

  @override
  String get authResetSent =>
      'If an account exists, a reset link has been sent to the email.';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authSignUpPrivacyNote =>
      'Your account is used only to verify your identity. In this version your closet stays on this device and is not uploaded.';

  @override
  String authVerifyBody(Object email) {
    return 'We sent a verification link to $email. After clicking it, tap the button below.';
  }

  @override
  String get authVerifyCheck => 'I\'ve verified';

  @override
  String get authVerifyLater => 'Later';

  @override
  String get authVerifyLaterNote =>
      'You can use your closet without verifying; finish verification later from Profile.';

  @override
  String get authVerifyOk => 'Your email is verified.';

  @override
  String get authVerifyResend => 'Resend link';

  @override
  String authVerifyResendWait(Object s) {
    return 'Resend in ${s}s';
  }

  @override
  String get authVerifySent => 'Verification email sent.';

  @override
  String get calendarChangeOutfit => 'Change outfit';

  @override
  String get calendarConfirmWorn => 'Confirm as worn';

  @override
  String get calendarDayEmpty => 'No plan for this day';

  @override
  String get calendarInvalidDate => 'The date is invalid.';

  @override
  String get calendarMonth => 'Month';

  @override
  String get calendarMore => 'More calendar tools';

  @override
  String get calendarNext => 'Next';

  @override
  String get calendarNoPlan => 'No plan';

  @override
  String get calendarOpenToday => 'Today\'s plan';

  @override
  String get calendarOutfitRemoved =>
      'This outfit was deleted; showing its saved snapshot.';

  @override
  String get calendarPickOutfit => 'Choose a saved outfit';

  @override
  String calendarPlannedFor(Object date) {
    return 'Planned for $date';
  }

  @override
  String get calendarPrevious => 'Previous';

  @override
  String get calendarReminder => 'Plan reminder';

  @override
  String calendarReminderAt(Object time) {
    return 'Set for $time';
  }

  @override
  String calendarReminderBody(Object name) {
    return 'Your planned outfit: $name';
  }

  @override
  String get calendarReminderHint =>
      'Optional; turning it on asks for notification permission.';

  @override
  String get calendarReminderPast =>
      'A reminder can\'t be set for a past time.';

  @override
  String get calendarReminderPermission =>
      'Reminders need notification permission. You can allow it in device settings; no notifications are sent without it.';

  @override
  String get calendarReminderSet => 'Reminder set';

  @override
  String get calendarReminderTime => 'Reminder time';

  @override
  String get calendarReminderTitle => 'Today\'s outfit';

  @override
  String get calendarRemovePlan => 'Remove plan';

  @override
  String get calendarRemovePlanMessage =>
      'This day\'s plan will be removed. The outfit is not deleted.';

  @override
  String get calendarRemovePlanWornMessage =>
      'Removing the plan also undoes this day\'s wear records.';

  @override
  String get calendarStatusPlanned => 'Planned';

  @override
  String get calendarStatusWorn => 'Worn';

  @override
  String get calendarUndoWorn => 'Undo worn confirmation';

  @override
  String get calendarWeek => 'Week';

  @override
  String get calendarWornDone => 'Marked as worn; wear counts updated.';

  @override
  String get calendarWornFuture =>
      'You can confirm as worn once the day arrives.';

  @override
  String get calendarWornLocked =>
      'A worn plan can\'t be changed; undo the confirmation first.';

  @override
  String capsuleColors(Object count) {
    return 'Colour family variety: $count';
  }

  @override
  String get capsuleDeleteBody =>
      'The capsule is deleted; its clothes stay in your wardrobe.';

  @override
  String get capsuleEmpty => 'No capsules yet.';

  @override
  String get capsuleIntro =>
      'Build a capsule of a few pieces; the app counts the real valid outfits those pieces can make.';

  @override
  String capsuleMissing(Object list) {
    return 'Missing: $list';
  }

  @override
  String get capsuleName => 'Capsule name';

  @override
  String get capsuleNameHint => 'e.g. Autumn office';

  @override
  String get capsuleNew => 'New capsule';

  @override
  String get capsuleNoPieces => 'No pieces selected yet.';

  @override
  String capsuleOutfits(Object count) {
    return '$count valid outfits';
  }

  @override
  String capsuleOutfitsCapped(Object count) {
    return 'At least $count valid outfits';
  }

  @override
  String capsulePerPiece(Object value) {
    return 'Outfits per piece: $value';
  }

  @override
  String get capsulePick => 'Choose capsule pieces';

  @override
  String capsulePieces(Object count) {
    return 'Pieces ($count)';
  }

  @override
  String get capsuleRuleNote =>
      'Counting follows the same rule as the suggestion engine: (top + bottom or one-piece) + shoes with matching colours. Clean/dirty status is ignored for planning.';

  @override
  String capsuleSeasons(Object list) {
    return 'Seasons with valid outfits: $list';
  }

  @override
  String capsuleSummary(Object outfits, Object pieces, Object target) {
    return '$pieces pieces · $outfits outfits · target $target';
  }

  @override
  String get capsuleTarget => 'Target number of outfits';

  @override
  String capsuleTargetMet(Object target) {
    return 'Target of $target outfits reached.';
  }

  @override
  String capsuleTargetMissing(Object left, Object target) {
    return 'Target $target; $left outfits to go.';
  }

  @override
  String get care2ActionDone => 'Cleaned';

  @override
  String get care2ActionDryClean => 'Dry cleaning';

  @override
  String get care2ActionIron => 'Ironed';

  @override
  String get care2ActionRepair => 'Send for repair';

  @override
  String get care2ActionRepaired => 'Back from repair';

  @override
  String get care2ActionWash => 'Send to wash';

  @override
  String get care2Applied => 'Care logged.';

  @override
  String get care2GroupBleach => 'Bleaching';

  @override
  String get care2GroupDry => 'Drying';

  @override
  String get care2GroupIron => 'Ironing';

  @override
  String get care2GroupPro => 'Professional cleaning';

  @override
  String get care2GroupWash => 'Washing';

  @override
  String get care2Intro =>
      'Log washing, dry cleaning, ironing and repairs. Statuses follow the same rules as basic care.';

  @override
  String get care2Label => 'Care label';

  @override
  String get care2LabelNote =>
      'Care labels are not read automatically; pick the symbols exactly as on the label. The manufacturer’s instructions always take priority.';

  @override
  String get care2NoLabel => 'No care label entered';

  @override
  String get care2NotAllowed =>
      'This action isn’t possible in the item’s current status.';

  @override
  String get care2Note => 'Care note';

  @override
  String get care2NoteHelp =>
      'You can add any extra instruction written on the label.';

  @override
  String get care2SymbolBleachOk => 'Bleach allowed';

  @override
  String get care2SymbolDryClean => 'Dry clean';

  @override
  String get care2SymbolFlatDry => 'Dry flat';

  @override
  String get care2SymbolHandWash => 'Hand wash';

  @override
  String get care2SymbolIronHigh => 'Iron high';

  @override
  String get care2SymbolIronLow => 'Iron low';

  @override
  String get care2SymbolIronMedium => 'Iron medium';

  @override
  String get care2SymbolLineDry => 'Line dry';

  @override
  String get care2SymbolNoBleach => 'Do not bleach';

  @override
  String get care2SymbolNoDryClean => 'Do not dry clean';

  @override
  String get care2SymbolNoIron => 'Do not iron';

  @override
  String get care2SymbolNoTumble => 'Do not tumble dry';

  @override
  String get care2SymbolNoWash => 'Do not wash';

  @override
  String get care2SymbolTumbleLow => 'Tumble dry low';

  @override
  String get care2SymbolTumbleNormal => 'Tumble dry';

  @override
  String get care2SymbolWash30 => 'Wash at 30 °C';

  @override
  String get care2SymbolWash40 => 'Wash at 40 °C';

  @override
  String get care2SymbolWash60 => 'Wash at 60 °C';

  @override
  String get catAccessories => 'Other accessories';

  @override
  String get catBags => 'Bags';

  @override
  String get catBelts => 'Belts';

  @override
  String get catBottoms => 'Bottoms';

  @override
  String get catBottomsJeans => 'Jeans';

  @override
  String get catBottomsLeggings => 'Leggings';

  @override
  String get catBottomsShorts => 'Shorts';

  @override
  String get catBottomsTrousers => 'Trousers';

  @override
  String get catDresses => 'Dresses';

  @override
  String get catJewelry => 'Jewelry';

  @override
  String get catJumpsuits => 'Jumpsuits';

  @override
  String get catOuterwear => 'Outerwear';

  @override
  String get catOuterwearBlazer => 'Blazer';

  @override
  String get catOuterwearCoat => 'Coat';

  @override
  String get catOuterwearJacket => 'Jacket';

  @override
  String get catOuterwearTrench => 'Trench coat';

  @override
  String get catScarves => 'Scarves';

  @override
  String get catShoes => 'Shoes';

  @override
  String get catShoesBoots => 'Boots';

  @override
  String get catShoesFlats => 'Flats';

  @override
  String get catShoesHeels => 'Heels';

  @override
  String get catShoesLoafers => 'Loafers';

  @override
  String get catShoesSandals => 'Sandals';

  @override
  String get catShoesSneakers => 'Sneakers';

  @override
  String get catSkirts => 'Skirts';

  @override
  String get catSuits => 'Suits';

  @override
  String get catTies => 'Ties';

  @override
  String get catTops => 'Tops';

  @override
  String get catTopsBlouse => 'Blouse';

  @override
  String get catTopsCardigan => 'Cardigan';

  @override
  String get catTopsShirt => 'Shirt';

  @override
  String get catTopsSweater => 'Sweater';

  @override
  String get catTopsTshirt => 'T-shirt';

  @override
  String get catWatches => 'Watches';

  @override
  String get challengeAbandon => 'Give up';

  @override
  String get challengeActive => 'Active challenges';

  @override
  String get challengeAvailable => 'Start a challenge';

  @override
  String get challengeFewPiecesDesc =>
      'Pick 3–10 pieces; on 5 of the next 7 days, wear only those.';

  @override
  String get challengeFewPiecesMin => 'Please choose at least 3 pieces.';

  @override
  String get challengeFewPiecesPick => 'Pick 3–10 pieces';

  @override
  String get challengeFewPiecesTitle => 'A week with few pieces';

  @override
  String get challengeForgottenDesc =>
      'Within 14 days, wear a piece you haven’t worn for 90 days.';

  @override
  String get challengeForgottenNone =>
      'No piece unworn for 90 days was found; this challenge isn’t needed right now.';

  @override
  String get challengeForgottenTitle => 'Forgotten piece';

  @override
  String get challengeHistory => 'Past challenges';

  @override
  String get challengeIntro =>
      'Optional discovery challenges help you rediscover what you own. Progress comes only from real wear records; no challenge requires shopping.';

  @override
  String get challengeNoShoppingDesc =>
      'Go 7 days without logging a new clothing purchase. An item with a purchase date or a shopping entry marked “bought” ends the challenge.';

  @override
  String get challengeNoShoppingTitle => 'No-shopping week';

  @override
  String get challengeNote =>
      'Progress updates when you confirm an outfit as worn in the calendar or log a wear.';

  @override
  String challengeProgress(Object progress, Object target) {
    return 'Progress: $progress/$target';
  }

  @override
  String get challengeSevenDaysDesc =>
      'Within 14 days, wear a different outfit on 7 separate days.';

  @override
  String get challengeSevenDaysTitle => '7 different days';

  @override
  String get challengeStart => 'Start';

  @override
  String get challengeStarted => 'Challenge started.';

  @override
  String get challengeStateAbandoned => 'Given up';

  @override
  String get challengeStateActive => 'In progress';

  @override
  String get challengeStateCompleted => 'Completed';

  @override
  String get challengeStateExpired => 'Time’s up';

  @override
  String get challengeStateFailed => 'Not completed';

  @override
  String get chatBubbleLocal => 'Local suggestion';

  @override
  String get chatClearBody =>
      'All chat history on this device is permanently deleted.';

  @override
  String get chatClearConfirm => 'Delete';

  @override
  String get chatClearTitle => 'Delete chat';

  @override
  String get chatConsentNotSent => 'Not sent: photos, notes, prices, location.';

  @override
  String get chatConsentSent =>
      'Sent: your request and your clothes\' ID, category, colour, season, pattern and material.';

  @override
  String get chatConsentTitle => 'Allow the AI style assistant';

  @override
  String get chatConsentTraining =>
      'Your data is not used for model training or analytics.';

  @override
  String get chatConsentVoice =>
      'For voice requests only the text you confirm is sent; no audio is sent.';

  @override
  String chatDropped(Object n) {
    return '$n suggested items not in your wardrobe were hidden.';
  }

  @override
  String get chatFallbackInvalid =>
      'The AI couldn\'t give a valid answer; no quota was used. Below are suggestions from the on-device engine.';

  @override
  String get chatFallbackNoConsent =>
      'AI permission is off. The on-device engine was used; nothing was sent.';

  @override
  String get chatFallbackNotConfigured =>
      'The AI style assistant isn\'t set up on the server in this version. The on-device engine was used.';

  @override
  String get chatFallbackOffline =>
      'No connection. The on-device engine was used.';

  @override
  String get chatFallbackQuota =>
      'Your AI quota is used up. Until it renews, the on-device engine is used.';

  @override
  String get chatFallbackRate =>
      'Too many requests; try again shortly. Local suggestions for now:';

  @override
  String get chatFallbackSignedOut =>
      'The AI assistant needs you to sign in. The on-device engine was used.';

  @override
  String get chatFallbackUnavailable =>
      'The AI is temporarily unavailable. The on-device engine was used.';

  @override
  String get chatHint =>
      'E.g. what should I wear to school tomorrow with my black trousers?';

  @override
  String get chatListening => 'Listening… you can edit the text before sending';

  @override
  String get chatLocalEmpty =>
      'Not enough clean items in your wardrobe for a suggestion.';

  @override
  String get chatLocalMore => 'Open in advanced suggestions';

  @override
  String get chatLocalNote =>
      'The AI can only suggest real items from your wardrobe. Suggestions you don\'t own are shown separately as \"not in your wardrobe\".';

  @override
  String get chatLocalTitle => 'From the on-device engine';

  @override
  String get chatMicStart => 'Voice request';

  @override
  String get chatMicStop => 'Stop listening';

  @override
  String get chatMicUnavailable =>
      'Microphone permission was denied or speech recognition isn\'t available. You can keep typing.';

  @override
  String get chatMissingBadge => 'Not owned';

  @override
  String get chatMissingNote =>
      'These are only ideas; they aren\'t in your wardrobe.';

  @override
  String get chatMissingTitle => 'Ideas not in your wardrobe';

  @override
  String chatOutfit(Object n) {
    return 'Outfit $n';
  }

  @override
  String get chatSend => 'Send';

  @override
  String get chatSignIn =>
      'The AI style assistant needs an account. Without signing in you can still use the on-device engine.';

  @override
  String get cloudErrorAlreadyMember =>
      'You are already a member of this family.';

  @override
  String get cloudErrorFamilyFull =>
      'This group is full; no more members can join.';

  @override
  String get cloudErrorGeneric =>
      'Something went wrong. Please try again later.';

  @override
  String get cloudErrorInvitationExpired =>
      'This invitation has expired. Ask for a new one.';

  @override
  String get cloudErrorInvitationInvalid =>
      'The invitation is invalid or was revoked.';

  @override
  String get cloudErrorNotAllowed => 'You don’t have permission for this.';

  @override
  String get cloudErrorNotConfigured =>
      'This cloud service is unavailable right now: it isn’t set up on the server yet.';

  @override
  String get cloudErrorOffline =>
      'Couldn’t connect. Check your internet and try again.';

  @override
  String get cloudErrorQuota => 'Usage limit reached. Try again later.';

  @override
  String get cloudErrorSignIn =>
      'You need to sign in with your account for this.';

  @override
  String get cloudErrorTooManyFamilies => 'You can create up to 3 groups.';

  @override
  String get cloudErrorTransferFirst =>
      'Transfer ownership to another member before leaving.';

  @override
  String get cloudNeedAccount =>
      'Sign in with your account to use this. As a guest, your data stays on this device only.';

  @override
  String get cloudUnavailableTitle => 'Not available right now';

  @override
  String get colorBeige => 'Beige';

  @override
  String get colorBlack => 'Black';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorBrown => 'Brown';

  @override
  String get colorBurgundy => 'Burgundy';

  @override
  String get colorCamel => 'Camel';

  @override
  String get colorCharcoal => 'Charcoal';

  @override
  String get colorCobalt => 'Cobalt blue';

  @override
  String get colorCopper => 'Copper';

  @override
  String get colorCoral => 'Coral';

  @override
  String get colorCream => 'Cream';

  @override
  String get colorDenim => 'Denim blue';

  @override
  String get colorEmerald => 'Emerald';

  @override
  String get colorFuchsia => 'Fuchsia';

  @override
  String get colorGold => 'Gold';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorGrey => 'Grey';

  @override
  String get colorIndigo => 'Indigo';

  @override
  String get colorKhaki => 'Khaki';

  @override
  String get colorLavender => 'Lavender';

  @override
  String get colorLightblue => 'Light blue';

  @override
  String get colorLightgrey => 'Light grey';

  @override
  String get colorLilac => 'Lilac';

  @override
  String get colorMint => 'Mint';

  @override
  String get colorMustard => 'Mustard';

  @override
  String get colorNavy => 'Navy';

  @override
  String get colorOlive => 'Olive';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorPowderpink => 'Powder pink';

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorRed => 'Red';

  @override
  String get colorSalmon => 'Salmon';

  @override
  String get colorSilver => 'Silver';

  @override
  String get colorTaupe => 'Taupe';

  @override
  String get colorTeal => 'Teal';

  @override
  String get colorTerracotta => 'Terracotta';

  @override
  String get colorTurquoise => 'Turquoise';

  @override
  String get colorWhite => 'White';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get coloranAddManual => 'Choose colours';

  @override
  String get coloranAdded => 'Added to palette.';

  @override
  String get coloranAlready => 'This colour is already in your palette.';

  @override
  String get coloranDecodeFailed => 'The photo couldn’t be opened.';

  @override
  String get coloranIntro =>
      'Build a personal palette from colours you like. It’s used as your favourite colours in suggestions and analyses.';

  @override
  String coloranNearest(Object name) {
    return 'Closest colour: $name';
  }

  @override
  String get coloranNoInference =>
      'The photo is optional, processed only on your device and not saved. The app makes no inferences about your face, skin or background; you decide the palette.';

  @override
  String get coloranPalette => 'My palette';

  @override
  String get coloranPaletteEmpty => 'Your palette is empty. Add colours below.';

  @override
  String get coloranPhoto => 'Sample a colour from a photo (optional)';

  @override
  String get coloranPhotoHelp =>
      'Choose a photo and tap the spot whose colour you want, for example a fabric you like.';

  @override
  String get coloranPick => 'Choose photo';

  @override
  String get coloranPickOther => 'Choose another photo';

  @override
  String get coloranTapHint => 'Tap the photo to sample a colour.';

  @override
  String get coloranUncertain =>
      'The sample may be uneven or the light too dim/bright; please check the result.';

  @override
  String get coloranUncertainty =>
      'Colours in photos can look different from reality depending on light, camera and white balance, so the sample is only a suggestion.';

  @override
  String get colorfamilyBlue => 'Blues';

  @override
  String get colorfamilyBrown => 'Browns';

  @override
  String get colorfamilyGreen => 'Greens';

  @override
  String get colorfamilyNeutral => 'Neutral';

  @override
  String get colorfamilyOrange => 'Oranges';

  @override
  String get colorfamilyPink => 'Pinks';

  @override
  String get colorfamilyPurple => 'Purples';

  @override
  String get colorfamilyRed => 'Reds';

  @override
  String get colorfamilyYellow => 'Yellows';

  @override
  String get comingSoonBody =>
      'This feature will be available in a future update.';

  @override
  String get comingSoonInterest => 'I\'m interested';

  @override
  String get comingSoonInterestHint =>
      'This choice is stored only on this device and is not sent anywhere.';

  @override
  String get comingSoonInterestRemovedSnack => 'Interest removed.';

  @override
  String get comingSoonInterestSaved => 'Interest saved';

  @override
  String get comingSoonInterestSnack =>
      'Your interest was saved on this device.';

  @override
  String get comingSoonLabel => 'Coming soon';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonBack => 'Go back';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonClose => 'Close';

  @override
  String get commonComingSoon => 'Coming soon';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonDeleted => 'Deleted';

  @override
  String get commonDone => 'Done';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonFavorite => 'Favorite';

  @override
  String get commonFavorites => 'Favorites';

  @override
  String get commonFilter => 'Filter';

  @override
  String get commonLoading => 'Loading';

  @override
  String get commonNo => 'No';

  @override
  String get commonNone => 'None';

  @override
  String get commonNotCalculable => 'Not calculable yet';

  @override
  String get commonNotifications => 'Notifications';

  @override
  String get commonOptional => 'Optional';

  @override
  String get commonPremiumBadge => 'Premium';

  @override
  String get commonRequired => 'Required field';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSaved => 'Saved';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonToday => 'Today';

  @override
  String get commonUnavailableShort => 'Unavailable';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get commonYes => 'Yes';

  @override
  String get consentOff => 'Off — nothing is sent';

  @override
  String get consentOn => 'On';

  @override
  String get consentRevokeNote =>
      'You can turn this off any time; no new request starts after that.';

  @override
  String get consentSignInAction => 'Sign in';

  @override
  String get consentSignInTitle => 'Account required';

  @override
  String get coupleCreate => 'Create couple group';

  @override
  String get coupleCreated => 'Couple group created. Now invite your partner.';

  @override
  String get coupleIntro =>
      'Two adults can see colour- and style-matched outfits by sharing the items they choose. Each of you must consent separately.';

  @override
  String get coupleInviteAction => 'Invite your partner';

  @override
  String get coupleInviteTitle => 'Partner invitation';

  @override
  String get coupleLeave => 'Leave couple group';

  @override
  String get coupleLeaveBody =>
      'If you leave, sharing closes immediately and your shared items are deleted.';

  @override
  String get coupleMyConsent => 'I consent to couple sharing';

  @override
  String get coupleMyConsentHelp =>
      'If you withdraw consent, sharing closes immediately and your shared items are deleted.';

  @override
  String get coupleNoteAdults => 'Couple sharing is for two adults only.';

  @override
  String get coupleNoteRevoke =>
      'Access closes immediately when either of you withdraws consent or leaves.';

  @override
  String couplePairMine(Object items) {
    return 'You: $items';
  }

  @override
  String couplePairPartner(Object items) {
    return 'Your partner: $items';
  }

  @override
  String get couplePartnerConsentNo => 'Your partner hasn’t consented yet.';

  @override
  String get couplePartnerConsentYes => 'Your partner has consented.';

  @override
  String couplePartnerShared(Object n) {
    return 'Items shared by your partner: $n';
  }

  @override
  String get coupleShareEmpty =>
      'There are no items in your wardrobe to share.';

  @override
  String get coupleShareTitle => 'Items you share';

  @override
  String get coupleShareWhat =>
      'Only name, type, colour, season and occasion are shared. Photos, prices, brands and notes are not.';

  @override
  String get coupleStatusClosed =>
      'Sharing is closed: both consents are needed.';

  @override
  String get coupleStatusOpen => 'Sharing is open';

  @override
  String get coupleSuggestAction => 'Suggest matching outfits';

  @override
  String get coupleSuggestNone =>
      'No valid matching outfit pair can be made from the shared items right now.';

  @override
  String get coupleSuggestTitle => 'Outfits that match together';

  @override
  String get coupleUnnamed => 'Unnamed item';

  @override
  String get coupleWaitingPartner => 'Waiting for your partner to join';

  @override
  String get dailyAlternatives => 'Alternatives';

  @override
  String get dailyAlternativesNote =>
      'If you pick an alternative, you\'ll be asked before the current plan is replaced.';

  @override
  String get dailyDirtyMessage =>
      'Selected items are marked dirty and won\'t be suggested until they\'re clean. You can select none.';

  @override
  String get dailyDirtyTitle => 'Which items need washing?';

  @override
  String get dailyNoPlan =>
      'No plan for this day; you can plan one of the suggestions below.';

  @override
  String get dailyNotifBody => 'Take a look at today\'s plan and suggestions.';

  @override
  String get dailyNotifTitle => 'What should I wear today?';

  @override
  String get dailyOpenDay => 'Open day';

  @override
  String get dailyPlan => 'Plan for the day';

  @override
  String get dailyReminder => 'Morning reminder';

  @override
  String dailyReminderAt(Object time) {
    return 'Around $time';
  }

  @override
  String get dailyReminderDenied =>
      'Notifications aren\'t allowed; you can still see suggestions in the app.';

  @override
  String get dailyReminderNote =>
      'The reminder is set again for the next morning each time you open the app. It may arrive a few minutes late due to battery and system limits.';

  @override
  String get dailyReminderOff => 'Off';

  @override
  String get dailyReminderSet => 'Morning reminder set';

  @override
  String get dailyReminderTime => 'Reminder time';

  @override
  String get dailyReminderToggle => 'Remind me each morning';

  @override
  String get dailyShowAlternatives => 'Show alternatives';

  @override
  String get dailySuggestions => 'Suggestions';

  @override
  String get dailyTomorrow => 'Tomorrow';

  @override
  String get dailyWeatherConcern =>
      'This plan may not be ideal for the weather you entered. Nothing has changed; check alternatives if you like.';

  @override
  String get disposalAdd => 'Add to a list';

  @override
  String get disposalDoneBody =>
      'The item is archived as “given away / sold”. Your past outfits and stats are kept.';

  @override
  String get disposalDoneRepairBody =>
      'The item is marked as back from repair and set to clean.';

  @override
  String get disposalEmpty => 'Your lists are empty.';

  @override
  String get disposalHistory => 'Disposal history';

  @override
  String get disposalHistoryEmpty => 'No records yet.';

  @override
  String get disposalKindDiscard => 'Recycle / discard';

  @override
  String get disposalKindDonate => 'Donate';

  @override
  String get disposalKindRepair => 'Repair';

  @override
  String get disposalKindSell => 'Sell';

  @override
  String get disposalListed => 'Added to the list.';

  @override
  String get disposalLists => 'Donate / sell / repair lists';

  @override
  String get disposalMarkDone => 'Mark as done';

  @override
  String get disposalNoPlatform =>
      'There’s no marketplace, payment or shipping integration; the lists are only for your own tracking.';

  @override
  String get disposalStatusCancelled => 'Cancelled';

  @override
  String get disposalStatusDone => 'Done';

  @override
  String get disposalStatusListed => 'Listed';

  @override
  String get eventsAnniversary => 'Anniversary';

  @override
  String get eventsAnniversaryHint =>
      'Smart and personal; your favourite items come first.';

  @override
  String get eventsBirthday => 'Birthday';

  @override
  String get eventsBirthdayHint =>
      'Casual but put-together; a good day for colour.';

  @override
  String get eventsDressActive => 'Active';

  @override
  String get eventsDressCasual => 'Casual';

  @override
  String get eventsDressFormal => 'Formal';

  @override
  String get eventsDressSmart => 'Smart';

  @override
  String get eventsEngagement => 'Engagement';

  @override
  String get eventsEngagementHint =>
      'A formal code like a wedding; polished, elegant pieces.';

  @override
  String get eventsGraduation => 'Graduation';

  @override
  String get eventsGraduationHint =>
      'Smart but comfortable; mind your shoes as you\'ll be standing a lot.';

  @override
  String get eventsIntro =>
      'Pick an occasion and outfits that fit its dress code are suggested from your wardrobe. You choose the date first.';

  @override
  String get eventsJobInterview => 'Job interview';

  @override
  String get eventsJobInterviewHint =>
      'Simple and smart; shirts, trousers and blazers come first.';

  @override
  String get eventsNote =>
      'Dress codes are general tips; the host\'s request always comes first.';

  @override
  String get eventsPickDate => 'Date of the event';

  @override
  String get eventsSchoolWork => 'School / work';

  @override
  String get eventsSchoolWorkHint =>
      'Neat and comfortable; items marked for work come first.';

  @override
  String get eventsTitle => 'Special occasion';

  @override
  String get eventsWedding => 'Wedding';

  @override
  String get eventsWeddingHint =>
      'Formal pieces come first; sneakers, shorts and T-shirts are left out.';

  @override
  String familyCardTitle(Object n) {
    return 'Family wardrobe · $n members';
  }

  @override
  String get familyChildren =>
      'Child profiles aren’t available in this version. Social sharing, body photos and virtual try-on are never enabled for children.';

  @override
  String get familyCreate => 'Create family group';

  @override
  String get familyCreated => 'Family group created.';

  @override
  String get familyEmpty => 'You’re not in a family group yet.';

  @override
  String get familyInviteAction => 'Invite member';

  @override
  String get familyInviteBody =>
      'Share this link only with the person you want to invite. It is valid for 7 days and can be used once.';

  @override
  String get familyInviteCopy => 'Copy';

  @override
  String familyInviteExpires(Object time) {
    return 'Expires: $time';
  }

  @override
  String get familyInviteRevoke => 'Revoke invitation';

  @override
  String get familyInviteRevoked => 'Invitation revoked.';

  @override
  String get familyInviteShare => 'Share';

  @override
  String familyInviteShareText(Object link) {
    return 'My ClosetNexa invitation: $link';
  }

  @override
  String get familyInviteTitle => 'Invitation link';

  @override
  String get familyInviteViewer => 'Invite viewer';

  @override
  String get familyJoinAction => 'Join';

  @override
  String get familyJoinField => 'Invitation link or code';

  @override
  String get familyJoinHint => 'Paste the link you were sent';

  @override
  String get familyJoinTitle => 'Join with an invitation';

  @override
  String get familyJoined => 'You joined the group.';

  @override
  String get familyLabelTitle => 'Name shown on this device';

  @override
  String get familyLeave => 'Leave group';

  @override
  String get familyLeaveBody =>
      'If you leave, the items you shared are removed from the group. Your own wardrobe stays with you.';

  @override
  String get familyLeaveDeleteBody =>
      'You’re the only member; if you leave, the group and its shares are deleted.';

  @override
  String get familyLeft => 'You left the group.';

  @override
  String familyMemberAnon(Object id) {
    return 'Member $id';
  }

  @override
  String familyMyRole(Object role) {
    return 'Your role: $role';
  }

  @override
  String get familyNoContacts =>
      'Your contacts are never accessed; invitations work only through a link you share.';

  @override
  String get familyOwnership =>
      'Each member owns their own wardrobe. Only the items you choose are shared with the group; shares are deleted when access is removed.';

  @override
  String get familyRemoveAction => 'Remove from group';

  @override
  String get familyRemoveBody =>
      'This member loses access and the items they shared are removed from the group.';

  @override
  String get familyRemoveTitle => 'Remove member?';

  @override
  String get familyRemoved => 'Member removed.';

  @override
  String get familyRoleAdmin => 'Admin';

  @override
  String get familyRoleMember => 'Member';

  @override
  String get familyRoleOwner => 'Owner';

  @override
  String get familyRoleViewer => 'Viewer';

  @override
  String get familyTransferAction => 'Transfer ownership';

  @override
  String get familyTransferBody =>
      'This member becomes the group owner; you become an admin.';

  @override
  String get familyTransferTitle => 'Transfer ownership?';

  @override
  String get familyYou => 'You';

  @override
  String get featureAuthReset => 'Reset password';

  @override
  String get featureAuthSignIn => 'Sign in';

  @override
  String get featureAuthSignUp => 'Sign up';

  @override
  String get featureAuthVerify => 'Email verification';

  @override
  String get featureCalendar => 'Calendar';

  @override
  String get featureCalendarDay => 'Day plan';

  @override
  String get featureCalendarJournal => 'Style journal';

  @override
  String get featureCalendarJournalDesc =>
      'Record what you wore with notes and photos.';

  @override
  String get featureCalendarWeather => 'Weather';

  @override
  String get featureCalendarWeatherDesc =>
      'See your plans together with the forecast.';

  @override
  String get featureCalendarWeekPlan => 'Weekly plan';

  @override
  String get featureCalendarWeekPlanDesc =>
      'Plan the whole week\'s outfits at once.';

  @override
  String get featureDailyStyle => 'Daily style';

  @override
  String get featureDailyStyleDesc =>
      'A personal suggestion from your closet every morning.';

  @override
  String get featureInspiration => 'Inspiration board';

  @override
  String get featureInspirationDesc =>
      'Collect looks you love and match them with your closet.';

  @override
  String get featureNotifications => 'Notification center';

  @override
  String get featureOnboarding => 'Introduction';

  @override
  String get featureOnboardingStyle => 'Style preferences';

  @override
  String get featureOutfitDetail => 'Outfit details';

  @override
  String get featureOutfitEdit => 'Edit outfit';

  @override
  String get featureOutfitsAccessories => 'Accessory ideas';

  @override
  String get featureOutfitsAccessoriesDesc =>
      'Find accessories that complete your outfit.';

  @override
  String get featureOutfitsCouple => 'Couple outfits';

  @override
  String get featureOutfitsCoupleDesc => 'Plan matching looks together.';

  @override
  String get featureOutfitsCreate => 'Create outfit';

  @override
  String get featureOutfitsMood => 'By mood';

  @override
  String get featureOutfitsMoodDesc => 'Outfit ideas matching today\'s mood.';

  @override
  String get featureOutfitsOneFive => '1 piece, 5 outfits';

  @override
  String get featureOutfitsOneFiveDesc =>
      'Discover five different outfits around one piece.';

  @override
  String get featureOutfitsPoll => 'Outfit poll';

  @override
  String get featureOutfitsPollDesc => 'Ask friends which one you should wear.';

  @override
  String get featureOutfitsRecreate => 'Recreate a look';

  @override
  String get featureOutfitsRecreateDesc =>
      'Recreate a look you love with your own closet.';

  @override
  String get featureOutfitsRefresh => 'Refresh outfits';

  @override
  String get featureOutfitsRefreshDesc =>
      'New twists on outfits you wear often.';

  @override
  String get featureOutfitsReplace => 'Swap a piece';

  @override
  String get featureOutfitsReplaceDesc =>
      'Find a suitable alternative for one piece.';

  @override
  String get featureOutfitsSuggestAdvanced => 'Weather-based';

  @override
  String get featureOutfitsSuggestAdvancedDesc =>
      'Suggestions that learn from weather, events and your preferences.';

  @override
  String get featureOutfitsSuggestBasic => 'Smart outfit';

  @override
  String get featureOutfitsSuggestBasicDesc =>
      'Rule-based ideas from your closet';

  @override
  String get featureOutfitsTryOn => 'Virtual try-on';

  @override
  String get featureOutfitsTryOnDesc =>
      'See an outfit on you before wearing it.';

  @override
  String get featureProfileAccount => 'Account';

  @override
  String get featureProfileAppearance => 'Theme & appearance';

  @override
  String get featureProfileColorAnalysis => 'Color analysis';

  @override
  String get featureProfileColorAnalysisDesc =>
      'Discover the color palette that suits you best.';

  @override
  String get featureProfileFamily => 'Family';

  @override
  String get featureProfileFamilyDesc =>
      'Manage family members\' closets separately and safely.';

  @override
  String get featureProfilePermissions => 'Permissions';

  @override
  String get featureProfilePremium => 'Premium';

  @override
  String get featureProfilePremiumDesc =>
      'Extra quota for advanced AI and intensive analysis.';

  @override
  String get featureProfilePrivacy => 'Privacy & data';

  @override
  String get featureProfileSettings => 'Settings';

  @override
  String get featureProfileSizes => 'My sizes';

  @override
  String get featureProfileSizesDesc =>
      'Keep your measurements and brand sizes.';

  @override
  String get featureProfileStatsAdvanced => 'Closet health score';

  @override
  String get featureProfileStatsAdvancedDesc =>
      'Measure your closet\'s balance and usage efficiency.';

  @override
  String get featureProfileStatsBasic => 'Closet insights';

  @override
  String get featureProfileStatsBasicDesc => 'Usage and cost overview';

  @override
  String get featureProfileStyleAdvanced => 'Advanced style profile';

  @override
  String get featureProfileStyleAdvancedDesc =>
      'More accurate suggestions from body shape, color and style preferences.';

  @override
  String get featureProfileStyleBasic => 'My style profile';

  @override
  String get featureProfileSupport => 'Support';

  @override
  String get featureProfileSync => 'Cloud sync';

  @override
  String get featureProfileSyncDesc =>
      'Securely sync your closet across devices.';

  @override
  String get featureShopping => 'Shopping list';

  @override
  String get featureShoppingAdd => 'Add to list';

  @override
  String get featureShoppingAnalyze => 'Analyze before buying';

  @override
  String get featureShoppingAnalyzeDesc =>
      'See how many outfits an item would create with your closet before you buy.';

  @override
  String get featureShoppingDesc => 'Plan your needs and wishes.';

  @override
  String get featureShoppingItem => 'List item';

  @override
  String get featureSpecialEvents => 'Special events';

  @override
  String get featureSpecialEventsDesc =>
      'Plan outfits for weddings, meetings and other events.';

  @override
  String get featureStyleChat => 'Style assistant';

  @override
  String get featureStyleChatDesc =>
      'Ask by text or voice and get answers based on your closet.';

  @override
  String get featureStyleWorldAdvice => 'Style advice';

  @override
  String get featureStyleWorldAdviceDesc =>
      'Ask the community for feedback in a moderated way.';

  @override
  String get featureStyleWorldAffiliate => 'Product links';

  @override
  String get featureStyleWorldAffiliateDesc =>
      'Clearly disclosed links to products in posts.';

  @override
  String get featureStyleWorldBadges => 'Badges';

  @override
  String get featureStyleWorldBadgesDesc =>
      'Earn badges for your contributions.';

  @override
  String get featureStyleWorldBattles => 'Outfit battles';

  @override
  String get featureStyleWorldBattlesDesc =>
      'Two outfits face off; the community decides.';

  @override
  String get featureStyleWorldBrands => 'Brand profiles';

  @override
  String get featureStyleWorldBrandsDesc => 'Explore brands\' collections.';

  @override
  String get featureStyleWorldBudget => 'Budget & style adapt';

  @override
  String get featureStyleWorldBudgetDesc =>
      'Adapt a look to your budget and style.';

  @override
  String get featureStyleWorldChallenges => 'Challenges';

  @override
  String get featureStyleWorldChallengesDesc => 'Join themed style challenges.';

  @override
  String get featureStyleWorldClubs => 'Style clubs';

  @override
  String get featureStyleWorldClubsDesc => 'Communities with shared interests.';

  @override
  String get featureStyleWorldCollab => 'Collab outfit';

  @override
  String get featureStyleWorldCollabDesc =>
      'Create an outfit together with a friend.';

  @override
  String get featureStyleWorldCollections => 'Collections';

  @override
  String get featureStyleWorldCollectionsDesc =>
      'Save outfits you love into collections.';

  @override
  String get featureStyleWorldCreator => 'Creator insights';

  @override
  String get featureStyleWorldCreatorDesc =>
      'See reach and engagement of your posts.';

  @override
  String get featureStyleWorldDesc =>
      'Share outfits, get inspired and recreate looks with your own closet.';

  @override
  String get featureStyleWorldFollowing => 'Following';

  @override
  String get featureStyleWorldFollowingDesc => 'Posts from people you follow.';

  @override
  String get featureStyleWorldGlobal => 'Global explore settings';

  @override
  String get featureStyleWorldGlobalDesc =>
      'Choose local or global trends by country, season and currency.';

  @override
  String get featureStyleWorldLineage => 'Outfit lineage';

  @override
  String get featureStyleWorldLineageDesc =>
      'Follow how an outfit has been reinterpreted.';

  @override
  String get featureStyleWorldPost => 'Post';

  @override
  String get featureStyleWorldPostDesc =>
      'Outfit details, pieces and comments.';

  @override
  String get featureStyleWorldPrivacy => 'Social privacy';

  @override
  String get featureStyleWorldPrivacyDesc => 'You decide who can see you.';

  @override
  String get featureStyleWorldPublish => 'Publish';

  @override
  String get featureStyleWorldPublishDesc =>
      'Share your outfit safely with only the details you choose.';

  @override
  String get featureStyleWorldRemix => 'Remix';

  @override
  String get featureStyleWorldRemixDesc =>
      'Reinterpret a post with your own closet.';

  @override
  String get featureStyleWorldReport => 'Report & block';

  @override
  String get featureStyleWorldReportDesc =>
      'Report inappropriate content and block people.';

  @override
  String get featureStyleWorldSearch => 'Explore search';

  @override
  String get featureStyleWorldSearchDesc =>
      'Search outfits by color, style and budget.';

  @override
  String get featureStyleWorldTrends => 'Trends';

  @override
  String get featureStyleWorldTrendsDesc => 'The community\'s standout styles.';

  @override
  String get featureStyleWorldTryOn => 'Try a post on';

  @override
  String get featureStyleWorldTryOnDesc =>
      'See a look you like on you virtually.';

  @override
  String get featureStyleWorldUser => 'User profile';

  @override
  String get featureStyleWorldUserDesc =>
      'Posts, collections and follow lists.';

  @override
  String get featureStyleWorldWardrobeMatch => 'Explore with my closet';

  @override
  String get featureStyleWorldWardrobeMatchDesc =>
      'See posts you can recreate with pieces you own.';

  @override
  String get featureTravel => 'Packing';

  @override
  String get featureTravelDesc =>
      'Build a packing list based on your trip length.';

  @override
  String get featureWardrobeAdd => 'Add item';

  @override
  String get featureWardrobeAddDesc => 'Add quickly with a photo';

  @override
  String get featureWardrobeArchive => 'Archive';

  @override
  String get featureWardrobeArchiveDesc =>
      'Manage pieces you no longer use in a separate archive.';

  @override
  String get featureWardrobeBatch => 'Batch add';

  @override
  String get featureWardrobeCapsule => 'Capsule wardrobe';

  @override
  String get featureWardrobeCapsuleDesc =>
      'Build a small selection that creates many outfits.';

  @override
  String get featureWardrobeCareAdvanced => 'Advanced care';

  @override
  String get featureWardrobeCareAdvancedDesc =>
      'Washing instructions and care reminders.';

  @override
  String get featureWardrobeCareBasic => 'Care & laundry';

  @override
  String get featureWardrobeChallenges => 'Closet challenges';

  @override
  String get featureWardrobeChallengesDesc =>
      'Fun challenges to wear forgotten pieces.';

  @override
  String get featureWardrobeFilter => 'Filters';

  @override
  String get featureWardrobeImport => 'Import';

  @override
  String get featureWardrobeImportDesc =>
      'Bring in your closet from other sources.';

  @override
  String get featureWardrobeItem => 'Item details';

  @override
  String get featureWardrobeItemEdit => 'Edit item';

  @override
  String get featureWardrobeLocations => 'Closet locations';

  @override
  String get featureWardrobeLocationsDesc =>
      'Manage multiple closets and locations separately.';

  @override
  String get featureWardrobeOptimize => 'Closet optimization';

  @override
  String get featureWardrobeOptimizeDesc =>
      'Discover rarely used and missing pieces.';

  @override
  String get featureWelcomeAuth => 'Welcome';

  @override
  String get featureWelcomeLanguage => 'Language';

  @override
  String get garment2Location => 'Location (wardrobe/home/storage)';

  @override
  String get garment2Material => 'Material';

  @override
  String get garment2MaterialHint => 'e.g. cotton, wool, linen';

  @override
  String get garment2SizeSystem => 'Size system (optional)';

  @override
  String get healthCOutfits => 'Outfit potential';

  @override
  String get healthCUnique => 'Uniqueness';

  @override
  String get healthCUsage => 'Usage';

  @override
  String get healthCVariety => 'Variety';

  @override
  String healthDOutfits(Object count, Object full) {
    return '$count valid outfits ($full or more = full score)';
  }

  @override
  String healthDUnique(Object dupes) {
    return '$dupes near-identical items (same type, colour and pattern)';
  }

  @override
  String healthDUsage(Object active, Object worn) {
    return '$worn of $active active items worn in the last 90 days.';
  }

  @override
  String healthDUsageInsufficient(
    Object days,
    Object minDays,
    Object minWears,
    Object wears,
  ) {
    return 'Not enough data: $days days of history, $wears records (needs at least $minDays days and $minWears records).';
  }

  @override
  String healthDVariety(Object families, Object slots) {
    return 'Core slots: $slots/4 · colour families: $families';
  }

  @override
  String get healthFormula =>
      'Formula: 100 × (0.40 Usage + 0.20 Variety + 0.25 Outfits + 0.15 Uniqueness). Components without enough data are left out and the weights are rescaled.';

  @override
  String healthNotEnough(Object count, Object min) {
    return 'At least $min active items are needed for a score (currently $count).';
  }

  @override
  String get healthNotPerson =>
      'This score only measures how functional your wardrobe is; it never rates you, your body or your looks.';

  @override
  String get healthPartial =>
      'Usage data is insufficient, so the score uses the other components.';

  @override
  String healthScoreLabel(Object score) {
    return 'Health score $score out of 100';
  }

  @override
  String get healthTitle => 'Wardrobe Health Score';

  @override
  String get homeDayNone => 'No plan';

  @override
  String get homeGreeting => 'What should I wear today?';

  @override
  String get homeGuideBody =>
      'Your closet is empty. Let\'s start in three steps:';

  @override
  String get homeGuideStep1 => 'Add your first item';

  @override
  String get homeGuideStep1Desc => 'Take a photo or pick from your gallery.';

  @override
  String get homeGuideStep2 => 'Add several at once';

  @override
  String get homeGuideStep2Desc => 'Process multiple photos in one go.';

  @override
  String get homeGuideStep3 => 'Create your first outfit';

  @override
  String get homeGuideStep3Desc =>
      'Combine pieces and plan them in the calendar.';

  @override
  String get homeGuideTitle => 'Getting started';

  @override
  String get homeOutfitUnnamed => 'Untitled outfit';

  @override
  String get homePlanToday => 'Plan today';

  @override
  String get homePlanned => 'Planned';

  @override
  String get homeQuickAdd => 'Quick add';

  @override
  String get homeTodayNone => 'No outfit planned for today.';

  @override
  String get homeTodayOutfit => 'Today\'s outfit';

  @override
  String get homeTools => 'Tools';

  @override
  String homeUnread(Object count) {
    return '$count unread notifications';
  }

  @override
  String get homeWeek => 'This week';

  @override
  String homeWeekSummary(Object planned, Object worn) {
    return '$planned days planned, $worn worn';
  }

  @override
  String get homeWorn => 'Worn';

  @override
  String importApply(Object count) {
    return 'Import $count records';
  }

  @override
  String importDone(Object count) {
    return 'Import complete: $count records added.';
  }

  @override
  String get importErrorFormat =>
      'This file isn’t in this app’s export format.';

  @override
  String get importErrorNewer =>
      'The file comes from a newer version of the app. Please update the app first.';

  @override
  String get importErrorNotJson => 'The file isn’t valid JSON.';

  @override
  String get importErrorRead => 'The file couldn’t be read.';

  @override
  String get importIntro =>
      'Import an export file (JSON) created by this app. Records that already exist aren’t added twice.';

  @override
  String get importInvalid => 'This file can’t be imported';

  @override
  String importMissingPhotos(Object count) {
    return '$count photos weren’t found on this device; those items are added without photos.';
  }

  @override
  String get importNothing => 'No new records to add';

  @override
  String get importOnDevice => 'Exports on this device';

  @override
  String get importPhotosNote =>
      'Photos aren’t included in the export file. If a photo isn’t on this device, the item is added without one. Reminders aren’t recreated; importing from other apps or websites isn’t supported.';

  @override
  String get importPickFile => 'Choose file';

  @override
  String importPreview(Object source) {
    return 'Preview: $source';
  }

  @override
  String get importRemindersNote =>
      'Plan reminders aren’t imported; set them again in the calendar if needed.';

  @override
  String importSkipped(Object count) {
    return '$count records already existed and were skipped.';
  }

  @override
  String get importTGarments => 'Clothes';

  @override
  String get importTLocations => 'Locations';

  @override
  String get importTOther => 'Other records';

  @override
  String get importTOutfits => 'Outfits';

  @override
  String get importTPlans => 'Calendar plans';

  @override
  String get importTShopping => 'Shopping items';

  @override
  String get importTWears => 'Wear records';

  @override
  String get inspoAddPiece => 'Add piece';

  @override
  String get inspoCategoryOnly =>
      'Matched by category only because no colour was given.';

  @override
  String get inspoConfirmPiece => 'Confirm piece';

  @override
  String get inspoDoIHave => 'Do I have this look in my wardrobe?';

  @override
  String get inspoEdit => 'Edit inspiration';

  @override
  String get inspoEmptyBody =>
      'Add a photo or screenshot of a look you like and mark the pieces in it; we will check whether your wardrobe has similar ones.';

  @override
  String get inspoEmptyError => 'Add a photo, a note or at least one piece.';

  @override
  String get inspoEmptyTitle => 'Your inspiration board is empty';

  @override
  String inspoHaveCount(Object have, Object total) {
    return 'Similar to $have of $total pieces';
  }

  @override
  String get inspoLink => 'Source link';

  @override
  String inspoMissing(Object count) {
    return 'Missing pieces ($count)';
  }

  @override
  String get inspoMissingToShopping => 'Add missing pieces to the wish list';

  @override
  String get inspoNew => 'Add inspiration';

  @override
  String get inspoNoPieces => 'No pieces marked';

  @override
  String get inspoNoPiecesHelp =>
      'Mark the pieces in the image first to compare.';

  @override
  String get inspoNotFound =>
      'This inspiration could not be found or was deleted.';

  @override
  String get inspoNote => 'Note';

  @override
  String get inspoPhotoAdd => 'Add photo or screenshot';

  @override
  String get inspoPhotoChange => 'Change photo';

  @override
  String get inspoPhotoNote =>
      'The photo is stored only on this device. Save images that belong to others only for personal inspiration.';

  @override
  String get inspoPieces => 'Pieces in the image';

  @override
  String get inspoPiecesNote =>
      'The app has no automatic piece recognition. You mark the pieces you see with a category and colour.';

  @override
  String get inspoResultComplete => 'You have a similar piece for every item.';

  @override
  String inspoResultPartial(Object have, Object total) {
    return 'You have something similar for $have of $total pieces.';
  }

  @override
  String get inspoShoppingNote => 'Added from the inspiration board';

  @override
  String get inspoUntitled => 'Inspiration';

  @override
  String get journalAdd => 'Add to journal';

  @override
  String get journalDeleteMessage =>
      'The entry and its photo are deleted from this device.';

  @override
  String get journalDeleteTitle => 'Delete this entry?';

  @override
  String get journalEmptyMessage =>
      'Save the outfits you wore with photos and notes.';

  @override
  String get journalEmptyTitle => 'Your journal is empty';

  @override
  String get journalFilterNone => 'No entries match this filter.';

  @override
  String get journalFilterPhoto => 'With photo';

  @override
  String get journalNeedContent => 'Add an outfit, a photo or a note.';

  @override
  String get journalOutfitOptional => 'Pick an outfit (optional)';

  @override
  String get journalPhotoCamera => 'With camera';

  @override
  String get journalPhotoConfirmMessage =>
      'The photo is stored only in your journal on this device.';

  @override
  String get journalPhotoConfirmTitle => 'Add this photo?';

  @override
  String get journalPhotoFailed =>
      'The photo couldn\'t be processed. Try another one.';

  @override
  String get journalPhotoGallery => 'From gallery';

  @override
  String get journalPhotoNote =>
      'Only the image you pick is used; the system photo picker is used and no gallery access is requested.';

  @override
  String get journalPrivate =>
      'Your journal is private: it stays on this device and isn\'t shared.';

  @override
  String get locationsAdd => 'Add location';

  @override
  String get locationsAll => 'All';

  @override
  String get locationsAssign => 'Move clothes here';

  @override
  String locationsAssignTitle(Object name) {
    return 'Move to $name';
  }

  @override
  String locationsAssigned(Object count) {
    return '$count items moved.';
  }

  @override
  String get locationsDefault => 'default';

  @override
  String locationsDeleteBody(Object count, Object target) {
    return 'The $count items here will move to “$target”.';
  }

  @override
  String get locationsDeleteTitle => 'Delete location?';

  @override
  String locationsDeleted(Object count) {
    return 'Location deleted, $count items moved.';
  }

  @override
  String get locationsIntro =>
      'Organise your clothes by wardrobe, home and storage. If you delete a location, its items move to the default wardrobe; no clothes are deleted.';

  @override
  String get locationsKindCloset => 'Wardrobe';

  @override
  String get locationsKindHome => 'Other home';

  @override
  String get locationsKindStorage => 'Storage';

  @override
  String get locationsMoveDown => 'Move down';

  @override
  String get locationsMoveUp => 'Move up';

  @override
  String get locationsName => 'Location name';

  @override
  String get locationsShowInWardrobe => 'Show in wardrobe';

  @override
  String get moodBold => 'Bold';

  @override
  String get moodBoldDesc => 'Strong colours and patterns.';

  @override
  String get moodClassic => 'Classic';

  @override
  String get moodClassicDesc => 'Neutral colours and smart pieces.';

  @override
  String get moodEnergetic => 'Energetic';

  @override
  String get moodEnergeticDesc => 'Vivid, bright colours.';

  @override
  String get moodIntro =>
      'How do you want to feel today? Your choice guides the suggestions; it doesn\'t label you.';

  @override
  String get moodMinimal => 'Minimal';

  @override
  String get moodMinimalDesc => 'Plain, neutral and pared back.';

  @override
  String get moodNote =>
      'Mood only adds points based on colours and item types.';

  @override
  String get moodRelaxed => 'Relaxed';

  @override
  String get moodRelaxedDesc => 'Casual, comfortable pieces.';

  @override
  String get moodRomantic => 'Romantic';

  @override
  String get moodRomanticDesc => 'Soft tones, florals and flowing pieces.';

  @override
  String get moodSporty => 'Sporty';

  @override
  String get moodSportyDesc => 'Pieces that let you move.';

  @override
  String get moodTitle => 'Mood';

  @override
  String get notifChannelReminders => 'Reminders';

  @override
  String get notifChannelRemindersDesc =>
      'Outfit plan and daily style reminders';

  @override
  String get notifClear => 'Clear all';

  @override
  String get notifClearConfirm =>
      'All notifications will be removed from this device.';

  @override
  String get notifEmptyBody =>
      'Plan reminders and app messages appear here. Nothing is sent unless you allow notifications.';

  @override
  String get notifEmptyTitle => 'No notifications';

  @override
  String get notifMarkAllRead => 'Mark all as read';

  @override
  String get notifMenu => 'Notification options';

  @override
  String get notifReminderSettings => 'Reminder settings';

  @override
  String get occasionDaily => 'Everyday';

  @override
  String get occasionHome => 'Home';

  @override
  String get occasionSpecial => 'Special occasion';

  @override
  String get occasionSport => 'Sport';

  @override
  String get occasionWork => 'Work';

  @override
  String get onbAuthGuest => 'Continue as guest';

  @override
  String get onbAuthGuestNote =>
      'In guest mode your closet is stored only on this device. If you create an account later, you can transfer it safely.';

  @override
  String get onbAuthSubtitle =>
      'Membership is free. You can also use the app without an account.';

  @override
  String get onbAuthTitle => 'Welcome!';

  @override
  String get onbGenderFemale => 'Woman';

  @override
  String get onbGenderMale => 'Man';

  @override
  String get onbGenderNeutral => 'Neutral';

  @override
  String get onbGenderNone => 'Prefer not to say';

  @override
  String get onbLanguageSubtitle => 'You can change it later in Settings.';

  @override
  String get onbLanguageTitle => 'Choose your language';

  @override
  String get onbPage1Body =>
      'Add clothes with a photo and organize them by category, color and status.';

  @override
  String get onbPage1Title => 'Your closet in your pocket';

  @override
  String get onbPage2Body =>
      'Combine pieces yourself or get suggestions based on explainable rules.';

  @override
  String get onbPage2Title => 'Build your outfits';

  @override
  String get onbPage3Body =>
      'Plan outfits in the calendar, confirm when worn and see your real usage.';

  @override
  String get onbPage3Title => 'Plan your week';

  @override
  String onbPageOf(Object n, Object total) {
    return 'Page $n of $total';
  }

  @override
  String get onbStart => 'Get started';

  @override
  String get onbStyleGender => 'Gender (optional)';

  @override
  String get onbStyleGenderNote =>
      'Only suggests a default look. No category is ever hidden; you can change the look at any time.';

  @override
  String get onbStyleIntro =>
      'All of this is optional and stored only on this device. It is used to tailor suggestions and appearance to you.';

  @override
  String get optimizeDays => 'days';

  @override
  String optimizeInsufficient(Object days, Object threshold) {
    return 'Your history covers $days days, which isn’t enough yet for a $threshold-day threshold. Results aren’t conclusive.';
  }

  @override
  String get optimizeIntro =>
      'See clothes you haven’t worn in a while, based on your real wear records, and add them to a donate, sell or repair list if you want.';

  @override
  String optimizeLastWorn(Object date, Object days) {
    return 'Last worn: $date ($days days ago)';
  }

  @override
  String optimizeNeverWorn(Object days) {
    return 'No wear records · in your wardrobe for $days days';
  }

  @override
  String get optimizeNotAnOrder =>
      'These are only suggestions; you don’t need to delete or buy anything.';

  @override
  String optimizeThreshold(Object days) {
    return '$days days';
  }

  @override
  String get optimizeThresholdCustom => 'Custom';

  @override
  String optimizeTooNew(Object count) {
    return '$count newer items aren’t evaluated yet.';
  }

  @override
  String optimizeUnusedSummary(Object count, Object days) {
    return 'Not worn for $days days: $count items.';
  }

  @override
  String get optimizeUnusedTitle => 'Unused clothes';

  @override
  String get outfitAddAccessory => 'Add accessory';

  @override
  String get outfitChoose => 'Choose an item';

  @override
  String get outfitCopy => 'Copy';

  @override
  String get outfitDeleteMessage =>
      'Your items stay in your closet. Past calendar plans are kept.';

  @override
  String get outfitDeleteTitle => 'Delete outfit?';

  @override
  String get outfitHistory => 'Wear history';

  @override
  String get outfitHistoryEmpty => 'This outfit hasn\'t been worn yet.';

  @override
  String get outfitModeOnePiece => 'One piece';

  @override
  String get outfitModeSeparates => 'Top + bottom';

  @override
  String get outfitMore => 'More actions';

  @override
  String get outfitMoveDown => 'Move down';

  @override
  String get outfitMoveUp => 'Move up';

  @override
  String get outfitName => 'Outfit name';

  @override
  String get outfitNameHint => 'e.g. Monday office';

  @override
  String get outfitNoAccessories => 'No accessories added (optional).';

  @override
  String get outfitNotFound => 'Outfit not found';

  @override
  String get outfitNote => 'Note';

  @override
  String get outfitPickGarment => 'Choose an item';

  @override
  String get outfitPickerEmpty => 'No items for this slot';

  @override
  String get outfitPickerEmptyHint =>
      'Add items to your closet or show all categories.';

  @override
  String get outfitPickerShowAll => 'Show all categories';

  @override
  String get outfitPieces => 'Items';

  @override
  String outfitPiecesCount(Object count) {
    return '$count items';
  }

  @override
  String get outfitPlanToCalendar => 'Plan on calendar';

  @override
  String get outfitRemovedFromCloset => 'Removed from closet';

  @override
  String get outfitSaved => 'Outfit saved';

  @override
  String get outfitUnnamedGarment => 'Unnamed item';

  @override
  String get outfitUntitled => 'Untitled outfit';

  @override
  String get outfitValidationDuplicate => 'The same item cannot be used twice.';

  @override
  String get outfitValidationNeedBase =>
      'Choose a top and a bottom, or a one-piece (dress, jumpsuit, suit).';

  @override
  String get outfitValidationNeedBottom =>
      'A top is selected; please also choose a bottom.';

  @override
  String get outfitValidationNeedTop =>
      'A bottom is selected; please also choose a top.';

  @override
  String outfitWarningNotClean(Object items) {
    return 'These items aren\'t ready to wear right now: $items. You can still save.';
  }

  @override
  String get outfitWornToday => 'Wore it today';

  @override
  String get outfitWornTodayDone => 'Recorded as worn today';

  @override
  String get outfitWornTodayUndo => 'Worn today · undo';

  @override
  String get outfitsEmptyFavTitle => 'No favorite outfits';

  @override
  String get outfitsEmptyMessage =>
      'Create your first outfit from your closet or get a suggestion.';

  @override
  String get outfitsEmptyTitle => 'No outfits yet';

  @override
  String get outfitsModes => 'Outfit modes';

  @override
  String get outfitsMoreModes => 'More outfit tools';

  @override
  String get outfitsSaved => 'Saved outfits';

  @override
  String get packingEssCharger => 'Charger';

  @override
  String get packingEssGloves => 'Gloves';

  @override
  String get packingEssRainLayer => 'Rain jacket';

  @override
  String get packingEssSleepwear => 'Sleepwear';

  @override
  String get packingEssSocks => 'Socks (pairs)';

  @override
  String get packingEssSwimwear => 'Swimwear';

  @override
  String get packingEssThermal => 'Thermal base layer';

  @override
  String get packingEssToiletries => 'Toiletries bag';

  @override
  String get packingEssUmbrella => 'Umbrella';

  @override
  String get packingEssUnderwear => 'Underwear';

  @override
  String get patternChecked => 'Checked';

  @override
  String get patternDotted => 'Polka dot';

  @override
  String get patternFloral => 'Floral';

  @override
  String get patternOther => 'Other';

  @override
  String get patternPrinted => 'Printed';

  @override
  String get patternSolid => 'Solid';

  @override
  String get patternStriped => 'Striped';

  @override
  String get permCamera => 'Camera';

  @override
  String get permCameraBody =>
      'Requested only when you choose to take a clothing photo.';

  @override
  String get permGranted => 'Allowed';

  @override
  String get permIntro =>
      'Permissions are requested only when you use the related feature and can be changed any time in system settings.';

  @override
  String get permLocation => 'Location';

  @override
  String get permLocationBody =>
      'Location permission is not used in this version.';

  @override
  String get permNotGranted => 'Not allowed';

  @override
  String get permNotifications => 'Notifications';

  @override
  String get permNotificationsBody =>
      'Requested only when you turn on plan reminders.';

  @override
  String get permPhotos => 'Photo picker';

  @override
  String get permPhotosBody =>
      'The system photo picker is used; no full gallery access is requested. Only photos you select are copied into the app.';

  @override
  String get pickerEmpty => 'No clothes to choose from.';

  @override
  String pickerMax(Object count) {
    return 'You can select up to $count pieces.';
  }

  @override
  String pickerSelected(Object count) {
    return '$count selected';
  }

  @override
  String get pollAnonymous => 'Anonymous voting';

  @override
  String get pollAnonymousHelp =>
      'When on, not even you can see who voted for what; only totals are shown.';

  @override
  String get pollAnonymousOn => 'This poll is anonymous.';

  @override
  String get pollClose => 'End poll now';

  @override
  String get pollClosed => 'Poll ended';

  @override
  String get pollCreate => 'Start poll';

  @override
  String get pollCreated => 'Poll started.';

  @override
  String pollDays(Object n) {
    return '$n days';
  }

  @override
  String get pollDelete => 'Delete poll';

  @override
  String get pollDeleteBody =>
      'The poll and its results are permanently deleted.';

  @override
  String get pollDuration => 'Duration';

  @override
  String get pollErrorDuration => 'Duration must be shorter than 14 days.';

  @override
  String get pollErrorInvitees => 'Invite at least one person (up to 50).';

  @override
  String get pollErrorOptions => 'Choose between 2 and 4 outfits.';

  @override
  String get pollErrorTitle => 'Enter a title (up to 120 characters).';

  @override
  String get pollIntro =>
      'Pick 2–4 of your outfits and let family members vote on which one to wear. Each person votes once.';

  @override
  String get pollInvited => 'Polls you’re invited to';

  @override
  String get pollInvitedEmpty => 'No polls have invited you.';

  @override
  String get pollInvitees => 'Who should vote?';

  @override
  String get pollMine => 'Your polls';

  @override
  String get pollMineEmpty => 'You haven’t started a poll yet.';

  @override
  String get pollNeedOutfits => 'You need at least 2 saved outfits for a poll.';

  @override
  String get pollNew => 'New poll';

  @override
  String get pollNoPeople =>
      'No family members to invite. Add someone first in Profile > Family.';

  @override
  String get pollNoPhotos =>
      'No photos are added to the poll; only the outfit and item names are shared.';

  @override
  String pollOpenUntil(Object time) {
    return 'Open until $time';
  }

  @override
  String get pollPickOutfits => 'Choose outfits (2–4)';

  @override
  String get pollResultsPending =>
      'Results are calculated by the server when the poll ends.';

  @override
  String pollResultsTotal(Object n) {
    return 'Total votes: $n';
  }

  @override
  String get pollTitle => 'Question';

  @override
  String get pollVote => 'Vote for this';

  @override
  String get pollVoted => 'Your vote was recorded.';

  @override
  String pollVotes(Object n) {
    return '$n votes';
  }

  @override
  String get pollYourVote => 'Your vote';

  @override
  String get premiumActivated =>
      'Premium was verified by the server and is active.';

  @override
  String get premiumBuy => 'Subscribe';

  @override
  String get premiumErrNetwork =>
      'No connection; the purchase will be verified later.';

  @override
  String get premiumErrNotConfigured =>
      'Subscription verification isn\'t set up on the server in this version.';

  @override
  String get premiumErrOtherAccount =>
      'This purchase is linked to another account.';

  @override
  String get premiumErrSignIn => 'Sign in to purchase or restore.';

  @override
  String get premiumErrStore => 'The store transaction couldn\'t be completed.';

  @override
  String get premiumErrUnknownProduct => 'This product isn\'t recognised.';

  @override
  String get premiumErrVerify =>
      'The purchase couldn\'t be verified; Premium wasn\'t turned on. The store will resend it.';

  @override
  String get premiumFreeForever =>
      'Adding clothes and outfits, the calendar, basic stats, the shopping list and every on-device feature are free and unlimited.';

  @override
  String get premiumManage => 'Manage / cancel subscription';

  @override
  String get premiumNotActive =>
      'The purchase was recorded but the subscription isn\'t active right now.';

  @override
  String get premiumNoteAdult =>
      'Purchases are made only through an adult\'s account.';

  @override
  String get premiumNoteData =>
      'If Premium ends your data isn\'t deleted; you can still view and export it, only new paid actions stop.';

  @override
  String get premiumNoteNoAds => 'There are no ads in the app.';

  @override
  String get premiumPending =>
      'Your payment is pending. Premium won\'t turn on until the store confirms it.';

  @override
  String get premiumRestore => 'Restore purchases';

  @override
  String get premiumRestored =>
      'Your subscription status was refreshed from the server.';

  @override
  String get premiumSignIn =>
      'Subscribing needs an account. As a guest you can keep using every free feature.';

  @override
  String get premiumStatusActive => 'Premium is active';

  @override
  String get premiumStatusFree => 'Free plan';

  @override
  String get premiumStoreTerms =>
      'Price, trial period and renewal terms are shown by the store on the payment screen. You can cancel any time in the store.';

  @override
  String get premiumStoreUnavailable =>
      'Subscription products can\'t be loaded from the store right now or aren\'t configured in this version. No price is shown and nothing can be bought.';

  @override
  String get premiumTableChat => 'AI style chat';

  @override
  String get premiumTableFree => 'Free';

  @override
  String premiumTableLimits(Object d, Object m) {
    return '$d/day · $m/month';
  }

  @override
  String get premiumTableLocal => 'On-device features';

  @override
  String get premiumTableNote =>
      'Server limits come from the server configuration and may change; your current remaining quota is shown in each feature.';

  @override
  String get premiumTablePremium => 'Premium';

  @override
  String get premiumTableRecognition => 'Server clothing recognition';

  @override
  String get premiumTableTryOn => 'Virtual try-on';

  @override
  String get premiumTableUnlimitedLocal => 'Free';

  @override
  String get privacyAccountBody =>
      'If you create an account, only identity data (email, verification status) is kept in the authentication service (Firebase Authentication). In guest mode nothing is sent to a server.';

  @override
  String get privacyAccountTitle => 'Account data';

  @override
  String get privacyAiBody =>
      'Your photos and closet are never sent to any AI service or analytics tool. Color and category suggestions run on the device. Cloud and AI features will later require your separate consent.';

  @override
  String get privacyAiTitle => 'AI and analytics';

  @override
  String get privacyDeleteLocal => 'Delete local data';

  @override
  String get privacyDeleteLocalBody =>
      'All clothes, photos, outfits, plans and lists of the active profile on this device are deleted. Your account is not deleted.';

  @override
  String get privacyDeleteLocalConfirm =>
      'This cannot be undone. You may want to export your data first.';

  @override
  String get privacyDeleteLocalDone => 'Local data deleted.';

  @override
  String get privacyExport => 'Export my data';

  @override
  String get privacyExportBody =>
      'All your records are prepared as a readable JSON file and the share menu opens.';

  @override
  String get privacyExportFailed => 'The export could not be created.';

  @override
  String get privacyExportPhotos => 'Include photos';

  @override
  String get privacyExportReady => 'Export file is ready.';

  @override
  String get privacyExportSubject => 'ClosetNexa data export';

  @override
  String get privacyFullPolicy => 'Full privacy policy';

  @override
  String get privacyPhotosBody =>
      'Photos are kept in the app\'s private folder; location (EXIF) data is removed when saved. No general gallery access is requested; only photos you pick are used.';

  @override
  String get privacyPhotosTitle => 'Photos';

  @override
  String get privacyRightsBody =>
      'You can export your data, delete local data on this device and permanently delete your account.';

  @override
  String get privacyRightsTitle => 'You are in control';

  @override
  String get privacyWhereBody =>
      'In this version your closet, outfits, plans, shopping list and style preferences are stored only on this device. There is no cloud sync yet.';

  @override
  String get privacyWhereTitle => 'Where is your data?';

  @override
  String get profileFavoriteColors => 'Favorite colors';

  @override
  String get profileGuest => 'Guest';

  @override
  String get profileGuestNote => 'Your data is only on this device.';

  @override
  String get profileNotVerified => 'Email not verified';

  @override
  String get profileSectionAccount => 'Account';

  @override
  String get profileSectionAnalysis => 'Insights';

  @override
  String get profileSectionFamily => 'Family';

  @override
  String get profileSectionPremium => 'Premium';

  @override
  String get profileSectionPrivacy => 'Privacy & permissions';

  @override
  String get profileSectionSettings => 'Settings';

  @override
  String get profileSectionStyle => 'Style';

  @override
  String get profileSectionSupport => 'Support';

  @override
  String get profileSignedIn => 'Signed in';

  @override
  String get profileSizeBottom => 'Bottom size';

  @override
  String get profileSizeBottomHelp =>
      'For what you wear below the waist: trousers, jeans, skirts and shorts. For jeans you can enter waist/length (30/32).';

  @override
  String get profileSizeBottomHint => 'e.g. M, 38 or 30/32';

  @override
  String get profileSizeShoe => 'Shoe size';

  @override
  String get profileSizeShoeHelp => 'Your size for shoes, boots and sneakers.';

  @override
  String get profileSizeShoeHint => 'e.g. 8 or 42.5';

  @override
  String get profileSizeTop => 'Top size';

  @override
  String get profileSizeTopHelp =>
      'For what you wear above the waist: T-shirts, shirts, blouses, sweaters, jackets and coats.';

  @override
  String get profileSizeTopHint => 'e.g. M or 38';

  @override
  String get profileSizes => 'Sizes';

  @override
  String get profileStyleTags => 'My style';

  @override
  String get profileTagBohemian => 'Bohemian';

  @override
  String get profileTagBusiness => 'Business';

  @override
  String get profileTagCasual => 'Casual';

  @override
  String get profileTagClassic => 'Classic';

  @override
  String get profileTagElegant => 'Elegant';

  @override
  String get profileTagMinimal => 'Minimal';

  @override
  String get profileTagRomantic => 'Romantic';

  @override
  String get profileTagSporty => 'Sporty';

  @override
  String get profileTagStreetwear => 'Streetwear';

  @override
  String get profileTagVintage => 'Vintage';

  @override
  String quotaDay(Object n) {
    return '$n left today';
  }

  @override
  String quotaMonth(Object n) {
    return '$n left this month';
  }

  @override
  String quotaReset(Object date) {
    return 'Renews: $date';
  }

  @override
  String get quotaUnknown => 'Remaining quota not known yet';

  @override
  String get ruleAccessoryAdded =>
      'An accessory that keeps the color harmony was added.';

  @override
  String get ruleAlreadySaved => 'Already saved';

  @override
  String get ruleAnchor => 'Includes your fixed item.';

  @override
  String get ruleClean => 'All items are clean and ready to wear.';

  @override
  String get ruleColorAllNeutral => 'All-neutral colors always work together.';

  @override
  String get ruleColorAnalogous =>
      'Neighboring (analogous) colors on the color wheel.';

  @override
  String get ruleColorClash => 'These two accent colors clash.';

  @override
  String get ruleColorComplementary =>
      'Opposite (complementary) colors on the color wheel.';

  @override
  String get ruleColorMonochromeWithNeutrals =>
      'One color family balanced with neutrals.';

  @override
  String get ruleColorTooMany => 'More than two accent colors.';

  @override
  String get ruleFresh => 'You haven\'t worn these items yet.';

  @override
  String ruleMissingAnchorNotClean(Object status) {
    return 'Your fixed item isn\'t ready to wear ($status).';
  }

  @override
  String get ruleMissingAnchorUnavailable =>
      'Your fixed item is no longer in your closet.';

  @override
  String get ruleMissingBase =>
      'A clean top + bottom or a one-piece is needed.';

  @override
  String get ruleMissingColor =>
      'Suitable items exist, but their colors don\'t form a harmonious outfit.';

  @override
  String ruleMissingDirty(Object slot) {
    return 'All items are dirty, in the wash or in repair: $slot.';
  }

  @override
  String ruleMissingNone(Object slot) {
    return 'No items in your closet: $slot.';
  }

  @override
  String ruleMissingOccasion(Object slot) {
    return 'No items for the selected occasion: $slot.';
  }

  @override
  String get ruleMissingRepeat =>
      'Every possible outfit was worn in the last 7 days.';

  @override
  String ruleMissingSeason(Object season, Object slot) {
    return 'No items suitable for $season: $slot.';
  }

  @override
  String ruleOccasion(Object occasion) {
    return 'Fits the selected occasion: $occasion.';
  }

  @override
  String ruleOuterColdSeason(Object season) {
    return 'Outerwear added for $season.';
  }

  @override
  String ruleSeason(Object season) {
    return 'Items suitable for $season.';
  }

  @override
  String get seasonAutumn => 'Autumn';

  @override
  String get seasonSpring => 'Spring';

  @override
  String get seasonSummer => 'Summer';

  @override
  String get seasonWinter => 'Winter';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String get settingsCurrencyDefault => 'Default currency';

  @override
  String get settingsDensity => 'Density';

  @override
  String get settingsDensityDetailed => 'Detailed';

  @override
  String get settingsDensityDetailedDesc =>
      'Rich visuals, descriptive cards and subcategories.';

  @override
  String get settingsDensitySimple => 'Simple';

  @override
  String get settingsDensitySimpleDesc => 'Quick actions and short summaries.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'Device language';

  @override
  String get settingsLook => 'Look profile';

  @override
  String get settingsLookFeminine => 'Graceful (powder & champagne)';

  @override
  String get settingsLookMasculine => 'Clean (navy & anthracite)';

  @override
  String get settingsLookNeutral => 'Neutral';

  @override
  String get settingsLookNote =>
      'The look only changes colors and layout density. All categories and features are the same in every look.';

  @override
  String get settingsPreview => 'Preview';

  @override
  String get settingsReducedMotion => 'Reduce motion';

  @override
  String get settingsReducedMotionDesc => 'Turns off transition animations.';

  @override
  String get settingsReminderDenied =>
      'Notification permission was not granted; reminders stay off. You can allow it in system settings.';

  @override
  String get settingsReminderDesc =>
      'Local notification on planned days. Notification permission is requested when you turn it on.';

  @override
  String get settingsReminderEnable => 'Plan reminders';

  @override
  String get settingsReminderTime => 'Default time';

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get shopActions => 'Actions';

  @override
  String shopBought(Object count) {
    return 'Bought ($count)';
  }

  @override
  String get shopBudget => 'Shopping budget';

  @override
  String get shopBudgetEmpty => 'Nothing left to buy on the list.';

  @override
  String get shopBudgetNoPrices =>
      'No prices entered for open items; the total can\'t be calculated.';

  @override
  String shopBudgetUnknown(Object count) {
    return '$count items without a price are not included.';
  }

  @override
  String get shopCategory => 'Category';

  @override
  String get shopCurrency => 'Currency';

  @override
  String get shopEmptyBody => 'Add needs and wishes to shop more mindfully.';

  @override
  String get shopEmptyTitle => 'Your list is empty';

  @override
  String get shopEstPrice => 'Estimated price';

  @override
  String get shopKindNeed => 'Need';

  @override
  String get shopKindWant => 'Wish';

  @override
  String get shopMarkBought => 'Mark as bought';

  @override
  String get shopName => 'What to buy?';

  @override
  String get shopNotFound => 'This list item was not found.';

  @override
  String get shopNote => 'Note';

  @override
  String get shopPriceInvalid => 'Enter a valid amount (e.g. 1299.90).';

  @override
  String get shopPriceUnknown => 'Price unknown';

  @override
  String get shopPriority => 'Priority';

  @override
  String get shopPriority1 => 'High';

  @override
  String get shopPriority2 => 'Medium';

  @override
  String get shopPriority3 => 'Low';

  @override
  String shopToBuy(Object count) {
    return 'To buy ($count)';
  }

  @override
  String get shopToCloset => 'Move to closet';

  @override
  String get shopTransferred => 'Moved to closet';

  @override
  String get sizesAddBrand => 'Add size';

  @override
  String get sizesBrand => 'Brand';

  @override
  String get sizesCategory => 'Category';

  @override
  String get sizesFit => 'How did it fit?';

  @override
  String get sizesFitGood => 'Fits well';

  @override
  String get sizesFitLarge => 'Too large';

  @override
  String get sizesFitSmall => 'Too small';

  @override
  String get sizesHistory => 'Brand / category size history';

  @override
  String get sizesHistoryEmpty => 'No entries yet.';

  @override
  String get sizesIntro =>
      'Keep your own size history and, if you like, your measurements. The data stays on this device.';

  @override
  String get sizesInvalid => 'Enter a valid value.';

  @override
  String get sizesMChest => 'Chest';

  @override
  String get sizesMFoot => 'Foot length';

  @override
  String get sizesMHeight => 'Height';

  @override
  String get sizesMHips => 'Hips';

  @override
  String get sizesMInseam => 'Inseam';

  @override
  String get sizesMShoulder => 'Shoulder width';

  @override
  String get sizesMWaist => 'Waist';

  @override
  String get sizesMeasurements => 'Measurements';

  @override
  String get sizesMeasurementsOptional =>
      'Completely optional; you can delete them any time.';

  @override
  String get sizesNoGuarantee =>
      'This guide only shows your own history; it can’t guarantee the size of an item you buy. Brands fit differently.';

  @override
  String get sizesNotSet => 'Not set';

  @override
  String get sizesSize => 'Size';

  @override
  String get sizesSizeHint => 'e.g. M, 38, 42';

  @override
  String get sizesSystem => 'Size system';

  @override
  String get sizesUsual => 'Your usual size';

  @override
  String get sizesUsualNone =>
      'Add sizes with a category marked “fits well” to see a summary here.';

  @override
  String get slotAccessory => 'Accessory';

  @override
  String get slotBottom => 'Bottom';

  @override
  String get slotOnePiece => 'One-piece';

  @override
  String get slotOuter => 'Outer layer';

  @override
  String get slotShoes => 'Shoes';

  @override
  String get slotTop => 'Top';

  @override
  String get stateErrorMessage =>
      'The action could not be completed. Please try again.';

  @override
  String get stateErrorTitle => 'Something went wrong';

  @override
  String get stateNotFoundMessage =>
      'The page you are looking for does not exist.';

  @override
  String get stateNotFoundTitle => 'Page not found';

  @override
  String get stateOfflineMessage =>
      'Your closet and outfits keep working offline. Account actions need a connection.';

  @override
  String get stateOfflineTitle => 'No internet connection';

  @override
  String get statePermissionAllow => 'Allow';

  @override
  String get statePermissionTitle => 'Permission needed';

  @override
  String get stateUnavailableMessage =>
      'This section has a technical issue. Your data is safe; please try again later.';

  @override
  String get stateUnavailableTitle => 'Temporarily unavailable';

  @override
  String get stats2ByCategory => 'Wears by type';

  @override
  String get stats2ByColor => 'Wears by colour family';

  @override
  String get stats2CostPerWear => 'Cost per wear';

  @override
  String stats2CpwAvg(Object value) {
    return 'Average: $value';
  }

  @override
  String get stats2CpwNone =>
      'To calculate this you need items with a price that have been worn at least once.';

  @override
  String stats2CpwNote(Object priced, Object total) {
    return 'Prices are known for $priced of $total items; only those are counted.';
  }

  @override
  String get stats2DataNote =>
      'All figures are calculated only from your real records on this device; no estimates or sample data are used.';

  @override
  String get stats2Monthly => 'Monthly wears (last 12 months)';

  @override
  String get stats2MostUsed => 'Most used';

  @override
  String get stats2NoWears =>
      'No wear records yet. They appear here once you confirm an outfit as worn in the calendar.';

  @override
  String get stats2Yearly => 'Yearly wears';

  @override
  String get statsAvgCpw => 'Average';

  @override
  String get statsByCategory => 'By category';

  @override
  String get statsByStatus => 'Status';

  @override
  String get statsCost => 'Known purchase cost';

  @override
  String get statsCostPerWear => 'Cost per wear';

  @override
  String get statsCpwNote =>
      'Only items with a known price that were worn at least once are included.';

  @override
  String get statsEmptyBody =>
      'As you add items and confirm what you wear, real statistics appear here.';

  @override
  String get statsEmptyTitle => 'No data yet';

  @override
  String get statsKnownCost => 'Total';

  @override
  String get statsLeastWorn => 'Least worn';

  @override
  String get statsMostWorn => 'Most worn';

  @override
  String get statsNeverWorn => 'Never worn';

  @override
  String statsPricedItems(Object count, Object total) {
    return 'Price known for $count of $total items.';
  }

  @override
  String get statsStyle => 'My style profile';

  @override
  String get statsStyleEmpty => 'You haven\'t added style preferences yet.';

  @override
  String get statsTotal => 'Total items';

  @override
  String get statsTotalWears => 'Recorded wears';

  @override
  String get statsUsage => 'Usage';

  @override
  String statsWears(Object count) {
    return '$count times';
  }

  @override
  String get statusClean => 'Clean';

  @override
  String get statusDirty => 'Dirty';

  @override
  String get statusLaundry => 'In the wash';

  @override
  String get statusRepair => 'In repair';

  @override
  String get style2AvoidedColors => 'Colours you avoid';

  @override
  String get style2AvoidedColorsHint =>
      'Items in these colours aren\'t suggested with strict rules and lose points with flexible rules.';

  @override
  String get style2AvoidedMaterials => 'Materials you avoid';

  @override
  String get style2City => 'Your city';

  @override
  String get style2CityHint =>
      'Used as the default city for manual weather; no location permission is requested.';

  @override
  String get style2EditBasic => 'Edit styles and favourite colours';

  @override
  String get style2FavMaterials => 'Materials you like';

  @override
  String get style2Intro =>
      'Decide how suggestions are made. Your settings stay on this device and can be reset at any time.';

  @override
  String get style2Learning => 'Learning';

  @override
  String style2LearningCount(Object n) {
    return 'Saved feedback: $n';
  }

  @override
  String get style2LearningDesc =>
      'Only likes and dislikes you give explicitly are used; when off, no feedback is saved.';

  @override
  String get style2LearningToggle => 'Learn from my feedback';

  @override
  String get style2LengthUnit => 'Length';

  @override
  String get style2MaterialCashmere => 'Cashmere';

  @override
  String get style2MaterialCotton => 'Cotton';

  @override
  String get style2MaterialDenim => 'Denim';

  @override
  String get style2MaterialFleece => 'Fleece';

  @override
  String get style2MaterialKnit => 'Knit';

  @override
  String get style2MaterialLeather => 'Leather';

  @override
  String get style2MaterialLinen => 'Linen';

  @override
  String get style2MaterialNylon => 'Nylon';

  @override
  String get style2MaterialPolyester => 'Polyester';

  @override
  String get style2MaterialSilk => 'Silk';

  @override
  String get style2MaterialSuede => 'Suede';

  @override
  String get style2MaterialSyntheticLeather => 'Faux leather';

  @override
  String get style2MaterialViscose => 'Viscose';

  @override
  String get style2MaterialWool => 'Wool';

  @override
  String get style2MaterialsNote =>
      'Material is used only if it was entered for the item.';

  @override
  String get style2Reset => 'Reset what was learned';

  @override
  String get style2ResetConfirm => 'Reset';

  @override
  String get style2ResetDone => 'Learning reset';

  @override
  String get style2ResetMessage =>
      'All your likes and dislikes are deleted. Your preferences and outfits are kept.';

  @override
  String get style2SizeSystem => 'Size system';

  @override
  String get style2Strictness => 'Rule flexibility';

  @override
  String get style2StrictnessRelaxed => 'Flexible';

  @override
  String get style2StrictnessRelaxedDesc =>
      'These rules only lower the score; you\'ll see more, bolder outfits.';

  @override
  String get style2StrictnessStrict => 'Strict';

  @override
  String get style2StrictnessStrictDesc =>
      'Colour harmony, occasion and things you avoid are firm rules.';

  @override
  String get style2TempUnit => 'Temperature';

  @override
  String get style2UnitC => '°C';

  @override
  String get style2UnitCm => 'cm';

  @override
  String get style2UnitF => '°F';

  @override
  String get style2UnitIn => 'in';

  @override
  String get style2UnitKg => 'kg';

  @override
  String get style2UnitLb => 'lb';

  @override
  String get style2Units => 'Size system and units';

  @override
  String get style2WeightUnit => 'Weight';

  @override
  String get suggest2Disclaimer =>
      'The score shows how well the outfit fits the rules; it never rates you or your looks. The final decision is always yours.';

  @override
  String get suggest2Dislike => 'Not for me';

  @override
  String get suggest2FeedbackDisliked =>
      'Thanks; this outfit won\'t be suggested again.';

  @override
  String get suggest2FeedbackLearningOff =>
      'Learning is off; feedback wasn\'t saved. You can turn it on in your style profile.';

  @override
  String get suggest2FeedbackLiked =>
      'Thanks; similar suggestions will rank higher.';

  @override
  String get suggest2Intro =>
      'Suggestions are made on this device from the clean items in your wardrobe and scored with clear rules for weather, occasion, mood and your preferences. You can lock items and swap a single piece.';

  @override
  String get suggest2Like => 'I like it';

  @override
  String get suggest2Lock => 'Lock this item';

  @override
  String get suggest2LockPick => 'Pick an item you want to wear';

  @override
  String get suggest2Locked => 'Locked items';

  @override
  String suggest2MissingFiltered(Object slot) {
    return 'No item is left after your preferences and rules: $slot. You can relax the rules in your style profile.';
  }

  @override
  String get suggest2MissingLockBodyConflict =>
      'A one-piece can\'t be locked together with a top or bottom.';

  @override
  String suggest2MissingLockConflict(Object slot) {
    return 'Two items can\'t be locked in the same slot: $slot.';
  }

  @override
  String get suggest2MissingNoMore =>
      'There are no more valid outfits to show.';

  @override
  String get suggest2More => 'Show other suggestions';

  @override
  String suggest2OneFiveCount(Object n) {
    return '$n different outfits';
  }

  @override
  String get suggest2OneFiveFewer =>
      'This is how many valid outfits your clean, matching items allow.';

  @override
  String get suggest2OneFiveIntro =>
      'Pick one item and up to five different outfits are built around it. If there aren\'t enough valid outfits, fewer are shown.';

  @override
  String get suggest2OneFivePick => 'Pick an item';

  @override
  String get suggest2ReasonColor => 'Colours';

  @override
  String get suggest2ReasonComfort => 'Not comfortable';

  @override
  String get suggest2ReasonOccasion => 'Doesn\'t fit the occasion';

  @override
  String get suggest2ReasonOther => 'Other';

  @override
  String get suggest2ReasonStyle => 'Not my style';

  @override
  String get suggest2ReasonTitle => 'Why not?';

  @override
  String get suggest2ReasonWeather => 'Doesn\'t suit the weather';

  @override
  String get suggest2RefreshIntro =>
      'Keep the base of a past outfit and see alternatives for shoes, outerwear and accessories.';

  @override
  String get suggest2RefreshNone =>
      'No matching clean alternative for this slot.';

  @override
  String get suggest2RefreshSaveVariant => 'Save variant';

  @override
  String get suggest2ReplaceIntro =>
      'Swap a single piece in a saved outfit; the other items stay and alternatives are re-scored.';

  @override
  String get suggest2ReplaceNone =>
      'No other clean option goes with the remaining items.';

  @override
  String get suggest2ReplacePiece => 'Swap this item';

  @override
  String get suggest2ReplaceRemoved =>
      'This outfit has an item that\'s no longer in your wardrobe; edit the outfit first.';

  @override
  String get suggest2ReplaceResult => 'New outfit';

  @override
  String get suggest2ReplaceSaveNew => 'Save as a new outfit';

  @override
  String suggest2ReplaceTitle(Object slot) {
    return 'Alternatives: $slot';
  }

  @override
  String get suggest2ReplaceUpdate => 'Update this outfit';

  @override
  String get suggest2ReplaceUpdateMsg =>
      'The outfit\'s items will change. Past calendar plans keep their saved view.';

  @override
  String get suggest2ReplaceWhich => 'Which item do you want to swap?';

  @override
  String get suggest2Restart => 'Start over';

  @override
  String get suggest2ScoreAvoidedColor =>
      'Contains a colour you avoid (flexible rule).';

  @override
  String get suggest2ScoreAvoidedColorLocked =>
      'The item you locked is in a colour you avoid.';

  @override
  String get suggest2ScoreAvoidedMaterial =>
      'Contains a material you avoid (flexible rule).';

  @override
  String suggest2ScoreDressCode(Object code, Object event) {
    return '$event · dress code: $code.';
  }

  @override
  String get suggest2ScoreFavColor => 'Includes your favourite colours.';

  @override
  String get suggest2ScoreFavMaterial => 'Materials you like.';

  @override
  String get suggest2ScoreFavorites => 'Includes your favourite items.';

  @override
  String suggest2ScoreLabel(Object score) {
    return 'Score $score';
  }

  @override
  String get suggest2ScoreLearned =>
      'Adjusted based on your earlier likes and dislikes.';

  @override
  String get suggest2ScoreLikedBefore => 'You liked this outfit before.';

  @override
  String suggest2ScoreMood(Object mood) {
    return 'Matches the mood you chose: $mood.';
  }

  @override
  String get suggest2ScoreNote =>
      'The score is only the sum of the parts above; nothing is random.';

  @override
  String suggest2ScoreOccasionMismatch(Object occasion) {
    return 'Some items aren\'t marked for $occasion.';
  }

  @override
  String get suggest2ScoreRecentRepeat =>
      'This set was suggested or saved recently.';

  @override
  String suggest2ScoreRotation(Object n) {
    return 'Items were worn $n times in total; less-worn items come first.';
  }

  @override
  String get suggest2ScoreStyle => 'Matches the styles in your profile.';

  @override
  String get suggest2ScoreWeatherHeavy => 'Has heavy items for hot weather.';

  @override
  String get suggest2ScoreWeatherLight => 'Light items for hot weather.';

  @override
  String get suggest2ScoreWeatherNoOuter =>
      'No outerwear in cool or cold weather.';

  @override
  String get suggest2ScoreWeatherOuter =>
      'Has outerwear for cool or cold weather.';

  @override
  String get suggest2ScoreWeatherWarm => 'Warm items for cold weather.';

  @override
  String get suggest2ScoreWeatherWetBad => 'Shoes not suited to wet weather.';

  @override
  String get suggest2ScoreWeatherWetGood => 'Items suited to wet weather.';

  @override
  String get suggest2ScoreWeatherWindy =>
      'Items that may blow around in the wind.';

  @override
  String get suggest2Unlock => 'Unlock';

  @override
  String suggest2ValidCount(Object n) {
    return '$n valid outfits';
  }

  @override
  String get suggest2WarnNoOuter =>
      'It\'s cold, but there\'s no suitable clean outerwear.';

  @override
  String get suggest2WhyScore => 'Why this score?';

  @override
  String get suggestAdvancedModes => 'Advanced modes';

  @override
  String get suggestAnchorClear => 'Remove fixed item';

  @override
  String get suggestAnchorPick => 'Choose a fixed item';

  @override
  String suggestAnchorWith(Object name) {
    return 'Fixed: $name';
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
      'Suggestions are not definitive style advice; the final choice is always yours.';

  @override
  String get suggestEmptyMessage =>
      'Add at least a top, a bottom (or a one-piece) and shoes.';

  @override
  String get suggestEmptyTitle => 'Your closet is empty';

  @override
  String get suggestInsufficientTitle =>
      'A valid outfit can\'t be built right now';

  @override
  String get suggestIntro =>
      'Suggestions are built only on this device, from clean items in your closet, using transparent rules. Saving requires your approval.';

  @override
  String get suggestOccasion => 'Occasion';

  @override
  String get suggestOccasionAny => 'Any';

  @override
  String get suggestPlan => 'Plan for this date';

  @override
  String get suggestResults => 'Suggestions';

  @override
  String get suggestSave => 'Save as outfit';

  @override
  String get suggestSeason => 'Season';

  @override
  String get suggestView => 'View';

  @override
  String get suggestWhy => 'Why this outfit?';

  @override
  String get supportFaq => 'Frequently asked questions';

  @override
  String get supportFaqA1 =>
      'In this version your closet and photos are stored only on your device. With an account, only your identity data is kept on the server.';

  @override
  String get supportFaqA2 =>
      'Cloud sync comes in a future update. For now you can export your data from the Privacy screen.';

  @override
  String get supportFaqA3 =>
      'On the device, using explainable rules for season, color harmony, category and whether the item is clean. No random scores.';

  @override
  String get supportFaqA4 => 'No. The app is free and has no ads.';

  @override
  String get supportFaqQ1 => 'Where is my data stored?';

  @override
  String get supportFaqQ2 => 'Will my closet move if I change phones?';

  @override
  String get supportFaqQ3 => 'How are outfit suggestions made?';

  @override
  String get supportFaqQ4 => 'Is the app paid?';

  @override
  String get supportIntro =>
      'Email us with questions, suggestions or to report a problem.';

  @override
  String get supportNoMailApp => 'Could not open an email app.';

  @override
  String get supportNotConfigured =>
      'No support email address has been set for this build yet. You can use the developer contact on the app\'s store page.';

  @override
  String supportVersion(Object v) {
    return 'Version: $v';
  }

  @override
  String get swAffiliateDisclosure =>
      'This post contains product links; the creator may earn a commission.';

  @override
  String get swBrandPlaceholderBody =>
      'Verified brand profiles will appear here.';

  @override
  String get swBrandPlaceholderTitle => 'Brand space';

  @override
  String get swBrandUnknown => 'Brand not specified';

  @override
  String get swComment => 'Comment';

  @override
  String get swFieldBrand => 'Brand';

  @override
  String get swFieldPhoto => 'Photo';

  @override
  String get swFieldPrice => 'Price';

  @override
  String get swFieldSize => 'Size';

  @override
  String get swFollow => 'Follow';

  @override
  String get swItems => 'Pieces';

  @override
  String get swLike => 'Like';

  @override
  String get swPriceUnknown => 'Price not shared';

  @override
  String get swPublishButton => 'Publish';

  @override
  String get swPublishCopyNotice =>
      'Public posts can be copied by others. Your closet, sizes and family records stay private by default; only a copy of the fields you choose is shared.';

  @override
  String get swPublishFields => 'Details to share';

  @override
  String get swPublishTitle => 'Share your outfit';

  @override
  String get swRecreateCta => 'Create with my closet';

  @override
  String get swReport => 'Report';

  @override
  String get swSave => 'Save';

  @override
  String get swShare => 'Share';

  @override
  String get swSizeUnknown => 'Size not specified';

  @override
  String get swTabExplore => 'Explore';

  @override
  String get swTotalPrice => 'Total price';

  @override
  String syncBytes(Object size) {
    return 'Data sent from this device: $size';
  }

  @override
  String get syncConflictApply => 'Apply choices';

  @override
  String syncConflictCloud(Object v) {
    return 'Cloud: $v';
  }

  @override
  String get syncConflictDeleted =>
      'Deletion (deleted on one device, changed on another)';

  @override
  String syncConflictDevice(Object v) {
    return 'This device: $v';
  }

  @override
  String syncConflictItem(Object name) {
    return 'Conflict: $name';
  }

  @override
  String get syncConflictsTitle => 'Conflicts waiting for your decision';

  @override
  String get syncConsentBody =>
      'If you turn this on, your clothing, outfit, calendar, list and preference data is backed up to your account and synced with your other devices. This data is not sent to AI or analytics. You can turn it off any time.';

  @override
  String get syncConsentTitle => 'Cloud backup';

  @override
  String get syncConsentToggle => 'Back up and sync to my account';

  @override
  String get syncErrorWifiRequired =>
      'Wi-Fi only is on and there’s no Wi-Fi connection right now.';

  @override
  String get syncGateNoConsent => 'Turn on cloud backup consent first to sync.';

  @override
  String syncLast(Object time) {
    return 'Last sync: $time';
  }

  @override
  String get syncNever => 'Not synced yet.';

  @override
  String get syncNoteFairUse =>
      'Basic backup is free. If the fair-use limit is exceeded, your local data is not deleted; only new uploads stop.';

  @override
  String get syncNoteOffKeepsLocal =>
      'If you turn backup off, no new sync starts; the data on this device stays as it is.';

  @override
  String get syncNotePhotos =>
      'In this version, clothing photos stay on this device only; item details are backed up to the cloud.';

  @override
  String get syncNow => 'Sync now';

  @override
  String syncQueue(Object failed, Object pending) {
    return 'Pending: $pending · Failed: $failed';
  }

  @override
  String syncReport(
    Object conflicts,
    Object merged,
    Object pulled,
    Object pushed,
  ) {
    return 'Last run: $pushed sent, $pulled received, $merged merged, $conflicts conflicts';
  }

  @override
  String get syncWifiOnly => 'Sync on Wi-Fi only';

  @override
  String get tabHome => 'Home';

  @override
  String get tabOutfits => 'Outfits';

  @override
  String get tabProfile => 'Profile';

  @override
  String get tabStyleWorld => 'Style World';

  @override
  String get tabWardrobe => 'My Closet';

  @override
  String get travelAddItem => 'Add item';

  @override
  String travelChecklist(Object packed, Object total) {
    return 'Packing list ($packed/$total)';
  }

  @override
  String get travelCreatePlan => 'Save and create plan';

  @override
  String travelDays(Object count) {
    return '$count days';
  }

  @override
  String get travelDecrease => 'Decrease';

  @override
  String get travelDestination => 'Destination city';

  @override
  String get travelEdit => 'Edit trip';

  @override
  String get travelEmptyBody =>
      'Add a trip and we will plan day-by-day outfits and a packing list from the clean pieces in your wardrobe.';

  @override
  String get travelEmptyTitle => 'No trips yet';

  @override
  String get travelEvents => 'Activities';

  @override
  String get travelFewPieces => 'Variety with fewer pieces';

  @override
  String get travelFewPiecesHelp =>
      'When on, the same pieces are reused on different days; when off, as many different pieces as possible are chosen.';

  @override
  String get travelGarmentRemoved => 'Deleted item';

  @override
  String get travelIncrease => 'Increase';

  @override
  String get travelItemName => 'Name';

  @override
  String get travelKind => 'Trip type';

  @override
  String get travelKindBeach => 'Beach';

  @override
  String get travelKindBusiness => 'Business';

  @override
  String get travelKindCamping => 'Camping';

  @override
  String get travelKindCity => 'City';

  @override
  String get travelKindSki => 'Ski';

  @override
  String get travelLaundry => 'Laundry available';

  @override
  String travelLaundryHelp(Object days) {
    return 'Outfits are repeated at most every $days days.';
  }

  @override
  String get travelLimitInvalid => 'Enter a valid weight.';

  @override
  String get travelLuggageLimit => 'Luggage limit (kg)';

  @override
  String get travelLuggageLimitNote =>
      'Enter the limit yourself; airline rules are not included in the app and are never guessed.';

  @override
  String get travelMaxTemp => 'Highest °C';

  @override
  String get travelMinTemp => 'Lowest °C';

  @override
  String travelMissingAdded(Object count) {
    return '$count items added to the shopping list.';
  }

  @override
  String get travelMissingTitle =>
      'Missing items: no suitable clean pieces in your wardrobe';

  @override
  String get travelMissingToShopping => 'Add to shopping list';

  @override
  String get travelName => 'Trip name';

  @override
  String get travelNew => 'New trip';

  @override
  String get travelNoWeather =>
      'No weather conditions entered; the plan is based on the dates and trip type.';

  @override
  String get travelNotFound => 'This trip could not be found or was deleted.';

  @override
  String get travelPacked => 'Packed';

  @override
  String get travelPast => 'Past trips';

  @override
  String get travelPlan => 'Day-by-day outfits';

  @override
  String get travelPlanNone =>
      'A plan could not be created. Check the missing items or make sure your clothes are clean.';

  @override
  String get travelQuantity => 'Quantity';

  @override
  String get travelRain => 'Rain expected';

  @override
  String get travelRegenerate => 'Recreate plan';

  @override
  String get travelRegenerated =>
      'The plan was recreated from your current wardrobe.';

  @override
  String get travelReturn => 'Return: mark what I wore';

  @override
  String travelReturnConfirm(Object count) {
    return 'Complete return ($count dirty)';
  }

  @override
  String travelReturnDone(Object count) {
    return '$count pieces marked as dirty.';
  }

  @override
  String get travelReturnIntro =>
      'Select the pieces you wore on the trip. Only the ones you select are marked as dirty; the rest stay as they are.';

  @override
  String get travelReturnNothing =>
      'There are no wardrobe pieces in the luggage.';

  @override
  String get travelReturned => 'Returned';

  @override
  String travelReturnedNote(Object count) {
    return 'You are back from this trip; $count pieces were marked as worn.';
  }

  @override
  String get travelSetWeight => 'Enter weight';

  @override
  String get travelShare => 'Share';

  @override
  String get travelShareChecklist => 'Packing list:';

  @override
  String get travelShareCopy => 'Copy';

  @override
  String get travelShareNote =>
      'Only the text below is shared; no photos are shared.';

  @override
  String get travelSharePreview => 'Share preview';

  @override
  String get travelTempInvalid => 'Enter a whole number between -50 and 60.';

  @override
  String get travelUpcoming => 'Planned';

  @override
  String get travelWeather => 'Weather conditions';

  @override
  String get travelWeatherManual =>
      'No weather service is connected. You can enter the conditions you expect; if you leave them empty, the dates and trip type are used.';

  @override
  String travelWeatherSummary(Object max, Object min, Object season) {
    return 'Conditions you entered: $min…$max °C. Planning season: $season.';
  }

  @override
  String get travelWeight => 'Luggage weight';

  @override
  String get travelWeightBlankUnknown => 'Leave empty if you don\'t know.';

  @override
  String get travelWeightG => 'Weight (g)';

  @override
  String travelWeightKnown(Object kg) {
    return 'Entered weights: $kg kg';
  }

  @override
  String travelWeightMissing(Object count, Object total) {
    return '$count of $total items have no weight entered; the real total may be higher.';
  }

  @override
  String get travelWeightNote =>
      'Weight is calculated only from the values you enter; you can add the suitcase itself as a separate item.';

  @override
  String travelWeightOver(Object limit) {
    return 'The entered weights exceed your $limit kg limit.';
  }

  @override
  String travelWeightUncertain(Object limit) {
    return 'The entered weights are under your $limit kg limit, but the result is uncertain because some weights are missing.';
  }

  @override
  String get travelWeightUnknown => 'no weight entered';

  @override
  String travelWeightWithin(Object limit) {
    return 'All weights entered; the total is within your $limit kg limit.';
  }

  @override
  String get travelWind => 'Wind expected';

  @override
  String get tryonCancel => 'Cancel';

  @override
  String get tryonConsentDelete =>
      'You can delete the input photo and the result at any time.';

  @override
  String get tryonConsentTitle => 'Allow photo upload for virtual try-on';

  @override
  String get tryonConsentTraining =>
      'Your photo isn\'t used for model training or analytics.';

  @override
  String get tryonConsentUpload =>
      'The photo you pick is uploaded only to your account\'s secure area and sent to the try-on provider.';

  @override
  String get tryonCost =>
      'Each try-on uses 1 try-on credit. If the job fails, times out or is cancelled, the credit is refunded.';

  @override
  String get tryonDelete => 'Delete result';

  @override
  String get tryonErrChild => 'Virtual try-on is off for child profiles.';

  @override
  String get tryonErrConsent => 'Turn on the try-on permission first.';

  @override
  String get tryonErrGarment =>
      'This item wasn\'t found in your cloud backup. Turn on cloud backup and sync first.';

  @override
  String get tryonErrGeneric =>
      'The try-on couldn\'t start. No credit was used.';

  @override
  String get tryonErrNetwork => 'No connection. No credit was used.';

  @override
  String get tryonErrNotConfigured =>
      'No try-on provider is set up in this version. No job was created, no credit was used and the uploaded photo was deleted.';

  @override
  String get tryonErrQuota => 'Your try-on credits are used up.';

  @override
  String get tryonErrSignIn => 'Sign in to use virtual try-on.';

  @override
  String get tryonErrUpload =>
      'The photo couldn\'t be uploaded. No credit was used.';

  @override
  String get tryonFailedNote => 'The job failed; your credit is refunded.';

  @override
  String get tryonGarmentCloudNote =>
      'The server only accepts your own items from your cloud backup.';

  @override
  String get tryonGarmentPick => 'Pick an item';

  @override
  String get tryonGarmentTitle => 'Item to try on';

  @override
  String get tryonPhotoChange => 'Change photo';

  @override
  String get tryonPhotoOwnConfirm =>
      'This photo is of me; I\'m not using someone else\'s photo without permission.';

  @override
  String get tryonPhotoPick => 'Pick your own photo';

  @override
  String get tryonPhotoTitle => 'Your photo';

  @override
  String get tryonRefunded => 'Your credit was refunded.';

  @override
  String tryonRetentionDays(Object n) {
    return 'The photo and result are deleted automatically after $n days.';
  }

  @override
  String get tryonSignIn => 'Virtual try-on needs an account.';

  @override
  String get tryonStart => 'Start try-on';

  @override
  String get tryonStatusCancelled => 'Cancelled';

  @override
  String get tryonStatusDone => 'Ready';

  @override
  String get tryonStatusFailed => 'Failed';

  @override
  String get tryonStatusQueued => 'Queued';

  @override
  String get tryonStatusRunning => 'Processing';

  @override
  String get tryonStatusUnknown => 'Status unknown';

  @override
  String get tryonWarnChild =>
      'Body photos and virtual try-on are off for child profiles.';

  @override
  String get tryonWarnNoScore =>
      'No body, appearance or attractiveness score is produced.';

  @override
  String get tryonWarnOwnPhoto =>
      'Only use your own photo; don\'t upload someone else\'s photo without permission.';

  @override
  String get tryonWarnRetention =>
      'The uploaded photo and result are kept for a limited time, then deleted automatically; you can delete them earlier yourself.';

  @override
  String get tryonWarnSimulation =>
      'The result is a visual simulation, not a guarantee of real size or fit.';

  @override
  String get wardrobeAddBatchHint => 'Add several photos at once';

  @override
  String get wardrobeAddCamera => 'Take photo';

  @override
  String get wardrobeAddChooseSource => 'How would you like to add it?';

  @override
  String get wardrobeAddGallery => 'Choose from gallery';

  @override
  String get wardrobeAddNoPhoto => 'Save without photo';

  @override
  String get wardrobeAddNoPhotoHint => 'You can add a photo later';

  @override
  String get wardrobeAddNoPhotoSelected =>
      'No-photo entry: a category icon will be shown.';

  @override
  String get wardrobeAddPrivacyNote =>
      'Photos are processed and stored on your device; location data is removed and nothing is uploaded.';

  @override
  String get wardrobeArchive => 'Archive';

  @override
  String get wardrobeArchived => 'Archived';

  @override
  String get wardrobeArchivedNote =>
      'This item is archived; it is hidden from the list and suggestions.';

  @override
  String get wardrobeBatchCancelAll => 'Cancel all remaining';

  @override
  String get wardrobeBatchCancelAllMessage =>
      'All unsaved photos will be removed from the queue. Saved items stay in your closet.';

  @override
  String get wardrobeBatchClearFinished => 'Remove finished from list';

  @override
  String get wardrobeBatchEmpty => 'No photos in the queue';

  @override
  String get wardrobeBatchIntro =>
      'Choose several photos. Each becomes a separate item; you can review, edit or skip each before saving.';

  @override
  String wardrobeBatchNeedsCategory(Object count) {
    return '$count items need a category.';
  }

  @override
  String get wardrobeBatchNoCategory => 'No category chosen';

  @override
  String get wardrobeBatchPick => 'Choose photos';

  @override
  String wardrobeBatchProgress(Object done, Object total) {
    return '$done / $total photos processed';
  }

  @override
  String wardrobeBatchSaveReady(Object count) {
    return 'Save ready items ($count)';
  }

  @override
  String wardrobeBatchSaved(Object count, Object failed) {
    return '$count items saved, $failed failed.';
  }

  @override
  String get wardrobeBatchStatusDuplicate => 'Already in your closet; skipped';

  @override
  String get wardrobeBatchStatusFailed => 'Could not be processed';

  @override
  String get wardrobeBatchStatusNeedsCategory => 'Choose a category';

  @override
  String get wardrobeBatchStatusPending => 'Processing…';

  @override
  String get wardrobeBatchStatusReady => 'Ready to save';

  @override
  String get wardrobeBatchStatusSaved => 'Saved';

  @override
  String get wardrobeBatchStatusSkipped => 'Skipped';

  @override
  String get wardrobeBgFailed =>
      'The background could not be removed; the original photo is kept.';

  @override
  String get wardrobeBgHint =>
      'Done on your device; turn it off to revert if you don\'t like it.';

  @override
  String get wardrobeBgRemove => 'Remove background';

  @override
  String get wardrobeBgUnavailable => 'Not available on this device.';

  @override
  String get wardrobeBgWorking => 'Removing background';

  @override
  String get wardrobeCareAllClean => 'Mark all clean';

  @override
  String get wardrobeCareAllToLaundry => 'Send all to wash';

  @override
  String wardrobeCareBulkDone(Object count) {
    return '$count items updated.';
  }

  @override
  String get wardrobeCareGroupEmpty => 'No items in this group.';

  @override
  String get wardrobeCareIntro =>
      'Track dirty, washing and repair items here. Only clean items are used in outfit suggestions.';

  @override
  String get wardrobeCareNoEvents => 'No care activity yet.';

  @override
  String get wardrobeCareRecent => 'Recent care activity';

  @override
  String get wardrobeCategoryAll => 'All';

  @override
  String get wardrobeCategoryName => 'Category name';

  @override
  String get wardrobeCategoryNew => 'New category';

  @override
  String get wardrobeCategorySlot => 'Place in an outfit';

  @override
  String get wardrobeCategoryUnknown => 'Uncategorized';

  @override
  String wardrobeCount(Object count) {
    return '$count items';
  }

  @override
  String get wardrobeDefaultName => 'My main closet';

  @override
  String get wardrobeDeleteMessage =>
      'The item and its photo will be deleted from this device.';

  @override
  String wardrobeDeleteMessageUsed(Object count) {
    return 'This item is used in $count outfits. Your outfit history is kept; it will show as \"deleted\" there.';
  }

  @override
  String get wardrobeDeleteTitle => 'Delete this item?';

  @override
  String get wardrobeDeletedItem => 'Deleted item';

  @override
  String get wardrobeDetailChangeStatus => 'Change status';

  @override
  String get wardrobeDetailCreateOutfit => 'Create an outfit with this';

  @override
  String get wardrobeDetailInfo => 'Information';

  @override
  String get wardrobeDetailNeverWorn => 'Not recorded as worn yet.';

  @override
  String get wardrobeDetailSuggest => 'Suggest outfits for this';

  @override
  String get wardrobeDetailWearCount => 'Times worn';

  @override
  String get wardrobeDetailWearHistory => 'Wear history';

  @override
  String get wardrobeEmptyMessage =>
      'Your closet is empty. Your clothes are stored only on this device.';

  @override
  String get wardrobeEmptyStep1 =>
      'Take a photo of an item or choose one from your gallery.';

  @override
  String get wardrobeEmptyStep2 =>
      'Pick its category; add color, season and more if you like.';

  @override
  String get wardrobeEmptyStep3 =>
      'After a few items, create outfits or get suggestions.';

  @override
  String get wardrobeEmptyTitle => 'Start building your closet';

  @override
  String get wardrobeFavoriteAdd => 'Add to favorites';

  @override
  String get wardrobeFavoriteRemove => 'Remove from favorites';

  @override
  String get wardrobeFilterClearAll => 'Clear filters';

  @override
  String get wardrobeFilterColorFamily => 'Color family';

  @override
  String get wardrobeFilterFavoritesOnly => 'Favorites only';

  @override
  String get wardrobeFilterIncludeArchived => 'Include archived';

  @override
  String get wardrobeFilterSort => 'Sort by';

  @override
  String get wardrobeFormBrand => 'Brand';

  @override
  String get wardrobeFormCategory => 'Category';

  @override
  String get wardrobeFormCategoryRequired => 'Please choose a category.';

  @override
  String get wardrobeFormColors => 'Colors';

  @override
  String get wardrobeFormCurrency => 'Currency';

  @override
  String get wardrobeFormDetails => 'Details';

  @override
  String get wardrobeFormLocation => 'Location (where in the closet?)';

  @override
  String get wardrobeFormLocationHint => 'e.g. Top shelf';

  @override
  String get wardrobeFormName => 'Name';

  @override
  String get wardrobeFormNameHint => 'e.g. Blue linen shirt';

  @override
  String get wardrobeFormNote => 'Note';

  @override
  String get wardrobeFormOccasions => 'Occasion';

  @override
  String get wardrobeFormPattern => 'Pattern';

  @override
  String get wardrobeFormPrice => 'Purchase price';

  @override
  String get wardrobeFormPriceInvalid => 'Enter a valid amount (e.g. 249.90).';

  @override
  String get wardrobeFormPurchaseDate => 'Purchase date';

  @override
  String get wardrobeFormPurchaseDateNone => 'Not set';

  @override
  String get wardrobeFormSeasons => 'Season';

  @override
  String get wardrobeFormSeasonsHint =>
      'If none is selected, it counts as all-season.';

  @override
  String get wardrobeFormSize => 'Size';

  @override
  String get wardrobeFormStatus => 'Status';

  @override
  String get wardrobeFormSubcategory => 'Subcategory';

  @override
  String get wardrobeFormType => 'Type';

  @override
  String get wardrobeMore => 'More options';

  @override
  String get wardrobeNoMatchMessage => 'Try changing your search or filters.';

  @override
  String get wardrobeNoMatchTitle => 'No matching items';

  @override
  String get wardrobeNotFound => 'Item not found';

  @override
  String get wardrobeNotFoundMessage =>
      'This item was deleted or doesn\'t belong to this account.';

  @override
  String get wardrobePhotoCameraFailed =>
      'The camera could not be opened. You can check the camera permission in settings.';

  @override
  String get wardrobePhotoCrop => 'Crop / rotate';

  @override
  String get wardrobePhotoCropFailed => 'The crop screen could not be opened.';

  @override
  String get wardrobePhotoPickFailed =>
      'The photo could not be selected. Please try again.';

  @override
  String get wardrobePhotoPreview => 'Photo preview';

  @override
  String get wardrobePhotoProcessFailed =>
      'This photo could not be processed. Try another one.';

  @override
  String get wardrobePhotoProcessing => 'Preparing photo';

  @override
  String get wardrobePhotoRequired =>
      'Choose a photo or select saving without a photo.';

  @override
  String get wardrobeSearchHint => 'Search name, brand or note';

  @override
  String get wardrobeSelectorLabel => 'Closet selector';

  @override
  String get wardrobeSortLeastWorn => 'Least worn';

  @override
  String get wardrobeSortMostWorn => 'Most worn';

  @override
  String get wardrobeSortName => 'By name';

  @override
  String get wardrobeSortNewest => 'Newest';

  @override
  String get wardrobeSortOldest => 'Oldest';

  @override
  String wardrobeStatusChanged(Object status) {
    return 'Status: $status';
  }

  @override
  String get wardrobeStatusInvalid => 'This status change isn\'t allowed.';

  @override
  String wardrobeStatusMoveTo(Object status) {
    return 'Mark as $status';
  }

  @override
  String get wardrobeSuggestCategory => 'Category suggestion (tap to confirm):';

  @override
  String get wardrobeSuggestColors => 'Colors found in the photo:';

  @override
  String get wardrobeSuggestNone =>
      'No category could be suggested from the photo; please choose it.';

  @override
  String get wardrobeTools => 'Closet tools';

  @override
  String get wardrobeUnarchive => 'Unarchive';

  @override
  String get weatherAltNote =>
      'You\'ll be asked to confirm before the current plan is replaced.';

  @override
  String get weatherAltTitle => 'Alternative outfits';

  @override
  String get weatherCalendarIntro =>
      'Enter conditions for the next 7 days. If a planned outfit doesn\'t suit the weather, an alternative is suggested; your plan never changes without your approval.';

  @override
  String get weatherCity => 'City';

  @override
  String get weatherDialogHint =>
      'Only what you enter is saved; it isn\'t a forecast. Empty fields are ignored.';

  @override
  String get weatherDialogTitle => 'Weather conditions';

  @override
  String get weatherEnter => 'Enter';

  @override
  String get weatherInvalid => 'Enter a valid value.';

  @override
  String get weatherNoAlt => 'No suitable alternative for these conditions.';

  @override
  String get weatherNoProvider =>
      'There\'s no live forecast in this version; you enter the conditions and suggestions follow them.';

  @override
  String get weatherNotSet => 'No weather entered';

  @override
  String get weatherPlanOk =>
      'The planned outfit looks fine for these conditions.';

  @override
  String get weatherPrecip => 'Precipitation';

  @override
  String get weatherPrecipNone => 'No rain';

  @override
  String get weatherPrecipRain => 'Rain';

  @override
  String get weatherPrecipSnow => 'Snow';

  @override
  String weatherSourceManual(Object time) {
    return 'Entered manually · $time';
  }

  @override
  String weatherSourceManualPlace(Object place, Object time) {
    return '$place · entered manually · $time';
  }

  @override
  String get weatherSuggestAlt => 'Suggest a weather-friendly alternative';

  @override
  String get weatherTempC => 'Temperature (°C)';

  @override
  String get weatherTempF => 'Temperature (°F)';

  @override
  String get weatherWind => 'Wind (km/h)';

  @override
  String weatherWindValue(Object v) {
    return 'Wind $v km/h';
  }

  @override
  String weekApplied(Object n, Object s) {
    return '$n days planned, $s skipped.';
  }

  @override
  String weekApply(Object n) {
    return 'Plan the $n selected days';
  }

  @override
  String get weekApplyNote =>
      'Only ticked empty days are planned; days that got a plan in the meantime are skipped.';

  @override
  String get weekEditDay => 'Edit this day';

  @override
  String get weekIntro =>
      'Get suggestions for empty days in one tap; it tries not to repeat the same items across days. Planned days are left as they are.';

  @override
  String get weekNext => 'Next week';

  @override
  String get weekNoProposal => 'No valid outfit for this day.';

  @override
  String get weekOther => 'Another';

  @override
  String weekOutfitName(Object date) {
    return 'Plan · $date';
  }

  @override
  String get weekPast => 'Past day';

  @override
  String get weekPropose => 'Suggest for empty days';

  @override
  String get weekReplaceConfirm => 'Replace';

  @override
  String weekReplaceMessage(Object date) {
    return 'There\'s already a plan for $date. Replace it with the new outfit?';
  }

  @override
  String get weekReplaceTitle => 'Replace the plan?';

  @override
  String get weekRepropose => 'Suggest again';

  @override
  String get weekThis => 'This week';
}
