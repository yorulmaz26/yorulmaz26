import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('tr'),
  ];

  /// key: acc.add_to_outfit
  ///
  /// In en, this message translates to:
  /// **'Add to outfit'**
  String get accAddToOutfit;

  /// key: acc.added
  ///
  /// In en, this message translates to:
  /// **'Accessory added to the outfit'**
  String get accAdded;

  /// key: acc.color_check
  ///
  /// In en, this message translates to:
  /// **'Check the colour match'**
  String get accColorCheck;

  /// key: acc.color_ok
  ///
  /// In en, this message translates to:
  /// **'Colours match'**
  String get accColorOk;

  /// key: acc.idea.hair
  ///
  /// In en, this message translates to:
  /// **'A simple or tied-up hairstyle to suit the outfit.'**
  String get accIdeaHair;

  /// key: acc.idea.makeup
  ///
  /// In en, this message translates to:
  /// **'A lip or eye shade close to the outfit\'s accent colour.'**
  String get accIdeaMakeup;

  /// key: acc.idea.nails
  ///
  /// In en, this message translates to:
  /// **'Nail polish that repeats the accent colour, or a neutral one.'**
  String get accIdeaNails;

  /// key: acc.idea.with_color
  ///
  /// In en, this message translates to:
  /// **'A piece in {color} could complete the outfit.'**
  String accIdeaWithColor(Object color);

  /// key: acc.ideas
  ///
  /// In en, this message translates to:
  /// **'Ideas (not in your wardrobe)'**
  String get accIdeas;

  /// key: acc.ideas_note
  ///
  /// In en, this message translates to:
  /// **'These are only ideas, not shopping advice.'**
  String get accIdeasNote;

  /// key: acc.intro
  ///
  /// In en, this message translates to:
  /// **'Pick an outfit to see matching accessories from your wardrobe and, separately, ideas you don\'t own. Accessories are for everyone.'**
  String get accIntro;

  /// key: acc.kind.bag
  ///
  /// In en, this message translates to:
  /// **'Bag'**
  String get accKindBag;

  /// key: acc.kind.belt
  ///
  /// In en, this message translates to:
  /// **'Belt'**
  String get accKindBelt;

  /// key: acc.kind.hair
  ///
  /// In en, this message translates to:
  /// **'Hair'**
  String get accKindHair;

  /// key: acc.kind.jewelry
  ///
  /// In en, this message translates to:
  /// **'Jewellery'**
  String get accKindJewelry;

  /// key: acc.kind.makeup
  ///
  /// In en, this message translates to:
  /// **'Make-up'**
  String get accKindMakeup;

  /// key: acc.kind.nails
  ///
  /// In en, this message translates to:
  /// **'Nails'**
  String get accKindNails;

  /// key: acc.kind.other
  ///
  /// In en, this message translates to:
  /// **'Other accessory'**
  String get accKindOther;

  /// key: acc.kind.scarf
  ///
  /// In en, this message translates to:
  /// **'Scarf'**
  String get accKindScarf;

  /// key: acc.kind.tie
  ///
  /// In en, this message translates to:
  /// **'Tie'**
  String get accKindTie;

  /// key: acc.kind.watch
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get accKindWatch;

  /// key: acc.owned
  ///
  /// In en, this message translates to:
  /// **'In your wardrobe'**
  String get accOwned;

  /// key: acc.owned_none
  ///
  /// In en, this message translates to:
  /// **'There are no clean accessories in your wardrobe.'**
  String get accOwnedNone;

  /// key: acc.suggestion_badge
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get accSuggestionBadge;

  /// key: account.delete
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDelete;

  /// key: account.delete.body
  ///
  /// In en, this message translates to:
  /// **'Your account and identity data are permanently deleted. You can also choose to delete local data on this device.'**
  String get accountDeleteBody;

  /// key: account.delete.confirm
  ///
  /// In en, this message translates to:
  /// **'Your account will be permanently deleted. This cannot be undone.'**
  String get accountDeleteConfirm;

  /// key: account.deleted
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get accountDeleted;

  /// key: account.deleted.local_question
  ///
  /// In en, this message translates to:
  /// **'Also delete this account\'s local data on this device?'**
  String get accountDeletedLocalQuestion;

  /// key: account.guest.body
  ///
  /// In en, this message translates to:
  /// **'You are using the app as a guest. With an account you can safely transfer your closet; in this version data still stays on your device.'**
  String get accountGuestBody;

  /// key: account.reauth.body
  ///
  /// In en, this message translates to:
  /// **'For your security, enter your password again.'**
  String get accountReauthBody;

  /// key: account.reauth.title
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you'**
  String get accountReauthTitle;

  /// key: account.reset_password
  ///
  /// In en, this message translates to:
  /// **'Send password reset link'**
  String get accountResetPassword;

  /// key: account.sign_out
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// key: account.sign_out.body
  ///
  /// In en, this message translates to:
  /// **'After signing out, your closet stays on this device linked to your account and reappears when you sign in again. You switch to guest mode; other accounts cannot see this data.'**
  String get accountSignOutBody;

  /// key: account.sign_out.delete_local
  ///
  /// In en, this message translates to:
  /// **'Also delete this account\'s data on this device'**
  String get accountSignOutDeleteLocal;

  /// key: account.signed_out
  ///
  /// In en, this message translates to:
  /// **'Signed out.'**
  String get accountSignedOut;

  /// key: account.verified
  ///
  /// In en, this message translates to:
  /// **'Email verified'**
  String get accountVerified;

  /// key: analyze.add_to_list
  ///
  /// In en, this message translates to:
  /// **'Add to shopping list'**
  String get analyzeAddToList;

  /// key: analyze.budget_limit
  ///
  /// In en, this message translates to:
  /// **'Your budget limit'**
  String get analyzeBudgetLimit;

  /// key: analyze.budget.no_price
  ///
  /// In en, this message translates to:
  /// **'No price entered, so the budget was not calculated. Prices are never estimated.'**
  String get analyzeBudgetNoPrice;

  /// key: analyze.budget.over
  ///
  /// In en, this message translates to:
  /// **'Over budget: together with your list the total is {total}, which is {over} over your limit.'**
  String analyzeBudgetOver(Object over, Object total);

  /// key: analyze.budget.projected
  ///
  /// In en, this message translates to:
  /// **'With this, your open shopping list totals {total}.'**
  String analyzeBudgetProjected(Object total);

  /// key: analyze.budget.within
  ///
  /// In en, this message translates to:
  /// **'Together with your list the total is {total}, within your {limit} limit.'**
  String analyzeBudgetWithin(Object limit, Object total);

  /// key: analyze.category
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get analyzeCategory;

  /// key: analyze.color
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get analyzeColor;

  /// key: analyze.color.nothing_to_compare
  ///
  /// In en, this message translates to:
  /// **'There are no clean complementary pieces with a colour to compare with.'**
  String get analyzeColorNothingToCompare;

  /// key: analyze.color.result
  ///
  /// In en, this message translates to:
  /// **'By the colour rules, it goes with {ok} of {total} clean complementary pieces.'**
  String analyzeColorResult(Object ok, Object total);

  /// key: analyze.color.unknown
  ///
  /// In en, this message translates to:
  /// **'No colour selected, so colour harmony was not calculated.'**
  String get analyzeColorUnknown;

  /// key: analyze.data_used
  ///
  /// In en, this message translates to:
  /// **'Data used: the category, colour and season of the {count} clean, active pieces in your wardrobe, plus what you entered. The rules are the same as the outfit suggestions.'**
  String analyzeDataUsed(Object count);

  /// key: analyze.intro
  ///
  /// In en, this message translates to:
  /// **'Describe the piece you are thinking of buying and see how it works with the real pieces in your wardrobe. We never produce a single score, only the components of the calculation.'**
  String get analyzeIntro;

  /// key: analyze.kind.need
  ///
  /// In en, this message translates to:
  /// **'You marked this as a need.'**
  String get analyzeKindNeed;

  /// key: analyze.kind.want
  ///
  /// In en, this message translates to:
  /// **'You marked this as a wish; there is no need to rush.'**
  String get analyzeKindWant;

  /// key: analyze.link
  ///
  /// In en, this message translates to:
  /// **'Product link'**
  String get analyzeLink;

  /// key: analyze.link.invalid
  ///
  /// In en, this message translates to:
  /// **'Only a valid link starting with https:// can be entered.'**
  String get analyzeLinkInvalid;

  /// key: analyze.link.note
  ///
  /// In en, this message translates to:
  /// **'The link is only stored as a note. Product details, price and stock are not fetched or verified from the link; enter the details manually.'**
  String get analyzeLinkNote;

  /// key: analyze.name_required
  ///
  /// In en, this message translates to:
  /// **'Enter a name to add it to the list.'**
  String get analyzeNameRequired;

  /// key: analyze.outfits
  ///
  /// In en, this message translates to:
  /// **'For {seasons}, this piece makes {count} new valid outfits possible.'**
  String analyzeOutfits(Object count, Object seasons);

  /// key: analyze.outfits.capped
  ///
  /// In en, this message translates to:
  /// **'For {seasons}, this piece makes at least {count} new valid outfits possible (counting stopped here).'**
  String analyzeOutfitsCapped(Object count, Object seasons);

  /// key: analyze.pattern
  ///
  /// In en, this message translates to:
  /// **'Pattern'**
  String get analyzePattern;

  /// key: analyze.photo.add
  ///
  /// In en, this message translates to:
  /// **'Add photo (optional)'**
  String get analyzePhotoAdd;

  /// key: analyze.photo.change
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get analyzePhotoChange;

  /// key: analyze.photo.note
  ///
  /// In en, this message translates to:
  /// **'The photo is only used on this device to suggest colours and is deleted when you leave the analysis. Category and colour are not detected automatically; you choose them.'**
  String get analyzePhotoNote;

  /// key: analyze.photo.suggested
  ///
  /// In en, this message translates to:
  /// **'Colours suggested from the photo (tap to confirm):'**
  String get analyzePhotoSuggested;

  /// key: analyze.pick_category
  ///
  /// In en, this message translates to:
  /// **'Choose a category first to see the analysis.'**
  String get analyzePickCategory;

  /// key: analyze.preview
  ///
  /// In en, this message translates to:
  /// **'Example outfits with this piece'**
  String get analyzePreview;

  /// key: analyze.preview.item
  ///
  /// In en, this message translates to:
  /// **'Example outfit {n}'**
  String analyzePreviewItem(Object n);

  /// key: analyze.preview.none
  ///
  /// In en, this message translates to:
  /// **'No valid outfit can be made with this piece right now:'**
  String get analyzePreviewNone;

  /// key: analyze.results
  ///
  /// In en, this message translates to:
  /// **'Wardrobe fit'**
  String get analyzeResults;

  /// key: analyze.seasons
  ///
  /// In en, this message translates to:
  /// **'Seasons'**
  String get analyzeSeasons;

  /// key: analyze.similar
  ///
  /// In en, this message translates to:
  /// **'Similar pieces ({count})'**
  String analyzeSimilar(Object count);

  /// key: analyze.similar.note
  ///
  /// In en, this message translates to:
  /// **'Similarity is a suggestion based on category, colour and pattern; it does not mean the items are identical.'**
  String get analyzeSimilarNote;

  /// key: analyze.slot.count
  ///
  /// In en, this message translates to:
  /// **'You already have {count} {slot} pieces for these seasons.'**
  String analyzeSlotCount(Object count, Object slot);

  /// key: analyze.slot.gap
  ///
  /// In en, this message translates to:
  /// **'You have no {slot} pieces for these seasons; this piece fills a gap.'**
  String analyzeSlotGap(Object slot);

  /// key: analyze.update_item
  ///
  /// In en, this message translates to:
  /// **'Update list item'**
  String get analyzeUpdateItem;

  /// key: app.company
  ///
  /// In en, this message translates to:
  /// **'Magic Lumos Software'**
  String get appCompany;

  /// key: app.name
  ///
  /// In en, this message translates to:
  /// **'ClosetNexa'**
  String get appName;

  /// key: app.name_short
  ///
  /// In en, this message translates to:
  /// **'ClosetNexa'**
  String get appNameShort;

  /// key: app.slogan
  ///
  /// In en, this message translates to:
  /// **'Your Wardrobe. Your Style. Your World.'**
  String get appSlogan;

  /// key: archive.add
  ///
  /// In en, this message translates to:
  /// **'Archive items'**
  String get archiveAdd;

  /// key: archive.done
  ///
  /// In en, this message translates to:
  /// **'{count} items archived.'**
  String archiveDone(Object count);

  /// key: archive.empty
  ///
  /// In en, this message translates to:
  /// **'No archived clothes.'**
  String get archiveEmpty;

  /// key: archive.intro
  ///
  /// In en, this message translates to:
  /// **'Move off-season or currently unused clothes to the archive. Archived items aren’t deleted; your past outfits stay intact and they’re left out of suggestions and active stats.'**
  String get archiveIntro;

  /// key: archive.note
  ///
  /// In en, this message translates to:
  /// **'Items without seasons count as all-season and aren’t included in the seasonal suggestion.'**
  String get archiveNote;

  /// key: archive.reason
  ///
  /// In en, this message translates to:
  /// **'Archive reason'**
  String get archiveReason;

  /// key: archive.reason.disposal
  ///
  /// In en, this message translates to:
  /// **'Given away / sold'**
  String get archiveReasonDisposal;

  /// key: archive.reason.inactive
  ///
  /// In en, this message translates to:
  /// **'Inactive (not in use for now)'**
  String get archiveReasonInactive;

  /// key: archive.reason.other
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get archiveReasonOther;

  /// key: archive.reason.season
  ///
  /// In en, this message translates to:
  /// **'Off-season'**
  String get archiveReasonSeason;

  /// key: archive.restore
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get archiveRestore;

  /// key: archive.restored
  ///
  /// In en, this message translates to:
  /// **'{count} items restored.'**
  String archiveRestored(Object count);

  /// key: archive.season.body
  ///
  /// In en, this message translates to:
  /// **'{count} of your items aren’t marked for this season. You can review and archive them if you like.'**
  String archiveSeasonBody(Object count);

  /// key: archive.season.none
  ///
  /// In en, this message translates to:
  /// **'No items are marked as off-season.'**
  String get archiveSeasonNone;

  /// key: archive.season.review
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get archiveSeasonReview;

  /// key: archive.season.title
  ///
  /// In en, this message translates to:
  /// **'Seasonal archive ({season})'**
  String archiveSeasonTitle(Object season);

  /// key: auth.email
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// key: auth.error.accountExistsWithDifferentCredential
  ///
  /// In en, this message translates to:
  /// **'This email is registered with a different sign-in method. Use that method.'**
  String get authErrorAccountExistsWithDifferentCredential;

  /// key: auth.error.cancelled
  ///
  /// In en, this message translates to:
  /// **'The action was cancelled.'**
  String get authErrorCancelled;

  /// key: auth.error.emailInUse
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Try signing in.'**
  String get authErrorEmailInUse;

  /// key: auth.error.googleFailed
  ///
  /// In en, this message translates to:
  /// **'Google sign-in could not be completed. Try again or use email.'**
  String get authErrorGoogleFailed;

  /// key: auth.error.invalidEmail
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authErrorInvalidEmail;

  /// key: auth.error.network
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get authErrorNetwork;

  /// key: auth.error.notConfigured
  ///
  /// In en, this message translates to:
  /// **'The account service is not configured in this build. You can use the app as a guest.'**
  String get authErrorNotConfigured;

  /// key: auth.error.notVerified
  ///
  /// In en, this message translates to:
  /// **'Your email is not verified yet. Check your inbox (and spam folder).'**
  String get authErrorNotVerified;

  /// key: auth.error.requiresRecentLogin
  ///
  /// In en, this message translates to:
  /// **'For your security, please sign in again before this action.'**
  String get authErrorRequiresRecentLogin;

  /// key: auth.error.tooManyRequests
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get authErrorTooManyRequests;

  /// key: auth.error.unknown
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get authErrorUnknown;

  /// key: auth.error.userDisabled
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get authErrorUserDisabled;

  /// key: auth.error.userNotFound
  ///
  /// In en, this message translates to:
  /// **'No account found for this email.'**
  String get authErrorUserNotFound;

  /// key: auth.error.weakPassword
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters with a letter and a number.'**
  String get authErrorWeakPassword;

  /// key: auth.error.wrongCredentials
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get authErrorWrongCredentials;

  /// key: auth.forgot
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get authForgot;

  /// key: auth.google
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authGoogle;

  /// key: auth.have_account
  ///
  /// In en, this message translates to:
  /// **'Have an account? Sign in'**
  String get authHaveAccount;

  /// key: auth.hide_password
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// key: auth.migrate.body
  ///
  /// In en, this message translates to:
  /// **'You have clothes, outfits and plans saved as a guest on this device. Transfer them to this account? Identical photos won\'t be duplicated.'**
  String get authMigrateBody;

  /// key: auth.migrate.done
  ///
  /// In en, this message translates to:
  /// **'Transfer complete ({count} items).'**
  String authMigrateDone(Object count);

  /// key: auth.migrate.failed
  ///
  /// In en, this message translates to:
  /// **'Transfer failed; no data was changed.'**
  String get authMigrateFailed;

  /// key: auth.migrate.keep
  ///
  /// In en, this message translates to:
  /// **'Keep separate'**
  String get authMigrateKeep;

  /// key: auth.migrate.title
  ///
  /// In en, this message translates to:
  /// **'Transfer guest closet?'**
  String get authMigrateTitle;

  /// key: auth.migrate.transfer
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get authMigrateTransfer;

  /// key: auth.name
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get authName;

  /// key: auth.no_account
  ///
  /// In en, this message translates to:
  /// **'No account? Sign up'**
  String get authNoAccount;

  /// key: auth.or
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// key: auth.password
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// key: auth.password_confirm
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authPasswordConfirm;

  /// key: auth.password_mismatch
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get authPasswordMismatch;

  /// key: auth.password_rule
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters, with a letter and a number.'**
  String get authPasswordRule;

  /// key: auth.reset.body
  ///
  /// In en, this message translates to:
  /// **'Enter your email; if you have an account we will send a reset link.'**
  String get authResetBody;

  /// key: auth.reset.send
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get authResetSend;

  /// key: auth.reset.sent
  ///
  /// In en, this message translates to:
  /// **'If an account exists, a reset link has been sent to the email.'**
  String get authResetSent;

  /// key: auth.show_password
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// key: auth.sign_up.privacy_note
  ///
  /// In en, this message translates to:
  /// **'Your account is used only to verify your identity. In this version your closet stays on this device and is not uploaded.'**
  String get authSignUpPrivacyNote;

  /// key: auth.verify.body
  ///
  /// In en, this message translates to:
  /// **'We sent a verification link to {email}. After clicking it, tap the button below.'**
  String authVerifyBody(Object email);

  /// key: auth.verify.check
  ///
  /// In en, this message translates to:
  /// **'I\'ve verified'**
  String get authVerifyCheck;

  /// key: auth.verify.later
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get authVerifyLater;

  /// key: auth.verify.later_note
  ///
  /// In en, this message translates to:
  /// **'You can use your closet without verifying; finish verification later from Profile.'**
  String get authVerifyLaterNote;

  /// key: auth.verify.ok
  ///
  /// In en, this message translates to:
  /// **'Your email is verified.'**
  String get authVerifyOk;

  /// key: auth.verify.resend
  ///
  /// In en, this message translates to:
  /// **'Resend link'**
  String get authVerifyResend;

  /// key: auth.verify.resend_wait
  ///
  /// In en, this message translates to:
  /// **'Resend in {s}s'**
  String authVerifyResendWait(Object s);

  /// key: auth.verify.sent
  ///
  /// In en, this message translates to:
  /// **'Verification email sent.'**
  String get authVerifySent;

  /// key: calendar.change_outfit
  ///
  /// In en, this message translates to:
  /// **'Change outfit'**
  String get calendarChangeOutfit;

  /// key: calendar.confirm_worn
  ///
  /// In en, this message translates to:
  /// **'Confirm as worn'**
  String get calendarConfirmWorn;

  /// key: calendar.day_empty
  ///
  /// In en, this message translates to:
  /// **'No plan for this day'**
  String get calendarDayEmpty;

  /// key: calendar.invalid_date
  ///
  /// In en, this message translates to:
  /// **'The date is invalid.'**
  String get calendarInvalidDate;

  /// key: calendar.month
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calendarMonth;

  /// key: calendar.more
  ///
  /// In en, this message translates to:
  /// **'More calendar tools'**
  String get calendarMore;

  /// key: calendar.next
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get calendarNext;

  /// key: calendar.no_plan
  ///
  /// In en, this message translates to:
  /// **'No plan'**
  String get calendarNoPlan;

  /// key: calendar.open_today
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan'**
  String get calendarOpenToday;

  /// key: calendar.outfit_removed
  ///
  /// In en, this message translates to:
  /// **'This outfit was deleted; showing its saved snapshot.'**
  String get calendarOutfitRemoved;

  /// key: calendar.pick_outfit
  ///
  /// In en, this message translates to:
  /// **'Choose a saved outfit'**
  String get calendarPickOutfit;

  /// key: calendar.planned_for
  ///
  /// In en, this message translates to:
  /// **'Planned for {date}'**
  String calendarPlannedFor(Object date);

  /// key: calendar.previous
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get calendarPrevious;

  /// key: calendar.reminder
  ///
  /// In en, this message translates to:
  /// **'Plan reminder'**
  String get calendarReminder;

  /// key: calendar.reminder.at
  ///
  /// In en, this message translates to:
  /// **'Set for {time}'**
  String calendarReminderAt(Object time);

  /// key: calendar.reminder.body
  ///
  /// In en, this message translates to:
  /// **'Your planned outfit: {name}'**
  String calendarReminderBody(Object name);

  /// key: calendar.reminder.hint
  ///
  /// In en, this message translates to:
  /// **'Optional; turning it on asks for notification permission.'**
  String get calendarReminderHint;

  /// key: calendar.reminder.past
  ///
  /// In en, this message translates to:
  /// **'A reminder can\'t be set for a past time.'**
  String get calendarReminderPast;

  /// key: calendar.reminder.permission
  ///
  /// In en, this message translates to:
  /// **'Reminders need notification permission. You can allow it in device settings; no notifications are sent without it.'**
  String get calendarReminderPermission;

  /// key: calendar.reminder.set
  ///
  /// In en, this message translates to:
  /// **'Reminder set'**
  String get calendarReminderSet;

  /// key: calendar.reminder_time
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get calendarReminderTime;

  /// key: calendar.reminder.title
  ///
  /// In en, this message translates to:
  /// **'Today\'s outfit'**
  String get calendarReminderTitle;

  /// key: calendar.remove_plan
  ///
  /// In en, this message translates to:
  /// **'Remove plan'**
  String get calendarRemovePlan;

  /// key: calendar.remove_plan.message
  ///
  /// In en, this message translates to:
  /// **'This day\'s plan will be removed. The outfit is not deleted.'**
  String get calendarRemovePlanMessage;

  /// key: calendar.remove_plan.worn_message
  ///
  /// In en, this message translates to:
  /// **'Removing the plan also undoes this day\'s wear records.'**
  String get calendarRemovePlanWornMessage;

  /// key: calendar.status.planned
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get calendarStatusPlanned;

  /// key: calendar.status.worn
  ///
  /// In en, this message translates to:
  /// **'Worn'**
  String get calendarStatusWorn;

  /// key: calendar.undo_worn
  ///
  /// In en, this message translates to:
  /// **'Undo worn confirmation'**
  String get calendarUndoWorn;

  /// key: calendar.week
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get calendarWeek;

  /// key: calendar.worn_done
  ///
  /// In en, this message translates to:
  /// **'Marked as worn; wear counts updated.'**
  String get calendarWornDone;

  /// key: calendar.worn_future
  ///
  /// In en, this message translates to:
  /// **'You can confirm as worn once the day arrives.'**
  String get calendarWornFuture;

  /// key: calendar.worn_locked
  ///
  /// In en, this message translates to:
  /// **'A worn plan can\'t be changed; undo the confirmation first.'**
  String get calendarWornLocked;

  /// key: capsule.colors
  ///
  /// In en, this message translates to:
  /// **'Colour family variety: {count}'**
  String capsuleColors(Object count);

  /// key: capsule.delete_body
  ///
  /// In en, this message translates to:
  /// **'The capsule is deleted; its clothes stay in your wardrobe.'**
  String get capsuleDeleteBody;

  /// key: capsule.empty
  ///
  /// In en, this message translates to:
  /// **'No capsules yet.'**
  String get capsuleEmpty;

  /// key: capsule.intro
  ///
  /// In en, this message translates to:
  /// **'Build a capsule of a few pieces; the app counts the real valid outfits those pieces can make.'**
  String get capsuleIntro;

  /// key: capsule.missing
  ///
  /// In en, this message translates to:
  /// **'Missing: {list}'**
  String capsuleMissing(Object list);

  /// key: capsule.name
  ///
  /// In en, this message translates to:
  /// **'Capsule name'**
  String get capsuleName;

  /// key: capsule.name_hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Autumn office'**
  String get capsuleNameHint;

  /// key: capsule.new
  ///
  /// In en, this message translates to:
  /// **'New capsule'**
  String get capsuleNew;

  /// key: capsule.no_pieces
  ///
  /// In en, this message translates to:
  /// **'No pieces selected yet.'**
  String get capsuleNoPieces;

  /// key: capsule.outfits
  ///
  /// In en, this message translates to:
  /// **'{count} valid outfits'**
  String capsuleOutfits(Object count);

  /// key: capsule.outfits_capped
  ///
  /// In en, this message translates to:
  /// **'At least {count} valid outfits'**
  String capsuleOutfitsCapped(Object count);

  /// key: capsule.per_piece
  ///
  /// In en, this message translates to:
  /// **'Outfits per piece: {value}'**
  String capsulePerPiece(Object value);

  /// key: capsule.pick
  ///
  /// In en, this message translates to:
  /// **'Choose capsule pieces'**
  String get capsulePick;

  /// key: capsule.pieces
  ///
  /// In en, this message translates to:
  /// **'Pieces ({count})'**
  String capsulePieces(Object count);

  /// key: capsule.rule_note
  ///
  /// In en, this message translates to:
  /// **'Counting follows the same rule as the suggestion engine: (top + bottom or one-piece) + shoes with matching colours. Clean/dirty status is ignored for planning.'**
  String get capsuleRuleNote;

  /// key: capsule.seasons
  ///
  /// In en, this message translates to:
  /// **'Seasons with valid outfits: {list}'**
  String capsuleSeasons(Object list);

  /// key: capsule.summary
  ///
  /// In en, this message translates to:
  /// **'{pieces} pieces · {outfits} outfits · target {target}'**
  String capsuleSummary(Object outfits, Object pieces, Object target);

  /// key: capsule.target
  ///
  /// In en, this message translates to:
  /// **'Target number of outfits'**
  String get capsuleTarget;

  /// key: capsule.target_met
  ///
  /// In en, this message translates to:
  /// **'Target of {target} outfits reached.'**
  String capsuleTargetMet(Object target);

  /// key: capsule.target_missing
  ///
  /// In en, this message translates to:
  /// **'Target {target}; {left} outfits to go.'**
  String capsuleTargetMissing(Object left, Object target);

  /// key: care2.action.done
  ///
  /// In en, this message translates to:
  /// **'Cleaned'**
  String get care2ActionDone;

  /// key: care2.action.dry_clean
  ///
  /// In en, this message translates to:
  /// **'Dry cleaning'**
  String get care2ActionDryClean;

  /// key: care2.action.iron
  ///
  /// In en, this message translates to:
  /// **'Ironed'**
  String get care2ActionIron;

  /// key: care2.action.repair
  ///
  /// In en, this message translates to:
  /// **'Send for repair'**
  String get care2ActionRepair;

  /// key: care2.action.repaired
  ///
  /// In en, this message translates to:
  /// **'Back from repair'**
  String get care2ActionRepaired;

  /// key: care2.action.wash
  ///
  /// In en, this message translates to:
  /// **'Send to wash'**
  String get care2ActionWash;

  /// key: care2.applied
  ///
  /// In en, this message translates to:
  /// **'Care logged.'**
  String get care2Applied;

  /// key: care2.group.bleach
  ///
  /// In en, this message translates to:
  /// **'Bleaching'**
  String get care2GroupBleach;

  /// key: care2.group.dry
  ///
  /// In en, this message translates to:
  /// **'Drying'**
  String get care2GroupDry;

  /// key: care2.group.iron
  ///
  /// In en, this message translates to:
  /// **'Ironing'**
  String get care2GroupIron;

  /// key: care2.group.pro
  ///
  /// In en, this message translates to:
  /// **'Professional cleaning'**
  String get care2GroupPro;

  /// key: care2.group.wash
  ///
  /// In en, this message translates to:
  /// **'Washing'**
  String get care2GroupWash;

  /// key: care2.intro
  ///
  /// In en, this message translates to:
  /// **'Log washing, dry cleaning, ironing and repairs. Statuses follow the same rules as basic care.'**
  String get care2Intro;

  /// key: care2.label
  ///
  /// In en, this message translates to:
  /// **'Care label'**
  String get care2Label;

  /// key: care2.label_note
  ///
  /// In en, this message translates to:
  /// **'Care labels are not read automatically; pick the symbols exactly as on the label. The manufacturer’s instructions always take priority.'**
  String get care2LabelNote;

  /// key: care2.no_label
  ///
  /// In en, this message translates to:
  /// **'No care label entered'**
  String get care2NoLabel;

  /// key: care2.not_allowed
  ///
  /// In en, this message translates to:
  /// **'This action isn’t possible in the item’s current status.'**
  String get care2NotAllowed;

  /// key: care2.note
  ///
  /// In en, this message translates to:
  /// **'Care note'**
  String get care2Note;

  /// key: care2.note_help
  ///
  /// In en, this message translates to:
  /// **'You can add any extra instruction written on the label.'**
  String get care2NoteHelp;

  /// key: care2.symbol.bleach_ok
  ///
  /// In en, this message translates to:
  /// **'Bleach allowed'**
  String get care2SymbolBleachOk;

  /// key: care2.symbol.dry_clean
  ///
  /// In en, this message translates to:
  /// **'Dry clean'**
  String get care2SymbolDryClean;

  /// key: care2.symbol.flat_dry
  ///
  /// In en, this message translates to:
  /// **'Dry flat'**
  String get care2SymbolFlatDry;

  /// key: care2.symbol.hand_wash
  ///
  /// In en, this message translates to:
  /// **'Hand wash'**
  String get care2SymbolHandWash;

  /// key: care2.symbol.iron_high
  ///
  /// In en, this message translates to:
  /// **'Iron high'**
  String get care2SymbolIronHigh;

  /// key: care2.symbol.iron_low
  ///
  /// In en, this message translates to:
  /// **'Iron low'**
  String get care2SymbolIronLow;

  /// key: care2.symbol.iron_medium
  ///
  /// In en, this message translates to:
  /// **'Iron medium'**
  String get care2SymbolIronMedium;

  /// key: care2.symbol.line_dry
  ///
  /// In en, this message translates to:
  /// **'Line dry'**
  String get care2SymbolLineDry;

  /// key: care2.symbol.no_bleach
  ///
  /// In en, this message translates to:
  /// **'Do not bleach'**
  String get care2SymbolNoBleach;

  /// key: care2.symbol.no_dry_clean
  ///
  /// In en, this message translates to:
  /// **'Do not dry clean'**
  String get care2SymbolNoDryClean;

  /// key: care2.symbol.no_iron
  ///
  /// In en, this message translates to:
  /// **'Do not iron'**
  String get care2SymbolNoIron;

  /// key: care2.symbol.no_tumble
  ///
  /// In en, this message translates to:
  /// **'Do not tumble dry'**
  String get care2SymbolNoTumble;

  /// key: care2.symbol.no_wash
  ///
  /// In en, this message translates to:
  /// **'Do not wash'**
  String get care2SymbolNoWash;

  /// key: care2.symbol.tumble_low
  ///
  /// In en, this message translates to:
  /// **'Tumble dry low'**
  String get care2SymbolTumbleLow;

  /// key: care2.symbol.tumble_normal
  ///
  /// In en, this message translates to:
  /// **'Tumble dry'**
  String get care2SymbolTumbleNormal;

  /// key: care2.symbol.wash_30
  ///
  /// In en, this message translates to:
  /// **'Wash at 30 °C'**
  String get care2SymbolWash30;

  /// key: care2.symbol.wash_40
  ///
  /// In en, this message translates to:
  /// **'Wash at 40 °C'**
  String get care2SymbolWash40;

  /// key: care2.symbol.wash_60
  ///
  /// In en, this message translates to:
  /// **'Wash at 60 °C'**
  String get care2SymbolWash60;

  /// key: cat.accessories
  ///
  /// In en, this message translates to:
  /// **'Other accessories'**
  String get catAccessories;

  /// key: cat.bags
  ///
  /// In en, this message translates to:
  /// **'Bags'**
  String get catBags;

  /// key: cat.belts
  ///
  /// In en, this message translates to:
  /// **'Belts'**
  String get catBelts;

  /// key: cat.bottoms
  ///
  /// In en, this message translates to:
  /// **'Bottoms'**
  String get catBottoms;

  /// key: cat.bottoms.jeans
  ///
  /// In en, this message translates to:
  /// **'Jeans'**
  String get catBottomsJeans;

  /// key: cat.bottoms.leggings
  ///
  /// In en, this message translates to:
  /// **'Leggings'**
  String get catBottomsLeggings;

  /// key: cat.bottoms.shorts
  ///
  /// In en, this message translates to:
  /// **'Shorts'**
  String get catBottomsShorts;

  /// key: cat.bottoms.trousers
  ///
  /// In en, this message translates to:
  /// **'Trousers'**
  String get catBottomsTrousers;

  /// key: cat.dresses
  ///
  /// In en, this message translates to:
  /// **'Dresses'**
  String get catDresses;

  /// key: cat.jewelry
  ///
  /// In en, this message translates to:
  /// **'Jewelry'**
  String get catJewelry;

  /// key: cat.jumpsuits
  ///
  /// In en, this message translates to:
  /// **'Jumpsuits'**
  String get catJumpsuits;

  /// key: cat.outerwear
  ///
  /// In en, this message translates to:
  /// **'Outerwear'**
  String get catOuterwear;

  /// key: cat.outerwear.blazer
  ///
  /// In en, this message translates to:
  /// **'Blazer'**
  String get catOuterwearBlazer;

  /// key: cat.outerwear.coat
  ///
  /// In en, this message translates to:
  /// **'Coat'**
  String get catOuterwearCoat;

  /// key: cat.outerwear.jacket
  ///
  /// In en, this message translates to:
  /// **'Jacket'**
  String get catOuterwearJacket;

  /// key: cat.outerwear.trench
  ///
  /// In en, this message translates to:
  /// **'Trench coat'**
  String get catOuterwearTrench;

  /// key: cat.scarves
  ///
  /// In en, this message translates to:
  /// **'Scarves'**
  String get catScarves;

  /// key: cat.shoes
  ///
  /// In en, this message translates to:
  /// **'Shoes'**
  String get catShoes;

  /// key: cat.shoes.boots
  ///
  /// In en, this message translates to:
  /// **'Boots'**
  String get catShoesBoots;

  /// key: cat.shoes.flats
  ///
  /// In en, this message translates to:
  /// **'Flats'**
  String get catShoesFlats;

  /// key: cat.shoes.heels
  ///
  /// In en, this message translates to:
  /// **'Heels'**
  String get catShoesHeels;

  /// key: cat.shoes.loafers
  ///
  /// In en, this message translates to:
  /// **'Loafers'**
  String get catShoesLoafers;

  /// key: cat.shoes.sandals
  ///
  /// In en, this message translates to:
  /// **'Sandals'**
  String get catShoesSandals;

  /// key: cat.shoes.sneakers
  ///
  /// In en, this message translates to:
  /// **'Sneakers'**
  String get catShoesSneakers;

  /// key: cat.skirts
  ///
  /// In en, this message translates to:
  /// **'Skirts'**
  String get catSkirts;

  /// key: cat.suits
  ///
  /// In en, this message translates to:
  /// **'Suits'**
  String get catSuits;

  /// key: cat.ties
  ///
  /// In en, this message translates to:
  /// **'Ties'**
  String get catTies;

  /// key: cat.tops
  ///
  /// In en, this message translates to:
  /// **'Tops'**
  String get catTops;

  /// key: cat.tops.blouse
  ///
  /// In en, this message translates to:
  /// **'Blouse'**
  String get catTopsBlouse;

  /// key: cat.tops.cardigan
  ///
  /// In en, this message translates to:
  /// **'Cardigan'**
  String get catTopsCardigan;

  /// key: cat.tops.shirt
  ///
  /// In en, this message translates to:
  /// **'Shirt'**
  String get catTopsShirt;

  /// key: cat.tops.sweater
  ///
  /// In en, this message translates to:
  /// **'Sweater'**
  String get catTopsSweater;

  /// key: cat.tops.tshirt
  ///
  /// In en, this message translates to:
  /// **'T-shirt'**
  String get catTopsTshirt;

  /// key: cat.watches
  ///
  /// In en, this message translates to:
  /// **'Watches'**
  String get catWatches;

  /// key: challenge.abandon
  ///
  /// In en, this message translates to:
  /// **'Give up'**
  String get challengeAbandon;

  /// key: challenge.active
  ///
  /// In en, this message translates to:
  /// **'Active challenges'**
  String get challengeActive;

  /// key: challenge.available
  ///
  /// In en, this message translates to:
  /// **'Start a challenge'**
  String get challengeAvailable;

  /// key: challenge.few_pieces.desc
  ///
  /// In en, this message translates to:
  /// **'Pick 3–10 pieces; on 5 of the next 7 days, wear only those.'**
  String get challengeFewPiecesDesc;

  /// key: challenge.few_pieces.min
  ///
  /// In en, this message translates to:
  /// **'Please choose at least 3 pieces.'**
  String get challengeFewPiecesMin;

  /// key: challenge.few_pieces.pick
  ///
  /// In en, this message translates to:
  /// **'Pick 3–10 pieces'**
  String get challengeFewPiecesPick;

  /// key: challenge.few_pieces.title
  ///
  /// In en, this message translates to:
  /// **'A week with few pieces'**
  String get challengeFewPiecesTitle;

  /// key: challenge.forgotten.desc
  ///
  /// In en, this message translates to:
  /// **'Within 14 days, wear a piece you haven’t worn for 90 days.'**
  String get challengeForgottenDesc;

  /// key: challenge.forgotten.none
  ///
  /// In en, this message translates to:
  /// **'No piece unworn for 90 days was found; this challenge isn’t needed right now.'**
  String get challengeForgottenNone;

  /// key: challenge.forgotten.title
  ///
  /// In en, this message translates to:
  /// **'Forgotten piece'**
  String get challengeForgottenTitle;

  /// key: challenge.history
  ///
  /// In en, this message translates to:
  /// **'Past challenges'**
  String get challengeHistory;

  /// key: challenge.intro
  ///
  /// In en, this message translates to:
  /// **'Optional discovery challenges help you rediscover what you own. Progress comes only from real wear records; no challenge requires shopping.'**
  String get challengeIntro;

  /// key: challenge.no_shopping.desc
  ///
  /// In en, this message translates to:
  /// **'Go 7 days without logging a new clothing purchase. An item with a purchase date or a shopping entry marked “bought” ends the challenge.'**
  String get challengeNoShoppingDesc;

  /// key: challenge.no_shopping.title
  ///
  /// In en, this message translates to:
  /// **'No-shopping week'**
  String get challengeNoShoppingTitle;

  /// key: challenge.note
  ///
  /// In en, this message translates to:
  /// **'Progress updates when you confirm an outfit as worn in the calendar or log a wear.'**
  String get challengeNote;

  /// key: challenge.progress
  ///
  /// In en, this message translates to:
  /// **'Progress: {progress}/{target}'**
  String challengeProgress(Object progress, Object target);

  /// key: challenge.seven_days.desc
  ///
  /// In en, this message translates to:
  /// **'Within 14 days, wear a different outfit on 7 separate days.'**
  String get challengeSevenDaysDesc;

  /// key: challenge.seven_days.title
  ///
  /// In en, this message translates to:
  /// **'7 different days'**
  String get challengeSevenDaysTitle;

  /// key: challenge.start
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get challengeStart;

  /// key: challenge.started
  ///
  /// In en, this message translates to:
  /// **'Challenge started.'**
  String get challengeStarted;

  /// key: challenge.state.abandoned
  ///
  /// In en, this message translates to:
  /// **'Given up'**
  String get challengeStateAbandoned;

  /// key: challenge.state.active
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get challengeStateActive;

  /// key: challenge.state.completed
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get challengeStateCompleted;

  /// key: challenge.state.expired
  ///
  /// In en, this message translates to:
  /// **'Time’s up'**
  String get challengeStateExpired;

  /// key: challenge.state.failed
  ///
  /// In en, this message translates to:
  /// **'Not completed'**
  String get challengeStateFailed;

  /// key: chat.bubble.local
  ///
  /// In en, this message translates to:
  /// **'Local suggestion'**
  String get chatBubbleLocal;

  /// key: chat.clear.body
  ///
  /// In en, this message translates to:
  /// **'All chat history on this device is permanently deleted.'**
  String get chatClearBody;

  /// key: chat.clear.confirm
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get chatClearConfirm;

  /// key: chat.clear.title
  ///
  /// In en, this message translates to:
  /// **'Delete chat'**
  String get chatClearTitle;

  /// key: chat.consent.not_sent
  ///
  /// In en, this message translates to:
  /// **'Not sent: photos, notes, prices, location.'**
  String get chatConsentNotSent;

  /// key: chat.consent.sent
  ///
  /// In en, this message translates to:
  /// **'Sent: your request and your clothes\' ID, category, colour, season, pattern and material.'**
  String get chatConsentSent;

  /// key: chat.consent.title
  ///
  /// In en, this message translates to:
  /// **'Allow the AI style assistant'**
  String get chatConsentTitle;

  /// key: chat.consent.training
  ///
  /// In en, this message translates to:
  /// **'Your data is not used for model training or analytics.'**
  String get chatConsentTraining;

  /// key: chat.consent.voice
  ///
  /// In en, this message translates to:
  /// **'For voice requests only the text you confirm is sent; no audio is sent.'**
  String get chatConsentVoice;

  /// key: chat.dropped
  ///
  /// In en, this message translates to:
  /// **'{n} suggested items not in your wardrobe were hidden.'**
  String chatDropped(Object n);

  /// key: chat.fallback.invalid
  ///
  /// In en, this message translates to:
  /// **'The AI couldn\'t give a valid answer; no quota was used. Below are suggestions from the on-device engine.'**
  String get chatFallbackInvalid;

  /// key: chat.fallback.no_consent
  ///
  /// In en, this message translates to:
  /// **'AI permission is off. The on-device engine was used; nothing was sent.'**
  String get chatFallbackNoConsent;

  /// key: chat.fallback.not_configured
  ///
  /// In en, this message translates to:
  /// **'The AI style assistant isn\'t set up on the server in this version. The on-device engine was used.'**
  String get chatFallbackNotConfigured;

  /// key: chat.fallback.offline
  ///
  /// In en, this message translates to:
  /// **'No connection. The on-device engine was used.'**
  String get chatFallbackOffline;

  /// key: chat.fallback.quota
  ///
  /// In en, this message translates to:
  /// **'Your AI quota is used up. Until it renews, the on-device engine is used.'**
  String get chatFallbackQuota;

  /// key: chat.fallback.rate
  ///
  /// In en, this message translates to:
  /// **'Too many requests; try again shortly. Local suggestions for now:'**
  String get chatFallbackRate;

  /// key: chat.fallback.signed_out
  ///
  /// In en, this message translates to:
  /// **'The AI assistant needs you to sign in. The on-device engine was used.'**
  String get chatFallbackSignedOut;

  /// key: chat.fallback.unavailable
  ///
  /// In en, this message translates to:
  /// **'The AI is temporarily unavailable. The on-device engine was used.'**
  String get chatFallbackUnavailable;

  /// key: chat.hint
  ///
  /// In en, this message translates to:
  /// **'E.g. what should I wear to school tomorrow with my black trousers?'**
  String get chatHint;

  /// key: chat.listening
  ///
  /// In en, this message translates to:
  /// **'Listening… you can edit the text before sending'**
  String get chatListening;

  /// key: chat.local.empty
  ///
  /// In en, this message translates to:
  /// **'Not enough clean items in your wardrobe for a suggestion.'**
  String get chatLocalEmpty;

  /// key: chat.local.more
  ///
  /// In en, this message translates to:
  /// **'Open in advanced suggestions'**
  String get chatLocalMore;

  /// key: chat.local_note
  ///
  /// In en, this message translates to:
  /// **'The AI can only suggest real items from your wardrobe. Suggestions you don\'t own are shown separately as \"not in your wardrobe\".'**
  String get chatLocalNote;

  /// key: chat.local.title
  ///
  /// In en, this message translates to:
  /// **'From the on-device engine'**
  String get chatLocalTitle;

  /// key: chat.mic.start
  ///
  /// In en, this message translates to:
  /// **'Voice request'**
  String get chatMicStart;

  /// key: chat.mic.stop
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get chatMicStop;

  /// key: chat.mic.unavailable
  ///
  /// In en, this message translates to:
  /// **'Microphone permission was denied or speech recognition isn\'t available. You can keep typing.'**
  String get chatMicUnavailable;

  /// key: chat.missing.badge
  ///
  /// In en, this message translates to:
  /// **'Not owned'**
  String get chatMissingBadge;

  /// key: chat.missing.note
  ///
  /// In en, this message translates to:
  /// **'These are only ideas; they aren\'t in your wardrobe.'**
  String get chatMissingNote;

  /// key: chat.missing.title
  ///
  /// In en, this message translates to:
  /// **'Ideas not in your wardrobe'**
  String get chatMissingTitle;

  /// key: chat.outfit
  ///
  /// In en, this message translates to:
  /// **'Outfit {n}'**
  String chatOutfit(Object n);

  /// key: chat.send
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// key: chat.sign_in
  ///
  /// In en, this message translates to:
  /// **'The AI style assistant needs an account. Without signing in you can still use the on-device engine.'**
  String get chatSignIn;

  /// key: cloud.error.already_member
  ///
  /// In en, this message translates to:
  /// **'You are already a member of this family.'**
  String get cloudErrorAlreadyMember;

  /// key: cloud.error.family_full
  ///
  /// In en, this message translates to:
  /// **'This group is full; no more members can join.'**
  String get cloudErrorFamilyFull;

  /// key: cloud.error.generic
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again later.'**
  String get cloudErrorGeneric;

  /// key: cloud.error.invitation_expired
  ///
  /// In en, this message translates to:
  /// **'This invitation has expired. Ask for a new one.'**
  String get cloudErrorInvitationExpired;

  /// key: cloud.error.invitation_invalid
  ///
  /// In en, this message translates to:
  /// **'The invitation is invalid or was revoked.'**
  String get cloudErrorInvitationInvalid;

  /// key: cloud.error.not_allowed
  ///
  /// In en, this message translates to:
  /// **'You don’t have permission for this.'**
  String get cloudErrorNotAllowed;

  /// key: cloud.error.not_configured
  ///
  /// In en, this message translates to:
  /// **'This cloud service is unavailable right now: it isn’t set up on the server yet.'**
  String get cloudErrorNotConfigured;

  /// key: cloud.error.offline
  ///
  /// In en, this message translates to:
  /// **'Couldn’t connect. Check your internet and try again.'**
  String get cloudErrorOffline;

  /// key: cloud.error.quota
  ///
  /// In en, this message translates to:
  /// **'Usage limit reached. Try again later.'**
  String get cloudErrorQuota;

  /// key: cloud.error.sign_in
  ///
  /// In en, this message translates to:
  /// **'You need to sign in with your account for this.'**
  String get cloudErrorSignIn;

  /// key: cloud.error.too_many_families
  ///
  /// In en, this message translates to:
  /// **'You can create up to 3 groups.'**
  String get cloudErrorTooManyFamilies;

  /// key: cloud.error.transfer_first
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership to another member before leaving.'**
  String get cloudErrorTransferFirst;

  /// key: cloud.need_account
  ///
  /// In en, this message translates to:
  /// **'Sign in with your account to use this. As a guest, your data stays on this device only.'**
  String get cloudNeedAccount;

  /// key: cloud.unavailable.title
  ///
  /// In en, this message translates to:
  /// **'Not available right now'**
  String get cloudUnavailableTitle;

  /// key: color.beige
  ///
  /// In en, this message translates to:
  /// **'Beige'**
  String get colorBeige;

  /// key: color.black
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get colorBlack;

  /// key: color.blue
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorBlue;

  /// key: color.brown
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get colorBrown;

  /// key: color.burgundy
  ///
  /// In en, this message translates to:
  /// **'Burgundy'**
  String get colorBurgundy;

  /// key: color.camel
  ///
  /// In en, this message translates to:
  /// **'Camel'**
  String get colorCamel;

  /// key: color.charcoal
  ///
  /// In en, this message translates to:
  /// **'Charcoal'**
  String get colorCharcoal;

  /// key: color.cobalt
  ///
  /// In en, this message translates to:
  /// **'Cobalt blue'**
  String get colorCobalt;

  /// key: color.copper
  ///
  /// In en, this message translates to:
  /// **'Copper'**
  String get colorCopper;

  /// key: color.coral
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get colorCoral;

  /// key: color.cream
  ///
  /// In en, this message translates to:
  /// **'Cream'**
  String get colorCream;

  /// key: color.denim
  ///
  /// In en, this message translates to:
  /// **'Denim blue'**
  String get colorDenim;

  /// key: color.emerald
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get colorEmerald;

  /// key: color.fuchsia
  ///
  /// In en, this message translates to:
  /// **'Fuchsia'**
  String get colorFuchsia;

  /// key: color.gold
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get colorGold;

  /// key: color.green
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorGreen;

  /// key: color.grey
  ///
  /// In en, this message translates to:
  /// **'Grey'**
  String get colorGrey;

  /// key: color.indigo
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get colorIndigo;

  /// key: color.khaki
  ///
  /// In en, this message translates to:
  /// **'Khaki'**
  String get colorKhaki;

  /// key: color.lavender
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get colorLavender;

  /// key: color.lightblue
  ///
  /// In en, this message translates to:
  /// **'Light blue'**
  String get colorLightblue;

  /// key: color.lightgrey
  ///
  /// In en, this message translates to:
  /// **'Light grey'**
  String get colorLightgrey;

  /// key: color.lilac
  ///
  /// In en, this message translates to:
  /// **'Lilac'**
  String get colorLilac;

  /// key: color.mint
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get colorMint;

  /// key: color.mustard
  ///
  /// In en, this message translates to:
  /// **'Mustard'**
  String get colorMustard;

  /// key: color.navy
  ///
  /// In en, this message translates to:
  /// **'Navy'**
  String get colorNavy;

  /// key: color.olive
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get colorOlive;

  /// key: color.orange
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get colorOrange;

  /// key: color.pink
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get colorPink;

  /// key: color.powderpink
  ///
  /// In en, this message translates to:
  /// **'Powder pink'**
  String get colorPowderpink;

  /// key: color.purple
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get colorPurple;

  /// key: color.red
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colorRed;

  /// key: color.salmon
  ///
  /// In en, this message translates to:
  /// **'Salmon'**
  String get colorSalmon;

  /// key: color.silver
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get colorSilver;

  /// key: color.taupe
  ///
  /// In en, this message translates to:
  /// **'Taupe'**
  String get colorTaupe;

  /// key: color.teal
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get colorTeal;

  /// key: color.terracotta
  ///
  /// In en, this message translates to:
  /// **'Terracotta'**
  String get colorTerracotta;

  /// key: color.turquoise
  ///
  /// In en, this message translates to:
  /// **'Turquoise'**
  String get colorTurquoise;

  /// key: color.white
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get colorWhite;

  /// key: color.yellow
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get colorYellow;

  /// key: coloran.add_manual
  ///
  /// In en, this message translates to:
  /// **'Choose colours'**
  String get coloranAddManual;

  /// key: coloran.added
  ///
  /// In en, this message translates to:
  /// **'Added to palette.'**
  String get coloranAdded;

  /// key: coloran.already
  ///
  /// In en, this message translates to:
  /// **'This colour is already in your palette.'**
  String get coloranAlready;

  /// key: coloran.decode_failed
  ///
  /// In en, this message translates to:
  /// **'The photo couldn’t be opened.'**
  String get coloranDecodeFailed;

  /// key: coloran.intro
  ///
  /// In en, this message translates to:
  /// **'Build a personal palette from colours you like. It’s used as your favourite colours in suggestions and analyses.'**
  String get coloranIntro;

  /// key: coloran.nearest
  ///
  /// In en, this message translates to:
  /// **'Closest colour: {name}'**
  String coloranNearest(Object name);

  /// key: coloran.no_inference
  ///
  /// In en, this message translates to:
  /// **'The photo is optional, processed only on your device and not saved. The app makes no inferences about your face, skin or background; you decide the palette.'**
  String get coloranNoInference;

  /// key: coloran.palette
  ///
  /// In en, this message translates to:
  /// **'My palette'**
  String get coloranPalette;

  /// key: coloran.palette_empty
  ///
  /// In en, this message translates to:
  /// **'Your palette is empty. Add colours below.'**
  String get coloranPaletteEmpty;

  /// key: coloran.photo
  ///
  /// In en, this message translates to:
  /// **'Sample a colour from a photo (optional)'**
  String get coloranPhoto;

  /// key: coloran.photo_help
  ///
  /// In en, this message translates to:
  /// **'Choose a photo and tap the spot whose colour you want, for example a fabric you like.'**
  String get coloranPhotoHelp;

  /// key: coloran.pick
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get coloranPick;

  /// key: coloran.pick_other
  ///
  /// In en, this message translates to:
  /// **'Choose another photo'**
  String get coloranPickOther;

  /// key: coloran.tap_hint
  ///
  /// In en, this message translates to:
  /// **'Tap the photo to sample a colour.'**
  String get coloranTapHint;

  /// key: coloran.uncertain
  ///
  /// In en, this message translates to:
  /// **'The sample may be uneven or the light too dim/bright; please check the result.'**
  String get coloranUncertain;

  /// key: coloran.uncertainty
  ///
  /// In en, this message translates to:
  /// **'Colours in photos can look different from reality depending on light, camera and white balance, so the sample is only a suggestion.'**
  String get coloranUncertainty;

  /// key: colorfamily.blue
  ///
  /// In en, this message translates to:
  /// **'Blues'**
  String get colorfamilyBlue;

  /// key: colorfamily.brown
  ///
  /// In en, this message translates to:
  /// **'Browns'**
  String get colorfamilyBrown;

  /// key: colorfamily.green
  ///
  /// In en, this message translates to:
  /// **'Greens'**
  String get colorfamilyGreen;

  /// key: colorfamily.neutral
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get colorfamilyNeutral;

  /// key: colorfamily.orange
  ///
  /// In en, this message translates to:
  /// **'Oranges'**
  String get colorfamilyOrange;

  /// key: colorfamily.pink
  ///
  /// In en, this message translates to:
  /// **'Pinks'**
  String get colorfamilyPink;

  /// key: colorfamily.purple
  ///
  /// In en, this message translates to:
  /// **'Purples'**
  String get colorfamilyPurple;

  /// key: colorfamily.red
  ///
  /// In en, this message translates to:
  /// **'Reds'**
  String get colorfamilyRed;

  /// key: colorfamily.yellow
  ///
  /// In en, this message translates to:
  /// **'Yellows'**
  String get colorfamilyYellow;

  /// key: coming_soon.body
  ///
  /// In en, this message translates to:
  /// **'This feature will be available in a future update.'**
  String get comingSoonBody;

  /// key: coming_soon.interest
  ///
  /// In en, this message translates to:
  /// **'I\'m interested'**
  String get comingSoonInterest;

  /// key: coming_soon.interest_hint
  ///
  /// In en, this message translates to:
  /// **'This choice is stored only on this device and is not sent anywhere.'**
  String get comingSoonInterestHint;

  /// key: coming_soon.interest_removed_snack
  ///
  /// In en, this message translates to:
  /// **'Interest removed.'**
  String get comingSoonInterestRemovedSnack;

  /// key: coming_soon.interest_saved
  ///
  /// In en, this message translates to:
  /// **'Interest saved'**
  String get comingSoonInterestSaved;

  /// key: coming_soon.interest_snack
  ///
  /// In en, this message translates to:
  /// **'Your interest was saved on this device.'**
  String get comingSoonInterestSnack;

  /// key: coming_soon.label
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonLabel;

  /// key: common.add
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// key: common.apply
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get commonApply;

  /// key: common.back
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get commonBack;

  /// key: common.cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// key: common.clear
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// key: common.close
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// key: common.coming_soon
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get commonComingSoon;

  /// key: common.continue
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// key: common.delete
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// key: common.deleted
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get commonDeleted;

  /// key: common.done
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// key: common.edit
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// key: common.favorite
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get commonFavorite;

  /// key: common.favorites
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get commonFavorites;

  /// key: common.filter
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get commonFilter;

  /// key: common.loading
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get commonLoading;

  /// key: common.no
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// key: common.none
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get commonNone;

  /// key: common.not_calculable
  ///
  /// In en, this message translates to:
  /// **'Not calculable yet'**
  String get commonNotCalculable;

  /// key: common.notifications
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get commonNotifications;

  /// key: common.optional
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get commonOptional;

  /// key: common.premium_badge
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get commonPremiumBadge;

  /// key: common.required
  ///
  /// In en, this message translates to:
  /// **'Required field'**
  String get commonRequired;

  /// key: common.retry
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// key: common.save
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// key: common.saved
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get commonSaved;

  /// key: common.search
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// key: common.see_all
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get commonSeeAll;

  /// key: common.skip
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// key: common.today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// key: common.unavailable_short
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get commonUnavailableShort;

  /// key: common.undo
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// key: common.unknown
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get commonUnknown;

  /// key: common.yes
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// key: consent.off
  ///
  /// In en, this message translates to:
  /// **'Off — nothing is sent'**
  String get consentOff;

  /// key: consent.on
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get consentOn;

  /// key: consent.revoke_note
  ///
  /// In en, this message translates to:
  /// **'You can turn this off any time; no new request starts after that.'**
  String get consentRevokeNote;

  /// key: consent.sign_in.action
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get consentSignInAction;

  /// key: consent.sign_in.title
  ///
  /// In en, this message translates to:
  /// **'Account required'**
  String get consentSignInTitle;

  /// key: couple.create
  ///
  /// In en, this message translates to:
  /// **'Create couple group'**
  String get coupleCreate;

  /// key: couple.created
  ///
  /// In en, this message translates to:
  /// **'Couple group created. Now invite your partner.'**
  String get coupleCreated;

  /// key: couple.intro
  ///
  /// In en, this message translates to:
  /// **'Two adults can see colour- and style-matched outfits by sharing the items they choose. Each of you must consent separately.'**
  String get coupleIntro;

  /// key: couple.invite.action
  ///
  /// In en, this message translates to:
  /// **'Invite your partner'**
  String get coupleInviteAction;

  /// key: couple.invite.title
  ///
  /// In en, this message translates to:
  /// **'Partner invitation'**
  String get coupleInviteTitle;

  /// key: couple.leave
  ///
  /// In en, this message translates to:
  /// **'Leave couple group'**
  String get coupleLeave;

  /// key: couple.leave.body
  ///
  /// In en, this message translates to:
  /// **'If you leave, sharing closes immediately and your shared items are deleted.'**
  String get coupleLeaveBody;

  /// key: couple.my_consent
  ///
  /// In en, this message translates to:
  /// **'I consent to couple sharing'**
  String get coupleMyConsent;

  /// key: couple.my_consent.help
  ///
  /// In en, this message translates to:
  /// **'If you withdraw consent, sharing closes immediately and your shared items are deleted.'**
  String get coupleMyConsentHelp;

  /// key: couple.note.adults
  ///
  /// In en, this message translates to:
  /// **'Couple sharing is for two adults only.'**
  String get coupleNoteAdults;

  /// key: couple.note.revoke
  ///
  /// In en, this message translates to:
  /// **'Access closes immediately when either of you withdraws consent or leaves.'**
  String get coupleNoteRevoke;

  /// key: couple.pair.mine
  ///
  /// In en, this message translates to:
  /// **'You: {items}'**
  String couplePairMine(Object items);

  /// key: couple.pair.partner
  ///
  /// In en, this message translates to:
  /// **'Your partner: {items}'**
  String couplePairPartner(Object items);

  /// key: couple.partner_consent.no
  ///
  /// In en, this message translates to:
  /// **'Your partner hasn’t consented yet.'**
  String get couplePartnerConsentNo;

  /// key: couple.partner_consent.yes
  ///
  /// In en, this message translates to:
  /// **'Your partner has consented.'**
  String get couplePartnerConsentYes;

  /// key: couple.partner_shared
  ///
  /// In en, this message translates to:
  /// **'Items shared by your partner: {n}'**
  String couplePartnerShared(Object n);

  /// key: couple.share.empty
  ///
  /// In en, this message translates to:
  /// **'There are no items in your wardrobe to share.'**
  String get coupleShareEmpty;

  /// key: couple.share.title
  ///
  /// In en, this message translates to:
  /// **'Items you share'**
  String get coupleShareTitle;

  /// key: couple.share.what
  ///
  /// In en, this message translates to:
  /// **'Only name, type, colour, season and occasion are shared. Photos, prices, brands and notes are not.'**
  String get coupleShareWhat;

  /// key: couple.status.closed
  ///
  /// In en, this message translates to:
  /// **'Sharing is closed: both consents are needed.'**
  String get coupleStatusClosed;

  /// key: couple.status.open
  ///
  /// In en, this message translates to:
  /// **'Sharing is open'**
  String get coupleStatusOpen;

  /// key: couple.suggest.action
  ///
  /// In en, this message translates to:
  /// **'Suggest matching outfits'**
  String get coupleSuggestAction;

  /// key: couple.suggest.none
  ///
  /// In en, this message translates to:
  /// **'No valid matching outfit pair can be made from the shared items right now.'**
  String get coupleSuggestNone;

  /// key: couple.suggest.title
  ///
  /// In en, this message translates to:
  /// **'Outfits that match together'**
  String get coupleSuggestTitle;

  /// key: couple.unnamed
  ///
  /// In en, this message translates to:
  /// **'Unnamed item'**
  String get coupleUnnamed;

  /// key: couple.waiting_partner
  ///
  /// In en, this message translates to:
  /// **'Waiting for your partner to join'**
  String get coupleWaitingPartner;

  /// key: daily.alternatives
  ///
  /// In en, this message translates to:
  /// **'Alternatives'**
  String get dailyAlternatives;

  /// key: daily.alternatives_note
  ///
  /// In en, this message translates to:
  /// **'If you pick an alternative, you\'ll be asked before the current plan is replaced.'**
  String get dailyAlternativesNote;

  /// key: daily.dirty.message
  ///
  /// In en, this message translates to:
  /// **'Selected items are marked dirty and won\'t be suggested until they\'re clean. You can select none.'**
  String get dailyDirtyMessage;

  /// key: daily.dirty.title
  ///
  /// In en, this message translates to:
  /// **'Which items need washing?'**
  String get dailyDirtyTitle;

  /// key: daily.no_plan
  ///
  /// In en, this message translates to:
  /// **'No plan for this day; you can plan one of the suggestions below.'**
  String get dailyNoPlan;

  /// key: daily.notif.body
  ///
  /// In en, this message translates to:
  /// **'Take a look at today\'s plan and suggestions.'**
  String get dailyNotifBody;

  /// key: daily.notif.title
  ///
  /// In en, this message translates to:
  /// **'What should I wear today?'**
  String get dailyNotifTitle;

  /// key: daily.open_day
  ///
  /// In en, this message translates to:
  /// **'Open day'**
  String get dailyOpenDay;

  /// key: daily.plan
  ///
  /// In en, this message translates to:
  /// **'Plan for the day'**
  String get dailyPlan;

  /// key: daily.reminder
  ///
  /// In en, this message translates to:
  /// **'Morning reminder'**
  String get dailyReminder;

  /// key: daily.reminder.at
  ///
  /// In en, this message translates to:
  /// **'Around {time}'**
  String dailyReminderAt(Object time);

  /// key: daily.reminder.denied
  ///
  /// In en, this message translates to:
  /// **'Notifications aren\'t allowed; you can still see suggestions in the app.'**
  String get dailyReminderDenied;

  /// key: daily.reminder.note
  ///
  /// In en, this message translates to:
  /// **'The reminder is set again for the next morning each time you open the app. It may arrive a few minutes late due to battery and system limits.'**
  String get dailyReminderNote;

  /// key: daily.reminder.off
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get dailyReminderOff;

  /// key: daily.reminder.set
  ///
  /// In en, this message translates to:
  /// **'Morning reminder set'**
  String get dailyReminderSet;

  /// key: daily.reminder.time
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get dailyReminderTime;

  /// key: daily.reminder.toggle
  ///
  /// In en, this message translates to:
  /// **'Remind me each morning'**
  String get dailyReminderToggle;

  /// key: daily.show_alternatives
  ///
  /// In en, this message translates to:
  /// **'Show alternatives'**
  String get dailyShowAlternatives;

  /// key: daily.suggestions
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get dailySuggestions;

  /// key: daily.tomorrow
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dailyTomorrow;

  /// key: daily.weather_concern
  ///
  /// In en, this message translates to:
  /// **'This plan may not be ideal for the weather you entered. Nothing has changed; check alternatives if you like.'**
  String get dailyWeatherConcern;

  /// key: disposal.add
  ///
  /// In en, this message translates to:
  /// **'Add to a list'**
  String get disposalAdd;

  /// key: disposal.done_body
  ///
  /// In en, this message translates to:
  /// **'The item is archived as “given away / sold”. Your past outfits and stats are kept.'**
  String get disposalDoneBody;

  /// key: disposal.done_repair_body
  ///
  /// In en, this message translates to:
  /// **'The item is marked as back from repair and set to clean.'**
  String get disposalDoneRepairBody;

  /// key: disposal.empty
  ///
  /// In en, this message translates to:
  /// **'Your lists are empty.'**
  String get disposalEmpty;

  /// key: disposal.history
  ///
  /// In en, this message translates to:
  /// **'Disposal history'**
  String get disposalHistory;

  /// key: disposal.history_empty
  ///
  /// In en, this message translates to:
  /// **'No records yet.'**
  String get disposalHistoryEmpty;

  /// key: disposal.kind.discard
  ///
  /// In en, this message translates to:
  /// **'Recycle / discard'**
  String get disposalKindDiscard;

  /// key: disposal.kind.donate
  ///
  /// In en, this message translates to:
  /// **'Donate'**
  String get disposalKindDonate;

  /// key: disposal.kind.repair
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get disposalKindRepair;

  /// key: disposal.kind.sell
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get disposalKindSell;

  /// key: disposal.listed
  ///
  /// In en, this message translates to:
  /// **'Added to the list.'**
  String get disposalListed;

  /// key: disposal.lists
  ///
  /// In en, this message translates to:
  /// **'Donate / sell / repair lists'**
  String get disposalLists;

  /// key: disposal.mark_done
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get disposalMarkDone;

  /// key: disposal.no_platform
  ///
  /// In en, this message translates to:
  /// **'There’s no marketplace, payment or shipping integration; the lists are only for your own tracking.'**
  String get disposalNoPlatform;

  /// key: disposal.status.cancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get disposalStatusCancelled;

  /// key: disposal.status.done
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get disposalStatusDone;

  /// key: disposal.status.listed
  ///
  /// In en, this message translates to:
  /// **'Listed'**
  String get disposalStatusListed;

  /// key: events.anniversary
  ///
  /// In en, this message translates to:
  /// **'Anniversary'**
  String get eventsAnniversary;

  /// key: events.anniversary.hint
  ///
  /// In en, this message translates to:
  /// **'Smart and personal; your favourite items come first.'**
  String get eventsAnniversaryHint;

  /// key: events.birthday
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get eventsBirthday;

  /// key: events.birthday.hint
  ///
  /// In en, this message translates to:
  /// **'Casual but put-together; a good day for colour.'**
  String get eventsBirthdayHint;

  /// key: events.dress.active
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get eventsDressActive;

  /// key: events.dress.casual
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get eventsDressCasual;

  /// key: events.dress.formal
  ///
  /// In en, this message translates to:
  /// **'Formal'**
  String get eventsDressFormal;

  /// key: events.dress.smart
  ///
  /// In en, this message translates to:
  /// **'Smart'**
  String get eventsDressSmart;

  /// key: events.engagement
  ///
  /// In en, this message translates to:
  /// **'Engagement'**
  String get eventsEngagement;

  /// key: events.engagement.hint
  ///
  /// In en, this message translates to:
  /// **'A formal code like a wedding; polished, elegant pieces.'**
  String get eventsEngagementHint;

  /// key: events.graduation
  ///
  /// In en, this message translates to:
  /// **'Graduation'**
  String get eventsGraduation;

  /// key: events.graduation.hint
  ///
  /// In en, this message translates to:
  /// **'Smart but comfortable; mind your shoes as you\'ll be standing a lot.'**
  String get eventsGraduationHint;

  /// key: events.intro
  ///
  /// In en, this message translates to:
  /// **'Pick an occasion and outfits that fit its dress code are suggested from your wardrobe. You choose the date first.'**
  String get eventsIntro;

  /// key: events.job_interview
  ///
  /// In en, this message translates to:
  /// **'Job interview'**
  String get eventsJobInterview;

  /// key: events.job_interview.hint
  ///
  /// In en, this message translates to:
  /// **'Simple and smart; shirts, trousers and blazers come first.'**
  String get eventsJobInterviewHint;

  /// key: events.note
  ///
  /// In en, this message translates to:
  /// **'Dress codes are general tips; the host\'s request always comes first.'**
  String get eventsNote;

  /// key: events.pick_date
  ///
  /// In en, this message translates to:
  /// **'Date of the event'**
  String get eventsPickDate;

  /// key: events.school_work
  ///
  /// In en, this message translates to:
  /// **'School / work'**
  String get eventsSchoolWork;

  /// key: events.school_work.hint
  ///
  /// In en, this message translates to:
  /// **'Neat and comfortable; items marked for work come first.'**
  String get eventsSchoolWorkHint;

  /// key: events.title
  ///
  /// In en, this message translates to:
  /// **'Special occasion'**
  String get eventsTitle;

  /// key: events.wedding
  ///
  /// In en, this message translates to:
  /// **'Wedding'**
  String get eventsWedding;

  /// key: events.wedding.hint
  ///
  /// In en, this message translates to:
  /// **'Formal pieces come first; sneakers, shorts and T-shirts are left out.'**
  String get eventsWeddingHint;

  /// key: family.card.title
  ///
  /// In en, this message translates to:
  /// **'Family wardrobe · {n} members'**
  String familyCardTitle(Object n);

  /// key: family.children
  ///
  /// In en, this message translates to:
  /// **'Child profiles aren’t available in this version. Social sharing, body photos and virtual try-on are never enabled for children.'**
  String get familyChildren;

  /// key: family.create
  ///
  /// In en, this message translates to:
  /// **'Create family group'**
  String get familyCreate;

  /// key: family.created
  ///
  /// In en, this message translates to:
  /// **'Family group created.'**
  String get familyCreated;

  /// key: family.empty
  ///
  /// In en, this message translates to:
  /// **'You’re not in a family group yet.'**
  String get familyEmpty;

  /// key: family.invite.action
  ///
  /// In en, this message translates to:
  /// **'Invite member'**
  String get familyInviteAction;

  /// key: family.invite.body
  ///
  /// In en, this message translates to:
  /// **'Share this link only with the person you want to invite. It is valid for 7 days and can be used once.'**
  String get familyInviteBody;

  /// key: family.invite.copy
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get familyInviteCopy;

  /// key: family.invite.expires
  ///
  /// In en, this message translates to:
  /// **'Expires: {time}'**
  String familyInviteExpires(Object time);

  /// key: family.invite.revoke
  ///
  /// In en, this message translates to:
  /// **'Revoke invitation'**
  String get familyInviteRevoke;

  /// key: family.invite.revoked
  ///
  /// In en, this message translates to:
  /// **'Invitation revoked.'**
  String get familyInviteRevoked;

  /// key: family.invite.share
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get familyInviteShare;

  /// key: family.invite.share_text
  ///
  /// In en, this message translates to:
  /// **'My ClosetNexa invitation: {link}'**
  String familyInviteShareText(Object link);

  /// key: family.invite.title
  ///
  /// In en, this message translates to:
  /// **'Invitation link'**
  String get familyInviteTitle;

  /// key: family.invite.viewer
  ///
  /// In en, this message translates to:
  /// **'Invite viewer'**
  String get familyInviteViewer;

  /// key: family.join.action
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get familyJoinAction;

  /// key: family.join.field
  ///
  /// In en, this message translates to:
  /// **'Invitation link or code'**
  String get familyJoinField;

  /// key: family.join.hint
  ///
  /// In en, this message translates to:
  /// **'Paste the link you were sent'**
  String get familyJoinHint;

  /// key: family.join.title
  ///
  /// In en, this message translates to:
  /// **'Join with an invitation'**
  String get familyJoinTitle;

  /// key: family.joined
  ///
  /// In en, this message translates to:
  /// **'You joined the group.'**
  String get familyJoined;

  /// key: family.label.title
  ///
  /// In en, this message translates to:
  /// **'Name shown on this device'**
  String get familyLabelTitle;

  /// key: family.leave
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get familyLeave;

  /// key: family.leave.body
  ///
  /// In en, this message translates to:
  /// **'If you leave, the items you shared are removed from the group. Your own wardrobe stays with you.'**
  String get familyLeaveBody;

  /// key: family.leave.delete_body
  ///
  /// In en, this message translates to:
  /// **'You’re the only member; if you leave, the group and its shares are deleted.'**
  String get familyLeaveDeleteBody;

  /// key: family.left
  ///
  /// In en, this message translates to:
  /// **'You left the group.'**
  String get familyLeft;

  /// key: family.member_anon
  ///
  /// In en, this message translates to:
  /// **'Member {id}'**
  String familyMemberAnon(Object id);

  /// key: family.my_role
  ///
  /// In en, this message translates to:
  /// **'Your role: {role}'**
  String familyMyRole(Object role);

  /// key: family.no_contacts
  ///
  /// In en, this message translates to:
  /// **'Your contacts are never accessed; invitations work only through a link you share.'**
  String get familyNoContacts;

  /// key: family.ownership
  ///
  /// In en, this message translates to:
  /// **'Each member owns their own wardrobe. Only the items you choose are shared with the group; shares are deleted when access is removed.'**
  String get familyOwnership;

  /// key: family.remove.action
  ///
  /// In en, this message translates to:
  /// **'Remove from group'**
  String get familyRemoveAction;

  /// key: family.remove.body
  ///
  /// In en, this message translates to:
  /// **'This member loses access and the items they shared are removed from the group.'**
  String get familyRemoveBody;

  /// key: family.remove.title
  ///
  /// In en, this message translates to:
  /// **'Remove member?'**
  String get familyRemoveTitle;

  /// key: family.removed
  ///
  /// In en, this message translates to:
  /// **'Member removed.'**
  String get familyRemoved;

  /// key: family.role.admin
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get familyRoleAdmin;

  /// key: family.role.member
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get familyRoleMember;

  /// key: family.role.owner
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get familyRoleOwner;

  /// key: family.role.viewer
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get familyRoleViewer;

  /// key: family.transfer.action
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership'**
  String get familyTransferAction;

  /// key: family.transfer.body
  ///
  /// In en, this message translates to:
  /// **'This member becomes the group owner; you become an admin.'**
  String get familyTransferBody;

  /// key: family.transfer.title
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership?'**
  String get familyTransferTitle;

  /// key: family.you
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get familyYou;

  /// key: feature.auth_reset
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get featureAuthReset;

  /// key: feature.auth_sign_in
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get featureAuthSignIn;

  /// key: feature.auth_sign_up
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get featureAuthSignUp;

  /// key: feature.auth_verify
  ///
  /// In en, this message translates to:
  /// **'Email verification'**
  String get featureAuthVerify;

  /// key: feature.calendar
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get featureCalendar;

  /// key: feature.calendar_day
  ///
  /// In en, this message translates to:
  /// **'Day plan'**
  String get featureCalendarDay;

  /// key: feature.calendar_journal
  ///
  /// In en, this message translates to:
  /// **'Style journal'**
  String get featureCalendarJournal;

  /// key: feature.calendar_journal.desc
  ///
  /// In en, this message translates to:
  /// **'Record what you wore with notes and photos.'**
  String get featureCalendarJournalDesc;

  /// key: feature.calendar_weather
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get featureCalendarWeather;

  /// key: feature.calendar_weather.desc
  ///
  /// In en, this message translates to:
  /// **'See your plans together with the forecast.'**
  String get featureCalendarWeatherDesc;

  /// key: feature.calendar_week_plan
  ///
  /// In en, this message translates to:
  /// **'Weekly plan'**
  String get featureCalendarWeekPlan;

  /// key: feature.calendar_week_plan.desc
  ///
  /// In en, this message translates to:
  /// **'Plan the whole week\'s outfits at once.'**
  String get featureCalendarWeekPlanDesc;

  /// key: feature.daily_style
  ///
  /// In en, this message translates to:
  /// **'Daily style'**
  String get featureDailyStyle;

  /// key: feature.daily_style.desc
  ///
  /// In en, this message translates to:
  /// **'A personal suggestion from your closet every morning.'**
  String get featureDailyStyleDesc;

  /// key: feature.inspiration
  ///
  /// In en, this message translates to:
  /// **'Inspiration board'**
  String get featureInspiration;

  /// key: feature.inspiration.desc
  ///
  /// In en, this message translates to:
  /// **'Collect looks you love and match them with your closet.'**
  String get featureInspirationDesc;

  /// key: feature.notifications
  ///
  /// In en, this message translates to:
  /// **'Notification center'**
  String get featureNotifications;

  /// key: feature.onboarding
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get featureOnboarding;

  /// key: feature.onboarding_style
  ///
  /// In en, this message translates to:
  /// **'Style preferences'**
  String get featureOnboardingStyle;

  /// key: feature.outfit_detail
  ///
  /// In en, this message translates to:
  /// **'Outfit details'**
  String get featureOutfitDetail;

  /// key: feature.outfit_edit
  ///
  /// In en, this message translates to:
  /// **'Edit outfit'**
  String get featureOutfitEdit;

  /// key: feature.outfits_accessories
  ///
  /// In en, this message translates to:
  /// **'Accessory ideas'**
  String get featureOutfitsAccessories;

  /// key: feature.outfits_accessories.desc
  ///
  /// In en, this message translates to:
  /// **'Find accessories that complete your outfit.'**
  String get featureOutfitsAccessoriesDesc;

  /// key: feature.outfits_couple
  ///
  /// In en, this message translates to:
  /// **'Couple outfits'**
  String get featureOutfitsCouple;

  /// key: feature.outfits_couple.desc
  ///
  /// In en, this message translates to:
  /// **'Plan matching looks together.'**
  String get featureOutfitsCoupleDesc;

  /// key: feature.outfits_create
  ///
  /// In en, this message translates to:
  /// **'Create outfit'**
  String get featureOutfitsCreate;

  /// key: feature.outfits_mood
  ///
  /// In en, this message translates to:
  /// **'By mood'**
  String get featureOutfitsMood;

  /// key: feature.outfits_mood.desc
  ///
  /// In en, this message translates to:
  /// **'Outfit ideas matching today\'s mood.'**
  String get featureOutfitsMoodDesc;

  /// key: feature.outfits_one_five
  ///
  /// In en, this message translates to:
  /// **'1 piece, 5 outfits'**
  String get featureOutfitsOneFive;

  /// key: feature.outfits_one_five.desc
  ///
  /// In en, this message translates to:
  /// **'Discover five different outfits around one piece.'**
  String get featureOutfitsOneFiveDesc;

  /// key: feature.outfits_poll
  ///
  /// In en, this message translates to:
  /// **'Outfit poll'**
  String get featureOutfitsPoll;

  /// key: feature.outfits_poll.desc
  ///
  /// In en, this message translates to:
  /// **'Ask friends which one you should wear.'**
  String get featureOutfitsPollDesc;

  /// key: feature.outfits_recreate
  ///
  /// In en, this message translates to:
  /// **'Recreate a look'**
  String get featureOutfitsRecreate;

  /// key: feature.outfits_recreate.desc
  ///
  /// In en, this message translates to:
  /// **'Recreate a look you love with your own closet.'**
  String get featureOutfitsRecreateDesc;

  /// key: feature.outfits_refresh
  ///
  /// In en, this message translates to:
  /// **'Refresh outfits'**
  String get featureOutfitsRefresh;

  /// key: feature.outfits_refresh.desc
  ///
  /// In en, this message translates to:
  /// **'New twists on outfits you wear often.'**
  String get featureOutfitsRefreshDesc;

  /// key: feature.outfits_replace
  ///
  /// In en, this message translates to:
  /// **'Swap a piece'**
  String get featureOutfitsReplace;

  /// key: feature.outfits_replace.desc
  ///
  /// In en, this message translates to:
  /// **'Find a suitable alternative for one piece.'**
  String get featureOutfitsReplaceDesc;

  /// key: feature.outfits_suggest_advanced
  ///
  /// In en, this message translates to:
  /// **'Weather-based'**
  String get featureOutfitsSuggestAdvanced;

  /// key: feature.outfits_suggest_advanced.desc
  ///
  /// In en, this message translates to:
  /// **'Suggestions that learn from weather, events and your preferences.'**
  String get featureOutfitsSuggestAdvancedDesc;

  /// key: feature.outfits_suggest_basic
  ///
  /// In en, this message translates to:
  /// **'Smart outfit'**
  String get featureOutfitsSuggestBasic;

  /// key: feature.outfits_suggest_basic.desc
  ///
  /// In en, this message translates to:
  /// **'Rule-based ideas from your closet'**
  String get featureOutfitsSuggestBasicDesc;

  /// key: feature.outfits_try_on
  ///
  /// In en, this message translates to:
  /// **'Virtual try-on'**
  String get featureOutfitsTryOn;

  /// key: feature.outfits_try_on.desc
  ///
  /// In en, this message translates to:
  /// **'See an outfit on you before wearing it.'**
  String get featureOutfitsTryOnDesc;

  /// key: feature.profile_account
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get featureProfileAccount;

  /// key: feature.profile_appearance
  ///
  /// In en, this message translates to:
  /// **'Theme & appearance'**
  String get featureProfileAppearance;

  /// key: feature.profile_color_analysis
  ///
  /// In en, this message translates to:
  /// **'Color analysis'**
  String get featureProfileColorAnalysis;

  /// key: feature.profile_color_analysis.desc
  ///
  /// In en, this message translates to:
  /// **'Discover the color palette that suits you best.'**
  String get featureProfileColorAnalysisDesc;

  /// key: feature.profile_family
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get featureProfileFamily;

  /// key: feature.profile_family.desc
  ///
  /// In en, this message translates to:
  /// **'Manage family members\' closets separately and safely.'**
  String get featureProfileFamilyDesc;

  /// key: feature.profile_permissions
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get featureProfilePermissions;

  /// key: feature.profile_premium
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get featureProfilePremium;

  /// key: feature.profile_premium.desc
  ///
  /// In en, this message translates to:
  /// **'Extra quota for advanced AI and intensive analysis.'**
  String get featureProfilePremiumDesc;

  /// key: feature.profile_privacy
  ///
  /// In en, this message translates to:
  /// **'Privacy & data'**
  String get featureProfilePrivacy;

  /// key: feature.profile_settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get featureProfileSettings;

  /// key: feature.profile_sizes
  ///
  /// In en, this message translates to:
  /// **'My sizes'**
  String get featureProfileSizes;

  /// key: feature.profile_sizes.desc
  ///
  /// In en, this message translates to:
  /// **'Keep your measurements and brand sizes.'**
  String get featureProfileSizesDesc;

  /// key: feature.profile_stats_advanced
  ///
  /// In en, this message translates to:
  /// **'Closet health score'**
  String get featureProfileStatsAdvanced;

  /// key: feature.profile_stats_advanced.desc
  ///
  /// In en, this message translates to:
  /// **'Measure your closet\'s balance and usage efficiency.'**
  String get featureProfileStatsAdvancedDesc;

  /// key: feature.profile_stats_basic
  ///
  /// In en, this message translates to:
  /// **'Closet insights'**
  String get featureProfileStatsBasic;

  /// key: feature.profile_stats_basic.desc
  ///
  /// In en, this message translates to:
  /// **'Usage and cost overview'**
  String get featureProfileStatsBasicDesc;

  /// key: feature.profile_style_advanced
  ///
  /// In en, this message translates to:
  /// **'Advanced style profile'**
  String get featureProfileStyleAdvanced;

  /// key: feature.profile_style_advanced.desc
  ///
  /// In en, this message translates to:
  /// **'More accurate suggestions from body shape, color and style preferences.'**
  String get featureProfileStyleAdvancedDesc;

  /// key: feature.profile_style_basic
  ///
  /// In en, this message translates to:
  /// **'My style profile'**
  String get featureProfileStyleBasic;

  /// key: feature.profile_support
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get featureProfileSupport;

  /// key: feature.profile_sync
  ///
  /// In en, this message translates to:
  /// **'Cloud sync'**
  String get featureProfileSync;

  /// key: feature.profile_sync.desc
  ///
  /// In en, this message translates to:
  /// **'Securely sync your closet across devices.'**
  String get featureProfileSyncDesc;

  /// key: feature.shopping
  ///
  /// In en, this message translates to:
  /// **'Shopping list'**
  String get featureShopping;

  /// key: feature.shopping_add
  ///
  /// In en, this message translates to:
  /// **'Add to list'**
  String get featureShoppingAdd;

  /// key: feature.shopping_analyze
  ///
  /// In en, this message translates to:
  /// **'Analyze before buying'**
  String get featureShoppingAnalyze;

  /// key: feature.shopping_analyze.desc
  ///
  /// In en, this message translates to:
  /// **'See how many outfits an item would create with your closet before you buy.'**
  String get featureShoppingAnalyzeDesc;

  /// key: feature.shopping.desc
  ///
  /// In en, this message translates to:
  /// **'Plan your needs and wishes.'**
  String get featureShoppingDesc;

  /// key: feature.shopping_item
  ///
  /// In en, this message translates to:
  /// **'List item'**
  String get featureShoppingItem;

  /// key: feature.special_events
  ///
  /// In en, this message translates to:
  /// **'Special events'**
  String get featureSpecialEvents;

  /// key: feature.special_events.desc
  ///
  /// In en, this message translates to:
  /// **'Plan outfits for weddings, meetings and other events.'**
  String get featureSpecialEventsDesc;

  /// key: feature.style_chat
  ///
  /// In en, this message translates to:
  /// **'Style assistant'**
  String get featureStyleChat;

  /// key: feature.style_chat.desc
  ///
  /// In en, this message translates to:
  /// **'Ask by text or voice and get answers based on your closet.'**
  String get featureStyleChatDesc;

  /// key: feature.style_world_advice
  ///
  /// In en, this message translates to:
  /// **'Style advice'**
  String get featureStyleWorldAdvice;

  /// key: feature.style_world_advice.desc
  ///
  /// In en, this message translates to:
  /// **'Ask the community for feedback in a moderated way.'**
  String get featureStyleWorldAdviceDesc;

  /// key: feature.style_world_affiliate
  ///
  /// In en, this message translates to:
  /// **'Product links'**
  String get featureStyleWorldAffiliate;

  /// key: feature.style_world_affiliate.desc
  ///
  /// In en, this message translates to:
  /// **'Clearly disclosed links to products in posts.'**
  String get featureStyleWorldAffiliateDesc;

  /// key: feature.style_world_badges
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get featureStyleWorldBadges;

  /// key: feature.style_world_badges.desc
  ///
  /// In en, this message translates to:
  /// **'Earn badges for your contributions.'**
  String get featureStyleWorldBadgesDesc;

  /// key: feature.style_world_battles
  ///
  /// In en, this message translates to:
  /// **'Outfit battles'**
  String get featureStyleWorldBattles;

  /// key: feature.style_world_battles.desc
  ///
  /// In en, this message translates to:
  /// **'Two outfits face off; the community decides.'**
  String get featureStyleWorldBattlesDesc;

  /// key: feature.style_world_brands
  ///
  /// In en, this message translates to:
  /// **'Brand profiles'**
  String get featureStyleWorldBrands;

  /// key: feature.style_world_brands.desc
  ///
  /// In en, this message translates to:
  /// **'Explore brands\' collections.'**
  String get featureStyleWorldBrandsDesc;

  /// key: feature.style_world_budget
  ///
  /// In en, this message translates to:
  /// **'Budget & style adapt'**
  String get featureStyleWorldBudget;

  /// key: feature.style_world_budget.desc
  ///
  /// In en, this message translates to:
  /// **'Adapt a look to your budget and style.'**
  String get featureStyleWorldBudgetDesc;

  /// key: feature.style_world_challenges
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get featureStyleWorldChallenges;

  /// key: feature.style_world_challenges.desc
  ///
  /// In en, this message translates to:
  /// **'Join themed style challenges.'**
  String get featureStyleWorldChallengesDesc;

  /// key: feature.style_world_clubs
  ///
  /// In en, this message translates to:
  /// **'Style clubs'**
  String get featureStyleWorldClubs;

  /// key: feature.style_world_clubs.desc
  ///
  /// In en, this message translates to:
  /// **'Communities with shared interests.'**
  String get featureStyleWorldClubsDesc;

  /// key: feature.style_world_collab
  ///
  /// In en, this message translates to:
  /// **'Collab outfit'**
  String get featureStyleWorldCollab;

  /// key: feature.style_world_collab.desc
  ///
  /// In en, this message translates to:
  /// **'Create an outfit together with a friend.'**
  String get featureStyleWorldCollabDesc;

  /// key: feature.style_world_collections
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get featureStyleWorldCollections;

  /// key: feature.style_world_collections.desc
  ///
  /// In en, this message translates to:
  /// **'Save outfits you love into collections.'**
  String get featureStyleWorldCollectionsDesc;

  /// key: feature.style_world_creator
  ///
  /// In en, this message translates to:
  /// **'Creator insights'**
  String get featureStyleWorldCreator;

  /// key: feature.style_world_creator.desc
  ///
  /// In en, this message translates to:
  /// **'See reach and engagement of your posts.'**
  String get featureStyleWorldCreatorDesc;

  /// key: feature.style_world.desc
  ///
  /// In en, this message translates to:
  /// **'Share outfits, get inspired and recreate looks with your own closet.'**
  String get featureStyleWorldDesc;

  /// key: feature.style_world_following
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get featureStyleWorldFollowing;

  /// key: feature.style_world_following.desc
  ///
  /// In en, this message translates to:
  /// **'Posts from people you follow.'**
  String get featureStyleWorldFollowingDesc;

  /// key: feature.style_world_global
  ///
  /// In en, this message translates to:
  /// **'Global explore settings'**
  String get featureStyleWorldGlobal;

  /// key: feature.style_world_global.desc
  ///
  /// In en, this message translates to:
  /// **'Choose local or global trends by country, season and currency.'**
  String get featureStyleWorldGlobalDesc;

  /// key: feature.style_world_lineage
  ///
  /// In en, this message translates to:
  /// **'Outfit lineage'**
  String get featureStyleWorldLineage;

  /// key: feature.style_world_lineage.desc
  ///
  /// In en, this message translates to:
  /// **'Follow how an outfit has been reinterpreted.'**
  String get featureStyleWorldLineageDesc;

  /// key: feature.style_world_post
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get featureStyleWorldPost;

  /// key: feature.style_world_post.desc
  ///
  /// In en, this message translates to:
  /// **'Outfit details, pieces and comments.'**
  String get featureStyleWorldPostDesc;

  /// key: feature.style_world_privacy
  ///
  /// In en, this message translates to:
  /// **'Social privacy'**
  String get featureStyleWorldPrivacy;

  /// key: feature.style_world_privacy.desc
  ///
  /// In en, this message translates to:
  /// **'You decide who can see you.'**
  String get featureStyleWorldPrivacyDesc;

  /// key: feature.style_world_publish
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get featureStyleWorldPublish;

  /// key: feature.style_world_publish.desc
  ///
  /// In en, this message translates to:
  /// **'Share your outfit safely with only the details you choose.'**
  String get featureStyleWorldPublishDesc;

  /// key: feature.style_world_remix
  ///
  /// In en, this message translates to:
  /// **'Remix'**
  String get featureStyleWorldRemix;

  /// key: feature.style_world_remix.desc
  ///
  /// In en, this message translates to:
  /// **'Reinterpret a post with your own closet.'**
  String get featureStyleWorldRemixDesc;

  /// key: feature.style_world_report
  ///
  /// In en, this message translates to:
  /// **'Report & block'**
  String get featureStyleWorldReport;

  /// key: feature.style_world_report.desc
  ///
  /// In en, this message translates to:
  /// **'Report inappropriate content and block people.'**
  String get featureStyleWorldReportDesc;

  /// key: feature.style_world_search
  ///
  /// In en, this message translates to:
  /// **'Explore search'**
  String get featureStyleWorldSearch;

  /// key: feature.style_world_search.desc
  ///
  /// In en, this message translates to:
  /// **'Search outfits by color, style and budget.'**
  String get featureStyleWorldSearchDesc;

  /// key: feature.style_world_trends
  ///
  /// In en, this message translates to:
  /// **'Trends'**
  String get featureStyleWorldTrends;

  /// key: feature.style_world_trends.desc
  ///
  /// In en, this message translates to:
  /// **'The community\'s standout styles.'**
  String get featureStyleWorldTrendsDesc;

  /// key: feature.style_world_try_on
  ///
  /// In en, this message translates to:
  /// **'Try a post on'**
  String get featureStyleWorldTryOn;

  /// key: feature.style_world_try_on.desc
  ///
  /// In en, this message translates to:
  /// **'See a look you like on you virtually.'**
  String get featureStyleWorldTryOnDesc;

  /// key: feature.style_world_user
  ///
  /// In en, this message translates to:
  /// **'User profile'**
  String get featureStyleWorldUser;

  /// key: feature.style_world_user.desc
  ///
  /// In en, this message translates to:
  /// **'Posts, collections and follow lists.'**
  String get featureStyleWorldUserDesc;

  /// key: feature.style_world_wardrobe_match
  ///
  /// In en, this message translates to:
  /// **'Explore with my closet'**
  String get featureStyleWorldWardrobeMatch;

  /// key: feature.style_world_wardrobe_match.desc
  ///
  /// In en, this message translates to:
  /// **'See posts you can recreate with pieces you own.'**
  String get featureStyleWorldWardrobeMatchDesc;

  /// key: feature.travel
  ///
  /// In en, this message translates to:
  /// **'Packing'**
  String get featureTravel;

  /// key: feature.travel.desc
  ///
  /// In en, this message translates to:
  /// **'Build a packing list based on your trip length.'**
  String get featureTravelDesc;

  /// key: feature.wardrobe_add
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get featureWardrobeAdd;

  /// key: feature.wardrobe_add.desc
  ///
  /// In en, this message translates to:
  /// **'Add quickly with a photo'**
  String get featureWardrobeAddDesc;

  /// key: feature.wardrobe_archive
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get featureWardrobeArchive;

  /// key: feature.wardrobe_archive.desc
  ///
  /// In en, this message translates to:
  /// **'Manage pieces you no longer use in a separate archive.'**
  String get featureWardrobeArchiveDesc;

  /// key: feature.wardrobe_batch
  ///
  /// In en, this message translates to:
  /// **'Batch add'**
  String get featureWardrobeBatch;

  /// key: feature.wardrobe_capsule
  ///
  /// In en, this message translates to:
  /// **'Capsule wardrobe'**
  String get featureWardrobeCapsule;

  /// key: feature.wardrobe_capsule.desc
  ///
  /// In en, this message translates to:
  /// **'Build a small selection that creates many outfits.'**
  String get featureWardrobeCapsuleDesc;

  /// key: feature.wardrobe_care_advanced
  ///
  /// In en, this message translates to:
  /// **'Advanced care'**
  String get featureWardrobeCareAdvanced;

  /// key: feature.wardrobe_care_advanced.desc
  ///
  /// In en, this message translates to:
  /// **'Washing instructions and care reminders.'**
  String get featureWardrobeCareAdvancedDesc;

  /// key: feature.wardrobe_care_basic
  ///
  /// In en, this message translates to:
  /// **'Care & laundry'**
  String get featureWardrobeCareBasic;

  /// key: feature.wardrobe_challenges
  ///
  /// In en, this message translates to:
  /// **'Closet challenges'**
  String get featureWardrobeChallenges;

  /// key: feature.wardrobe_challenges.desc
  ///
  /// In en, this message translates to:
  /// **'Fun challenges to wear forgotten pieces.'**
  String get featureWardrobeChallengesDesc;

  /// key: feature.wardrobe_filter
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get featureWardrobeFilter;

  /// key: feature.wardrobe_import
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get featureWardrobeImport;

  /// key: feature.wardrobe_import.desc
  ///
  /// In en, this message translates to:
  /// **'Bring in your closet from other sources.'**
  String get featureWardrobeImportDesc;

  /// key: feature.wardrobe_item
  ///
  /// In en, this message translates to:
  /// **'Item details'**
  String get featureWardrobeItem;

  /// key: feature.wardrobe_item_edit
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get featureWardrobeItemEdit;

  /// key: feature.wardrobe_locations
  ///
  /// In en, this message translates to:
  /// **'Closet locations'**
  String get featureWardrobeLocations;

  /// key: feature.wardrobe_locations.desc
  ///
  /// In en, this message translates to:
  /// **'Manage multiple closets and locations separately.'**
  String get featureWardrobeLocationsDesc;

  /// key: feature.wardrobe_optimize
  ///
  /// In en, this message translates to:
  /// **'Closet optimization'**
  String get featureWardrobeOptimize;

  /// key: feature.wardrobe_optimize.desc
  ///
  /// In en, this message translates to:
  /// **'Discover rarely used and missing pieces.'**
  String get featureWardrobeOptimizeDesc;

  /// key: feature.welcome_auth
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get featureWelcomeAuth;

  /// key: feature.welcome_language
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get featureWelcomeLanguage;

  /// key: garment2.location
  ///
  /// In en, this message translates to:
  /// **'Location (wardrobe/home/storage)'**
  String get garment2Location;

  /// key: garment2.material
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get garment2Material;

  /// key: garment2.material_hint
  ///
  /// In en, this message translates to:
  /// **'e.g. cotton, wool, linen'**
  String get garment2MaterialHint;

  /// key: garment2.size_system
  ///
  /// In en, this message translates to:
  /// **'Size system (optional)'**
  String get garment2SizeSystem;

  /// key: health.c.outfits
  ///
  /// In en, this message translates to:
  /// **'Outfit potential'**
  String get healthCOutfits;

  /// key: health.c.unique
  ///
  /// In en, this message translates to:
  /// **'Uniqueness'**
  String get healthCUnique;

  /// key: health.c.usage
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get healthCUsage;

  /// key: health.c.variety
  ///
  /// In en, this message translates to:
  /// **'Variety'**
  String get healthCVariety;

  /// key: health.d.outfits
  ///
  /// In en, this message translates to:
  /// **'{count} valid outfits ({full} or more = full score)'**
  String healthDOutfits(Object count, Object full);

  /// key: health.d.unique
  ///
  /// In en, this message translates to:
  /// **'{dupes} near-identical items (same type, colour and pattern)'**
  String healthDUnique(Object dupes);

  /// key: health.d.usage
  ///
  /// In en, this message translates to:
  /// **'{worn} of {active} active items worn in the last 90 days.'**
  String healthDUsage(Object active, Object worn);

  /// key: health.d.usage_insufficient
  ///
  /// In en, this message translates to:
  /// **'Not enough data: {days} days of history, {wears} records (needs at least {minDays} days and {minWears} records).'**
  String healthDUsageInsufficient(
    Object days,
    Object minDays,
    Object minWears,
    Object wears,
  );

  /// key: health.d.variety
  ///
  /// In en, this message translates to:
  /// **'Core slots: {slots}/4 · colour families: {families}'**
  String healthDVariety(Object families, Object slots);

  /// key: health.formula
  ///
  /// In en, this message translates to:
  /// **'Formula: 100 × (0.40 Usage + 0.20 Variety + 0.25 Outfits + 0.15 Uniqueness). Components without enough data are left out and the weights are rescaled.'**
  String get healthFormula;

  /// key: health.not_enough
  ///
  /// In en, this message translates to:
  /// **'At least {min} active items are needed for a score (currently {count}).'**
  String healthNotEnough(Object count, Object min);

  /// key: health.not_person
  ///
  /// In en, this message translates to:
  /// **'This score only measures how functional your wardrobe is; it never rates you, your body or your looks.'**
  String get healthNotPerson;

  /// key: health.partial
  ///
  /// In en, this message translates to:
  /// **'Usage data is insufficient, so the score uses the other components.'**
  String get healthPartial;

  /// key: health.score_label
  ///
  /// In en, this message translates to:
  /// **'Health score {score} out of 100'**
  String healthScoreLabel(Object score);

  /// key: health.title
  ///
  /// In en, this message translates to:
  /// **'Wardrobe Health Score'**
  String get healthTitle;

  /// key: home.day.none
  ///
  /// In en, this message translates to:
  /// **'No plan'**
  String get homeDayNone;

  /// key: home.greeting
  ///
  /// In en, this message translates to:
  /// **'What should I wear today?'**
  String get homeGreeting;

  /// key: home.guide.body
  ///
  /// In en, this message translates to:
  /// **'Your closet is empty. Let\'s start in three steps:'**
  String get homeGuideBody;

  /// key: home.guide.step1
  ///
  /// In en, this message translates to:
  /// **'Add your first item'**
  String get homeGuideStep1;

  /// key: home.guide.step1.desc
  ///
  /// In en, this message translates to:
  /// **'Take a photo or pick from your gallery.'**
  String get homeGuideStep1Desc;

  /// key: home.guide.step2
  ///
  /// In en, this message translates to:
  /// **'Add several at once'**
  String get homeGuideStep2;

  /// key: home.guide.step2.desc
  ///
  /// In en, this message translates to:
  /// **'Process multiple photos in one go.'**
  String get homeGuideStep2Desc;

  /// key: home.guide.step3
  ///
  /// In en, this message translates to:
  /// **'Create your first outfit'**
  String get homeGuideStep3;

  /// key: home.guide.step3.desc
  ///
  /// In en, this message translates to:
  /// **'Combine pieces and plan them in the calendar.'**
  String get homeGuideStep3Desc;

  /// key: home.guide.title
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get homeGuideTitle;

  /// key: home.outfit_unnamed
  ///
  /// In en, this message translates to:
  /// **'Untitled outfit'**
  String get homeOutfitUnnamed;

  /// key: home.plan_today
  ///
  /// In en, this message translates to:
  /// **'Plan today'**
  String get homePlanToday;

  /// key: home.planned
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get homePlanned;

  /// key: home.quick_add
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get homeQuickAdd;

  /// key: home.today_none
  ///
  /// In en, this message translates to:
  /// **'No outfit planned for today.'**
  String get homeTodayNone;

  /// key: home.today_outfit
  ///
  /// In en, this message translates to:
  /// **'Today\'s outfit'**
  String get homeTodayOutfit;

  /// key: home.tools
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get homeTools;

  /// key: home.unread
  ///
  /// In en, this message translates to:
  /// **'{count} unread notifications'**
  String homeUnread(Object count);

  /// key: home.week
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get homeWeek;

  /// key: home.week_summary
  ///
  /// In en, this message translates to:
  /// **'{planned} days planned, {worn} worn'**
  String homeWeekSummary(Object planned, Object worn);

  /// key: home.worn
  ///
  /// In en, this message translates to:
  /// **'Worn'**
  String get homeWorn;

  /// key: import.apply
  ///
  /// In en, this message translates to:
  /// **'Import {count} records'**
  String importApply(Object count);

  /// key: import.done
  ///
  /// In en, this message translates to:
  /// **'Import complete: {count} records added.'**
  String importDone(Object count);

  /// key: import.error.format
  ///
  /// In en, this message translates to:
  /// **'This file isn’t in this app’s export format.'**
  String get importErrorFormat;

  /// key: import.error.newer
  ///
  /// In en, this message translates to:
  /// **'The file comes from a newer version of the app. Please update the app first.'**
  String get importErrorNewer;

  /// key: import.error.not_json
  ///
  /// In en, this message translates to:
  /// **'The file isn’t valid JSON.'**
  String get importErrorNotJson;

  /// key: import.error.read
  ///
  /// In en, this message translates to:
  /// **'The file couldn’t be read.'**
  String get importErrorRead;

  /// key: import.intro
  ///
  /// In en, this message translates to:
  /// **'Import an export file (JSON) created by this app. Records that already exist aren’t added twice.'**
  String get importIntro;

  /// key: import.invalid
  ///
  /// In en, this message translates to:
  /// **'This file can’t be imported'**
  String get importInvalid;

  /// key: import.missing_photos
  ///
  /// In en, this message translates to:
  /// **'{count} photos weren’t found on this device; those items are added without photos.'**
  String importMissingPhotos(Object count);

  /// key: import.nothing
  ///
  /// In en, this message translates to:
  /// **'No new records to add'**
  String get importNothing;

  /// key: import.on_device
  ///
  /// In en, this message translates to:
  /// **'Exports on this device'**
  String get importOnDevice;

  /// key: import.photos_note
  ///
  /// In en, this message translates to:
  /// **'Photos aren’t included in the export file. If a photo isn’t on this device, the item is added without one. Reminders aren’t recreated; importing from other apps or websites isn’t supported.'**
  String get importPhotosNote;

  /// key: import.pick_file
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get importPickFile;

  /// key: import.preview
  ///
  /// In en, this message translates to:
  /// **'Preview: {source}'**
  String importPreview(Object source);

  /// key: import.reminders_note
  ///
  /// In en, this message translates to:
  /// **'Plan reminders aren’t imported; set them again in the calendar if needed.'**
  String get importRemindersNote;

  /// key: import.skipped
  ///
  /// In en, this message translates to:
  /// **'{count} records already existed and were skipped.'**
  String importSkipped(Object count);

  /// key: import.t.garments
  ///
  /// In en, this message translates to:
  /// **'Clothes'**
  String get importTGarments;

  /// key: import.t.locations
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get importTLocations;

  /// key: import.t.other
  ///
  /// In en, this message translates to:
  /// **'Other records'**
  String get importTOther;

  /// key: import.t.outfits
  ///
  /// In en, this message translates to:
  /// **'Outfits'**
  String get importTOutfits;

  /// key: import.t.plans
  ///
  /// In en, this message translates to:
  /// **'Calendar plans'**
  String get importTPlans;

  /// key: import.t.shopping
  ///
  /// In en, this message translates to:
  /// **'Shopping items'**
  String get importTShopping;

  /// key: import.t.wears
  ///
  /// In en, this message translates to:
  /// **'Wear records'**
  String get importTWears;

  /// key: inspo.add_piece
  ///
  /// In en, this message translates to:
  /// **'Add piece'**
  String get inspoAddPiece;

  /// key: inspo.category_only
  ///
  /// In en, this message translates to:
  /// **'Matched by category only because no colour was given.'**
  String get inspoCategoryOnly;

  /// key: inspo.confirm_piece
  ///
  /// In en, this message translates to:
  /// **'Confirm piece'**
  String get inspoConfirmPiece;

  /// key: inspo.do_i_have
  ///
  /// In en, this message translates to:
  /// **'Do I have this look in my wardrobe?'**
  String get inspoDoIHave;

  /// key: inspo.edit
  ///
  /// In en, this message translates to:
  /// **'Edit inspiration'**
  String get inspoEdit;

  /// key: inspo.empty.body
  ///
  /// In en, this message translates to:
  /// **'Add a photo or screenshot of a look you like and mark the pieces in it; we will check whether your wardrobe has similar ones.'**
  String get inspoEmptyBody;

  /// key: inspo.empty_error
  ///
  /// In en, this message translates to:
  /// **'Add a photo, a note or at least one piece.'**
  String get inspoEmptyError;

  /// key: inspo.empty.title
  ///
  /// In en, this message translates to:
  /// **'Your inspiration board is empty'**
  String get inspoEmptyTitle;

  /// key: inspo.have_count
  ///
  /// In en, this message translates to:
  /// **'Similar to {have} of {total} pieces'**
  String inspoHaveCount(Object have, Object total);

  /// key: inspo.link
  ///
  /// In en, this message translates to:
  /// **'Source link'**
  String get inspoLink;

  /// key: inspo.missing
  ///
  /// In en, this message translates to:
  /// **'Missing pieces ({count})'**
  String inspoMissing(Object count);

  /// key: inspo.missing.to_shopping
  ///
  /// In en, this message translates to:
  /// **'Add missing pieces to the wish list'**
  String get inspoMissingToShopping;

  /// key: inspo.new
  ///
  /// In en, this message translates to:
  /// **'Add inspiration'**
  String get inspoNew;

  /// key: inspo.no_pieces
  ///
  /// In en, this message translates to:
  /// **'No pieces marked'**
  String get inspoNoPieces;

  /// key: inspo.no_pieces.help
  ///
  /// In en, this message translates to:
  /// **'Mark the pieces in the image first to compare.'**
  String get inspoNoPiecesHelp;

  /// key: inspo.not_found
  ///
  /// In en, this message translates to:
  /// **'This inspiration could not be found or was deleted.'**
  String get inspoNotFound;

  /// key: inspo.note
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get inspoNote;

  /// key: inspo.photo.add
  ///
  /// In en, this message translates to:
  /// **'Add photo or screenshot'**
  String get inspoPhotoAdd;

  /// key: inspo.photo.change
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get inspoPhotoChange;

  /// key: inspo.photo.note
  ///
  /// In en, this message translates to:
  /// **'The photo is stored only on this device. Save images that belong to others only for personal inspiration.'**
  String get inspoPhotoNote;

  /// key: inspo.pieces
  ///
  /// In en, this message translates to:
  /// **'Pieces in the image'**
  String get inspoPieces;

  /// key: inspo.pieces.note
  ///
  /// In en, this message translates to:
  /// **'The app has no automatic piece recognition. You mark the pieces you see with a category and colour.'**
  String get inspoPiecesNote;

  /// key: inspo.result.complete
  ///
  /// In en, this message translates to:
  /// **'You have a similar piece for every item.'**
  String get inspoResultComplete;

  /// key: inspo.result.partial
  ///
  /// In en, this message translates to:
  /// **'You have something similar for {have} of {total} pieces.'**
  String inspoResultPartial(Object have, Object total);

  /// key: inspo.shopping_note
  ///
  /// In en, this message translates to:
  /// **'Added from the inspiration board'**
  String get inspoShoppingNote;

  /// key: inspo.untitled
  ///
  /// In en, this message translates to:
  /// **'Inspiration'**
  String get inspoUntitled;

  /// key: journal.add
  ///
  /// In en, this message translates to:
  /// **'Add to journal'**
  String get journalAdd;

  /// key: journal.delete.message
  ///
  /// In en, this message translates to:
  /// **'The entry and its photo are deleted from this device.'**
  String get journalDeleteMessage;

  /// key: journal.delete.title
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get journalDeleteTitle;

  /// key: journal.empty.message
  ///
  /// In en, this message translates to:
  /// **'Save the outfits you wore with photos and notes.'**
  String get journalEmptyMessage;

  /// key: journal.empty.title
  ///
  /// In en, this message translates to:
  /// **'Your journal is empty'**
  String get journalEmptyTitle;

  /// key: journal.filter.none
  ///
  /// In en, this message translates to:
  /// **'No entries match this filter.'**
  String get journalFilterNone;

  /// key: journal.filter.photo
  ///
  /// In en, this message translates to:
  /// **'With photo'**
  String get journalFilterPhoto;

  /// key: journal.need_content
  ///
  /// In en, this message translates to:
  /// **'Add an outfit, a photo or a note.'**
  String get journalNeedContent;

  /// key: journal.outfit_optional
  ///
  /// In en, this message translates to:
  /// **'Pick an outfit (optional)'**
  String get journalOutfitOptional;

  /// key: journal.photo.camera
  ///
  /// In en, this message translates to:
  /// **'With camera'**
  String get journalPhotoCamera;

  /// key: journal.photo.confirm_message
  ///
  /// In en, this message translates to:
  /// **'The photo is stored only in your journal on this device.'**
  String get journalPhotoConfirmMessage;

  /// key: journal.photo.confirm_title
  ///
  /// In en, this message translates to:
  /// **'Add this photo?'**
  String get journalPhotoConfirmTitle;

  /// key: journal.photo.failed
  ///
  /// In en, this message translates to:
  /// **'The photo couldn\'t be processed. Try another one.'**
  String get journalPhotoFailed;

  /// key: journal.photo.gallery
  ///
  /// In en, this message translates to:
  /// **'From gallery'**
  String get journalPhotoGallery;

  /// key: journal.photo.note
  ///
  /// In en, this message translates to:
  /// **'Only the image you pick is used; the system photo picker is used and no gallery access is requested.'**
  String get journalPhotoNote;

  /// key: journal.private
  ///
  /// In en, this message translates to:
  /// **'Your journal is private: it stays on this device and isn\'t shared.'**
  String get journalPrivate;

  /// key: locations.add
  ///
  /// In en, this message translates to:
  /// **'Add location'**
  String get locationsAdd;

  /// key: locations.all
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get locationsAll;

  /// key: locations.assign
  ///
  /// In en, this message translates to:
  /// **'Move clothes here'**
  String get locationsAssign;

  /// key: locations.assign.title
  ///
  /// In en, this message translates to:
  /// **'Move to {name}'**
  String locationsAssignTitle(Object name);

  /// key: locations.assigned
  ///
  /// In en, this message translates to:
  /// **'{count} items moved.'**
  String locationsAssigned(Object count);

  /// key: locations.default
  ///
  /// In en, this message translates to:
  /// **'default'**
  String get locationsDefault;

  /// key: locations.delete.body
  ///
  /// In en, this message translates to:
  /// **'The {count} items here will move to “{target}”.'**
  String locationsDeleteBody(Object count, Object target);

  /// key: locations.delete.title
  ///
  /// In en, this message translates to:
  /// **'Delete location?'**
  String get locationsDeleteTitle;

  /// key: locations.deleted
  ///
  /// In en, this message translates to:
  /// **'Location deleted, {count} items moved.'**
  String locationsDeleted(Object count);

  /// key: locations.intro
  ///
  /// In en, this message translates to:
  /// **'Organise your clothes by wardrobe, home and storage. If you delete a location, its items move to the default wardrobe; no clothes are deleted.'**
  String get locationsIntro;

  /// key: locations.kind.closet
  ///
  /// In en, this message translates to:
  /// **'Wardrobe'**
  String get locationsKindCloset;

  /// key: locations.kind.home
  ///
  /// In en, this message translates to:
  /// **'Other home'**
  String get locationsKindHome;

  /// key: locations.kind.storage
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get locationsKindStorage;

  /// key: locations.move_down
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get locationsMoveDown;

  /// key: locations.move_up
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get locationsMoveUp;

  /// key: locations.name
  ///
  /// In en, this message translates to:
  /// **'Location name'**
  String get locationsName;

  /// key: locations.show_in_wardrobe
  ///
  /// In en, this message translates to:
  /// **'Show in wardrobe'**
  String get locationsShowInWardrobe;

  /// key: mood.bold
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get moodBold;

  /// key: mood.bold.desc
  ///
  /// In en, this message translates to:
  /// **'Strong colours and patterns.'**
  String get moodBoldDesc;

  /// key: mood.classic
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get moodClassic;

  /// key: mood.classic.desc
  ///
  /// In en, this message translates to:
  /// **'Neutral colours and smart pieces.'**
  String get moodClassicDesc;

  /// key: mood.energetic
  ///
  /// In en, this message translates to:
  /// **'Energetic'**
  String get moodEnergetic;

  /// key: mood.energetic.desc
  ///
  /// In en, this message translates to:
  /// **'Vivid, bright colours.'**
  String get moodEnergeticDesc;

  /// key: mood.intro
  ///
  /// In en, this message translates to:
  /// **'How do you want to feel today? Your choice guides the suggestions; it doesn\'t label you.'**
  String get moodIntro;

  /// key: mood.minimal
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get moodMinimal;

  /// key: mood.minimal.desc
  ///
  /// In en, this message translates to:
  /// **'Plain, neutral and pared back.'**
  String get moodMinimalDesc;

  /// key: mood.note
  ///
  /// In en, this message translates to:
  /// **'Mood only adds points based on colours and item types.'**
  String get moodNote;

  /// key: mood.relaxed
  ///
  /// In en, this message translates to:
  /// **'Relaxed'**
  String get moodRelaxed;

  /// key: mood.relaxed.desc
  ///
  /// In en, this message translates to:
  /// **'Casual, comfortable pieces.'**
  String get moodRelaxedDesc;

  /// key: mood.romantic
  ///
  /// In en, this message translates to:
  /// **'Romantic'**
  String get moodRomantic;

  /// key: mood.romantic.desc
  ///
  /// In en, this message translates to:
  /// **'Soft tones, florals and flowing pieces.'**
  String get moodRomanticDesc;

  /// key: mood.sporty
  ///
  /// In en, this message translates to:
  /// **'Sporty'**
  String get moodSporty;

  /// key: mood.sporty.desc
  ///
  /// In en, this message translates to:
  /// **'Pieces that let you move.'**
  String get moodSportyDesc;

  /// key: mood.title
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get moodTitle;

  /// key: notif.channel.reminders
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notifChannelReminders;

  /// key: notif.channel.reminders_desc
  ///
  /// In en, this message translates to:
  /// **'Outfit plan and daily style reminders'**
  String get notifChannelRemindersDesc;

  /// key: notif.clear
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get notifClear;

  /// key: notif.clear.confirm
  ///
  /// In en, this message translates to:
  /// **'All notifications will be removed from this device.'**
  String get notifClearConfirm;

  /// key: notif.empty.body
  ///
  /// In en, this message translates to:
  /// **'Plan reminders and app messages appear here. Nothing is sent unless you allow notifications.'**
  String get notifEmptyBody;

  /// key: notif.empty.title
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notifEmptyTitle;

  /// key: notif.mark_all_read
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notifMarkAllRead;

  /// key: notif.menu
  ///
  /// In en, this message translates to:
  /// **'Notification options'**
  String get notifMenu;

  /// key: notif.reminder_settings
  ///
  /// In en, this message translates to:
  /// **'Reminder settings'**
  String get notifReminderSettings;

  /// key: occasion.daily
  ///
  /// In en, this message translates to:
  /// **'Everyday'**
  String get occasionDaily;

  /// key: occasion.home
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get occasionHome;

  /// key: occasion.special
  ///
  /// In en, this message translates to:
  /// **'Special occasion'**
  String get occasionSpecial;

  /// key: occasion.sport
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get occasionSport;

  /// key: occasion.work
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get occasionWork;

  /// key: onb.auth.guest
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get onbAuthGuest;

  /// key: onb.auth.guest_note
  ///
  /// In en, this message translates to:
  /// **'In guest mode your closet is stored only on this device. If you create an account later, you can transfer it safely.'**
  String get onbAuthGuestNote;

  /// key: onb.auth.subtitle
  ///
  /// In en, this message translates to:
  /// **'Membership is free. You can also use the app without an account.'**
  String get onbAuthSubtitle;

  /// key: onb.auth.title
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get onbAuthTitle;

  /// key: onb.gender.female
  ///
  /// In en, this message translates to:
  /// **'Woman'**
  String get onbGenderFemale;

  /// key: onb.gender.male
  ///
  /// In en, this message translates to:
  /// **'Man'**
  String get onbGenderMale;

  /// key: onb.gender.neutral
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get onbGenderNeutral;

  /// key: onb.gender.none
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get onbGenderNone;

  /// key: onb.language.subtitle
  ///
  /// In en, this message translates to:
  /// **'You can change it later in Settings.'**
  String get onbLanguageSubtitle;

  /// key: onb.language.title
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get onbLanguageTitle;

  /// key: onb.page1.body
  ///
  /// In en, this message translates to:
  /// **'Add clothes with a photo and organize them by category, color and status.'**
  String get onbPage1Body;

  /// key: onb.page1.title
  ///
  /// In en, this message translates to:
  /// **'Your closet in your pocket'**
  String get onbPage1Title;

  /// key: onb.page2.body
  ///
  /// In en, this message translates to:
  /// **'Combine pieces yourself or get suggestions based on explainable rules.'**
  String get onbPage2Body;

  /// key: onb.page2.title
  ///
  /// In en, this message translates to:
  /// **'Build your outfits'**
  String get onbPage2Title;

  /// key: onb.page3.body
  ///
  /// In en, this message translates to:
  /// **'Plan outfits in the calendar, confirm when worn and see your real usage.'**
  String get onbPage3Body;

  /// key: onb.page3.title
  ///
  /// In en, this message translates to:
  /// **'Plan your week'**
  String get onbPage3Title;

  /// key: onb.page_of
  ///
  /// In en, this message translates to:
  /// **'Page {n} of {total}'**
  String onbPageOf(Object n, Object total);

  /// key: onb.start
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onbStart;

  /// key: onb.style.gender
  ///
  /// In en, this message translates to:
  /// **'Gender (optional)'**
  String get onbStyleGender;

  /// key: onb.style.gender_note
  ///
  /// In en, this message translates to:
  /// **'Only suggests a default look. No category is ever hidden; you can change the look at any time.'**
  String get onbStyleGenderNote;

  /// key: onb.style.intro
  ///
  /// In en, this message translates to:
  /// **'All of this is optional and stored only on this device. It is used to tailor suggestions and appearance to you.'**
  String get onbStyleIntro;

  /// key: optimize.days
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get optimizeDays;

  /// key: optimize.insufficient
  ///
  /// In en, this message translates to:
  /// **'Your history covers {days} days, which isn’t enough yet for a {threshold}-day threshold. Results aren’t conclusive.'**
  String optimizeInsufficient(Object days, Object threshold);

  /// key: optimize.intro
  ///
  /// In en, this message translates to:
  /// **'See clothes you haven’t worn in a while, based on your real wear records, and add them to a donate, sell or repair list if you want.'**
  String get optimizeIntro;

  /// key: optimize.last_worn
  ///
  /// In en, this message translates to:
  /// **'Last worn: {date} ({days} days ago)'**
  String optimizeLastWorn(Object date, Object days);

  /// key: optimize.never_worn
  ///
  /// In en, this message translates to:
  /// **'No wear records · in your wardrobe for {days} days'**
  String optimizeNeverWorn(Object days);

  /// key: optimize.not_an_order
  ///
  /// In en, this message translates to:
  /// **'These are only suggestions; you don’t need to delete or buy anything.'**
  String get optimizeNotAnOrder;

  /// key: optimize.threshold
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String optimizeThreshold(Object days);

  /// key: optimize.threshold.custom
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get optimizeThresholdCustom;

  /// key: optimize.too_new
  ///
  /// In en, this message translates to:
  /// **'{count} newer items aren’t evaluated yet.'**
  String optimizeTooNew(Object count);

  /// key: optimize.unused.summary
  ///
  /// In en, this message translates to:
  /// **'Not worn for {days} days: {count} items.'**
  String optimizeUnusedSummary(Object count, Object days);

  /// key: optimize.unused.title
  ///
  /// In en, this message translates to:
  /// **'Unused clothes'**
  String get optimizeUnusedTitle;

  /// key: outfit.add_accessory
  ///
  /// In en, this message translates to:
  /// **'Add accessory'**
  String get outfitAddAccessory;

  /// key: outfit.choose
  ///
  /// In en, this message translates to:
  /// **'Choose an item'**
  String get outfitChoose;

  /// key: outfit.copy
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get outfitCopy;

  /// key: outfit.delete.message
  ///
  /// In en, this message translates to:
  /// **'Your items stay in your closet. Past calendar plans are kept.'**
  String get outfitDeleteMessage;

  /// key: outfit.delete.title
  ///
  /// In en, this message translates to:
  /// **'Delete outfit?'**
  String get outfitDeleteTitle;

  /// key: outfit.history
  ///
  /// In en, this message translates to:
  /// **'Wear history'**
  String get outfitHistory;

  /// key: outfit.history_empty
  ///
  /// In en, this message translates to:
  /// **'This outfit hasn\'t been worn yet.'**
  String get outfitHistoryEmpty;

  /// key: outfit.mode.one_piece
  ///
  /// In en, this message translates to:
  /// **'One piece'**
  String get outfitModeOnePiece;

  /// key: outfit.mode.separates
  ///
  /// In en, this message translates to:
  /// **'Top + bottom'**
  String get outfitModeSeparates;

  /// key: outfit.more
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get outfitMore;

  /// key: outfit.move_down
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get outfitMoveDown;

  /// key: outfit.move_up
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get outfitMoveUp;

  /// key: outfit.name
  ///
  /// In en, this message translates to:
  /// **'Outfit name'**
  String get outfitName;

  /// key: outfit.name_hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Monday office'**
  String get outfitNameHint;

  /// key: outfit.no_accessories
  ///
  /// In en, this message translates to:
  /// **'No accessories added (optional).'**
  String get outfitNoAccessories;

  /// key: outfit.not_found
  ///
  /// In en, this message translates to:
  /// **'Outfit not found'**
  String get outfitNotFound;

  /// key: outfit.note
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get outfitNote;

  /// key: outfit.pick_garment
  ///
  /// In en, this message translates to:
  /// **'Choose an item'**
  String get outfitPickGarment;

  /// key: outfit.picker.empty
  ///
  /// In en, this message translates to:
  /// **'No items for this slot'**
  String get outfitPickerEmpty;

  /// key: outfit.picker.empty_hint
  ///
  /// In en, this message translates to:
  /// **'Add items to your closet or show all categories.'**
  String get outfitPickerEmptyHint;

  /// key: outfit.picker.show_all
  ///
  /// In en, this message translates to:
  /// **'Show all categories'**
  String get outfitPickerShowAll;

  /// key: outfit.pieces
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get outfitPieces;

  /// key: outfit.pieces_count
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String outfitPiecesCount(Object count);

  /// key: outfit.plan_to_calendar
  ///
  /// In en, this message translates to:
  /// **'Plan on calendar'**
  String get outfitPlanToCalendar;

  /// key: outfit.removed_from_closet
  ///
  /// In en, this message translates to:
  /// **'Removed from closet'**
  String get outfitRemovedFromCloset;

  /// key: outfit.saved
  ///
  /// In en, this message translates to:
  /// **'Outfit saved'**
  String get outfitSaved;

  /// key: outfit.unnamed_garment
  ///
  /// In en, this message translates to:
  /// **'Unnamed item'**
  String get outfitUnnamedGarment;

  /// key: outfit.untitled
  ///
  /// In en, this message translates to:
  /// **'Untitled outfit'**
  String get outfitUntitled;

  /// key: outfit.validation.duplicate
  ///
  /// In en, this message translates to:
  /// **'The same item cannot be used twice.'**
  String get outfitValidationDuplicate;

  /// key: outfit.validation.need_base
  ///
  /// In en, this message translates to:
  /// **'Choose a top and a bottom, or a one-piece (dress, jumpsuit, suit).'**
  String get outfitValidationNeedBase;

  /// key: outfit.validation.need_bottom
  ///
  /// In en, this message translates to:
  /// **'A top is selected; please also choose a bottom.'**
  String get outfitValidationNeedBottom;

  /// key: outfit.validation.need_top
  ///
  /// In en, this message translates to:
  /// **'A bottom is selected; please also choose a top.'**
  String get outfitValidationNeedTop;

  /// key: outfit.warning.not_clean
  ///
  /// In en, this message translates to:
  /// **'These items aren\'t ready to wear right now: {items}. You can still save.'**
  String outfitWarningNotClean(Object items);

  /// key: outfit.worn_today
  ///
  /// In en, this message translates to:
  /// **'Wore it today'**
  String get outfitWornToday;

  /// key: outfit.worn_today_done
  ///
  /// In en, this message translates to:
  /// **'Recorded as worn today'**
  String get outfitWornTodayDone;

  /// key: outfit.worn_today_undo
  ///
  /// In en, this message translates to:
  /// **'Worn today · undo'**
  String get outfitWornTodayUndo;

  /// key: outfits.empty_fav.title
  ///
  /// In en, this message translates to:
  /// **'No favorite outfits'**
  String get outfitsEmptyFavTitle;

  /// key: outfits.empty.message
  ///
  /// In en, this message translates to:
  /// **'Create your first outfit from your closet or get a suggestion.'**
  String get outfitsEmptyMessage;

  /// key: outfits.empty.title
  ///
  /// In en, this message translates to:
  /// **'No outfits yet'**
  String get outfitsEmptyTitle;

  /// key: outfits.modes
  ///
  /// In en, this message translates to:
  /// **'Outfit modes'**
  String get outfitsModes;

  /// key: outfits.more_modes
  ///
  /// In en, this message translates to:
  /// **'More outfit tools'**
  String get outfitsMoreModes;

  /// key: outfits.saved
  ///
  /// In en, this message translates to:
  /// **'Saved outfits'**
  String get outfitsSaved;

  /// key: packing.ess.charger
  ///
  /// In en, this message translates to:
  /// **'Charger'**
  String get packingEssCharger;

  /// key: packing.ess.gloves
  ///
  /// In en, this message translates to:
  /// **'Gloves'**
  String get packingEssGloves;

  /// key: packing.ess.rain_layer
  ///
  /// In en, this message translates to:
  /// **'Rain jacket'**
  String get packingEssRainLayer;

  /// key: packing.ess.sleepwear
  ///
  /// In en, this message translates to:
  /// **'Sleepwear'**
  String get packingEssSleepwear;

  /// key: packing.ess.socks
  ///
  /// In en, this message translates to:
  /// **'Socks (pairs)'**
  String get packingEssSocks;

  /// key: packing.ess.swimwear
  ///
  /// In en, this message translates to:
  /// **'Swimwear'**
  String get packingEssSwimwear;

  /// key: packing.ess.thermal
  ///
  /// In en, this message translates to:
  /// **'Thermal base layer'**
  String get packingEssThermal;

  /// key: packing.ess.toiletries
  ///
  /// In en, this message translates to:
  /// **'Toiletries bag'**
  String get packingEssToiletries;

  /// key: packing.ess.umbrella
  ///
  /// In en, this message translates to:
  /// **'Umbrella'**
  String get packingEssUmbrella;

  /// key: packing.ess.underwear
  ///
  /// In en, this message translates to:
  /// **'Underwear'**
  String get packingEssUnderwear;

  /// key: pattern.checked
  ///
  /// In en, this message translates to:
  /// **'Checked'**
  String get patternChecked;

  /// key: pattern.dotted
  ///
  /// In en, this message translates to:
  /// **'Polka dot'**
  String get patternDotted;

  /// key: pattern.floral
  ///
  /// In en, this message translates to:
  /// **'Floral'**
  String get patternFloral;

  /// key: pattern.other
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get patternOther;

  /// key: pattern.printed
  ///
  /// In en, this message translates to:
  /// **'Printed'**
  String get patternPrinted;

  /// key: pattern.solid
  ///
  /// In en, this message translates to:
  /// **'Solid'**
  String get patternSolid;

  /// key: pattern.striped
  ///
  /// In en, this message translates to:
  /// **'Striped'**
  String get patternStriped;

  /// key: perm.camera
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get permCamera;

  /// key: perm.camera.body
  ///
  /// In en, this message translates to:
  /// **'Requested only when you choose to take a clothing photo.'**
  String get permCameraBody;

  /// key: perm.granted
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get permGranted;

  /// key: perm.intro
  ///
  /// In en, this message translates to:
  /// **'Permissions are requested only when you use the related feature and can be changed any time in system settings.'**
  String get permIntro;

  /// key: perm.location
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get permLocation;

  /// key: perm.location.body
  ///
  /// In en, this message translates to:
  /// **'Location permission is not used in this version.'**
  String get permLocationBody;

  /// key: perm.not_granted
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get permNotGranted;

  /// key: perm.notifications
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permNotifications;

  /// key: perm.notifications.body
  ///
  /// In en, this message translates to:
  /// **'Requested only when you turn on plan reminders.'**
  String get permNotificationsBody;

  /// key: perm.photos
  ///
  /// In en, this message translates to:
  /// **'Photo picker'**
  String get permPhotos;

  /// key: perm.photos.body
  ///
  /// In en, this message translates to:
  /// **'The system photo picker is used; no full gallery access is requested. Only photos you select are copied into the app.'**
  String get permPhotosBody;

  /// key: picker.empty
  ///
  /// In en, this message translates to:
  /// **'No clothes to choose from.'**
  String get pickerEmpty;

  /// key: picker.max
  ///
  /// In en, this message translates to:
  /// **'You can select up to {count} pieces.'**
  String pickerMax(Object count);

  /// key: picker.selected
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String pickerSelected(Object count);

  /// key: poll.anonymous
  ///
  /// In en, this message translates to:
  /// **'Anonymous voting'**
  String get pollAnonymous;

  /// key: poll.anonymous.help
  ///
  /// In en, this message translates to:
  /// **'When on, not even you can see who voted for what; only totals are shown.'**
  String get pollAnonymousHelp;

  /// key: poll.anonymous.on
  ///
  /// In en, this message translates to:
  /// **'This poll is anonymous.'**
  String get pollAnonymousOn;

  /// key: poll.close
  ///
  /// In en, this message translates to:
  /// **'End poll now'**
  String get pollClose;

  /// key: poll.closed
  ///
  /// In en, this message translates to:
  /// **'Poll ended'**
  String get pollClosed;

  /// key: poll.create
  ///
  /// In en, this message translates to:
  /// **'Start poll'**
  String get pollCreate;

  /// key: poll.created
  ///
  /// In en, this message translates to:
  /// **'Poll started.'**
  String get pollCreated;

  /// key: poll.days
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String pollDays(Object n);

  /// key: poll.delete
  ///
  /// In en, this message translates to:
  /// **'Delete poll'**
  String get pollDelete;

  /// key: poll.delete.body
  ///
  /// In en, this message translates to:
  /// **'The poll and its results are permanently deleted.'**
  String get pollDeleteBody;

  /// key: poll.duration
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get pollDuration;

  /// key: poll.error.duration
  ///
  /// In en, this message translates to:
  /// **'Duration must be shorter than 14 days.'**
  String get pollErrorDuration;

  /// key: poll.error.invitees
  ///
  /// In en, this message translates to:
  /// **'Invite at least one person (up to 50).'**
  String get pollErrorInvitees;

  /// key: poll.error.options
  ///
  /// In en, this message translates to:
  /// **'Choose between 2 and 4 outfits.'**
  String get pollErrorOptions;

  /// key: poll.error.title
  ///
  /// In en, this message translates to:
  /// **'Enter a title (up to 120 characters).'**
  String get pollErrorTitle;

  /// key: poll.intro
  ///
  /// In en, this message translates to:
  /// **'Pick 2–4 of your outfits and let family members vote on which one to wear. Each person votes once.'**
  String get pollIntro;

  /// key: poll.invited
  ///
  /// In en, this message translates to:
  /// **'Polls you’re invited to'**
  String get pollInvited;

  /// key: poll.invited.empty
  ///
  /// In en, this message translates to:
  /// **'No polls have invited you.'**
  String get pollInvitedEmpty;

  /// key: poll.invitees
  ///
  /// In en, this message translates to:
  /// **'Who should vote?'**
  String get pollInvitees;

  /// key: poll.mine
  ///
  /// In en, this message translates to:
  /// **'Your polls'**
  String get pollMine;

  /// key: poll.mine.empty
  ///
  /// In en, this message translates to:
  /// **'You haven’t started a poll yet.'**
  String get pollMineEmpty;

  /// key: poll.need_outfits
  ///
  /// In en, this message translates to:
  /// **'You need at least 2 saved outfits for a poll.'**
  String get pollNeedOutfits;

  /// key: poll.new
  ///
  /// In en, this message translates to:
  /// **'New poll'**
  String get pollNew;

  /// key: poll.no_people
  ///
  /// In en, this message translates to:
  /// **'No family members to invite. Add someone first in Profile > Family.'**
  String get pollNoPeople;

  /// key: poll.no_photos
  ///
  /// In en, this message translates to:
  /// **'No photos are added to the poll; only the outfit and item names are shared.'**
  String get pollNoPhotos;

  /// key: poll.open_until
  ///
  /// In en, this message translates to:
  /// **'Open until {time}'**
  String pollOpenUntil(Object time);

  /// key: poll.pick_outfits
  ///
  /// In en, this message translates to:
  /// **'Choose outfits (2–4)'**
  String get pollPickOutfits;

  /// key: poll.results.pending
  ///
  /// In en, this message translates to:
  /// **'Results are calculated by the server when the poll ends.'**
  String get pollResultsPending;

  /// key: poll.results.total
  ///
  /// In en, this message translates to:
  /// **'Total votes: {n}'**
  String pollResultsTotal(Object n);

  /// key: poll.title
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get pollTitle;

  /// key: poll.vote
  ///
  /// In en, this message translates to:
  /// **'Vote for this'**
  String get pollVote;

  /// key: poll.voted
  ///
  /// In en, this message translates to:
  /// **'Your vote was recorded.'**
  String get pollVoted;

  /// key: poll.votes
  ///
  /// In en, this message translates to:
  /// **'{n} votes'**
  String pollVotes(Object n);

  /// key: poll.your_vote
  ///
  /// In en, this message translates to:
  /// **'Your vote'**
  String get pollYourVote;

  /// key: premium.activated
  ///
  /// In en, this message translates to:
  /// **'Premium was verified by the server and is active.'**
  String get premiumActivated;

  /// key: premium.buy
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get premiumBuy;

  /// key: premium.err.network
  ///
  /// In en, this message translates to:
  /// **'No connection; the purchase will be verified later.'**
  String get premiumErrNetwork;

  /// key: premium.err.not_configured
  ///
  /// In en, this message translates to:
  /// **'Subscription verification isn\'t set up on the server in this version.'**
  String get premiumErrNotConfigured;

  /// key: premium.err.other_account
  ///
  /// In en, this message translates to:
  /// **'This purchase is linked to another account.'**
  String get premiumErrOtherAccount;

  /// key: premium.err.sign_in
  ///
  /// In en, this message translates to:
  /// **'Sign in to purchase or restore.'**
  String get premiumErrSignIn;

  /// key: premium.err.store
  ///
  /// In en, this message translates to:
  /// **'The store transaction couldn\'t be completed.'**
  String get premiumErrStore;

  /// key: premium.err.unknown_product
  ///
  /// In en, this message translates to:
  /// **'This product isn\'t recognised.'**
  String get premiumErrUnknownProduct;

  /// key: premium.err.verify
  ///
  /// In en, this message translates to:
  /// **'The purchase couldn\'t be verified; Premium wasn\'t turned on. The store will resend it.'**
  String get premiumErrVerify;

  /// key: premium.free_forever
  ///
  /// In en, this message translates to:
  /// **'Adding clothes and outfits, the calendar, basic stats, the shopping list and every on-device feature are free and unlimited.'**
  String get premiumFreeForever;

  /// key: premium.manage
  ///
  /// In en, this message translates to:
  /// **'Manage / cancel subscription'**
  String get premiumManage;

  /// key: premium.not_active
  ///
  /// In en, this message translates to:
  /// **'The purchase was recorded but the subscription isn\'t active right now.'**
  String get premiumNotActive;

  /// key: premium.note.adult
  ///
  /// In en, this message translates to:
  /// **'Purchases are made only through an adult\'s account.'**
  String get premiumNoteAdult;

  /// key: premium.note.data
  ///
  /// In en, this message translates to:
  /// **'If Premium ends your data isn\'t deleted; you can still view and export it, only new paid actions stop.'**
  String get premiumNoteData;

  /// key: premium.note.no_ads
  ///
  /// In en, this message translates to:
  /// **'There are no ads in the app.'**
  String get premiumNoteNoAds;

  /// key: premium.pending
  ///
  /// In en, this message translates to:
  /// **'Your payment is pending. Premium won\'t turn on until the store confirms it.'**
  String get premiumPending;

  /// key: premium.restore
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get premiumRestore;

  /// key: premium.restored
  ///
  /// In en, this message translates to:
  /// **'Your subscription status was refreshed from the server.'**
  String get premiumRestored;

  /// key: premium.sign_in
  ///
  /// In en, this message translates to:
  /// **'Subscribing needs an account. As a guest you can keep using every free feature.'**
  String get premiumSignIn;

  /// key: premium.status.active
  ///
  /// In en, this message translates to:
  /// **'Premium is active'**
  String get premiumStatusActive;

  /// key: premium.status.free
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get premiumStatusFree;

  /// key: premium.store_terms
  ///
  /// In en, this message translates to:
  /// **'Price, trial period and renewal terms are shown by the store on the payment screen. You can cancel any time in the store.'**
  String get premiumStoreTerms;

  /// key: premium.store_unavailable
  ///
  /// In en, this message translates to:
  /// **'Subscription products can\'t be loaded from the store right now or aren\'t configured in this version. No price is shown and nothing can be bought.'**
  String get premiumStoreUnavailable;

  /// key: premium.table.chat
  ///
  /// In en, this message translates to:
  /// **'AI style chat'**
  String get premiumTableChat;

  /// key: premium.table.free
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get premiumTableFree;

  /// key: premium.table.limits
  ///
  /// In en, this message translates to:
  /// **'{d}/day · {m}/month'**
  String premiumTableLimits(Object d, Object m);

  /// key: premium.table.local
  ///
  /// In en, this message translates to:
  /// **'On-device features'**
  String get premiumTableLocal;

  /// key: premium.table.note
  ///
  /// In en, this message translates to:
  /// **'Server limits come from the server configuration and may change; your current remaining quota is shown in each feature.'**
  String get premiumTableNote;

  /// key: premium.table.premium
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumTablePremium;

  /// key: premium.table.recognition
  ///
  /// In en, this message translates to:
  /// **'Server clothing recognition'**
  String get premiumTableRecognition;

  /// key: premium.table.try_on
  ///
  /// In en, this message translates to:
  /// **'Virtual try-on'**
  String get premiumTableTryOn;

  /// key: premium.table.unlimited_local
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get premiumTableUnlimitedLocal;

  /// key: privacy.account.body
  ///
  /// In en, this message translates to:
  /// **'If you create an account, only identity data (email, verification status) is kept in the authentication service (Firebase Authentication). In guest mode nothing is sent to a server.'**
  String get privacyAccountBody;

  /// key: privacy.account.title
  ///
  /// In en, this message translates to:
  /// **'Account data'**
  String get privacyAccountTitle;

  /// key: privacy.ai.body
  ///
  /// In en, this message translates to:
  /// **'Your photos and closet are never sent to any AI service or analytics tool. Color and category suggestions run on the device. Cloud and AI features will later require your separate consent.'**
  String get privacyAiBody;

  /// key: privacy.ai.title
  ///
  /// In en, this message translates to:
  /// **'AI and analytics'**
  String get privacyAiTitle;

  /// key: privacy.delete_local
  ///
  /// In en, this message translates to:
  /// **'Delete local data'**
  String get privacyDeleteLocal;

  /// key: privacy.delete_local.body
  ///
  /// In en, this message translates to:
  /// **'All clothes, photos, outfits, plans and lists of the active profile on this device are deleted. Your account is not deleted.'**
  String get privacyDeleteLocalBody;

  /// key: privacy.delete_local.confirm
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. You may want to export your data first.'**
  String get privacyDeleteLocalConfirm;

  /// key: privacy.delete_local.done
  ///
  /// In en, this message translates to:
  /// **'Local data deleted.'**
  String get privacyDeleteLocalDone;

  /// key: privacy.export
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get privacyExport;

  /// key: privacy.export.body
  ///
  /// In en, this message translates to:
  /// **'All your records are prepared as a readable JSON file and the share menu opens.'**
  String get privacyExportBody;

  /// key: privacy.export.failed
  ///
  /// In en, this message translates to:
  /// **'The export could not be created.'**
  String get privacyExportFailed;

  /// key: privacy.export.photos
  ///
  /// In en, this message translates to:
  /// **'Include photos'**
  String get privacyExportPhotos;

  /// key: privacy.export.ready
  ///
  /// In en, this message translates to:
  /// **'Export file is ready.'**
  String get privacyExportReady;

  /// key: privacy.export.subject
  ///
  /// In en, this message translates to:
  /// **'ClosetNexa data export'**
  String get privacyExportSubject;

  /// key: privacy.full_policy
  ///
  /// In en, this message translates to:
  /// **'Full privacy policy'**
  String get privacyFullPolicy;

  /// key: privacy.photos.body
  ///
  /// In en, this message translates to:
  /// **'Photos are kept in the app\'s private folder; location (EXIF) data is removed when saved. No general gallery access is requested; only photos you pick are used.'**
  String get privacyPhotosBody;

  /// key: privacy.photos.title
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get privacyPhotosTitle;

  /// key: privacy.rights.body
  ///
  /// In en, this message translates to:
  /// **'You can export your data, delete local data on this device and permanently delete your account.'**
  String get privacyRightsBody;

  /// key: privacy.rights.title
  ///
  /// In en, this message translates to:
  /// **'You are in control'**
  String get privacyRightsTitle;

  /// key: privacy.where.body
  ///
  /// In en, this message translates to:
  /// **'In this version your closet, outfits, plans, shopping list and style preferences are stored only on this device. There is no cloud sync yet.'**
  String get privacyWhereBody;

  /// key: privacy.where.title
  ///
  /// In en, this message translates to:
  /// **'Where is your data?'**
  String get privacyWhereTitle;

  /// key: profile.favorite_colors
  ///
  /// In en, this message translates to:
  /// **'Favorite colors'**
  String get profileFavoriteColors;

  /// key: profile.guest
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get profileGuest;

  /// key: profile.guest_note
  ///
  /// In en, this message translates to:
  /// **'Your data is only on this device.'**
  String get profileGuestNote;

  /// key: profile.not_verified
  ///
  /// In en, this message translates to:
  /// **'Email not verified'**
  String get profileNotVerified;

  /// key: profile.section.account
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileSectionAccount;

  /// key: profile.section.analysis
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get profileSectionAnalysis;

  /// key: profile.section.family
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get profileSectionFamily;

  /// key: profile.section.premium
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get profileSectionPremium;

  /// key: profile.section.privacy
  ///
  /// In en, this message translates to:
  /// **'Privacy & permissions'**
  String get profileSectionPrivacy;

  /// key: profile.section.settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSectionSettings;

  /// key: profile.section.style
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get profileSectionStyle;

  /// key: profile.section.support
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get profileSectionSupport;

  /// key: profile.signed_in
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get profileSignedIn;

  /// key: profile.size.bottom
  ///
  /// In en, this message translates to:
  /// **'Bottom size'**
  String get profileSizeBottom;

  /// key: profile.size.bottom.help
  ///
  /// In en, this message translates to:
  /// **'For what you wear below the waist: trousers, jeans, skirts and shorts. For jeans you can enter waist/length (30/32).'**
  String get profileSizeBottomHelp;

  /// key: profile.size.bottom.hint
  ///
  /// In en, this message translates to:
  /// **'e.g. M, 38 or 30/32'**
  String get profileSizeBottomHint;

  /// key: profile.size.shoe
  ///
  /// In en, this message translates to:
  /// **'Shoe size'**
  String get profileSizeShoe;

  /// key: profile.size.shoe.help
  ///
  /// In en, this message translates to:
  /// **'Your size for shoes, boots and sneakers.'**
  String get profileSizeShoeHelp;

  /// key: profile.size.shoe.hint
  ///
  /// In en, this message translates to:
  /// **'e.g. 8 or 42.5'**
  String get profileSizeShoeHint;

  /// key: profile.size.top
  ///
  /// In en, this message translates to:
  /// **'Top size'**
  String get profileSizeTop;

  /// key: profile.size.top.help
  ///
  /// In en, this message translates to:
  /// **'For what you wear above the waist: T-shirts, shirts, blouses, sweaters, jackets and coats.'**
  String get profileSizeTopHelp;

  /// key: profile.size.top.hint
  ///
  /// In en, this message translates to:
  /// **'e.g. M or 38'**
  String get profileSizeTopHint;

  /// key: profile.sizes
  ///
  /// In en, this message translates to:
  /// **'Sizes'**
  String get profileSizes;

  /// key: profile.style_tags
  ///
  /// In en, this message translates to:
  /// **'My style'**
  String get profileStyleTags;

  /// key: profile.tag.bohemian
  ///
  /// In en, this message translates to:
  /// **'Bohemian'**
  String get profileTagBohemian;

  /// key: profile.tag.business
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get profileTagBusiness;

  /// key: profile.tag.casual
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get profileTagCasual;

  /// key: profile.tag.classic
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get profileTagClassic;

  /// key: profile.tag.elegant
  ///
  /// In en, this message translates to:
  /// **'Elegant'**
  String get profileTagElegant;

  /// key: profile.tag.minimal
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get profileTagMinimal;

  /// key: profile.tag.romantic
  ///
  /// In en, this message translates to:
  /// **'Romantic'**
  String get profileTagRomantic;

  /// key: profile.tag.sporty
  ///
  /// In en, this message translates to:
  /// **'Sporty'**
  String get profileTagSporty;

  /// key: profile.tag.streetwear
  ///
  /// In en, this message translates to:
  /// **'Streetwear'**
  String get profileTagStreetwear;

  /// key: profile.tag.vintage
  ///
  /// In en, this message translates to:
  /// **'Vintage'**
  String get profileTagVintage;

  /// key: quota.day
  ///
  /// In en, this message translates to:
  /// **'{n} left today'**
  String quotaDay(Object n);

  /// key: quota.month
  ///
  /// In en, this message translates to:
  /// **'{n} left this month'**
  String quotaMonth(Object n);

  /// key: quota.reset
  ///
  /// In en, this message translates to:
  /// **'Renews: {date}'**
  String quotaReset(Object date);

  /// key: quota.unknown
  ///
  /// In en, this message translates to:
  /// **'Remaining quota not known yet'**
  String get quotaUnknown;

  /// key: rule.accessory.added
  ///
  /// In en, this message translates to:
  /// **'An accessory that keeps the color harmony was added.'**
  String get ruleAccessoryAdded;

  /// key: rule.already_saved
  ///
  /// In en, this message translates to:
  /// **'Already saved'**
  String get ruleAlreadySaved;

  /// key: rule.anchor
  ///
  /// In en, this message translates to:
  /// **'Includes your fixed item.'**
  String get ruleAnchor;

  /// key: rule.clean
  ///
  /// In en, this message translates to:
  /// **'All items are clean and ready to wear.'**
  String get ruleClean;

  /// key: rule.color.all_neutral
  ///
  /// In en, this message translates to:
  /// **'All-neutral colors always work together.'**
  String get ruleColorAllNeutral;

  /// key: rule.color.analogous
  ///
  /// In en, this message translates to:
  /// **'Neighboring (analogous) colors on the color wheel.'**
  String get ruleColorAnalogous;

  /// key: rule.color.clash
  ///
  /// In en, this message translates to:
  /// **'These two accent colors clash.'**
  String get ruleColorClash;

  /// key: rule.color.complementary
  ///
  /// In en, this message translates to:
  /// **'Opposite (complementary) colors on the color wheel.'**
  String get ruleColorComplementary;

  /// key: rule.color.monochrome_with_neutrals
  ///
  /// In en, this message translates to:
  /// **'One color family balanced with neutrals.'**
  String get ruleColorMonochromeWithNeutrals;

  /// key: rule.color.too_many
  ///
  /// In en, this message translates to:
  /// **'More than two accent colors.'**
  String get ruleColorTooMany;

  /// key: rule.fresh
  ///
  /// In en, this message translates to:
  /// **'You haven\'t worn these items yet.'**
  String get ruleFresh;

  /// key: rule.missing.anchor_not_clean
  ///
  /// In en, this message translates to:
  /// **'Your fixed item isn\'t ready to wear ({status}).'**
  String ruleMissingAnchorNotClean(Object status);

  /// key: rule.missing.anchor_unavailable
  ///
  /// In en, this message translates to:
  /// **'Your fixed item is no longer in your closet.'**
  String get ruleMissingAnchorUnavailable;

  /// key: rule.missing.base
  ///
  /// In en, this message translates to:
  /// **'A clean top + bottom or a one-piece is needed.'**
  String get ruleMissingBase;

  /// key: rule.missing.color
  ///
  /// In en, this message translates to:
  /// **'Suitable items exist, but their colors don\'t form a harmonious outfit.'**
  String get ruleMissingColor;

  /// key: rule.missing.dirty
  ///
  /// In en, this message translates to:
  /// **'All items are dirty, in the wash or in repair: {slot}.'**
  String ruleMissingDirty(Object slot);

  /// key: rule.missing.none
  ///
  /// In en, this message translates to:
  /// **'No items in your closet: {slot}.'**
  String ruleMissingNone(Object slot);

  /// key: rule.missing.occasion
  ///
  /// In en, this message translates to:
  /// **'No items for the selected occasion: {slot}.'**
  String ruleMissingOccasion(Object slot);

  /// key: rule.missing.repeat
  ///
  /// In en, this message translates to:
  /// **'Every possible outfit was worn in the last 7 days.'**
  String get ruleMissingRepeat;

  /// key: rule.missing.season
  ///
  /// In en, this message translates to:
  /// **'No items suitable for {season}: {slot}.'**
  String ruleMissingSeason(Object season, Object slot);

  /// key: rule.occasion
  ///
  /// In en, this message translates to:
  /// **'Fits the selected occasion: {occasion}.'**
  String ruleOccasion(Object occasion);

  /// key: rule.outer.cold_season
  ///
  /// In en, this message translates to:
  /// **'Outerwear added for {season}.'**
  String ruleOuterColdSeason(Object season);

  /// key: rule.season
  ///
  /// In en, this message translates to:
  /// **'Items suitable for {season}.'**
  String ruleSeason(Object season);

  /// key: season.autumn
  ///
  /// In en, this message translates to:
  /// **'Autumn'**
  String get seasonAutumn;

  /// key: season.spring
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get seasonSpring;

  /// key: season.summer
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get seasonSummer;

  /// key: season.winter
  ///
  /// In en, this message translates to:
  /// **'Winter'**
  String get seasonWinter;

  /// key: settings.currency
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settingsCurrency;

  /// key: settings.currency.default
  ///
  /// In en, this message translates to:
  /// **'Default currency'**
  String get settingsCurrencyDefault;

  /// key: settings.density
  ///
  /// In en, this message translates to:
  /// **'Density'**
  String get settingsDensity;

  /// key: settings.density.detailed
  ///
  /// In en, this message translates to:
  /// **'Detailed'**
  String get settingsDensityDetailed;

  /// key: settings.density.detailed.desc
  ///
  /// In en, this message translates to:
  /// **'Rich visuals, descriptive cards and subcategories.'**
  String get settingsDensityDetailedDesc;

  /// key: settings.density.simple
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get settingsDensitySimple;

  /// key: settings.density.simple.desc
  ///
  /// In en, this message translates to:
  /// **'Quick actions and short summaries.'**
  String get settingsDensitySimpleDesc;

  /// key: settings.language
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// key: settings.language.system
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get settingsLanguageSystem;

  /// key: settings.look
  ///
  /// In en, this message translates to:
  /// **'Look profile'**
  String get settingsLook;

  /// key: settings.look.feminine
  ///
  /// In en, this message translates to:
  /// **'Graceful (powder & champagne)'**
  String get settingsLookFeminine;

  /// key: settings.look.masculine
  ///
  /// In en, this message translates to:
  /// **'Clean (navy & anthracite)'**
  String get settingsLookMasculine;

  /// key: settings.look.neutral
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get settingsLookNeutral;

  /// key: settings.look.note
  ///
  /// In en, this message translates to:
  /// **'The look only changes colors and layout density. All categories and features are the same in every look.'**
  String get settingsLookNote;

  /// key: settings.preview
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get settingsPreview;

  /// key: settings.reduced_motion
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get settingsReducedMotion;

  /// key: settings.reduced_motion.desc
  ///
  /// In en, this message translates to:
  /// **'Turns off transition animations.'**
  String get settingsReducedMotionDesc;

  /// key: settings.reminder.denied
  ///
  /// In en, this message translates to:
  /// **'Notification permission was not granted; reminders stay off. You can allow it in system settings.'**
  String get settingsReminderDenied;

  /// key: settings.reminder.desc
  ///
  /// In en, this message translates to:
  /// **'Local notification on planned days. Notification permission is requested when you turn it on.'**
  String get settingsReminderDesc;

  /// key: settings.reminder.enable
  ///
  /// In en, this message translates to:
  /// **'Plan reminders'**
  String get settingsReminderEnable;

  /// key: settings.reminder.time
  ///
  /// In en, this message translates to:
  /// **'Default time'**
  String get settingsReminderTime;

  /// key: settings.reminders
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsReminders;

  /// key: settings.theme
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// key: settings.theme.dark
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// key: settings.theme.light
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// key: settings.theme.system
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// key: shop.actions
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get shopActions;

  /// key: shop.bought
  ///
  /// In en, this message translates to:
  /// **'Bought ({count})'**
  String shopBought(Object count);

  /// key: shop.budget
  ///
  /// In en, this message translates to:
  /// **'Shopping budget'**
  String get shopBudget;

  /// key: shop.budget.empty
  ///
  /// In en, this message translates to:
  /// **'Nothing left to buy on the list.'**
  String get shopBudgetEmpty;

  /// key: shop.budget.no_prices
  ///
  /// In en, this message translates to:
  /// **'No prices entered for open items; the total can\'t be calculated.'**
  String get shopBudgetNoPrices;

  /// key: shop.budget.unknown
  ///
  /// In en, this message translates to:
  /// **'{count} items without a price are not included.'**
  String shopBudgetUnknown(Object count);

  /// key: shop.category
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get shopCategory;

  /// key: shop.currency
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get shopCurrency;

  /// key: shop.empty.body
  ///
  /// In en, this message translates to:
  /// **'Add needs and wishes to shop more mindfully.'**
  String get shopEmptyBody;

  /// key: shop.empty.title
  ///
  /// In en, this message translates to:
  /// **'Your list is empty'**
  String get shopEmptyTitle;

  /// key: shop.est_price
  ///
  /// In en, this message translates to:
  /// **'Estimated price'**
  String get shopEstPrice;

  /// key: shop.kind.need
  ///
  /// In en, this message translates to:
  /// **'Need'**
  String get shopKindNeed;

  /// key: shop.kind.want
  ///
  /// In en, this message translates to:
  /// **'Wish'**
  String get shopKindWant;

  /// key: shop.mark_bought
  ///
  /// In en, this message translates to:
  /// **'Mark as bought'**
  String get shopMarkBought;

  /// key: shop.name
  ///
  /// In en, this message translates to:
  /// **'What to buy?'**
  String get shopName;

  /// key: shop.not_found
  ///
  /// In en, this message translates to:
  /// **'This list item was not found.'**
  String get shopNotFound;

  /// key: shop.note
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get shopNote;

  /// key: shop.price_invalid
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount (e.g. 1299.90).'**
  String get shopPriceInvalid;

  /// key: shop.price_unknown
  ///
  /// In en, this message translates to:
  /// **'Price unknown'**
  String get shopPriceUnknown;

  /// key: shop.priority
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get shopPriority;

  /// key: shop.priority.1
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get shopPriority1;

  /// key: shop.priority.2
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get shopPriority2;

  /// key: shop.priority.3
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get shopPriority3;

  /// key: shop.to_buy
  ///
  /// In en, this message translates to:
  /// **'To buy ({count})'**
  String shopToBuy(Object count);

  /// key: shop.to_closet
  ///
  /// In en, this message translates to:
  /// **'Move to closet'**
  String get shopToCloset;

  /// key: shop.transferred
  ///
  /// In en, this message translates to:
  /// **'Moved to closet'**
  String get shopTransferred;

  /// key: sizes.add_brand
  ///
  /// In en, this message translates to:
  /// **'Add size'**
  String get sizesAddBrand;

  /// key: sizes.brand
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get sizesBrand;

  /// key: sizes.category
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get sizesCategory;

  /// key: sizes.fit
  ///
  /// In en, this message translates to:
  /// **'How did it fit?'**
  String get sizesFit;

  /// key: sizes.fit.good
  ///
  /// In en, this message translates to:
  /// **'Fits well'**
  String get sizesFitGood;

  /// key: sizes.fit.large
  ///
  /// In en, this message translates to:
  /// **'Too large'**
  String get sizesFitLarge;

  /// key: sizes.fit.small
  ///
  /// In en, this message translates to:
  /// **'Too small'**
  String get sizesFitSmall;

  /// key: sizes.history
  ///
  /// In en, this message translates to:
  /// **'Brand / category size history'**
  String get sizesHistory;

  /// key: sizes.history_empty
  ///
  /// In en, this message translates to:
  /// **'No entries yet.'**
  String get sizesHistoryEmpty;

  /// key: sizes.intro
  ///
  /// In en, this message translates to:
  /// **'Keep your own size history and, if you like, your measurements. The data stays on this device.'**
  String get sizesIntro;

  /// key: sizes.invalid
  ///
  /// In en, this message translates to:
  /// **'Enter a valid value.'**
  String get sizesInvalid;

  /// key: sizes.m.chest
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get sizesMChest;

  /// key: sizes.m.foot
  ///
  /// In en, this message translates to:
  /// **'Foot length'**
  String get sizesMFoot;

  /// key: sizes.m.height
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get sizesMHeight;

  /// key: sizes.m.hips
  ///
  /// In en, this message translates to:
  /// **'Hips'**
  String get sizesMHips;

  /// key: sizes.m.inseam
  ///
  /// In en, this message translates to:
  /// **'Inseam'**
  String get sizesMInseam;

  /// key: sizes.m.shoulder
  ///
  /// In en, this message translates to:
  /// **'Shoulder width'**
  String get sizesMShoulder;

  /// key: sizes.m.waist
  ///
  /// In en, this message translates to:
  /// **'Waist'**
  String get sizesMWaist;

  /// key: sizes.measurements
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get sizesMeasurements;

  /// key: sizes.measurements_optional
  ///
  /// In en, this message translates to:
  /// **'Completely optional; you can delete them any time.'**
  String get sizesMeasurementsOptional;

  /// key: sizes.no_guarantee
  ///
  /// In en, this message translates to:
  /// **'This guide only shows your own history; it can’t guarantee the size of an item you buy. Brands fit differently.'**
  String get sizesNoGuarantee;

  /// key: sizes.not_set
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get sizesNotSet;

  /// key: sizes.size
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sizesSize;

  /// key: sizes.size_hint
  ///
  /// In en, this message translates to:
  /// **'e.g. M, 38, 42'**
  String get sizesSizeHint;

  /// key: sizes.system
  ///
  /// In en, this message translates to:
  /// **'Size system'**
  String get sizesSystem;

  /// key: sizes.usual
  ///
  /// In en, this message translates to:
  /// **'Your usual size'**
  String get sizesUsual;

  /// key: sizes.usual_none
  ///
  /// In en, this message translates to:
  /// **'Add sizes with a category marked “fits well” to see a summary here.'**
  String get sizesUsualNone;

  /// key: slot.accessory
  ///
  /// In en, this message translates to:
  /// **'Accessory'**
  String get slotAccessory;

  /// key: slot.bottom
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get slotBottom;

  /// key: slot.onePiece
  ///
  /// In en, this message translates to:
  /// **'One-piece'**
  String get slotOnePiece;

  /// key: slot.outer
  ///
  /// In en, this message translates to:
  /// **'Outer layer'**
  String get slotOuter;

  /// key: slot.shoes
  ///
  /// In en, this message translates to:
  /// **'Shoes'**
  String get slotShoes;

  /// key: slot.top
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get slotTop;

  /// key: state.error.message
  ///
  /// In en, this message translates to:
  /// **'The action could not be completed. Please try again.'**
  String get stateErrorMessage;

  /// key: state.error.title
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get stateErrorTitle;

  /// key: state.not_found.message
  ///
  /// In en, this message translates to:
  /// **'The page you are looking for does not exist.'**
  String get stateNotFoundMessage;

  /// key: state.not_found.title
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get stateNotFoundTitle;

  /// key: state.offline.message
  ///
  /// In en, this message translates to:
  /// **'Your closet and outfits keep working offline. Account actions need a connection.'**
  String get stateOfflineMessage;

  /// key: state.offline.title
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get stateOfflineTitle;

  /// key: state.permission.allow
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get statePermissionAllow;

  /// key: state.permission.title
  ///
  /// In en, this message translates to:
  /// **'Permission needed'**
  String get statePermissionTitle;

  /// key: state.unavailable.message
  ///
  /// In en, this message translates to:
  /// **'This section has a technical issue. Your data is safe; please try again later.'**
  String get stateUnavailableMessage;

  /// key: state.unavailable.title
  ///
  /// In en, this message translates to:
  /// **'Temporarily unavailable'**
  String get stateUnavailableTitle;

  /// key: stats2.by_category
  ///
  /// In en, this message translates to:
  /// **'Wears by type'**
  String get stats2ByCategory;

  /// key: stats2.by_color
  ///
  /// In en, this message translates to:
  /// **'Wears by colour family'**
  String get stats2ByColor;

  /// key: stats2.cost_per_wear
  ///
  /// In en, this message translates to:
  /// **'Cost per wear'**
  String get stats2CostPerWear;

  /// key: stats2.cpw_avg
  ///
  /// In en, this message translates to:
  /// **'Average: {value}'**
  String stats2CpwAvg(Object value);

  /// key: stats2.cpw_none
  ///
  /// In en, this message translates to:
  /// **'To calculate this you need items with a price that have been worn at least once.'**
  String get stats2CpwNone;

  /// key: stats2.cpw_note
  ///
  /// In en, this message translates to:
  /// **'Prices are known for {priced} of {total} items; only those are counted.'**
  String stats2CpwNote(Object priced, Object total);

  /// key: stats2.data_note
  ///
  /// In en, this message translates to:
  /// **'All figures are calculated only from your real records on this device; no estimates or sample data are used.'**
  String get stats2DataNote;

  /// key: stats2.monthly
  ///
  /// In en, this message translates to:
  /// **'Monthly wears (last 12 months)'**
  String get stats2Monthly;

  /// key: stats2.most_used
  ///
  /// In en, this message translates to:
  /// **'Most used'**
  String get stats2MostUsed;

  /// key: stats2.no_wears
  ///
  /// In en, this message translates to:
  /// **'No wear records yet. They appear here once you confirm an outfit as worn in the calendar.'**
  String get stats2NoWears;

  /// key: stats2.yearly
  ///
  /// In en, this message translates to:
  /// **'Yearly wears'**
  String get stats2Yearly;

  /// key: stats.avg_cpw
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get statsAvgCpw;

  /// key: stats.by_category
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get statsByCategory;

  /// key: stats.by_status
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statsByStatus;

  /// key: stats.cost
  ///
  /// In en, this message translates to:
  /// **'Known purchase cost'**
  String get statsCost;

  /// key: stats.cost_per_wear
  ///
  /// In en, this message translates to:
  /// **'Cost per wear'**
  String get statsCostPerWear;

  /// key: stats.cpw_note
  ///
  /// In en, this message translates to:
  /// **'Only items with a known price that were worn at least once are included.'**
  String get statsCpwNote;

  /// key: stats.empty.body
  ///
  /// In en, this message translates to:
  /// **'As you add items and confirm what you wear, real statistics appear here.'**
  String get statsEmptyBody;

  /// key: stats.empty.title
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get statsEmptyTitle;

  /// key: stats.known_cost
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get statsKnownCost;

  /// key: stats.least_worn
  ///
  /// In en, this message translates to:
  /// **'Least worn'**
  String get statsLeastWorn;

  /// key: stats.most_worn
  ///
  /// In en, this message translates to:
  /// **'Most worn'**
  String get statsMostWorn;

  /// key: stats.never_worn
  ///
  /// In en, this message translates to:
  /// **'Never worn'**
  String get statsNeverWorn;

  /// key: stats.priced_items
  ///
  /// In en, this message translates to:
  /// **'Price known for {count} of {total} items.'**
  String statsPricedItems(Object count, Object total);

  /// key: stats.style
  ///
  /// In en, this message translates to:
  /// **'My style profile'**
  String get statsStyle;

  /// key: stats.style.empty
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added style preferences yet.'**
  String get statsStyleEmpty;

  /// key: stats.total
  ///
  /// In en, this message translates to:
  /// **'Total items'**
  String get statsTotal;

  /// key: stats.total_wears
  ///
  /// In en, this message translates to:
  /// **'Recorded wears'**
  String get statsTotalWears;

  /// key: stats.usage
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get statsUsage;

  /// key: stats.wears
  ///
  /// In en, this message translates to:
  /// **'{count} times'**
  String statsWears(Object count);

  /// key: status.clean
  ///
  /// In en, this message translates to:
  /// **'Clean'**
  String get statusClean;

  /// key: status.dirty
  ///
  /// In en, this message translates to:
  /// **'Dirty'**
  String get statusDirty;

  /// key: status.laundry
  ///
  /// In en, this message translates to:
  /// **'In the wash'**
  String get statusLaundry;

  /// key: status.repair
  ///
  /// In en, this message translates to:
  /// **'In repair'**
  String get statusRepair;

  /// key: style2.avoided_colors
  ///
  /// In en, this message translates to:
  /// **'Colours you avoid'**
  String get style2AvoidedColors;

  /// key: style2.avoided_colors.hint
  ///
  /// In en, this message translates to:
  /// **'Items in these colours aren\'t suggested with strict rules and lose points with flexible rules.'**
  String get style2AvoidedColorsHint;

  /// key: style2.avoided_materials
  ///
  /// In en, this message translates to:
  /// **'Materials you avoid'**
  String get style2AvoidedMaterials;

  /// key: style2.city
  ///
  /// In en, this message translates to:
  /// **'Your city'**
  String get style2City;

  /// key: style2.city.hint
  ///
  /// In en, this message translates to:
  /// **'Used as the default city for manual weather; no location permission is requested.'**
  String get style2CityHint;

  /// key: style2.edit_basic
  ///
  /// In en, this message translates to:
  /// **'Edit styles and favourite colours'**
  String get style2EditBasic;

  /// key: style2.fav_materials
  ///
  /// In en, this message translates to:
  /// **'Materials you like'**
  String get style2FavMaterials;

  /// key: style2.intro
  ///
  /// In en, this message translates to:
  /// **'Decide how suggestions are made. Your settings stay on this device and can be reset at any time.'**
  String get style2Intro;

  /// key: style2.learning
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get style2Learning;

  /// key: style2.learning.count
  ///
  /// In en, this message translates to:
  /// **'Saved feedback: {n}'**
  String style2LearningCount(Object n);

  /// key: style2.learning.desc
  ///
  /// In en, this message translates to:
  /// **'Only likes and dislikes you give explicitly are used; when off, no feedback is saved.'**
  String get style2LearningDesc;

  /// key: style2.learning.toggle
  ///
  /// In en, this message translates to:
  /// **'Learn from my feedback'**
  String get style2LearningToggle;

  /// key: style2.length_unit
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get style2LengthUnit;

  /// key: style2.material.cashmere
  ///
  /// In en, this message translates to:
  /// **'Cashmere'**
  String get style2MaterialCashmere;

  /// key: style2.material.cotton
  ///
  /// In en, this message translates to:
  /// **'Cotton'**
  String get style2MaterialCotton;

  /// key: style2.material.denim
  ///
  /// In en, this message translates to:
  /// **'Denim'**
  String get style2MaterialDenim;

  /// key: style2.material.fleece
  ///
  /// In en, this message translates to:
  /// **'Fleece'**
  String get style2MaterialFleece;

  /// key: style2.material.knit
  ///
  /// In en, this message translates to:
  /// **'Knit'**
  String get style2MaterialKnit;

  /// key: style2.material.leather
  ///
  /// In en, this message translates to:
  /// **'Leather'**
  String get style2MaterialLeather;

  /// key: style2.material.linen
  ///
  /// In en, this message translates to:
  /// **'Linen'**
  String get style2MaterialLinen;

  /// key: style2.material.nylon
  ///
  /// In en, this message translates to:
  /// **'Nylon'**
  String get style2MaterialNylon;

  /// key: style2.material.polyester
  ///
  /// In en, this message translates to:
  /// **'Polyester'**
  String get style2MaterialPolyester;

  /// key: style2.material.silk
  ///
  /// In en, this message translates to:
  /// **'Silk'**
  String get style2MaterialSilk;

  /// key: style2.material.suede
  ///
  /// In en, this message translates to:
  /// **'Suede'**
  String get style2MaterialSuede;

  /// key: style2.material.synthetic_leather
  ///
  /// In en, this message translates to:
  /// **'Faux leather'**
  String get style2MaterialSyntheticLeather;

  /// key: style2.material.viscose
  ///
  /// In en, this message translates to:
  /// **'Viscose'**
  String get style2MaterialViscose;

  /// key: style2.material.wool
  ///
  /// In en, this message translates to:
  /// **'Wool'**
  String get style2MaterialWool;

  /// key: style2.materials.note
  ///
  /// In en, this message translates to:
  /// **'Material is used only if it was entered for the item.'**
  String get style2MaterialsNote;

  /// key: style2.reset
  ///
  /// In en, this message translates to:
  /// **'Reset what was learned'**
  String get style2Reset;

  /// key: style2.reset.confirm
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get style2ResetConfirm;

  /// key: style2.reset.done
  ///
  /// In en, this message translates to:
  /// **'Learning reset'**
  String get style2ResetDone;

  /// key: style2.reset.message
  ///
  /// In en, this message translates to:
  /// **'All your likes and dislikes are deleted. Your preferences and outfits are kept.'**
  String get style2ResetMessage;

  /// key: style2.size_system
  ///
  /// In en, this message translates to:
  /// **'Size system'**
  String get style2SizeSystem;

  /// key: style2.strictness
  ///
  /// In en, this message translates to:
  /// **'Rule flexibility'**
  String get style2Strictness;

  /// key: style2.strictness.relaxed
  ///
  /// In en, this message translates to:
  /// **'Flexible'**
  String get style2StrictnessRelaxed;

  /// key: style2.strictness.relaxed.desc
  ///
  /// In en, this message translates to:
  /// **'These rules only lower the score; you\'ll see more, bolder outfits.'**
  String get style2StrictnessRelaxedDesc;

  /// key: style2.strictness.strict
  ///
  /// In en, this message translates to:
  /// **'Strict'**
  String get style2StrictnessStrict;

  /// key: style2.strictness.strict.desc
  ///
  /// In en, this message translates to:
  /// **'Colour harmony, occasion and things you avoid are firm rules.'**
  String get style2StrictnessStrictDesc;

  /// key: style2.temp_unit
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get style2TempUnit;

  /// key: style2.unit.c
  ///
  /// In en, this message translates to:
  /// **'°C'**
  String get style2UnitC;

  /// key: style2.unit.cm
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get style2UnitCm;

  /// key: style2.unit.f
  ///
  /// In en, this message translates to:
  /// **'°F'**
  String get style2UnitF;

  /// key: style2.unit.in
  ///
  /// In en, this message translates to:
  /// **'in'**
  String get style2UnitIn;

  /// key: style2.unit.kg
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get style2UnitKg;

  /// key: style2.unit.lb
  ///
  /// In en, this message translates to:
  /// **'lb'**
  String get style2UnitLb;

  /// key: style2.units
  ///
  /// In en, this message translates to:
  /// **'Size system and units'**
  String get style2Units;

  /// key: style2.weight_unit
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get style2WeightUnit;

  /// key: suggest2.disclaimer
  ///
  /// In en, this message translates to:
  /// **'The score shows how well the outfit fits the rules; it never rates you or your looks. The final decision is always yours.'**
  String get suggest2Disclaimer;

  /// key: suggest2.dislike
  ///
  /// In en, this message translates to:
  /// **'Not for me'**
  String get suggest2Dislike;

  /// key: suggest2.feedback.disliked
  ///
  /// In en, this message translates to:
  /// **'Thanks; this outfit won\'t be suggested again.'**
  String get suggest2FeedbackDisliked;

  /// key: suggest2.feedback.learning_off
  ///
  /// In en, this message translates to:
  /// **'Learning is off; feedback wasn\'t saved. You can turn it on in your style profile.'**
  String get suggest2FeedbackLearningOff;

  /// key: suggest2.feedback.liked
  ///
  /// In en, this message translates to:
  /// **'Thanks; similar suggestions will rank higher.'**
  String get suggest2FeedbackLiked;

  /// key: suggest2.intro
  ///
  /// In en, this message translates to:
  /// **'Suggestions are made on this device from the clean items in your wardrobe and scored with clear rules for weather, occasion, mood and your preferences. You can lock items and swap a single piece.'**
  String get suggest2Intro;

  /// key: suggest2.like
  ///
  /// In en, this message translates to:
  /// **'I like it'**
  String get suggest2Like;

  /// key: suggest2.lock
  ///
  /// In en, this message translates to:
  /// **'Lock this item'**
  String get suggest2Lock;

  /// key: suggest2.lock_pick
  ///
  /// In en, this message translates to:
  /// **'Pick an item you want to wear'**
  String get suggest2LockPick;

  /// key: suggest2.locked
  ///
  /// In en, this message translates to:
  /// **'Locked items'**
  String get suggest2Locked;

  /// key: suggest2.missing.filtered
  ///
  /// In en, this message translates to:
  /// **'No item is left after your preferences and rules: {slot}. You can relax the rules in your style profile.'**
  String suggest2MissingFiltered(Object slot);

  /// key: suggest2.missing.lock_body_conflict
  ///
  /// In en, this message translates to:
  /// **'A one-piece can\'t be locked together with a top or bottom.'**
  String get suggest2MissingLockBodyConflict;

  /// key: suggest2.missing.lock_conflict
  ///
  /// In en, this message translates to:
  /// **'Two items can\'t be locked in the same slot: {slot}.'**
  String suggest2MissingLockConflict(Object slot);

  /// key: suggest2.missing.no_more
  ///
  /// In en, this message translates to:
  /// **'There are no more valid outfits to show.'**
  String get suggest2MissingNoMore;

  /// key: suggest2.more
  ///
  /// In en, this message translates to:
  /// **'Show other suggestions'**
  String get suggest2More;

  /// key: suggest2.one_five.count
  ///
  /// In en, this message translates to:
  /// **'{n} different outfits'**
  String suggest2OneFiveCount(Object n);

  /// key: suggest2.one_five.fewer
  ///
  /// In en, this message translates to:
  /// **'This is how many valid outfits your clean, matching items allow.'**
  String get suggest2OneFiveFewer;

  /// key: suggest2.one_five.intro
  ///
  /// In en, this message translates to:
  /// **'Pick one item and up to five different outfits are built around it. If there aren\'t enough valid outfits, fewer are shown.'**
  String get suggest2OneFiveIntro;

  /// key: suggest2.one_five.pick
  ///
  /// In en, this message translates to:
  /// **'Pick an item'**
  String get suggest2OneFivePick;

  /// key: suggest2.reason.color
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get suggest2ReasonColor;

  /// key: suggest2.reason.comfort
  ///
  /// In en, this message translates to:
  /// **'Not comfortable'**
  String get suggest2ReasonComfort;

  /// key: suggest2.reason.occasion
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t fit the occasion'**
  String get suggest2ReasonOccasion;

  /// key: suggest2.reason.other
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get suggest2ReasonOther;

  /// key: suggest2.reason.style
  ///
  /// In en, this message translates to:
  /// **'Not my style'**
  String get suggest2ReasonStyle;

  /// key: suggest2.reason.title
  ///
  /// In en, this message translates to:
  /// **'Why not?'**
  String get suggest2ReasonTitle;

  /// key: suggest2.reason.weather
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t suit the weather'**
  String get suggest2ReasonWeather;

  /// key: suggest2.refresh.intro
  ///
  /// In en, this message translates to:
  /// **'Keep the base of a past outfit and see alternatives for shoes, outerwear and accessories.'**
  String get suggest2RefreshIntro;

  /// key: suggest2.refresh.none
  ///
  /// In en, this message translates to:
  /// **'No matching clean alternative for this slot.'**
  String get suggest2RefreshNone;

  /// key: suggest2.refresh.save_variant
  ///
  /// In en, this message translates to:
  /// **'Save variant'**
  String get suggest2RefreshSaveVariant;

  /// key: suggest2.replace.intro
  ///
  /// In en, this message translates to:
  /// **'Swap a single piece in a saved outfit; the other items stay and alternatives are re-scored.'**
  String get suggest2ReplaceIntro;

  /// key: suggest2.replace_none
  ///
  /// In en, this message translates to:
  /// **'No other clean option goes with the remaining items.'**
  String get suggest2ReplaceNone;

  /// key: suggest2.replace_piece
  ///
  /// In en, this message translates to:
  /// **'Swap this item'**
  String get suggest2ReplacePiece;

  /// key: suggest2.replace.removed
  ///
  /// In en, this message translates to:
  /// **'This outfit has an item that\'s no longer in your wardrobe; edit the outfit first.'**
  String get suggest2ReplaceRemoved;

  /// key: suggest2.replace.result
  ///
  /// In en, this message translates to:
  /// **'New outfit'**
  String get suggest2ReplaceResult;

  /// key: suggest2.replace.save_new
  ///
  /// In en, this message translates to:
  /// **'Save as a new outfit'**
  String get suggest2ReplaceSaveNew;

  /// key: suggest2.replace_title
  ///
  /// In en, this message translates to:
  /// **'Alternatives: {slot}'**
  String suggest2ReplaceTitle(Object slot);

  /// key: suggest2.replace.update
  ///
  /// In en, this message translates to:
  /// **'Update this outfit'**
  String get suggest2ReplaceUpdate;

  /// key: suggest2.replace.update_msg
  ///
  /// In en, this message translates to:
  /// **'The outfit\'s items will change. Past calendar plans keep their saved view.'**
  String get suggest2ReplaceUpdateMsg;

  /// key: suggest2.replace.which
  ///
  /// In en, this message translates to:
  /// **'Which item do you want to swap?'**
  String get suggest2ReplaceWhich;

  /// key: suggest2.restart
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get suggest2Restart;

  /// key: suggest2.score.avoided_color
  ///
  /// In en, this message translates to:
  /// **'Contains a colour you avoid (flexible rule).'**
  String get suggest2ScoreAvoidedColor;

  /// key: suggest2.score.avoided_color_locked
  ///
  /// In en, this message translates to:
  /// **'The item you locked is in a colour you avoid.'**
  String get suggest2ScoreAvoidedColorLocked;

  /// key: suggest2.score.avoided_material
  ///
  /// In en, this message translates to:
  /// **'Contains a material you avoid (flexible rule).'**
  String get suggest2ScoreAvoidedMaterial;

  /// key: suggest2.score.dress_code
  ///
  /// In en, this message translates to:
  /// **'{event} · dress code: {code}.'**
  String suggest2ScoreDressCode(Object code, Object event);

  /// key: suggest2.score.fav_color
  ///
  /// In en, this message translates to:
  /// **'Includes your favourite colours.'**
  String get suggest2ScoreFavColor;

  /// key: suggest2.score.fav_material
  ///
  /// In en, this message translates to:
  /// **'Materials you like.'**
  String get suggest2ScoreFavMaterial;

  /// key: suggest2.score.favorites
  ///
  /// In en, this message translates to:
  /// **'Includes your favourite items.'**
  String get suggest2ScoreFavorites;

  /// key: suggest2.score_label
  ///
  /// In en, this message translates to:
  /// **'Score {score}'**
  String suggest2ScoreLabel(Object score);

  /// key: suggest2.score.learned
  ///
  /// In en, this message translates to:
  /// **'Adjusted based on your earlier likes and dislikes.'**
  String get suggest2ScoreLearned;

  /// key: suggest2.score.liked_before
  ///
  /// In en, this message translates to:
  /// **'You liked this outfit before.'**
  String get suggest2ScoreLikedBefore;

  /// key: suggest2.score.mood
  ///
  /// In en, this message translates to:
  /// **'Matches the mood you chose: {mood}.'**
  String suggest2ScoreMood(Object mood);

  /// key: suggest2.score_note
  ///
  /// In en, this message translates to:
  /// **'The score is only the sum of the parts above; nothing is random.'**
  String get suggest2ScoreNote;

  /// key: suggest2.score.occasion_mismatch
  ///
  /// In en, this message translates to:
  /// **'Some items aren\'t marked for {occasion}.'**
  String suggest2ScoreOccasionMismatch(Object occasion);

  /// key: suggest2.score.recent_repeat
  ///
  /// In en, this message translates to:
  /// **'This set was suggested or saved recently.'**
  String get suggest2ScoreRecentRepeat;

  /// key: suggest2.score.rotation
  ///
  /// In en, this message translates to:
  /// **'Items were worn {n} times in total; less-worn items come first.'**
  String suggest2ScoreRotation(Object n);

  /// key: suggest2.score.style
  ///
  /// In en, this message translates to:
  /// **'Matches the styles in your profile.'**
  String get suggest2ScoreStyle;

  /// key: suggest2.score.weather_heavy
  ///
  /// In en, this message translates to:
  /// **'Has heavy items for hot weather.'**
  String get suggest2ScoreWeatherHeavy;

  /// key: suggest2.score.weather_light
  ///
  /// In en, this message translates to:
  /// **'Light items for hot weather.'**
  String get suggest2ScoreWeatherLight;

  /// key: suggest2.score.weather_no_outer
  ///
  /// In en, this message translates to:
  /// **'No outerwear in cool or cold weather.'**
  String get suggest2ScoreWeatherNoOuter;

  /// key: suggest2.score.weather_outer
  ///
  /// In en, this message translates to:
  /// **'Has outerwear for cool or cold weather.'**
  String get suggest2ScoreWeatherOuter;

  /// key: suggest2.score.weather_warm
  ///
  /// In en, this message translates to:
  /// **'Warm items for cold weather.'**
  String get suggest2ScoreWeatherWarm;

  /// key: suggest2.score.weather_wet_bad
  ///
  /// In en, this message translates to:
  /// **'Shoes not suited to wet weather.'**
  String get suggest2ScoreWeatherWetBad;

  /// key: suggest2.score.weather_wet_good
  ///
  /// In en, this message translates to:
  /// **'Items suited to wet weather.'**
  String get suggest2ScoreWeatherWetGood;

  /// key: suggest2.score.weather_windy
  ///
  /// In en, this message translates to:
  /// **'Items that may blow around in the wind.'**
  String get suggest2ScoreWeatherWindy;

  /// key: suggest2.unlock
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get suggest2Unlock;

  /// key: suggest2.valid_count
  ///
  /// In en, this message translates to:
  /// **'{n} valid outfits'**
  String suggest2ValidCount(Object n);

  /// key: suggest2.warn.no_outer
  ///
  /// In en, this message translates to:
  /// **'It\'s cold, but there\'s no suitable clean outerwear.'**
  String get suggest2WarnNoOuter;

  /// key: suggest2.why_score
  ///
  /// In en, this message translates to:
  /// **'Why this score?'**
  String get suggest2WhyScore;

  /// key: suggest.advanced_modes
  ///
  /// In en, this message translates to:
  /// **'Advanced modes'**
  String get suggestAdvancedModes;

  /// key: suggest.anchor_clear
  ///
  /// In en, this message translates to:
  /// **'Remove fixed item'**
  String get suggestAnchorClear;

  /// key: suggest.anchor_pick
  ///
  /// In en, this message translates to:
  /// **'Choose a fixed item'**
  String get suggestAnchorPick;

  /// key: suggest.anchor_with
  ///
  /// In en, this message translates to:
  /// **'Fixed: {name}'**
  String suggestAnchorWith(Object name);

  /// key: suggest.candidate
  ///
  /// In en, this message translates to:
  /// **'Suggestion {n}'**
  String suggestCandidate(Object n);

  /// key: suggest.default_name
  ///
  /// In en, this message translates to:
  /// **'Suggestion · {date}'**
  String suggestDefaultName(Object date);

  /// key: suggest.disclaimer
  ///
  /// In en, this message translates to:
  /// **'Suggestions are not definitive style advice; the final choice is always yours.'**
  String get suggestDisclaimer;

  /// key: suggest.empty.message
  ///
  /// In en, this message translates to:
  /// **'Add at least a top, a bottom (or a one-piece) and shoes.'**
  String get suggestEmptyMessage;

  /// key: suggest.empty.title
  ///
  /// In en, this message translates to:
  /// **'Your closet is empty'**
  String get suggestEmptyTitle;

  /// key: suggest.insufficient.title
  ///
  /// In en, this message translates to:
  /// **'A valid outfit can\'t be built right now'**
  String get suggestInsufficientTitle;

  /// key: suggest.intro
  ///
  /// In en, this message translates to:
  /// **'Suggestions are built only on this device, from clean items in your closet, using transparent rules. Saving requires your approval.'**
  String get suggestIntro;

  /// key: suggest.occasion
  ///
  /// In en, this message translates to:
  /// **'Occasion'**
  String get suggestOccasion;

  /// key: suggest.occasion_any
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get suggestOccasionAny;

  /// key: suggest.plan
  ///
  /// In en, this message translates to:
  /// **'Plan for this date'**
  String get suggestPlan;

  /// key: suggest.results
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get suggestResults;

  /// key: suggest.save
  ///
  /// In en, this message translates to:
  /// **'Save as outfit'**
  String get suggestSave;

  /// key: suggest.season
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get suggestSeason;

  /// key: suggest.view
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get suggestView;

  /// key: suggest.why
  ///
  /// In en, this message translates to:
  /// **'Why this outfit?'**
  String get suggestWhy;

  /// key: support.faq
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get supportFaq;

  /// key: support.faq.a1
  ///
  /// In en, this message translates to:
  /// **'In this version your closet and photos are stored only on your device. With an account, only your identity data is kept on the server.'**
  String get supportFaqA1;

  /// key: support.faq.a2
  ///
  /// In en, this message translates to:
  /// **'Cloud sync comes in a future update. For now you can export your data from the Privacy screen.'**
  String get supportFaqA2;

  /// key: support.faq.a3
  ///
  /// In en, this message translates to:
  /// **'On the device, using explainable rules for season, color harmony, category and whether the item is clean. No random scores.'**
  String get supportFaqA3;

  /// key: support.faq.a4
  ///
  /// In en, this message translates to:
  /// **'No. The app is free and has no ads.'**
  String get supportFaqA4;

  /// key: support.faq.q1
  ///
  /// In en, this message translates to:
  /// **'Where is my data stored?'**
  String get supportFaqQ1;

  /// key: support.faq.q2
  ///
  /// In en, this message translates to:
  /// **'Will my closet move if I change phones?'**
  String get supportFaqQ2;

  /// key: support.faq.q3
  ///
  /// In en, this message translates to:
  /// **'How are outfit suggestions made?'**
  String get supportFaqQ3;

  /// key: support.faq.q4
  ///
  /// In en, this message translates to:
  /// **'Is the app paid?'**
  String get supportFaqQ4;

  /// key: support.intro
  ///
  /// In en, this message translates to:
  /// **'Email us with questions, suggestions or to report a problem.'**
  String get supportIntro;

  /// key: support.no_mail_app
  ///
  /// In en, this message translates to:
  /// **'Could not open an email app.'**
  String get supportNoMailApp;

  /// key: support.not_configured
  ///
  /// In en, this message translates to:
  /// **'No support email address has been set for this build yet. You can use the developer contact on the app\'s store page.'**
  String get supportNotConfigured;

  /// key: support.version
  ///
  /// In en, this message translates to:
  /// **'Version: {v}'**
  String supportVersion(Object v);

  /// key: sw.affiliate.disclosure
  ///
  /// In en, this message translates to:
  /// **'This post contains product links; the creator may earn a commission.'**
  String get swAffiliateDisclosure;

  /// key: sw.brand.placeholder_body
  ///
  /// In en, this message translates to:
  /// **'Verified brand profiles will appear here.'**
  String get swBrandPlaceholderBody;

  /// key: sw.brand.placeholder_title
  ///
  /// In en, this message translates to:
  /// **'Brand space'**
  String get swBrandPlaceholderTitle;

  /// key: sw.brand_unknown
  ///
  /// In en, this message translates to:
  /// **'Brand not specified'**
  String get swBrandUnknown;

  /// key: sw.comment
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get swComment;

  /// key: sw.field.brand
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get swFieldBrand;

  /// key: sw.field.photo
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get swFieldPhoto;

  /// key: sw.field.price
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get swFieldPrice;

  /// key: sw.field.size
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get swFieldSize;

  /// key: sw.follow
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get swFollow;

  /// key: sw.items
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get swItems;

  /// key: sw.like
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get swLike;

  /// key: sw.price_unknown
  ///
  /// In en, this message translates to:
  /// **'Price not shared'**
  String get swPriceUnknown;

  /// key: sw.publish.button
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get swPublishButton;

  /// key: sw.publish.copy_notice
  ///
  /// In en, this message translates to:
  /// **'Public posts can be copied by others. Your closet, sizes and family records stay private by default; only a copy of the fields you choose is shared.'**
  String get swPublishCopyNotice;

  /// key: sw.publish.fields
  ///
  /// In en, this message translates to:
  /// **'Details to share'**
  String get swPublishFields;

  /// key: sw.publish.title
  ///
  /// In en, this message translates to:
  /// **'Share your outfit'**
  String get swPublishTitle;

  /// key: sw.recreate_cta
  ///
  /// In en, this message translates to:
  /// **'Create with my closet'**
  String get swRecreateCta;

  /// key: sw.report
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get swReport;

  /// key: sw.save
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get swSave;

  /// key: sw.share
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get swShare;

  /// key: sw.size_unknown
  ///
  /// In en, this message translates to:
  /// **'Size not specified'**
  String get swSizeUnknown;

  /// key: sw.tab.explore
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get swTabExplore;

  /// key: sw.total_price
  ///
  /// In en, this message translates to:
  /// **'Total price'**
  String get swTotalPrice;

  /// key: sync.bytes
  ///
  /// In en, this message translates to:
  /// **'Data sent from this device: {size}'**
  String syncBytes(Object size);

  /// key: sync.conflict.apply
  ///
  /// In en, this message translates to:
  /// **'Apply choices'**
  String get syncConflictApply;

  /// key: sync.conflict.cloud
  ///
  /// In en, this message translates to:
  /// **'Cloud: {v}'**
  String syncConflictCloud(Object v);

  /// key: sync.conflict.deleted
  ///
  /// In en, this message translates to:
  /// **'Deletion (deleted on one device, changed on another)'**
  String get syncConflictDeleted;

  /// key: sync.conflict.device
  ///
  /// In en, this message translates to:
  /// **'This device: {v}'**
  String syncConflictDevice(Object v);

  /// key: sync.conflict.item
  ///
  /// In en, this message translates to:
  /// **'Conflict: {name}'**
  String syncConflictItem(Object name);

  /// key: sync.conflicts.title
  ///
  /// In en, this message translates to:
  /// **'Conflicts waiting for your decision'**
  String get syncConflictsTitle;

  /// key: sync.consent.body
  ///
  /// In en, this message translates to:
  /// **'If you turn this on, your clothing, outfit, calendar, list and preference data is backed up to your account and synced with your other devices. This data is not sent to AI or analytics. You can turn it off any time.'**
  String get syncConsentBody;

  /// key: sync.consent.title
  ///
  /// In en, this message translates to:
  /// **'Cloud backup'**
  String get syncConsentTitle;

  /// key: sync.consent.toggle
  ///
  /// In en, this message translates to:
  /// **'Back up and sync to my account'**
  String get syncConsentToggle;

  /// key: sync.error.wifi_required
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi only is on and there’s no Wi-Fi connection right now.'**
  String get syncErrorWifiRequired;

  /// key: sync.gate.no_consent
  ///
  /// In en, this message translates to:
  /// **'Turn on cloud backup consent first to sync.'**
  String get syncGateNoConsent;

  /// key: sync.last
  ///
  /// In en, this message translates to:
  /// **'Last sync: {time}'**
  String syncLast(Object time);

  /// key: sync.never
  ///
  /// In en, this message translates to:
  /// **'Not synced yet.'**
  String get syncNever;

  /// key: sync.note.fair_use
  ///
  /// In en, this message translates to:
  /// **'Basic backup is free. If the fair-use limit is exceeded, your local data is not deleted; only new uploads stop.'**
  String get syncNoteFairUse;

  /// key: sync.note.off_keeps_local
  ///
  /// In en, this message translates to:
  /// **'If you turn backup off, no new sync starts; the data on this device stays as it is.'**
  String get syncNoteOffKeepsLocal;

  /// key: sync.note.photos
  ///
  /// In en, this message translates to:
  /// **'In this version, clothing photos stay on this device only; item details are backed up to the cloud.'**
  String get syncNotePhotos;

  /// key: sync.now
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// key: sync.queue
  ///
  /// In en, this message translates to:
  /// **'Pending: {pending} · Failed: {failed}'**
  String syncQueue(Object failed, Object pending);

  /// key: sync.report
  ///
  /// In en, this message translates to:
  /// **'Last run: {pushed} sent, {pulled} received, {merged} merged, {conflicts} conflicts'**
  String syncReport(
    Object conflicts,
    Object merged,
    Object pulled,
    Object pushed,
  );

  /// key: sync.wifi_only
  ///
  /// In en, this message translates to:
  /// **'Sync on Wi-Fi only'**
  String get syncWifiOnly;

  /// key: tab.home
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// key: tab.outfits
  ///
  /// In en, this message translates to:
  /// **'Outfits'**
  String get tabOutfits;

  /// key: tab.profile
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// key: tab.style_world
  ///
  /// In en, this message translates to:
  /// **'Style World'**
  String get tabStyleWorld;

  /// key: tab.wardrobe
  ///
  /// In en, this message translates to:
  /// **'My Closet'**
  String get tabWardrobe;

  /// key: travel.add_item
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get travelAddItem;

  /// key: travel.checklist
  ///
  /// In en, this message translates to:
  /// **'Packing list ({packed}/{total})'**
  String travelChecklist(Object packed, Object total);

  /// key: travel.create_plan
  ///
  /// In en, this message translates to:
  /// **'Save and create plan'**
  String get travelCreatePlan;

  /// key: travel.days
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String travelDays(Object count);

  /// key: travel.decrease
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get travelDecrease;

  /// key: travel.destination
  ///
  /// In en, this message translates to:
  /// **'Destination city'**
  String get travelDestination;

  /// key: travel.edit
  ///
  /// In en, this message translates to:
  /// **'Edit trip'**
  String get travelEdit;

  /// key: travel.empty.body
  ///
  /// In en, this message translates to:
  /// **'Add a trip and we will plan day-by-day outfits and a packing list from the clean pieces in your wardrobe.'**
  String get travelEmptyBody;

  /// key: travel.empty.title
  ///
  /// In en, this message translates to:
  /// **'No trips yet'**
  String get travelEmptyTitle;

  /// key: travel.events
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get travelEvents;

  /// key: travel.few_pieces
  ///
  /// In en, this message translates to:
  /// **'Variety with fewer pieces'**
  String get travelFewPieces;

  /// key: travel.few_pieces.help
  ///
  /// In en, this message translates to:
  /// **'When on, the same pieces are reused on different days; when off, as many different pieces as possible are chosen.'**
  String get travelFewPiecesHelp;

  /// key: travel.garment_removed
  ///
  /// In en, this message translates to:
  /// **'Deleted item'**
  String get travelGarmentRemoved;

  /// key: travel.increase
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get travelIncrease;

  /// key: travel.item_name
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get travelItemName;

  /// key: travel.kind
  ///
  /// In en, this message translates to:
  /// **'Trip type'**
  String get travelKind;

  /// key: travel.kind.beach
  ///
  /// In en, this message translates to:
  /// **'Beach'**
  String get travelKindBeach;

  /// key: travel.kind.business
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get travelKindBusiness;

  /// key: travel.kind.camping
  ///
  /// In en, this message translates to:
  /// **'Camping'**
  String get travelKindCamping;

  /// key: travel.kind.city
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get travelKindCity;

  /// key: travel.kind.ski
  ///
  /// In en, this message translates to:
  /// **'Ski'**
  String get travelKindSki;

  /// key: travel.laundry
  ///
  /// In en, this message translates to:
  /// **'Laundry available'**
  String get travelLaundry;

  /// key: travel.laundry.help
  ///
  /// In en, this message translates to:
  /// **'Outfits are repeated at most every {days} days.'**
  String travelLaundryHelp(Object days);

  /// key: travel.limit_invalid
  ///
  /// In en, this message translates to:
  /// **'Enter a valid weight.'**
  String get travelLimitInvalid;

  /// key: travel.luggage_limit
  ///
  /// In en, this message translates to:
  /// **'Luggage limit (kg)'**
  String get travelLuggageLimit;

  /// key: travel.luggage_limit.note
  ///
  /// In en, this message translates to:
  /// **'Enter the limit yourself; airline rules are not included in the app and are never guessed.'**
  String get travelLuggageLimitNote;

  /// key: travel.max_temp
  ///
  /// In en, this message translates to:
  /// **'Highest °C'**
  String get travelMaxTemp;

  /// key: travel.min_temp
  ///
  /// In en, this message translates to:
  /// **'Lowest °C'**
  String get travelMinTemp;

  /// key: travel.missing.added
  ///
  /// In en, this message translates to:
  /// **'{count} items added to the shopping list.'**
  String travelMissingAdded(Object count);

  /// key: travel.missing.title
  ///
  /// In en, this message translates to:
  /// **'Missing items: no suitable clean pieces in your wardrobe'**
  String get travelMissingTitle;

  /// key: travel.missing.to_shopping
  ///
  /// In en, this message translates to:
  /// **'Add to shopping list'**
  String get travelMissingToShopping;

  /// key: travel.name
  ///
  /// In en, this message translates to:
  /// **'Trip name'**
  String get travelName;

  /// key: travel.new
  ///
  /// In en, this message translates to:
  /// **'New trip'**
  String get travelNew;

  /// key: travel.no_weather
  ///
  /// In en, this message translates to:
  /// **'No weather conditions entered; the plan is based on the dates and trip type.'**
  String get travelNoWeather;

  /// key: travel.not_found
  ///
  /// In en, this message translates to:
  /// **'This trip could not be found or was deleted.'**
  String get travelNotFound;

  /// key: travel.packed
  ///
  /// In en, this message translates to:
  /// **'Packed'**
  String get travelPacked;

  /// key: travel.past
  ///
  /// In en, this message translates to:
  /// **'Past trips'**
  String get travelPast;

  /// key: travel.plan
  ///
  /// In en, this message translates to:
  /// **'Day-by-day outfits'**
  String get travelPlan;

  /// key: travel.plan.none
  ///
  /// In en, this message translates to:
  /// **'A plan could not be created. Check the missing items or make sure your clothes are clean.'**
  String get travelPlanNone;

  /// key: travel.quantity
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get travelQuantity;

  /// key: travel.rain
  ///
  /// In en, this message translates to:
  /// **'Rain expected'**
  String get travelRain;

  /// key: travel.regenerate
  ///
  /// In en, this message translates to:
  /// **'Recreate plan'**
  String get travelRegenerate;

  /// key: travel.regenerated
  ///
  /// In en, this message translates to:
  /// **'The plan was recreated from your current wardrobe.'**
  String get travelRegenerated;

  /// key: travel.return
  ///
  /// In en, this message translates to:
  /// **'Return: mark what I wore'**
  String get travelReturn;

  /// key: travel.return.confirm
  ///
  /// In en, this message translates to:
  /// **'Complete return ({count} dirty)'**
  String travelReturnConfirm(Object count);

  /// key: travel.return.done
  ///
  /// In en, this message translates to:
  /// **'{count} pieces marked as dirty.'**
  String travelReturnDone(Object count);

  /// key: travel.return.intro
  ///
  /// In en, this message translates to:
  /// **'Select the pieces you wore on the trip. Only the ones you select are marked as dirty; the rest stay as they are.'**
  String get travelReturnIntro;

  /// key: travel.return.nothing
  ///
  /// In en, this message translates to:
  /// **'There are no wardrobe pieces in the luggage.'**
  String get travelReturnNothing;

  /// key: travel.returned
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get travelReturned;

  /// key: travel.returned.note
  ///
  /// In en, this message translates to:
  /// **'You are back from this trip; {count} pieces were marked as worn.'**
  String travelReturnedNote(Object count);

  /// key: travel.set_weight
  ///
  /// In en, this message translates to:
  /// **'Enter weight'**
  String get travelSetWeight;

  /// key: travel.share
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get travelShare;

  /// key: travel.share.checklist
  ///
  /// In en, this message translates to:
  /// **'Packing list:'**
  String get travelShareChecklist;

  /// key: travel.share.copy
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get travelShareCopy;

  /// key: travel.share.note
  ///
  /// In en, this message translates to:
  /// **'Only the text below is shared; no photos are shared.'**
  String get travelShareNote;

  /// key: travel.share.preview
  ///
  /// In en, this message translates to:
  /// **'Share preview'**
  String get travelSharePreview;

  /// key: travel.temp_invalid
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number between -50 and 60.'**
  String get travelTempInvalid;

  /// key: travel.upcoming
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get travelUpcoming;

  /// key: travel.weather
  ///
  /// In en, this message translates to:
  /// **'Weather conditions'**
  String get travelWeather;

  /// key: travel.weather.manual
  ///
  /// In en, this message translates to:
  /// **'No weather service is connected. You can enter the conditions you expect; if you leave them empty, the dates and trip type are used.'**
  String get travelWeatherManual;

  /// key: travel.weather.summary
  ///
  /// In en, this message translates to:
  /// **'Conditions you entered: {min}…{max} °C. Planning season: {season}.'**
  String travelWeatherSummary(Object max, Object min, Object season);

  /// key: travel.weight
  ///
  /// In en, this message translates to:
  /// **'Luggage weight'**
  String get travelWeight;

  /// key: travel.weight.blank_unknown
  ///
  /// In en, this message translates to:
  /// **'Leave empty if you don\'t know.'**
  String get travelWeightBlankUnknown;

  /// key: travel.weight_g
  ///
  /// In en, this message translates to:
  /// **'Weight (g)'**
  String get travelWeightG;

  /// key: travel.weight.known
  ///
  /// In en, this message translates to:
  /// **'Entered weights: {kg} kg'**
  String travelWeightKnown(Object kg);

  /// key: travel.weight.missing
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} items have no weight entered; the real total may be higher.'**
  String travelWeightMissing(Object count, Object total);

  /// key: travel.weight.note
  ///
  /// In en, this message translates to:
  /// **'Weight is calculated only from the values you enter; you can add the suitcase itself as a separate item.'**
  String get travelWeightNote;

  /// key: travel.weight.over
  ///
  /// In en, this message translates to:
  /// **'The entered weights exceed your {limit} kg limit.'**
  String travelWeightOver(Object limit);

  /// key: travel.weight.uncertain
  ///
  /// In en, this message translates to:
  /// **'The entered weights are under your {limit} kg limit, but the result is uncertain because some weights are missing.'**
  String travelWeightUncertain(Object limit);

  /// key: travel.weight_unknown
  ///
  /// In en, this message translates to:
  /// **'no weight entered'**
  String get travelWeightUnknown;

  /// key: travel.weight.within
  ///
  /// In en, this message translates to:
  /// **'All weights entered; the total is within your {limit} kg limit.'**
  String travelWeightWithin(Object limit);

  /// key: travel.wind
  ///
  /// In en, this message translates to:
  /// **'Wind expected'**
  String get travelWind;

  /// key: tryon.cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get tryonCancel;

  /// key: tryon.consent.delete
  ///
  /// In en, this message translates to:
  /// **'You can delete the input photo and the result at any time.'**
  String get tryonConsentDelete;

  /// key: tryon.consent.title
  ///
  /// In en, this message translates to:
  /// **'Allow photo upload for virtual try-on'**
  String get tryonConsentTitle;

  /// key: tryon.consent.training
  ///
  /// In en, this message translates to:
  /// **'Your photo isn\'t used for model training or analytics.'**
  String get tryonConsentTraining;

  /// key: tryon.consent.upload
  ///
  /// In en, this message translates to:
  /// **'The photo you pick is uploaded only to your account\'s secure area and sent to the try-on provider.'**
  String get tryonConsentUpload;

  /// key: tryon.cost
  ///
  /// In en, this message translates to:
  /// **'Each try-on uses 1 try-on credit. If the job fails, times out or is cancelled, the credit is refunded.'**
  String get tryonCost;

  /// key: tryon.delete
  ///
  /// In en, this message translates to:
  /// **'Delete result'**
  String get tryonDelete;

  /// key: tryon.err.child
  ///
  /// In en, this message translates to:
  /// **'Virtual try-on is off for child profiles.'**
  String get tryonErrChild;

  /// key: tryon.err.consent
  ///
  /// In en, this message translates to:
  /// **'Turn on the try-on permission first.'**
  String get tryonErrConsent;

  /// key: tryon.err.garment
  ///
  /// In en, this message translates to:
  /// **'This item wasn\'t found in your cloud backup. Turn on cloud backup and sync first.'**
  String get tryonErrGarment;

  /// key: tryon.err.generic
  ///
  /// In en, this message translates to:
  /// **'The try-on couldn\'t start. No credit was used.'**
  String get tryonErrGeneric;

  /// key: tryon.err.network
  ///
  /// In en, this message translates to:
  /// **'No connection. No credit was used.'**
  String get tryonErrNetwork;

  /// key: tryon.err.not_configured
  ///
  /// In en, this message translates to:
  /// **'No try-on provider is set up in this version. No job was created, no credit was used and the uploaded photo was deleted.'**
  String get tryonErrNotConfigured;

  /// key: tryon.err.quota
  ///
  /// In en, this message translates to:
  /// **'Your try-on credits are used up.'**
  String get tryonErrQuota;

  /// key: tryon.err.sign_in
  ///
  /// In en, this message translates to:
  /// **'Sign in to use virtual try-on.'**
  String get tryonErrSignIn;

  /// key: tryon.err.upload
  ///
  /// In en, this message translates to:
  /// **'The photo couldn\'t be uploaded. No credit was used.'**
  String get tryonErrUpload;

  /// key: tryon.failed_note
  ///
  /// In en, this message translates to:
  /// **'The job failed; your credit is refunded.'**
  String get tryonFailedNote;

  /// key: tryon.garment.cloud_note
  ///
  /// In en, this message translates to:
  /// **'The server only accepts your own items from your cloud backup.'**
  String get tryonGarmentCloudNote;

  /// key: tryon.garment.pick
  ///
  /// In en, this message translates to:
  /// **'Pick an item'**
  String get tryonGarmentPick;

  /// key: tryon.garment.title
  ///
  /// In en, this message translates to:
  /// **'Item to try on'**
  String get tryonGarmentTitle;

  /// key: tryon.photo.change
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get tryonPhotoChange;

  /// key: tryon.photo.own_confirm
  ///
  /// In en, this message translates to:
  /// **'This photo is of me; I\'m not using someone else\'s photo without permission.'**
  String get tryonPhotoOwnConfirm;

  /// key: tryon.photo.pick
  ///
  /// In en, this message translates to:
  /// **'Pick your own photo'**
  String get tryonPhotoPick;

  /// key: tryon.photo.title
  ///
  /// In en, this message translates to:
  /// **'Your photo'**
  String get tryonPhotoTitle;

  /// key: tryon.refunded
  ///
  /// In en, this message translates to:
  /// **'Your credit was refunded.'**
  String get tryonRefunded;

  /// key: tryon.retention_days
  ///
  /// In en, this message translates to:
  /// **'The photo and result are deleted automatically after {n} days.'**
  String tryonRetentionDays(Object n);

  /// key: tryon.sign_in
  ///
  /// In en, this message translates to:
  /// **'Virtual try-on needs an account.'**
  String get tryonSignIn;

  /// key: tryon.start
  ///
  /// In en, this message translates to:
  /// **'Start try-on'**
  String get tryonStart;

  /// key: tryon.status.cancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tryonStatusCancelled;

  /// key: tryon.status.done
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get tryonStatusDone;

  /// key: tryon.status.failed
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get tryonStatusFailed;

  /// key: tryon.status.queued
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get tryonStatusQueued;

  /// key: tryon.status.running
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get tryonStatusRunning;

  /// key: tryon.status.unknown
  ///
  /// In en, this message translates to:
  /// **'Status unknown'**
  String get tryonStatusUnknown;

  /// key: tryon.warn.child
  ///
  /// In en, this message translates to:
  /// **'Body photos and virtual try-on are off for child profiles.'**
  String get tryonWarnChild;

  /// key: tryon.warn.no_score
  ///
  /// In en, this message translates to:
  /// **'No body, appearance or attractiveness score is produced.'**
  String get tryonWarnNoScore;

  /// key: tryon.warn.own_photo
  ///
  /// In en, this message translates to:
  /// **'Only use your own photo; don\'t upload someone else\'s photo without permission.'**
  String get tryonWarnOwnPhoto;

  /// key: tryon.warn.retention
  ///
  /// In en, this message translates to:
  /// **'The uploaded photo and result are kept for a limited time, then deleted automatically; you can delete them earlier yourself.'**
  String get tryonWarnRetention;

  /// key: tryon.warn.simulation
  ///
  /// In en, this message translates to:
  /// **'The result is a visual simulation, not a guarantee of real size or fit.'**
  String get tryonWarnSimulation;

  /// key: wardrobe.add.batch_hint
  ///
  /// In en, this message translates to:
  /// **'Add several photos at once'**
  String get wardrobeAddBatchHint;

  /// key: wardrobe.add.camera
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get wardrobeAddCamera;

  /// key: wardrobe.add.choose_source
  ///
  /// In en, this message translates to:
  /// **'How would you like to add it?'**
  String get wardrobeAddChooseSource;

  /// key: wardrobe.add.gallery
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get wardrobeAddGallery;

  /// key: wardrobe.add.no_photo
  ///
  /// In en, this message translates to:
  /// **'Save without photo'**
  String get wardrobeAddNoPhoto;

  /// key: wardrobe.add.no_photo_hint
  ///
  /// In en, this message translates to:
  /// **'You can add a photo later'**
  String get wardrobeAddNoPhotoHint;

  /// key: wardrobe.add.no_photo_selected
  ///
  /// In en, this message translates to:
  /// **'No-photo entry: a category icon will be shown.'**
  String get wardrobeAddNoPhotoSelected;

  /// key: wardrobe.add.privacy_note
  ///
  /// In en, this message translates to:
  /// **'Photos are processed and stored on your device; location data is removed and nothing is uploaded.'**
  String get wardrobeAddPrivacyNote;

  /// key: wardrobe.archive
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get wardrobeArchive;

  /// key: wardrobe.archived
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get wardrobeArchived;

  /// key: wardrobe.archived_note
  ///
  /// In en, this message translates to:
  /// **'This item is archived; it is hidden from the list and suggestions.'**
  String get wardrobeArchivedNote;

  /// key: wardrobe.batch.cancel_all
  ///
  /// In en, this message translates to:
  /// **'Cancel all remaining'**
  String get wardrobeBatchCancelAll;

  /// key: wardrobe.batch.cancel_all_message
  ///
  /// In en, this message translates to:
  /// **'All unsaved photos will be removed from the queue. Saved items stay in your closet.'**
  String get wardrobeBatchCancelAllMessage;

  /// key: wardrobe.batch.clear_finished
  ///
  /// In en, this message translates to:
  /// **'Remove finished from list'**
  String get wardrobeBatchClearFinished;

  /// key: wardrobe.batch.empty
  ///
  /// In en, this message translates to:
  /// **'No photos in the queue'**
  String get wardrobeBatchEmpty;

  /// key: wardrobe.batch.intro
  ///
  /// In en, this message translates to:
  /// **'Choose several photos. Each becomes a separate item; you can review, edit or skip each before saving.'**
  String get wardrobeBatchIntro;

  /// key: wardrobe.batch.needs_category
  ///
  /// In en, this message translates to:
  /// **'{count} items need a category.'**
  String wardrobeBatchNeedsCategory(Object count);

  /// key: wardrobe.batch.no_category
  ///
  /// In en, this message translates to:
  /// **'No category chosen'**
  String get wardrobeBatchNoCategory;

  /// key: wardrobe.batch.pick
  ///
  /// In en, this message translates to:
  /// **'Choose photos'**
  String get wardrobeBatchPick;

  /// key: wardrobe.batch.progress
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} photos processed'**
  String wardrobeBatchProgress(Object done, Object total);

  /// key: wardrobe.batch.save_ready
  ///
  /// In en, this message translates to:
  /// **'Save ready items ({count})'**
  String wardrobeBatchSaveReady(Object count);

  /// key: wardrobe.batch.saved
  ///
  /// In en, this message translates to:
  /// **'{count} items saved, {failed} failed.'**
  String wardrobeBatchSaved(Object count, Object failed);

  /// key: wardrobe.batch.status.duplicate
  ///
  /// In en, this message translates to:
  /// **'Already in your closet; skipped'**
  String get wardrobeBatchStatusDuplicate;

  /// key: wardrobe.batch.status.failed
  ///
  /// In en, this message translates to:
  /// **'Could not be processed'**
  String get wardrobeBatchStatusFailed;

  /// key: wardrobe.batch.status.needs_category
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get wardrobeBatchStatusNeedsCategory;

  /// key: wardrobe.batch.status.pending
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get wardrobeBatchStatusPending;

  /// key: wardrobe.batch.status.ready
  ///
  /// In en, this message translates to:
  /// **'Ready to save'**
  String get wardrobeBatchStatusReady;

  /// key: wardrobe.batch.status.saved
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get wardrobeBatchStatusSaved;

  /// key: wardrobe.batch.status.skipped
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get wardrobeBatchStatusSkipped;

  /// key: wardrobe.bg.failed
  ///
  /// In en, this message translates to:
  /// **'The background could not be removed; the original photo is kept.'**
  String get wardrobeBgFailed;

  /// key: wardrobe.bg.hint
  ///
  /// In en, this message translates to:
  /// **'Done on your device; turn it off to revert if you don\'t like it.'**
  String get wardrobeBgHint;

  /// key: wardrobe.bg.remove
  ///
  /// In en, this message translates to:
  /// **'Remove background'**
  String get wardrobeBgRemove;

  /// key: wardrobe.bg.unavailable
  ///
  /// In en, this message translates to:
  /// **'Not available on this device.'**
  String get wardrobeBgUnavailable;

  /// key: wardrobe.bg.working
  ///
  /// In en, this message translates to:
  /// **'Removing background'**
  String get wardrobeBgWorking;

  /// key: wardrobe.care.all_clean
  ///
  /// In en, this message translates to:
  /// **'Mark all clean'**
  String get wardrobeCareAllClean;

  /// key: wardrobe.care.all_to_laundry
  ///
  /// In en, this message translates to:
  /// **'Send all to wash'**
  String get wardrobeCareAllToLaundry;

  /// key: wardrobe.care.bulk_done
  ///
  /// In en, this message translates to:
  /// **'{count} items updated.'**
  String wardrobeCareBulkDone(Object count);

  /// key: wardrobe.care.group_empty
  ///
  /// In en, this message translates to:
  /// **'No items in this group.'**
  String get wardrobeCareGroupEmpty;

  /// key: wardrobe.care.intro
  ///
  /// In en, this message translates to:
  /// **'Track dirty, washing and repair items here. Only clean items are used in outfit suggestions.'**
  String get wardrobeCareIntro;

  /// key: wardrobe.care.no_events
  ///
  /// In en, this message translates to:
  /// **'No care activity yet.'**
  String get wardrobeCareNoEvents;

  /// key: wardrobe.care.recent
  ///
  /// In en, this message translates to:
  /// **'Recent care activity'**
  String get wardrobeCareRecent;

  /// key: wardrobe.category.all
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get wardrobeCategoryAll;

  /// key: wardrobe.category.name
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get wardrobeCategoryName;

  /// key: wardrobe.category.new
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get wardrobeCategoryNew;

  /// key: wardrobe.category.slot
  ///
  /// In en, this message translates to:
  /// **'Place in an outfit'**
  String get wardrobeCategorySlot;

  /// key: wardrobe.category.unknown
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get wardrobeCategoryUnknown;

  /// key: wardrobe.count
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String wardrobeCount(Object count);

  /// key: wardrobe.default_name
  ///
  /// In en, this message translates to:
  /// **'My main closet'**
  String get wardrobeDefaultName;

  /// key: wardrobe.delete.message
  ///
  /// In en, this message translates to:
  /// **'The item and its photo will be deleted from this device.'**
  String get wardrobeDeleteMessage;

  /// key: wardrobe.delete.message_used
  ///
  /// In en, this message translates to:
  /// **'This item is used in {count} outfits. Your outfit history is kept; it will show as \"deleted\" there.'**
  String wardrobeDeleteMessageUsed(Object count);

  /// key: wardrobe.delete.title
  ///
  /// In en, this message translates to:
  /// **'Delete this item?'**
  String get wardrobeDeleteTitle;

  /// key: wardrobe.deleted_item
  ///
  /// In en, this message translates to:
  /// **'Deleted item'**
  String get wardrobeDeletedItem;

  /// key: wardrobe.detail.change_status
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get wardrobeDetailChangeStatus;

  /// key: wardrobe.detail.create_outfit
  ///
  /// In en, this message translates to:
  /// **'Create an outfit with this'**
  String get wardrobeDetailCreateOutfit;

  /// key: wardrobe.detail.info
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get wardrobeDetailInfo;

  /// key: wardrobe.detail.never_worn
  ///
  /// In en, this message translates to:
  /// **'Not recorded as worn yet.'**
  String get wardrobeDetailNeverWorn;

  /// key: wardrobe.detail.suggest
  ///
  /// In en, this message translates to:
  /// **'Suggest outfits for this'**
  String get wardrobeDetailSuggest;

  /// key: wardrobe.detail.wear_count
  ///
  /// In en, this message translates to:
  /// **'Times worn'**
  String get wardrobeDetailWearCount;

  /// key: wardrobe.detail.wear_history
  ///
  /// In en, this message translates to:
  /// **'Wear history'**
  String get wardrobeDetailWearHistory;

  /// key: wardrobe.empty.message
  ///
  /// In en, this message translates to:
  /// **'Your closet is empty. Your clothes are stored only on this device.'**
  String get wardrobeEmptyMessage;

  /// key: wardrobe.empty.step1
  ///
  /// In en, this message translates to:
  /// **'Take a photo of an item or choose one from your gallery.'**
  String get wardrobeEmptyStep1;

  /// key: wardrobe.empty.step2
  ///
  /// In en, this message translates to:
  /// **'Pick its category; add color, season and more if you like.'**
  String get wardrobeEmptyStep2;

  /// key: wardrobe.empty.step3
  ///
  /// In en, this message translates to:
  /// **'After a few items, create outfits or get suggestions.'**
  String get wardrobeEmptyStep3;

  /// key: wardrobe.empty.title
  ///
  /// In en, this message translates to:
  /// **'Start building your closet'**
  String get wardrobeEmptyTitle;

  /// key: wardrobe.favorite.add
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get wardrobeFavoriteAdd;

  /// key: wardrobe.favorite.remove
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get wardrobeFavoriteRemove;

  /// key: wardrobe.filter.clear_all
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get wardrobeFilterClearAll;

  /// key: wardrobe.filter.color_family
  ///
  /// In en, this message translates to:
  /// **'Color family'**
  String get wardrobeFilterColorFamily;

  /// key: wardrobe.filter.favorites_only
  ///
  /// In en, this message translates to:
  /// **'Favorites only'**
  String get wardrobeFilterFavoritesOnly;

  /// key: wardrobe.filter.include_archived
  ///
  /// In en, this message translates to:
  /// **'Include archived'**
  String get wardrobeFilterIncludeArchived;

  /// key: wardrobe.filter.sort
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get wardrobeFilterSort;

  /// key: wardrobe.form.brand
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get wardrobeFormBrand;

  /// key: wardrobe.form.category
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get wardrobeFormCategory;

  /// key: wardrobe.form.category_required
  ///
  /// In en, this message translates to:
  /// **'Please choose a category.'**
  String get wardrobeFormCategoryRequired;

  /// key: wardrobe.form.colors
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get wardrobeFormColors;

  /// key: wardrobe.form.currency
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get wardrobeFormCurrency;

  /// key: wardrobe.form.details
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get wardrobeFormDetails;

  /// key: wardrobe.form.location
  ///
  /// In en, this message translates to:
  /// **'Location (where in the closet?)'**
  String get wardrobeFormLocation;

  /// key: wardrobe.form.location_hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Top shelf'**
  String get wardrobeFormLocationHint;

  /// key: wardrobe.form.name
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get wardrobeFormName;

  /// key: wardrobe.form.name_hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Blue linen shirt'**
  String get wardrobeFormNameHint;

  /// key: wardrobe.form.note
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get wardrobeFormNote;

  /// key: wardrobe.form.occasions
  ///
  /// In en, this message translates to:
  /// **'Occasion'**
  String get wardrobeFormOccasions;

  /// key: wardrobe.form.pattern
  ///
  /// In en, this message translates to:
  /// **'Pattern'**
  String get wardrobeFormPattern;

  /// key: wardrobe.form.price
  ///
  /// In en, this message translates to:
  /// **'Purchase price'**
  String get wardrobeFormPrice;

  /// key: wardrobe.form.price_invalid
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount (e.g. 249.90).'**
  String get wardrobeFormPriceInvalid;

  /// key: wardrobe.form.purchase_date
  ///
  /// In en, this message translates to:
  /// **'Purchase date'**
  String get wardrobeFormPurchaseDate;

  /// key: wardrobe.form.purchase_date_none
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get wardrobeFormPurchaseDateNone;

  /// key: wardrobe.form.seasons
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get wardrobeFormSeasons;

  /// key: wardrobe.form.seasons_hint
  ///
  /// In en, this message translates to:
  /// **'If none is selected, it counts as all-season.'**
  String get wardrobeFormSeasonsHint;

  /// key: wardrobe.form.size
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get wardrobeFormSize;

  /// key: wardrobe.form.status
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get wardrobeFormStatus;

  /// key: wardrobe.form.subcategory
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get wardrobeFormSubcategory;

  /// key: wardrobe.form.type
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get wardrobeFormType;

  /// key: wardrobe.more
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get wardrobeMore;

  /// key: wardrobe.no_match.message
  ///
  /// In en, this message translates to:
  /// **'Try changing your search or filters.'**
  String get wardrobeNoMatchMessage;

  /// key: wardrobe.no_match.title
  ///
  /// In en, this message translates to:
  /// **'No matching items'**
  String get wardrobeNoMatchTitle;

  /// key: wardrobe.not_found
  ///
  /// In en, this message translates to:
  /// **'Item not found'**
  String get wardrobeNotFound;

  /// key: wardrobe.not_found_message
  ///
  /// In en, this message translates to:
  /// **'This item was deleted or doesn\'t belong to this account.'**
  String get wardrobeNotFoundMessage;

  /// key: wardrobe.photo.camera_failed
  ///
  /// In en, this message translates to:
  /// **'The camera could not be opened. You can check the camera permission in settings.'**
  String get wardrobePhotoCameraFailed;

  /// key: wardrobe.photo.crop
  ///
  /// In en, this message translates to:
  /// **'Crop / rotate'**
  String get wardrobePhotoCrop;

  /// key: wardrobe.photo.crop_failed
  ///
  /// In en, this message translates to:
  /// **'The crop screen could not be opened.'**
  String get wardrobePhotoCropFailed;

  /// key: wardrobe.photo.pick_failed
  ///
  /// In en, this message translates to:
  /// **'The photo could not be selected. Please try again.'**
  String get wardrobePhotoPickFailed;

  /// key: wardrobe.photo.preview
  ///
  /// In en, this message translates to:
  /// **'Photo preview'**
  String get wardrobePhotoPreview;

  /// key: wardrobe.photo.process_failed
  ///
  /// In en, this message translates to:
  /// **'This photo could not be processed. Try another one.'**
  String get wardrobePhotoProcessFailed;

  /// key: wardrobe.photo.processing
  ///
  /// In en, this message translates to:
  /// **'Preparing photo'**
  String get wardrobePhotoProcessing;

  /// key: wardrobe.photo.required
  ///
  /// In en, this message translates to:
  /// **'Choose a photo or select saving without a photo.'**
  String get wardrobePhotoRequired;

  /// key: wardrobe.search_hint
  ///
  /// In en, this message translates to:
  /// **'Search name, brand or note'**
  String get wardrobeSearchHint;

  /// key: wardrobe.selector_label
  ///
  /// In en, this message translates to:
  /// **'Closet selector'**
  String get wardrobeSelectorLabel;

  /// key: wardrobe.sort.leastWorn
  ///
  /// In en, this message translates to:
  /// **'Least worn'**
  String get wardrobeSortLeastWorn;

  /// key: wardrobe.sort.mostWorn
  ///
  /// In en, this message translates to:
  /// **'Most worn'**
  String get wardrobeSortMostWorn;

  /// key: wardrobe.sort.name
  ///
  /// In en, this message translates to:
  /// **'By name'**
  String get wardrobeSortName;

  /// key: wardrobe.sort.newest
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get wardrobeSortNewest;

  /// key: wardrobe.sort.oldest
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get wardrobeSortOldest;

  /// key: wardrobe.status.changed
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String wardrobeStatusChanged(Object status);

  /// key: wardrobe.status.invalid
  ///
  /// In en, this message translates to:
  /// **'This status change isn\'t allowed.'**
  String get wardrobeStatusInvalid;

  /// key: wardrobe.status.move_to
  ///
  /// In en, this message translates to:
  /// **'Mark as {status}'**
  String wardrobeStatusMoveTo(Object status);

  /// key: wardrobe.suggest.category
  ///
  /// In en, this message translates to:
  /// **'Category suggestion (tap to confirm):'**
  String get wardrobeSuggestCategory;

  /// key: wardrobe.suggest.colors
  ///
  /// In en, this message translates to:
  /// **'Colors found in the photo:'**
  String get wardrobeSuggestColors;

  /// key: wardrobe.suggest.none
  ///
  /// In en, this message translates to:
  /// **'No category could be suggested from the photo; please choose it.'**
  String get wardrobeSuggestNone;

  /// key: wardrobe.tools
  ///
  /// In en, this message translates to:
  /// **'Closet tools'**
  String get wardrobeTools;

  /// key: wardrobe.unarchive
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get wardrobeUnarchive;

  /// key: weather.alt_note
  ///
  /// In en, this message translates to:
  /// **'You\'ll be asked to confirm before the current plan is replaced.'**
  String get weatherAltNote;

  /// key: weather.alt_title
  ///
  /// In en, this message translates to:
  /// **'Alternative outfits'**
  String get weatherAltTitle;

  /// key: weather.calendar_intro
  ///
  /// In en, this message translates to:
  /// **'Enter conditions for the next 7 days. If a planned outfit doesn\'t suit the weather, an alternative is suggested; your plan never changes without your approval.'**
  String get weatherCalendarIntro;

  /// key: weather.city
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get weatherCity;

  /// key: weather.dialog_hint
  ///
  /// In en, this message translates to:
  /// **'Only what you enter is saved; it isn\'t a forecast. Empty fields are ignored.'**
  String get weatherDialogHint;

  /// key: weather.dialog_title
  ///
  /// In en, this message translates to:
  /// **'Weather conditions'**
  String get weatherDialogTitle;

  /// key: weather.enter
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get weatherEnter;

  /// key: weather.invalid
  ///
  /// In en, this message translates to:
  /// **'Enter a valid value.'**
  String get weatherInvalid;

  /// key: weather.no_alt
  ///
  /// In en, this message translates to:
  /// **'No suitable alternative for these conditions.'**
  String get weatherNoAlt;

  /// key: weather.no_provider
  ///
  /// In en, this message translates to:
  /// **'There\'s no live forecast in this version; you enter the conditions and suggestions follow them.'**
  String get weatherNoProvider;

  /// key: weather.not_set
  ///
  /// In en, this message translates to:
  /// **'No weather entered'**
  String get weatherNotSet;

  /// key: weather.plan_ok
  ///
  /// In en, this message translates to:
  /// **'The planned outfit looks fine for these conditions.'**
  String get weatherPlanOk;

  /// key: weather.precip
  ///
  /// In en, this message translates to:
  /// **'Precipitation'**
  String get weatherPrecip;

  /// key: weather.precip.none
  ///
  /// In en, this message translates to:
  /// **'No rain'**
  String get weatherPrecipNone;

  /// key: weather.precip.rain
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get weatherPrecipRain;

  /// key: weather.precip.snow
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get weatherPrecipSnow;

  /// key: weather.source_manual
  ///
  /// In en, this message translates to:
  /// **'Entered manually · {time}'**
  String weatherSourceManual(Object time);

  /// key: weather.source_manual_place
  ///
  /// In en, this message translates to:
  /// **'{place} · entered manually · {time}'**
  String weatherSourceManualPlace(Object place, Object time);

  /// key: weather.suggest_alt
  ///
  /// In en, this message translates to:
  /// **'Suggest a weather-friendly alternative'**
  String get weatherSuggestAlt;

  /// key: weather.temp_c
  ///
  /// In en, this message translates to:
  /// **'Temperature (°C)'**
  String get weatherTempC;

  /// key: weather.temp_f
  ///
  /// In en, this message translates to:
  /// **'Temperature (°F)'**
  String get weatherTempF;

  /// key: weather.wind
  ///
  /// In en, this message translates to:
  /// **'Wind (km/h)'**
  String get weatherWind;

  /// key: weather.wind_value
  ///
  /// In en, this message translates to:
  /// **'Wind {v} km/h'**
  String weatherWindValue(Object v);

  /// key: week.applied
  ///
  /// In en, this message translates to:
  /// **'{n} days planned, {s} skipped.'**
  String weekApplied(Object n, Object s);

  /// key: week.apply
  ///
  /// In en, this message translates to:
  /// **'Plan the {n} selected days'**
  String weekApply(Object n);

  /// key: week.apply_note
  ///
  /// In en, this message translates to:
  /// **'Only ticked empty days are planned; days that got a plan in the meantime are skipped.'**
  String get weekApplyNote;

  /// key: week.edit_day
  ///
  /// In en, this message translates to:
  /// **'Edit this day'**
  String get weekEditDay;

  /// key: week.intro
  ///
  /// In en, this message translates to:
  /// **'Get suggestions for empty days in one tap; it tries not to repeat the same items across days. Planned days are left as they are.'**
  String get weekIntro;

  /// key: week.next
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get weekNext;

  /// key: week.no_proposal
  ///
  /// In en, this message translates to:
  /// **'No valid outfit for this day.'**
  String get weekNoProposal;

  /// key: week.other
  ///
  /// In en, this message translates to:
  /// **'Another'**
  String get weekOther;

  /// key: week.outfit_name
  ///
  /// In en, this message translates to:
  /// **'Plan · {date}'**
  String weekOutfitName(Object date);

  /// key: week.past
  ///
  /// In en, this message translates to:
  /// **'Past day'**
  String get weekPast;

  /// key: week.propose
  ///
  /// In en, this message translates to:
  /// **'Suggest for empty days'**
  String get weekPropose;

  /// key: week.replace.confirm
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get weekReplaceConfirm;

  /// key: week.replace.message
  ///
  /// In en, this message translates to:
  /// **'There\'s already a plan for {date}. Replace it with the new outfit?'**
  String weekReplaceMessage(Object date);

  /// key: week.replace.title
  ///
  /// In en, this message translates to:
  /// **'Replace the plan?'**
  String get weekReplaceTitle;

  /// key: week.repropose
  ///
  /// In en, this message translates to:
  /// **'Suggest again'**
  String get weekRepropose;

  /// key: week.this
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get weekThis;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'tr',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
