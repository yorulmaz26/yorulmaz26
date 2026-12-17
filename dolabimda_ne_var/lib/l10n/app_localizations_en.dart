// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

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
  String get appCompany => 'Magic Lumos Software';

  @override
  String get appName => 'ClosetNexa';

  @override
  String get appNameShort => 'ClosetNexa';

  @override
  String get appSlogan => 'Your Wardrobe. Your Style. Your World.';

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
  String get calendarReminderTitle => 'Today\'s outfit';

  @override
  String get calendarReminderTime => 'Reminder time';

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
  String get commonUndo => 'Undo';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get commonYes => 'Yes';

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
  String get featureShoppingDesc => 'Plan your needs and wishes.';

  @override
  String get featureShoppingAdd => 'Add to list';

  @override
  String get featureShoppingAnalyze => 'Analyze before buying';

  @override
  String get featureShoppingAnalyzeDesc =>
      'See how many outfits an item would create with your closet before you buy.';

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
  String get featureStyleWorldDesc =>
      'Share outfits, get inspired and recreate looks with your own closet.';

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
  String get featureStyleWorldFollowing => 'Following';

  @override
  String get featureStyleWorldFollowingDesc => 'Posts from people you follow.';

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
  String get outfitsEmptyMessage =>
      'Create your first outfit from your closet or get a suggestion.';

  @override
  String get outfitsEmptyTitle => 'No outfits yet';

  @override
  String get outfitsEmptyFavTitle => 'No favorite outfits';

  @override
  String get outfitsModes => 'Outfit modes';

  @override
  String get outfitsMoreModes => 'More outfit tools';

  @override
  String get outfitsSaved => 'Saved outfits';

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
  String get settingsLanguageSystem => 'Device language';
}
