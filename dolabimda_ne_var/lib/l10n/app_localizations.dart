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

  /// key: calendar.reminder.title
  ///
  /// In en, this message translates to:
  /// **'Today\'s outfit'**
  String get calendarReminderTitle;

  /// key: calendar.reminder_time
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get calendarReminderTime;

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

  /// key: feature.shopping.desc
  ///
  /// In en, this message translates to:
  /// **'Plan your needs and wishes.'**
  String get featureShoppingDesc;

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

  /// key: feature.style_world.desc
  ///
  /// In en, this message translates to:
  /// **'Share outfits, get inspired and recreate looks with your own closet.'**
  String get featureStyleWorldDesc;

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

  /// key: outfits.empty_fav.title
  ///
  /// In en, this message translates to:
  /// **'No favorite outfits'**
  String get outfitsEmptyFavTitle;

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

  /// key: settings.language.system
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get settingsLanguageSystem;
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
