import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @a11yPriceChart.
  ///
  /// In en, this message translates to:
  /// **'Price chart over {days} days, low {low}, high {high}'**
  String a11yPriceChart(Object days, Object low, Object high);

  /// No description provided for @a11yCopyHash.
  ///
  /// In en, this message translates to:
  /// **'Copy the full hash'**
  String get a11yCopyHash;

  /// No description provided for @a11yFreshnessScore.
  ///
  /// In en, this message translates to:
  /// **'Freshness score {score} out of 10'**
  String a11yFreshnessScore(Object score);

  /// No description provided for @a11yBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get a11yBack;

  /// No description provided for @searchClearTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClearTooltip;

  /// No description provided for @storeShareTooltip.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get storeShareTooltip;

  /// No description provided for @sellerProductMoreTooltip.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get sellerProductMoreTooltip;

  /// No description provided for @a11yToggleFlash.
  ///
  /// In en, this message translates to:
  /// **'Toggle the flash'**
  String get a11yToggleFlash;

  /// No description provided for @a11yCloseCamera.
  ///
  /// In en, this message translates to:
  /// **'Close the camera'**
  String get a11yCloseCamera;

  /// No description provided for @a11yShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show the password'**
  String get a11yShowPassword;

  /// No description provided for @a11yHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide the password'**
  String get a11yHidePassword;

  /// No description provided for @a11yRateStars.
  ///
  /// In en, this message translates to:
  /// **'Rate {count} stars'**
  String a11yRateStars(Object count);

  /// Application title.
  ///
  /// In en, this message translates to:
  /// **'VnGrocery'**
  String get appTitle;

  /// No description provided for @authLoginTab.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authLoginTab;

  /// No description provided for @authRegisterTab.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authRegisterTab;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeBack;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account to save product checks'**
  String get authRegisterSubtitle;

  /// No description provided for @authLoginInfo.
  ///
  /// In en, this message translates to:
  /// **'Sign in to check products, view maps and compare store prices.'**
  String get authLoginInfo;

  /// No description provided for @authRegisterInfo.
  ///
  /// In en, this message translates to:
  /// **'Create an account to check products and keep your reviews.'**
  String get authRegisterInfo;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authDisplayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get authDisplayNameLabel;

  /// No description provided for @validationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter email'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get validationEmailInvalid;

  /// No description provided for @validationDisplayNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Enter a display name with at least 2 characters'**
  String get validationDisplayNameTooShort;

  /// No description provided for @validationPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get validationPasswordTooShort;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get validationPasswordRequired;

  /// No description provided for @validationNewPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'New password must be at least 8 characters'**
  String get validationNewPasswordTooShort;

  /// No description provided for @validationCurrentPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter current password'**
  String get validationCurrentPasswordRequired;

  /// No description provided for @validationCurrentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get validationCurrentPasswordLabel;

  /// No description provided for @validationPasswordMustDiffer.
  ///
  /// In en, this message translates to:
  /// **'New password must be different from current password'**
  String get validationPasswordMustDiffer;

  /// No description provided for @validationConfirmPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get validationConfirmPasswordMismatch;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authPasswordStrength.
  ///
  /// In en, this message translates to:
  /// **'Password strength'**
  String get authPasswordStrength;

  /// No description provided for @authPasswordStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get authPasswordStrong;

  /// No description provided for @authPasswordMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get authPasswordMedium;

  /// No description provided for @authPasswordWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get authPasswordWeak;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get authForgotPasswordTitle;

  /// No description provided for @authResetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authResetPasswordTitle;

  /// No description provided for @authForgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email to get a reset code.'**
  String get authForgotPasswordSubtitle;

  /// No description provided for @authResetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new password to continue signing in.'**
  String get authResetPasswordSubtitle;

  /// No description provided for @authNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPasswordLabel;

  /// No description provided for @authConfirmNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get authConfirmNewPasswordLabel;

  /// No description provided for @authContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get authContinue;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingStart;

  /// No description provided for @authChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get authChangePassword;

  /// No description provided for @authPasswordSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Account security'**
  String get authPasswordSecurityTitle;

  /// No description provided for @authPasswordRuleTitle.
  ///
  /// In en, this message translates to:
  /// **'Password requirements'**
  String get authPasswordRuleTitle;

  /// No description provided for @authPasswordRuleMinLength.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get authPasswordRuleMinLength;

  /// No description provided for @authPasswordRuleComplexity.
  ///
  /// In en, this message translates to:
  /// **'Should include uppercase letters, numbers, and special characters'**
  String get authPasswordRuleComplexity;

  /// No description provided for @authPasswordRuleDifferentFromCurrent.
  ///
  /// In en, this message translates to:
  /// **'Do not reuse your current password'**
  String get authPasswordRuleDifferentFromCurrent;

  /// No description provided for @authPasswordStrengthWeakHint.
  ///
  /// In en, this message translates to:
  /// **'New password is still weak'**
  String get authPasswordStrengthWeakHint;

  /// No description provided for @authPasswordStrengthMediumHint.
  ///
  /// In en, this message translates to:
  /// **'New password is moderate'**
  String get authPasswordStrengthMediumHint;

  /// No description provided for @authPasswordStrengthStrongHint.
  ///
  /// In en, this message translates to:
  /// **'New password is strong'**
  String get authPasswordStrengthStrongHint;

  /// No description provided for @authPasswordUpdateSaving.
  ///
  /// In en, this message translates to:
  /// **'Updating...'**
  String get authPasswordUpdateSaving;

  /// No description provided for @authPasswordUpdateSubmit.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get authPasswordUpdateSubmit;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get commonDate;

  /// No description provided for @commonDecreaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get commonDecreaseQuantity;

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping list'**
  String get cartTitle;

  /// No description provided for @cartClearTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear list'**
  String get cartClearTooltip;

  /// No description provided for @cartEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your shopping list is empty.\nAdd items by stall to estimate your market trip and check vouchers.'**
  String get cartEmptyBody;

  /// No description provided for @cartExpiryNotice.
  ///
  /// In en, this message translates to:
  /// **'Items in your shopping list are kept for 24 hours to estimate stall costs and check offers.'**
  String get cartExpiryNotice;

  /// No description provided for @cartGrandSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Grand subtotal'**
  String get cartGrandSubtotal;

  /// No description provided for @cartGrandDiscount.
  ///
  /// In en, this message translates to:
  /// **'Total voucher discount'**
  String get cartGrandDiscount;

  /// No description provided for @cartGrandTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated grand total'**
  String get cartGrandTotal;

  /// No description provided for @cartUnavailableShopName.
  ///
  /// In en, this message translates to:
  /// **'Store unavailable'**
  String get cartUnavailableShopName;

  /// No description provided for @cartAppliedVoucher.
  ///
  /// In en, this message translates to:
  /// **'Applied: {code}'**
  String cartAppliedVoucher(Object code);

  /// No description provided for @cartRemoveVoucher.
  ///
  /// In en, this message translates to:
  /// **'Remove code'**
  String get cartRemoveVoucher;

  /// No description provided for @cartVoucherFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Store voucher code'**
  String get cartVoucherFieldLabel;

  /// No description provided for @cartCheckVoucher.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get cartCheckVoucher;

  /// No description provided for @cartShopSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get cartShopSubtotal;

  /// No description provided for @cartShopDiscount.
  ///
  /// In en, this message translates to:
  /// **'Voucher discount'**
  String get cartShopDiscount;

  /// No description provided for @cartShopTotal.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get cartShopTotal;

  /// No description provided for @cartBadgeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Shopping list'**
  String get cartBadgeTooltip;

  /// No description provided for @buyerCheckResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Check result'**
  String get buyerCheckResultTitle;

  /// No description provided for @buyerCheckViewStore.
  ///
  /// In en, this message translates to:
  /// **'View store'**
  String get buyerCheckViewStore;

  /// No description provided for @buyerCheckRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get buyerCheckRetake;

  /// No description provided for @buyerCheckVoucherSaved.
  ///
  /// In en, this message translates to:
  /// **'Voucher saved to wallet'**
  String get buyerCheckVoucherSaved;

  /// No description provided for @buyerCheckLocationNear.
  ///
  /// In en, this message translates to:
  /// **'Recorded at the counter'**
  String get buyerCheckLocationNear;

  /// No description provided for @buyerCheckLocationNeedsMore.
  ///
  /// In en, this message translates to:
  /// **'More confirmations needed'**
  String get buyerCheckLocationNeedsMore;

  /// No description provided for @buyerCheckLocationNearBody.
  ///
  /// In en, this message translates to:
  /// **'You are near the store. This check is counted in recent store data.'**
  String get buyerCheckLocationNearBody;

  /// No description provided for @buyerCheckLocationNeedsMoreBody.
  ///
  /// In en, this message translates to:
  /// **'You are not near the store. This check is for reference only.'**
  String get buyerCheckLocationNeedsMoreBody;

  /// No description provided for @buyerCheckVerdictTitle.
  ///
  /// In en, this message translates to:
  /// **'Compared with the latest data'**
  String get buyerCheckVerdictTitle;

  /// No description provided for @buyerCheckVerdictValue.
  ///
  /// In en, this message translates to:
  /// **'Result: {verdict}'**
  String buyerCheckVerdictValue(Object verdict);

  /// No description provided for @buyerCheckVerdictBody.
  ///
  /// In en, this message translates to:
  /// **'This result is based on the photo you submitted and the recorded information.'**
  String get buyerCheckVerdictBody;

  /// No description provided for @buyerCheckVoucherTitle.
  ///
  /// In en, this message translates to:
  /// **'Check voucher'**
  String get buyerCheckVoucherTitle;

  /// No description provided for @buyerCheckVoucherCodeHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. FRESH20'**
  String get buyerCheckVoucherCodeHint;

  /// No description provided for @buyerCheckVoucherDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get buyerCheckVoucherDiscount;

  /// No description provided for @buyerCheckVoucherRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get buyerCheckVoucherRemaining;

  /// No description provided for @buyerCheckOpenWallet.
  ///
  /// In en, this message translates to:
  /// **'Open wallet'**
  String get buyerCheckOpenWallet;

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore stores'**
  String get exploreTitle;

  /// No description provided for @exploreStoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Stores'**
  String get exploreStoreTitle;

  /// No description provided for @exploreNearbyStoresTitle.
  ///
  /// In en, this message translates to:
  /// **'Stores near you'**
  String get exploreNearbyStoresTitle;

  /// No description provided for @exploreAllStoresTitle.
  ///
  /// In en, this message translates to:
  /// **'All stores'**
  String get exploreAllStoresTitle;

  /// No description provided for @exploreNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching stores found'**
  String get exploreNoResults;

  /// No description provided for @exploreSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by store name or address...'**
  String get exploreSearchHint;

  /// No description provided for @exploreDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get exploreDirections;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Your location'**
  String get exploreYourLocation;

  /// No description provided for @exploreOpenMap.
  ///
  /// In en, this message translates to:
  /// **'Open map'**
  String get exploreOpenMap;

  /// No description provided for @exploreTopRatedBadge.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get exploreTopRatedBadge;

  /// No description provided for @exploreRatingLabel.
  ///
  /// In en, this message translates to:
  /// **' {rating} rating points'**
  String exploreRatingLabel(Object rating);

  /// No description provided for @exploreFilterTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get exploreFilterTopRated;

  /// No description provided for @exploreFilterRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get exploreFilterRecorded;

  /// Explore chip that orders shops by distance.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get exploreFilterNearby;

  /// No description provided for @exploreFilterNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get exploreFilterNewest;

  /// No description provided for @commonIncreaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get commonIncreaseQuantity;

  /// No description provided for @accountProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get accountProfileTitle;

  /// No description provided for @accountProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get accountProfileUpdated;

  /// No description provided for @accountLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountLogoutTitle;

  /// No description provided for @accountLogoutPrompt.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get accountLogoutPrompt;

  /// No description provided for @accountModeSwitchedSeller.
  ///
  /// In en, this message translates to:
  /// **'Switched to seller mode'**
  String get accountModeSwitchedSeller;

  /// No description provided for @accountModeSwitchedBuyer.
  ///
  /// In en, this message translates to:
  /// **'Switched to buyer mode'**
  String get accountModeSwitchedBuyer;

  /// No description provided for @accountCurrentMode.
  ///
  /// In en, this message translates to:
  /// **'Current mode'**
  String get accountCurrentMode;

  /// No description provided for @accountSellerNotApproved.
  ///
  /// In en, this message translates to:
  /// **'Want to open a stall? Enable seller mode below to create your shop and publish transparent prices.'**
  String get accountSellerNotApproved;

  /// No description provided for @accountSellerManagement.
  ///
  /// In en, this message translates to:
  /// **'Seller management'**
  String get accountSellerManagement;

  /// No description provided for @accountBuyerActivity.
  ///
  /// In en, this message translates to:
  /// **'Buyer activity'**
  String get accountBuyerActivity;

  /// No description provided for @accountSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get accountSettings;

  /// No description provided for @accountMyProducts.
  ///
  /// In en, this message translates to:
  /// **'My products'**
  String get accountMyProducts;

  /// No description provided for @accountStoreInfo.
  ///
  /// In en, this message translates to:
  /// **'Store information'**
  String get accountStoreInfo;

  /// No description provided for @sellerShopSaved.
  ///
  /// In en, this message translates to:
  /// **'Store details saved'**
  String get sellerShopSaved;

  /// No description provided for @changeReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for the change'**
  String get changeReasonLabel;

  /// No description provided for @changeReasonHint.
  ///
  /// In en, this message translates to:
  /// **'For example: moved to a new stall'**
  String get changeReasonHint;

  /// No description provided for @changeReasonTooShort.
  ///
  /// In en, this message translates to:
  /// **'Write at least 5 characters so a buyer understands why'**
  String get changeReasonTooShort;

  /// No description provided for @changeReasonExplainer.
  ///
  /// In en, this message translates to:
  /// **'The reason is signed with the change and shown in the product history — it cannot be edited later.'**
  String get changeReasonExplainer;

  /// No description provided for @commentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Buyer comments'**
  String get commentsTitle;

  /// No description provided for @commentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody has commented on this product yet.'**
  String get commentsEmpty;

  /// No description provided for @commentsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the comments.'**
  String get commentsFailed;

  /// No description provided for @commentsFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get commentsFailedBody;

  /// No description provided for @commentsNeedCheck.
  ///
  /// In en, this message translates to:
  /// **'Check the product at the stall before commenting — a comment needs evidence behind it.'**
  String get commentsNeedCheck;

  /// No description provided for @commentsWriteHint.
  ///
  /// In en, this message translates to:
  /// **'How were the goods?'**
  String get commentsWriteHint;

  /// No description provided for @commentsSend.
  ///
  /// In en, this message translates to:
  /// **'Post comment'**
  String get commentsSend;

  /// No description provided for @commentsTooShort.
  ///
  /// In en, this message translates to:
  /// **'Write at least 5 characters'**
  String get commentsTooShort;

  /// No description provided for @commentsSent.
  ///
  /// In en, this message translates to:
  /// **'Comment posted'**
  String get commentsSent;

  /// No description provided for @commentsSendFailed.
  ///
  /// In en, this message translates to:
  /// **'The comment could not be posted'**
  String get commentsSendFailed;

  /// No description provided for @commentsPendingMine.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the shop to review it'**
  String get commentsPendingMine;

  /// No description provided for @commentsRejectedMine.
  ///
  /// In en, this message translates to:
  /// **'The shop rejected this comment'**
  String get commentsRejectedMine;

  /// No description provided for @commentsVerifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'Checked at the stall'**
  String get commentsVerifiedBadge;

  /// No description provided for @commentsModerationOn.
  ///
  /// In en, this message translates to:
  /// **'This shop reviews comments before they appear'**
  String get commentsModerationOn;

  /// No description provided for @commentsWithheld.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} comments are not being shown}}'**
  String commentsWithheld(int count);

  /// No description provided for @commentsModerationEffect.
  ///
  /// In en, this message translates to:
  /// **'Comments held back lower the shop\'s trust score.'**
  String get commentsModerationEffect;

  /// No description provided for @commentsWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw my comment'**
  String get commentsWithdraw;

  /// No description provided for @commentsWithdrawReason.
  ///
  /// In en, this message translates to:
  /// **'Why withdraw it?'**
  String get commentsWithdrawReason;

  /// No description provided for @commentsWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Comment withdrawn'**
  String get commentsWithdrawn;

  /// No description provided for @sellerCommentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Review comments'**
  String get sellerCommentsTitle;

  /// No description provided for @sellerCommentsModerationLabel.
  ///
  /// In en, this message translates to:
  /// **'Review comments before they appear'**
  String get sellerCommentsModerationLabel;

  /// No description provided for @sellerCommentsModerationExplainer.
  ///
  /// In en, this message translates to:
  /// **'With this on, new comments wait for you. Buyers still see how many are being held, and the comment part of your trust score is reduced by the share you do not publish.'**
  String get sellerCommentsModerationExplainer;

  /// No description provided for @sellerCommentsApprove.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get sellerCommentsApprove;

  /// No description provided for @sellerCommentsReject.
  ///
  /// In en, this message translates to:
  /// **'Do not publish'**
  String get sellerCommentsReject;

  /// No description provided for @sellerCommentsReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for the decision'**
  String get sellerCommentsReasonLabel;

  /// No description provided for @sellerCommentsApproveHint.
  ///
  /// In en, this message translates to:
  /// **'For example: matches today\'s goods'**
  String get sellerCommentsApproveHint;

  /// No description provided for @sellerCommentsReasonHint.
  ///
  /// In en, this message translates to:
  /// **'For example: posted on the wrong product'**
  String get sellerCommentsReasonHint;

  /// No description provided for @sellerCommentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting for review.'**
  String get sellerCommentsEmpty;

  /// No description provided for @sellerCommentsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'New comments wait here while you have review turned on. Turn it off and they appear straight away, with nothing taken off your trust score.'**
  String get sellerCommentsEmptyBody;

  /// No description provided for @sellerCommentsEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Back to shop settings'**
  String get sellerCommentsEmptyAction;

  /// No description provided for @sellerCommentsDone.
  ///
  /// In en, this message translates to:
  /// **'Decision saved'**
  String get sellerCommentsDone;

  /// No description provided for @sellerCommentsFailed.
  ///
  /// In en, this message translates to:
  /// **'The decision could not be saved'**
  String get sellerCommentsFailed;

  /// No description provided for @sellerCommentsStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get sellerCommentsStatusPending;

  /// No description provided for @sellerCommentsStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get sellerCommentsStatusApproved;

  /// No description provided for @sellerCommentsReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get sellerCommentsReply;

  /// No description provided for @sellerCommentsReplyHint.
  ///
  /// In en, this message translates to:
  /// **'For example: thanks for the feedback, price fixed'**
  String get sellerCommentsReplyHint;

  /// No description provided for @sellerCommentsReplySent.
  ///
  /// In en, this message translates to:
  /// **'Reply sent'**
  String get sellerCommentsReplySent;

  /// No description provided for @sellerCommentsReplyFailed.
  ///
  /// In en, this message translates to:
  /// **'The reply could not be sent'**
  String get sellerCommentsReplyFailed;

  /// No description provided for @commentsShopReplyLabel.
  ///
  /// In en, this message translates to:
  /// **'Reply from the shop'**
  String get commentsShopReplyLabel;

  /// No description provided for @sellerPledgeNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Why this score?'**
  String get sellerPledgeNoteLabel;

  /// No description provided for @sellerPledgeNoteHint.
  ///
  /// In en, this message translates to:
  /// **'For example: delivered fresh this morning'**
  String get sellerPledgeNoteHint;

  /// No description provided for @sellerShopNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Store name'**
  String get sellerShopNameLabel;

  /// No description provided for @sellerShopDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get sellerShopDescriptionLabel;

  /// No description provided for @sellerShopAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get sellerShopAddressLabel;

  /// No description provided for @sellerShopFootnote.
  ///
  /// In en, this message translates to:
  /// **'This information is shown on the store page and product labels.'**
  String get sellerShopFootnote;

  /// No description provided for @sellerShopNotRatedYet.
  ///
  /// In en, this message translates to:
  /// **'Not rated yet'**
  String get sellerShopNotRatedYet;

  /// No description provided for @sellerShopGradeSummary.
  ///
  /// In en, this message translates to:
  /// **'Grade {grade} - {rating} points'**
  String sellerShopGradeSummary(Object grade, Object rating);

  /// No description provided for @sellerShopPledgesMetric.
  ///
  /// In en, this message translates to:
  /// **'Pledges'**
  String get sellerShopPledgesMetric;

  /// No description provided for @sellerShopWarningsMetric.
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get sellerShopWarningsMetric;

  /// No description provided for @sellerProductNoShop.
  ///
  /// In en, this message translates to:
  /// **'Your account does not have a store yet.'**
  String get sellerProductNoShop;

  /// No description provided for @sellerProductCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Add new product'**
  String get sellerProductCreateTitle;

  /// No description provided for @sellerProductSaved.
  ///
  /// In en, this message translates to:
  /// **'Product published'**
  String get sellerProductSaved;

  /// No description provided for @sellerProductSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the product. Check the connection and try again.'**
  String get sellerProductSaveFailed;

  /// No description provided for @sellerProductImageUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be uploaded. The product was saved without it.'**
  String get sellerProductImageUploadFailed;

  /// No description provided for @sellerProductImageRemoved.
  ///
  /// In en, this message translates to:
  /// **'Product image removed'**
  String get sellerProductImageRemoved;

  /// No description provided for @sellerProductStateAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get sellerProductStateAll;

  /// No description provided for @sellerProductStatePublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get sellerProductStatePublished;

  /// No description provided for @sellerProductStateDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get sellerProductStateDraft;

  /// No description provided for @sellerProductStateArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get sellerProductStateArchived;

  /// No description provided for @sellerCategoryBeef.
  ///
  /// In en, this message translates to:
  /// **'Beef'**
  String get sellerCategoryBeef;

  /// No description provided for @sellerCategoryPork.
  ///
  /// In en, this message translates to:
  /// **'Pork'**
  String get sellerCategoryPork;

  /// No description provided for @sellerCategoryChicken.
  ///
  /// In en, this message translates to:
  /// **'Chicken'**
  String get sellerCategoryChicken;

  /// No description provided for @sellerCategorySeafood.
  ///
  /// In en, this message translates to:
  /// **'Seafood'**
  String get sellerCategorySeafood;

  /// No description provided for @sellerCategoryPoultry.
  ///
  /// In en, this message translates to:
  /// **'Poultry'**
  String get sellerCategoryPoultry;

  /// No description provided for @sellerCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get sellerCategoryOther;

  /// No description provided for @sellerProductFreshnessWithImage.
  ///
  /// In en, this message translates to:
  /// **'New product, photo attached.'**
  String get sellerProductFreshnessWithImage;

  /// No description provided for @sellerProductFreshnessWithoutImage.
  ///
  /// In en, this message translates to:
  /// **'Newly created product.'**
  String get sellerProductFreshnessWithoutImage;

  /// No description provided for @sellerProductImageTitle.
  ///
  /// In en, this message translates to:
  /// **'Product image'**
  String get sellerProductImageTitle;

  /// No description provided for @sellerProductImageReady.
  ///
  /// In en, this message translates to:
  /// **'Photo attached'**
  String get sellerProductImageReady;

  /// No description provided for @sellerProductImageSelect.
  ///
  /// In en, this message translates to:
  /// **'Take a product photo'**
  String get sellerProductImageSelect;

  /// No description provided for @sellerProductNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get sellerProductNameLabel;

  /// No description provided for @sellerProductPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get sellerProductPriceLabel;

  /// No description provided for @sellerProductCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get sellerProductCategoryLabel;

  /// No description provided for @sellerProductDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get sellerProductDescriptionLabel;

  /// No description provided for @sellerProductTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get sellerProductTagsLabel;

  /// No description provided for @sellerProductTagsHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. fresh, clean, organic'**
  String get sellerProductTagsHint;

  /// No description provided for @sellerProductSave.
  ///
  /// In en, this message translates to:
  /// **'Save product'**
  String get sellerProductSave;

  /// No description provided for @sellerProductActionViewDetail.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get sellerProductActionViewDetail;

  /// No description provided for @sellerProductActionViewHistory.
  ///
  /// In en, this message translates to:
  /// **'View history'**
  String get sellerProductActionViewHistory;

  /// No description provided for @sellerProductActionAddPledge.
  ///
  /// In en, this message translates to:
  /// **'Add pledge'**
  String get sellerProductActionAddPledge;

  /// No description provided for @sellerProductEmpty.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get sellerProductEmpty;

  /// No description provided for @sellerProductCategoryValue.
  ///
  /// In en, this message translates to:
  /// **'Category: {category}'**
  String sellerProductCategoryValue(Object category);

  /// No description provided for @sellerProductHistoryShort.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get sellerProductHistoryShort;

  /// No description provided for @sellerProductAddPledgeShort.
  ///
  /// In en, this message translates to:
  /// **'Add pledge'**
  String get sellerProductAddPledgeShort;

  /// No description provided for @sellerPledgeCategoryBeef.
  ///
  /// In en, this message translates to:
  /// **'Beef'**
  String get sellerPledgeCategoryBeef;

  /// No description provided for @sellerPledgeCategoryPork.
  ///
  /// In en, this message translates to:
  /// **'Pork'**
  String get sellerPledgeCategoryPork;

  /// No description provided for @sellerPledgeCategoryChicken.
  ///
  /// In en, this message translates to:
  /// **'Chicken'**
  String get sellerPledgeCategoryChicken;

  /// No description provided for @sellerPledgeCategorySeafood.
  ///
  /// In en, this message translates to:
  /// **'Seafood'**
  String get sellerPledgeCategorySeafood;

  /// No description provided for @sellerPledgeCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get sellerPledgeCategoryOther;

  /// No description provided for @sellerPledgeStepCapture.
  ///
  /// In en, this message translates to:
  /// **'Step 1: Capture product photo'**
  String get sellerPledgeStepCapture;

  /// No description provided for @sellerPledgeStepEvaluate.
  ///
  /// In en, this message translates to:
  /// **'Step 2: Evaluate product'**
  String get sellerPledgeStepEvaluate;

  /// No description provided for @sellerPledgeStepConfirm.
  ///
  /// In en, this message translates to:
  /// **'Step 3: Confirm pledge'**
  String get sellerPledgeStepConfirm;

  /// No description provided for @sellerPledgeRecordTimeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get sellerPledgeRecordTimeJustNow;

  /// No description provided for @sellerPledgeRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Seller added a new pledge'**
  String get sellerPledgeRecordTitle;

  /// No description provided for @sellerPledgeRecordDescription.
  ///
  /// In en, this message translates to:
  /// **'Score {score}/10 for category: {category}.'**
  String sellerPledgeRecordDescription(Object score, Object category);

  /// No description provided for @sellerPledgeCaptureInvalidImage.
  ///
  /// In en, this message translates to:
  /// **'That photo could not be used. Take a clearer one.'**
  String get sellerPledgeCaptureInvalidImage;

  /// No description provided for @sellerPledgeCaptureUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The scoring service is unavailable. Try again in a few minutes.'**
  String get sellerPledgeCaptureUnavailable;

  /// No description provided for @sellerPledgeCaptureFailed.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be scored. Check the connection and try again.'**
  String get sellerPledgeCaptureFailed;

  /// No description provided for @sellerPledgeCaptureAction.
  ///
  /// In en, this message translates to:
  /// **'Capture product photo'**
  String get sellerPledgeCaptureAction;

  /// No description provided for @sellerPledgeSuggestedScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'SUGGESTED SCORE FROM IMAGE'**
  String get sellerPledgeSuggestedScoreTitle;

  /// No description provided for @sellerPledgeSellerScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'SELLER SCORE'**
  String get sellerPledgeSellerScoreTitle;

  /// No description provided for @sellerPledgeScoreRange.
  ///
  /// In en, this message translates to:
  /// **'A score from 0 to 10'**
  String get sellerPledgeScoreRange;

  /// No description provided for @sellerPledgeSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the record. Check the connection and try again.'**
  String get sellerPledgeSaveFailed;

  /// No description provided for @sellerPledgeSellerScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter score (0-10)'**
  String get sellerPledgeSellerScoreLabel;

  /// No description provided for @sellerPledgeContinueConfirm.
  ///
  /// In en, this message translates to:
  /// **'Continue to confirm'**
  String get sellerPledgeContinueConfirm;

  /// No description provided for @sellerPledgeCategoryValue.
  ///
  /// In en, this message translates to:
  /// **'Category: {category}'**
  String sellerPledgeCategoryValue(Object category);

  /// No description provided for @sellerPledgeRecordContentTitle.
  ///
  /// In en, this message translates to:
  /// **'PLEDGE CONTENT'**
  String get sellerPledgeRecordContentTitle;

  /// No description provided for @sellerPledgeRecordPreview.
  ///
  /// In en, this message translates to:
  /// **'I recorded this product at the counter with a score of {score}.'**
  String sellerPledgeRecordPreview(Object score);

  /// No description provided for @sellerPledgeConfirmSave.
  ///
  /// In en, this message translates to:
  /// **'Confirm & save pledge'**
  String get sellerPledgeConfirmSave;

  /// No description provided for @sellerPledgeSaved.
  ///
  /// In en, this message translates to:
  /// **'Product pledge saved.'**
  String get sellerPledgeSaved;

  /// No description provided for @accountExploreStores.
  ///
  /// In en, this message translates to:
  /// **'Explore stores'**
  String get accountExploreStores;

  /// No description provided for @accountScanProducts.
  ///
  /// In en, this message translates to:
  /// **'Scan products'**
  String get accountScanProducts;

  /// No description provided for @scannerFrameHint.
  ///
  /// In en, this message translates to:
  /// **'Put the product in the frame, then take a photo'**
  String get scannerFrameHint;

  /// No description provided for @scannerCheckingAction.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get scannerCheckingAction;

  /// No description provided for @scannerSimulateAction.
  ///
  /// In en, this message translates to:
  /// **'Capture & analyse on device'**
  String get scannerSimulateAction;

  /// No description provided for @scannerCaptureAction.
  ///
  /// In en, this message translates to:
  /// **'Capture & send for checking'**
  String get scannerCaptureAction;

  /// No description provided for @scannerNeedsCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Scan the code on the seller\'s tag first, then take a photo to compare against it.'**
  String get scannerNeedsCodeHint;

  /// No description provided for @scannerLocalAiFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not run the on-device AI model. Please retake a clearer photo or restart the app.'**
  String get scannerLocalAiFailed;

  /// No description provided for @scannerCaptureFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not take the photo. Please try again.'**
  String get scannerCaptureFailed;

  /// No description provided for @scannerStatusVerifying.
  ///
  /// In en, this message translates to:
  /// **'Checking counter location...'**
  String get scannerStatusVerifying;

  /// No description provided for @scannerStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to verify product'**
  String get scannerStatusReady;

  /// No description provided for @scannerOverlayVerifying.
  ///
  /// In en, this message translates to:
  /// **'Checking product...'**
  String get scannerOverlayVerifying;

  /// No description provided for @accountDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get accountDarkMode;

  /// Label for the language selection setting.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get accountLanguage;

  /// Vietnamese language name.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVietnamese;

  /// English language name.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Tooltip or header for language picker.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get languageSelect;

  /// Confirmation when language changes.
  ///
  /// In en, this message translates to:
  /// **'Language changed to {language}'**
  String languageChanged(Object language);

  /// No description provided for @accountEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get accountEditProfile;

  /// No description provided for @accountHelpAndSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get accountHelpAndSupport;

  /// No description provided for @accountSaveProfileChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get accountSaveProfileChanges;

  /// No description provided for @accountHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get accountHelpTitle;

  /// No description provided for @accountHelpScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan products'**
  String get accountHelpScanTitle;

  /// No description provided for @accountHelpScanBody.
  ///
  /// In en, this message translates to:
  /// **'Capture products and QR codes to verify recorded data.'**
  String get accountHelpScanBody;

  /// No description provided for @accountHelpStoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Stores'**
  String get accountHelpStoreTitle;

  /// No description provided for @accountHelpStoreBody.
  ///
  /// In en, this message translates to:
  /// **'Browse stores, ratings, and recent products.'**
  String get accountHelpStoreBody;

  /// No description provided for @accountHelpContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get accountHelpContactTitle;

  /// No description provided for @accountHelpContactBody.
  ///
  /// In en, this message translates to:
  /// **'Email support@vngrocery.local when you need help.'**
  String get accountHelpContactBody;

  /// No description provided for @commonBuyer.
  ///
  /// In en, this message translates to:
  /// **'Buyer'**
  String get commonBuyer;

  /// No description provided for @commonSeller.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get commonSeller;

  /// No description provided for @accountSellerModeBody.
  ///
  /// In en, this message translates to:
  /// **'Seller mode: manage store, products, and pledges.'**
  String get accountSellerModeBody;

  /// No description provided for @accountBuyerModeBody.
  ///
  /// In en, this message translates to:
  /// **'Buyer mode: explore, scan codes, and check products.'**
  String get accountBuyerModeBody;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello,'**
  String get homeGreeting;

  /// No description provided for @homeLocationDistrict1.
  ///
  /// In en, this message translates to:
  /// **'District 1'**
  String get homeLocationDistrict1;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search stores, products...'**
  String get homeSearchHint;

  /// No description provided for @homeScanHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Check against recorded data'**
  String get homeScanHeroBody;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get homeCategoriesTitle;

  /// No description provided for @homeCategoryPork.
  ///
  /// In en, this message translates to:
  /// **'Pork'**
  String get homeCategoryPork;

  /// No description provided for @homeCategoryBeef.
  ///
  /// In en, this message translates to:
  /// **'Beef'**
  String get homeCategoryBeef;

  /// No description provided for @homeCategoryPoultry.
  ///
  /// In en, this message translates to:
  /// **'Poultry'**
  String get homeCategoryPoultry;

  /// No description provided for @homeCategorySeafood.
  ///
  /// In en, this message translates to:
  /// **'Seafood'**
  String get homeCategorySeafood;

  /// No description provided for @homeTopRatedStoresTitle.
  ///
  /// In en, this message translates to:
  /// **'Top-rated stores'**
  String get homeTopRatedStoresTitle;

  /// No description provided for @homeRecentChecksTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently checked products'**
  String get homeRecentChecksTitle;

  /// No description provided for @homeShopRatingValue.
  ///
  /// In en, this message translates to:
  /// **' {rating}'**
  String homeShopRatingValue(Object rating);

  /// No description provided for @homeShopReviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String homeShopReviewCount(Object count);

  /// No description provided for @aiFreshnessTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit check photo'**
  String get aiFreshnessTitle;

  /// No description provided for @aiFreshnessHeading.
  ///
  /// In en, this message translates to:
  /// **'Take a product photo at the counter'**
  String get aiFreshnessHeading;

  /// No description provided for @aiFreshnessBody.
  ///
  /// In en, this message translates to:
  /// **'This photo helps compare with recently recorded information.'**
  String get aiFreshnessBody;

  /// No description provided for @aiFreshnessAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Comparing with latest data...'**
  String get aiFreshnessAnalyzing;

  /// No description provided for @aiFreshnessAction.
  ///
  /// In en, this message translates to:
  /// **'Take photo & check'**
  String get aiFreshnessAction;

  /// No description provided for @pledgeOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Seller overview'**
  String get pledgeOverviewTitle;

  /// No description provided for @pledgeOverviewMetricsTitle.
  ///
  /// In en, this message translates to:
  /// **'Store metrics'**
  String get pledgeOverviewMetricsTitle;

  /// No description provided for @pledgeOverviewHint.
  ///
  /// In en, this message translates to:
  /// **'Shoot in good light so the score is stable. Each record is anchored on the blockchain.'**
  String get pledgeOverviewHint;

  /// No description provided for @voucherWalletTitle.
  ///
  /// In en, this message translates to:
  /// **'Voucher wallet'**
  String get voucherWalletTitle;

  /// No description provided for @voucherWalletAddManualTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add manually'**
  String get voucherWalletAddManualTooltip;

  /// No description provided for @qrLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Product QR code'**
  String get qrLabelTitle;

  /// No description provided for @qrLabelCopied.
  ///
  /// In en, this message translates to:
  /// **'QR label content copied'**
  String get qrLabelCopied;

  /// No description provided for @splashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check prices and products near you'**
  String get splashSubtitle;

  /// No description provided for @splashFootnote.
  ///
  /// In en, this message translates to:
  /// **'Data from store counters and the community'**
  String get splashFootnote;

  /// No description provided for @voucherWalletUsableCount.
  ///
  /// In en, this message translates to:
  /// **'{count} vouchers ready to use'**
  String voucherWalletUsableCount(Object count);

  /// No description provided for @voucherWalletTotalCount.
  ///
  /// In en, this message translates to:
  /// **'{count} vouchers in wallet'**
  String voucherWalletTotalCount(Object count);

  /// No description provided for @voucherWalletEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching vouchers yet'**
  String get voucherWalletEmptyTitle;

  /// No description provided for @voucherWalletEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Scan products, enter a code, or add vouchers manually to save them here.'**
  String get voucherWalletEmptyBody;

  /// No description provided for @voucherWalletSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your vouchers'**
  String get voucherWalletSectionTitle;

  /// No description provided for @voucherWalletShowUsed.
  ///
  /// In en, this message translates to:
  /// **'Show used'**
  String get voucherWalletShowUsed;

  /// No description provided for @voucherCodeLabelInline.
  ///
  /// In en, this message translates to:
  /// **'Code: {code}'**
  String voucherCodeLabelInline(Object code);

  /// No description provided for @manualVoucherTitle.
  ///
  /// In en, this message translates to:
  /// **'Add manual voucher'**
  String get manualVoucherTitle;

  /// No description provided for @manualVoucherSaved.
  ///
  /// In en, this message translates to:
  /// **'Manual voucher added to wallet'**
  String get manualVoucherSaved;

  /// No description provided for @manualVoucherNotice.
  ///
  /// In en, this message translates to:
  /// **'Manual vouchers are details you enter yourself to save and use directly at the stall. This content has not been verified by the store, so please confirm usage conditions at the counter.'**
  String get manualVoucherNotice;

  /// No description provided for @manualVoucherShopLabel.
  ///
  /// In en, this message translates to:
  /// **'Applicable store'**
  String get manualVoucherShopLabel;

  /// No description provided for @manualVoucherScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get manualVoucherScanQr;

  /// No description provided for @manualVoucherScanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get manualVoucherScanBarcode;

  /// No description provided for @manualVoucherCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Voucher code'**
  String get manualVoucherCodeLabel;

  /// No description provided for @manualVoucherCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter voucher code'**
  String get manualVoucherCodeRequired;

  /// No description provided for @manualVoucherTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference title'**
  String get manualVoucherTitleLabel;

  /// No description provided for @manualVoucherTitleHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. 20% off weekend meat purchase'**
  String get manualVoucherTitleHint;

  /// No description provided for @manualVoucherNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Your notes'**
  String get manualVoucherNoteLabel;

  /// No description provided for @manualVoucherNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Usage conditions, where you got the code, checkout notes...'**
  String get manualVoucherNoteHint;

  /// No description provided for @manualVoucherExpiryLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get manualVoucherExpiryLabel;

  /// No description provided for @manualVoucherChangeDate.
  ///
  /// In en, this message translates to:
  /// **'Change date'**
  String get manualVoucherChangeDate;

  /// No description provided for @manualVoucherSaveToWallet.
  ///
  /// In en, this message translates to:
  /// **'Save to wallet'**
  String get manualVoucherSaveToWallet;

  /// No description provided for @storeDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Store details'**
  String get storeDetailTitle;

  /// No description provided for @storeDetailRecentCheckedProducts.
  ///
  /// In en, this message translates to:
  /// **'Recently checked products'**
  String get storeDetailRecentCheckedProducts;

  /// No description provided for @storeDetailCopied.
  ///
  /// In en, this message translates to:
  /// **'Store details copied'**
  String get storeDetailCopied;

  /// No description provided for @storeDetailNoReceipt.
  ///
  /// In en, this message translates to:
  /// **'This store has no product receipt yet'**
  String get storeDetailNoReceipt;

  /// No description provided for @storeDetailLatestReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently verified product'**
  String get storeDetailLatestReceiptTitle;

  /// No description provided for @storeDetailLatestReceiptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt available in history'**
  String get storeDetailLatestReceiptSubtitle;

  /// No description provided for @storeDetailViewReceipt.
  ///
  /// In en, this message translates to:
  /// **'View receipt'**
  String get storeDetailViewReceipt;

  /// No description provided for @storeDetailProductsTab.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get storeDetailProductsTab;

  /// No description provided for @storeDetailReviewsTab.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get storeDetailReviewsTab;

  /// No description provided for @storeDetailWriteReview.
  ///
  /// In en, this message translates to:
  /// **'Write review'**
  String get storeDetailWriteReview;

  /// No description provided for @storeShareSummary.
  ///
  /// In en, this message translates to:
  /// **'{rating} rating points - {reviewCount} reviews'**
  String storeShareSummary(Object rating, Object reviewCount);

  /// No description provided for @storeProductShopLabel.
  ///
  /// In en, this message translates to:
  /// **'Store: {shopId}'**
  String storeProductShopLabel(Object shopId);

  /// No description provided for @storeProductScore.
  ///
  /// In en, this message translates to:
  /// **'{score} points'**
  String storeProductScore(Object score);

  /// No description provided for @productDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Product details'**
  String get productDetailTitle;

  /// No description provided for @productDetailAddedToCart.
  ///
  /// In en, this message translates to:
  /// **'Added {productName}'**
  String productDetailAddedToCart(Object productName);

  /// No description provided for @productDetailAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to list'**
  String get productDetailAddToCart;

  /// No description provided for @productDetailCounterImage.
  ///
  /// In en, this message translates to:
  /// **'Counter image'**
  String get productDetailCounterImage;

  /// No description provided for @productDetailPricePerKg.
  ///
  /// In en, this message translates to:
  /// **'Price: {price} /kg'**
  String productDetailPricePerKg(Object price);

  /// No description provided for @productDetailLatestScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'LATEST SCORE'**
  String get productDetailLatestScoreTitle;

  /// No description provided for @productDetailLatestScoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Based on recorded images and product details'**
  String get productDetailLatestScoreSubtitle;

  /// No description provided for @productDetailCheckAction.
  ///
  /// In en, this message translates to:
  /// **'Submit product photo for review'**
  String get productDetailCheckAction;

  /// No description provided for @productDetailCheckActionHint.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the price board or product to compare with the latest recorded data.'**
  String get productDetailCheckActionHint;

  /// No description provided for @productDetailSpecsTitle.
  ///
  /// In en, this message translates to:
  /// **'Product information'**
  String get productDetailSpecsTitle;

  /// No description provided for @productDetailDescriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Product description'**
  String get productDetailDescriptionTitle;

  /// No description provided for @productDetailDescriptionExpand.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get productDetailDescriptionExpand;

  /// No description provided for @productDetailDescriptionCollapse.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get productDetailDescriptionCollapse;

  /// No description provided for @productDetailCounterInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Counter information'**
  String get productDetailCounterInfoTitle;

  /// No description provided for @productDetailShopCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Store code'**
  String get productDetailShopCodeLabel;

  /// No description provided for @productDetailFreshnessNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Product note'**
  String get productDetailFreshnessNoteLabel;

  /// No description provided for @productDetailViewStoreInfo.
  ///
  /// In en, this message translates to:
  /// **'View store details'**
  String get productDetailViewStoreInfo;

  /// No description provided for @productCertificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Certifications'**
  String get productCertificationsTitle;

  /// No description provided for @productCertificationsPendingNote.
  ///
  /// In en, this message translates to:
  /// **'Awaiting review — not verified yet.'**
  String get productCertificationsPendingNote;

  /// No description provided for @productCertificationsExpiredNote.
  ///
  /// In en, this message translates to:
  /// **'This certificate has expired.'**
  String get productCertificationsExpiredNote;

  /// No description provided for @productCertificationsIssuer.
  ///
  /// In en, this message translates to:
  /// **'Issued by {issuer}'**
  String productCertificationsIssuer(String issuer);

  /// No description provided for @productCertificationsNumber.
  ///
  /// In en, this message translates to:
  /// **'No. {number}'**
  String productCertificationsNumber(String number);

  /// No description provided for @productCertificationsValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String productCertificationsValidUntil(String date);

  /// No description provided for @productCertificationsOcopStars.
  ///
  /// In en, this message translates to:
  /// **'OCOP {stars} star'**
  String productCertificationsOcopStars(int stars);

  /// No description provided for @productCertKindOcop.
  ///
  /// In en, this message translates to:
  /// **'OCOP'**
  String get productCertKindOcop;

  /// No description provided for @productCertKindVietgap.
  ///
  /// In en, this message translates to:
  /// **'VietGAP'**
  String get productCertKindVietgap;

  /// No description provided for @productCertKindGlobalgap.
  ///
  /// In en, this message translates to:
  /// **'GlobalG.A.P.'**
  String get productCertKindGlobalgap;

  /// No description provided for @productCertKindOrganic.
  ///
  /// In en, this message translates to:
  /// **'Organic'**
  String get productCertKindOrganic;

  /// No description provided for @productCertKindHaccp.
  ///
  /// In en, this message translates to:
  /// **'HACCP'**
  String get productCertKindHaccp;

  /// No description provided for @productCertKindOther.
  ///
  /// In en, this message translates to:
  /// **'Certification'**
  String get productCertKindOther;

  /// No description provided for @productMediaTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo clips'**
  String get productMediaTitle;

  /// No description provided for @productMediaVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get productMediaVideo;

  /// No description provided for @productMediaAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get productMediaAudio;

  /// No description provided for @productMediaUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This clip could not be played.'**
  String get productMediaUnavailable;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Store review'**
  String get reviewTitle;

  /// No description provided for @reviewIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'How was your experience?'**
  String get reviewIntroTitle;

  /// No description provided for @reviewIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Your review helps the community choose better products.'**
  String get reviewIntroBody;

  /// No description provided for @reviewCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your comments here...'**
  String get reviewCommentHint;

  /// Shown after attaching a review photo.
  ///
  /// In en, this message translates to:
  /// **'Photo attached'**
  String get reviewPhotoAttached;

  /// No description provided for @reviewPhotoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get reviewPhotoAdd;

  /// No description provided for @reviewSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit review'**
  String get reviewSubmit;

  /// Submit button when the reader has already reviewed this shop, so sending replaces their previous review rather than adding a second one.
  ///
  /// In en, this message translates to:
  /// **'Update review'**
  String get reviewUpdate;

  /// Shown when a review is resent before the server's cooldown is over. The wait comes from the server.
  ///
  /// In en, this message translates to:
  /// **'You just reviewed this shop. You can change it in {hours} hours.'**
  String reviewCooldownNotice(int hours);

  /// No description provided for @reviewSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Review submitted. Thank you!'**
  String get reviewSubmitted;

  /// No description provided for @reviewSubmittedWithPhoto.
  ///
  /// In en, this message translates to:
  /// **'Review with photo submitted. Thank you!'**
  String get reviewSubmittedWithPhoto;

  /// No description provided for @scoreBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get scoreBadgeLabel;

  /// No description provided for @voucherManualBadge.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get voucherManualBadge;

  /// No description provided for @voucherUseTitle.
  ///
  /// In en, this message translates to:
  /// **'Use voucher'**
  String get voucherUseTitle;

  /// No description provided for @voucherManualUseWarning.
  ///
  /// In en, this message translates to:
  /// **'This voucher information was entered manually and has not been verified by the store. Please re-check the conditions at the stall before using it.'**
  String get voucherManualUseWarning;

  /// No description provided for @voucherUsed.
  ///
  /// In en, this message translates to:
  /// **'Voucher used'**
  String get voucherUsed;

  /// No description provided for @voucherMarkUsed.
  ///
  /// In en, this message translates to:
  /// **'Mark as used'**
  String get voucherMarkUsed;

  /// No description provided for @voucherViewStore.
  ///
  /// In en, this message translates to:
  /// **'View applicable store'**
  String get voucherViewStore;

  /// No description provided for @voucherConfirmUseTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm voucher use'**
  String get voucherConfirmUseTitle;

  /// No description provided for @voucherConfirmUseBody.
  ///
  /// In en, this message translates to:
  /// **'A voucher can only be used once. After confirmation, it will move to the used state.'**
  String get voucherConfirmUseBody;

  /// No description provided for @voucherMarkedUsed.
  ///
  /// In en, this message translates to:
  /// **'Voucher marked as used'**
  String get voucherMarkedUsed;

  /// No description provided for @voucherUsageConditions.
  ///
  /// In en, this message translates to:
  /// **'Usage conditions'**
  String get voucherUsageConditions;

  /// No description provided for @voucherRuleStore.
  ///
  /// In en, this message translates to:
  /// **'Only valid at {shopName}'**
  String voucherRuleStore(Object shopName);

  /// No description provided for @voucherRuleMinSpend.
  ///
  /// In en, this message translates to:
  /// **'Spend from {amount}'**
  String voucherRuleMinSpend(Object amount);

  /// Trust badge label when the pledge hash matches the on-chain record.
  ///
  /// In en, this message translates to:
  /// **'Verified on blockchain'**
  String get trustProofVerifiedLabel;

  /// Trust badge label while the hash is still being anchored.
  ///
  /// In en, this message translates to:
  /// **'Anchoring to blockchain'**
  String get trustProofPendingLabel;

  /// Trust badge label when the stored hash disagrees with the chain.
  ///
  /// In en, this message translates to:
  /// **'Mismatch detected'**
  String get trustProofWarningLabel;

  /// Trust badge label when the pledge has been revoked.
  ///
  /// In en, this message translates to:
  /// **'Pledge revoked'**
  String get trustProofRevokedLabel;

  /// Trust badge label when the proof could not be resolved.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet'**
  String get trustProofUnknownLabel;

  /// Explanation shown with the verified badge.
  ///
  /// In en, this message translates to:
  /// **'The freshness pledge was anchored on the blockchain and still matches.'**
  String get trustProofVerifiedSummary;

  /// Explanation shown with the pending badge.
  ///
  /// In en, this message translates to:
  /// **'The pledge was created but has not finished anchoring yet.'**
  String get trustProofPendingSummary;

  /// Explanation shown with the warning badge.
  ///
  /// In en, this message translates to:
  /// **'The stored data no longer matches the record on the blockchain.'**
  String get trustProofWarningSummary;

  /// Explanation shown with the revoked badge.
  ///
  /// In en, this message translates to:
  /// **'This pledge was withdrawn and should no longer be trusted.'**
  String get trustProofRevokedSummary;

  /// Explanation shown with the neutral badge.
  ///
  /// In en, this message translates to:
  /// **'The blockchain record for this pledge could not be checked.'**
  String get trustProofUnknownSummary;

  /// Trust grade band for scores 85 and above.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get trustGradeExcellent;

  /// Trust grade band for scores 70 to 84.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get trustGradeGood;

  /// Trust grade band for scores 55 to 69.
  ///
  /// In en, this message translates to:
  /// **'Needs watching'**
  String get trustGradeWatch;

  /// Trust grade band for scores below 55.
  ///
  /// In en, this message translates to:
  /// **'Risky'**
  String get trustGradeRisk;

  /// Heading of the trust score card.
  ///
  /// In en, this message translates to:
  /// **'Trust score'**
  String get trustScoreTitle;

  /// Shown instead of a score when the shop has no signal.
  ///
  /// In en, this message translates to:
  /// **'Not enough data to rate this shop yet.'**
  String get trustScoreNoData;

  /// Heading above the sub-score bars.
  ///
  /// In en, this message translates to:
  /// **'How this score is made up'**
  String get trustScoreBreakdown;

  /// Heading above the reason list.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get trustScoreReasons;

  /// Footnote naming the server formula version.
  ///
  /// In en, this message translates to:
  /// **'Formula {version}'**
  String trustScoreFormula(Object version);

  /// Sub-score name.
  ///
  /// In en, this message translates to:
  /// **'Seller pledges'**
  String get trustComponentPledge;

  /// Sub-score name.
  ///
  /// In en, this message translates to:
  /// **'Customer reviews'**
  String get trustComponentReview;

  /// Sub-score name.
  ///
  /// In en, this message translates to:
  /// **'Buyer checks'**
  String get trustComponentBuyerCheck;

  /// Sub-score name.
  ///
  /// In en, this message translates to:
  /// **'Consistency'**
  String get trustComponentConsistency;

  /// Sub-score name.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get trustComponentRecency;

  /// Sub-score name.
  ///
  /// In en, this message translates to:
  /// **'Signal coverage'**
  String get trustComponentCoverage;

  /// Reason code partial_trust_data.
  ///
  /// In en, this message translates to:
  /// **'Only part of the trust data is available'**
  String get trustReasonPartialTrustData;

  /// Reason code no_customer_reviews.
  ///
  /// In en, this message translates to:
  /// **'No customer reviews yet'**
  String get trustReasonNoCustomerReviews;

  /// Reason code no_buyer_checks.
  ///
  /// In en, this message translates to:
  /// **'No buyer has verified a product yet'**
  String get trustReasonNoBuyerChecks;

  /// Reason code no_eligible_buyer_checks.
  ///
  /// In en, this message translates to:
  /// **'No buyer check counted towards the score'**
  String get trustReasonNoEligibleBuyerChecks;

  /// Reason code buyer_checks_confirmed.
  ///
  /// In en, this message translates to:
  /// **'Buyer checks confirmed the seller pledges'**
  String get trustReasonBuyerChecksConfirmed;

  /// Reason code buyer_checks_high_risk.
  ///
  /// In en, this message translates to:
  /// **'Buyer checks flagged a high risk'**
  String get trustReasonBuyerChecksHighRisk;

  /// Reason code buyer_checks_show_consistency_issues.
  ///
  /// In en, this message translates to:
  /// **'Buyer checks disagree with the pledges'**
  String get trustReasonBuyerChecksConsistencyIssues;

  /// Reason code duplicate_buyer_checks_discounted.
  ///
  /// In en, this message translates to:
  /// **'Duplicate buyer checks were discounted'**
  String get trustReasonDuplicateBuyerChecks;

  /// Reason code pledges_consistent_with_buyer_checks.
  ///
  /// In en, this message translates to:
  /// **'Pledges are consistent with buyer checks'**
  String get trustReasonPledgesConsistent;

  /// Reason code limited_consistency_data.
  ///
  /// In en, this message translates to:
  /// **'Not enough data to judge consistency'**
  String get trustReasonLimitedConsistencyData;

  /// Reason code no_consistency_signals.
  ///
  /// In en, this message translates to:
  /// **'No consistency signals available'**
  String get trustReasonNoConsistencySignals;

  /// Reason code limited_signal_coverage.
  ///
  /// In en, this message translates to:
  /// **'Trust signals cover only a few products'**
  String get trustReasonLimitedSignalCoverage;

  /// Reason code recent_activity_available.
  ///
  /// In en, this message translates to:
  /// **'The shop has been active recently'**
  String get trustReasonRecentActivity;

  /// Reason code no_recent_activity.
  ///
  /// In en, this message translates to:
  /// **'No recent activity from this shop'**
  String get trustReasonNoRecentActivity;

  /// Reason code no_pledge.
  ///
  /// In en, this message translates to:
  /// **'This product has no freshness pledge'**
  String get trustReasonNoPledge;

  /// Reason code no_seller_pledges.
  ///
  /// In en, this message translates to:
  /// **'The seller has not made any pledge yet'**
  String get trustReasonNoSellerPledges;

  /// Reason code some_pledges_low_confidence.
  ///
  /// In en, this message translates to:
  /// **'Some pledges have low confidence'**
  String get trustReasonSomePledgesLowConfidence;

  /// Title of the blockchain proof screen.
  ///
  /// In en, this message translates to:
  /// **'Blockchain certificate'**
  String get blockchainProofTitle;

  /// Label for the pledge id row.
  ///
  /// In en, this message translates to:
  /// **'Pledge'**
  String get blockchainProofPledge;

  /// Label for the on-chain transaction hash.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get blockchainProofTxHash;

  /// Label for the block number.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockchainProofBlock;

  /// Label for the pledge data hash.
  ///
  /// In en, this message translates to:
  /// **'Data hash'**
  String get blockchainProofDataHash;

  /// Label for the anchoring timestamp.
  ///
  /// In en, this message translates to:
  /// **'Anchored at'**
  String get blockchainProofAnchoredAt;

  /// Label for the on-chain match row.
  ///
  /// In en, this message translates to:
  /// **'Hash matches the chain'**
  String get blockchainProofMatch;

  /// Affirmative value.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get blockchainProofYes;

  /// Negative value.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get blockchainProofNo;

  /// Shown when nothing has been anchored yet.
  ///
  /// In en, this message translates to:
  /// **'This pledge has no record on the blockchain yet.'**
  String get blockchainProofNoRecord;

  /// Button that reloads the proof.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get blockchainProofRefresh;

  /// Snackbar after copying a value.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get blockchainProofCopied;

  /// Hint under the certificate rows.
  ///
  /// In en, this message translates to:
  /// **'Tap a value to copy it'**
  String get blockchainProofCopyHint;

  /// Label for the pledged score row.
  ///
  /// In en, this message translates to:
  /// **'Pledged freshness'**
  String get blockchainProofScore;

  /// Heading of the comparison card.
  ///
  /// In en, this message translates to:
  /// **'Pledge vs. what we measured'**
  String get buyerCheckCompareTitle;

  /// Label for the pledged score.
  ///
  /// In en, this message translates to:
  /// **'Seller pledged'**
  String get buyerCheckPledged;

  /// Label for the measured score.
  ///
  /// In en, this message translates to:
  /// **'Measured now'**
  String get buyerCheckMeasured;

  /// Label for the score difference.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get buyerCheckDelta;

  /// Label for the category match row.
  ///
  /// In en, this message translates to:
  /// **'Product type matches'**
  String get buyerCheckCategoryMatch;

  /// Shown when the check had no pledge.
  ///
  /// In en, this message translates to:
  /// **'This product has no pledge to compare against.'**
  String get buyerCheckNoPledge;

  /// Shown when the server marks the check trusted.
  ///
  /// In en, this message translates to:
  /// **'Consistent with the pledge'**
  String get buyerCheckTrusted;

  /// Shown when the check is not trusted.
  ///
  /// In en, this message translates to:
  /// **'Does not match the pledge'**
  String get buyerCheckNotTrusted;

  /// Footnote with the model confidence.
  ///
  /// In en, this message translates to:
  /// **'AI confidence {percent}%'**
  String buyerCheckConfidence(Object percent);

  /// Title of the QR scanner screen.
  ///
  /// In en, this message translates to:
  /// **'Scan bundle code'**
  String get qrScanTitle;

  /// Instruction under the scan frame.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the code on the label'**
  String get qrScanHint;

  /// Shown when the scanned code is unrelated.
  ///
  /// In en, this message translates to:
  /// **'This is not a VnGrocery code'**
  String get qrScanNotOurCode;

  /// Shown when the token exp has passed.
  ///
  /// In en, this message translates to:
  /// **'This code has expired, ask the seller for a new label'**
  String get qrScanExpired;

  /// Shown for an unknown qrVersion.
  ///
  /// In en, this message translates to:
  /// **'This code needs a newer app version'**
  String get qrScanUnsupported;

  /// Shown when the scanner fails to start.
  ///
  /// In en, this message translates to:
  /// **'Cannot open the camera'**
  String get qrScanCameraError;

  /// Shown while the buyer check runs.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get qrScanChecking;

  /// Shown when the buyer check quota is used up. The wait comes from the server.
  ///
  /// In en, this message translates to:
  /// **'You have checked a lot in a short time. Try again in {minutes} minutes.'**
  String buyerCheckErrorRateLimited(int minutes);

  /// Shown when the buyer check could not be sent at all.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection and try again.'**
  String get buyerCheckErrorNetwork;

  /// Fallback for a buyer check the app cannot explain.
  ///
  /// In en, this message translates to:
  /// **'Could not check this code. Please try again.'**
  String get buyerCheckErrorGeneric;

  /// Shown when a scanned crate label resolves to nothing.
  ///
  /// In en, this message translates to:
  /// **'No such lot code. The label may be old or misprinted.'**
  String get lotNotFound;

  /// Shown when the lot lookup could not reach the server.
  ///
  /// In en, this message translates to:
  /// **'Could not look up the lot code. Check your connection and try again.'**
  String get lotLookupFailed;

  /// Hands the rendered label image to the system share sheet.
  ///
  /// In en, this message translates to:
  /// **'Save / print label'**
  String get qrLabelExportAction;

  /// Shown while the label image is being produced.
  ///
  /// In en, this message translates to:
  /// **'Rendering the label...'**
  String get qrLabelExporting;

  /// Shown when rendering or sharing the label failed.
  ///
  /// In en, this message translates to:
  /// **'Could not export the label image. Please try again.'**
  String get qrLabelExportFailed;

  /// Heading of the card showing the pledge behind a scanned crate label.
  ///
  /// In en, this message translates to:
  /// **'THE LOT YOU SCANNED'**
  String get scannedLotTitle;

  /// When the seller committed the scanned lot.
  ///
  /// In en, this message translates to:
  /// **'Recorded by the seller on {date}'**
  String scannedLotCommitted(String date);

  /// Opens the sheet where a buyer scores the produce themselves.
  ///
  /// In en, this message translates to:
  /// **'Rate freshness'**
  String get freshnessReportAction;

  /// Title of the buyer self-scoring sheet.
  ///
  /// In en, this message translates to:
  /// **'How was the produce?'**
  String get freshnessReportTitle;

  /// States that the score is unverified, so it is not mistaken for the pledge score.
  ///
  /// In en, this message translates to:
  /// **'Buyer self-reported. This is your impression, not an inspection result.'**
  String get freshnessReportSelfReportedNote;

  /// No description provided for @freshnessModeTitle.
  ///
  /// In en, this message translates to:
  /// **'How should this be scored?'**
  String get freshnessModeTitle;

  /// No description provided for @freshnessModeManual.
  ///
  /// In en, this message translates to:
  /// **'I score it myself'**
  String get freshnessModeManual;

  /// No description provided for @freshnessModeManualHint.
  ///
  /// In en, this message translates to:
  /// **'You set the number. Manual reports wait for admin review before being anchored on the blockchain.'**
  String get freshnessModeManualHint;

  /// No description provided for @freshnessModeDevice.
  ///
  /// In en, this message translates to:
  /// **'Let the AI on this phone score it'**
  String get freshnessModeDevice;

  /// No description provided for @freshnessModeDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'The ONNX model runs directly on your phone with zero server AI; verified scores are anchored to the blockchain.'**
  String get freshnessModeDeviceHint;

  /// No description provided for @freshnessModeDeviceRunning.
  ///
  /// In en, this message translates to:
  /// **'Scoring on this phone...'**
  String get freshnessModeDeviceRunning;

  /// No description provided for @freshnessModeDeviceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The on-device AI model could not run, so nothing was scored automatically. You can still score it yourself for review.'**
  String get freshnessModeDeviceUnavailable;

  /// No description provided for @freshnessModeDeviceNotFood.
  ///
  /// In en, this message translates to:
  /// **'The model does not see produce or meat in this photo, so it did not score it. Take it again, or score it yourself.'**
  String get freshnessModeDeviceNotFood;

  /// No description provided for @freshnessModeDeviceTooFar.
  ///
  /// In en, this message translates to:
  /// **'The produce fills too little of the frame for the model to judge. Move closer and take it again, or score it yourself.'**
  String get freshnessModeDeviceTooFar;

  /// No description provided for @freshnessReportDeviceScored.
  ///
  /// In en, this message translates to:
  /// **'Scored by the on-device ONNX model. You can still adjust the score before submitting and anchoring on chain.'**
  String get freshnessReportDeviceScored;

  /// No description provided for @freshnessReportDeviceConfidence.
  ///
  /// In en, this message translates to:
  /// **'Model confidence {percent}%'**
  String freshnessReportDeviceConfidence(String percent);

  /// Hint on the camera screen opened before the rating sheet.
  ///
  /// In en, this message translates to:
  /// **'Photograph the part of the goods you mean'**
  String get freshnessReportPhotoHint;

  /// Defect class: nothing wrong.
  ///
  /// In en, this message translates to:
  /// **'Fresh'**
  String get freshnessCategoryFresh;

  /// Defect class: knocked about.
  ///
  /// In en, this message translates to:
  /// **'Bruised'**
  String get freshnessCategoryBruised;

  /// Defect class: limp or dried out.
  ///
  /// In en, this message translates to:
  /// **'Wilted'**
  String get freshnessCategoryWilted;

  /// Defect class: not fit to eat.
  ///
  /// In en, this message translates to:
  /// **'Spoiled'**
  String get freshnessCategorySpoiled;

  /// Label of the optional comment field.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get freshnessReportCommentLabel;

  /// Example comment.
  ///
  /// In en, this message translates to:
  /// **'For example: bruised on one side, the rest is fresh'**
  String get freshnessReportCommentHint;

  /// Submits the self-reported score.
  ///
  /// In en, this message translates to:
  /// **'Send rating'**
  String get freshnessReportSubmit;

  /// Shown on the submit button while the report is in flight.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get freshnessReportSending;

  /// Confirms the report reached the server.
  ///
  /// In en, this message translates to:
  /// **'Your rating was recorded'**
  String get freshnessReportSent;

  /// Shown when the freshness report quota is used up. The wait comes from the server.
  ///
  /// In en, this message translates to:
  /// **'You have rated a lot in a short time. Try again in {minutes} minutes.'**
  String freshnessReportErrorRateLimited(int minutes);

  /// Shown when the report could not be sent at all.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection and try again.'**
  String get freshnessReportErrorNetwork;

  /// Fallback for a failed report the app cannot explain.
  ///
  /// In en, this message translates to:
  /// **'Could not send your rating. Please try again.'**
  String get freshnessReportErrorGeneric;

  /// Bottom navigation and side menu label.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Bottom navigation and side menu label.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// Bottom navigation and side menu label.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get navScanProducts;

  /// Bottom navigation and side menu label.
  ///
  /// In en, this message translates to:
  /// **'Stores'**
  String get navStores;

  /// Bottom navigation and side menu label.
  ///
  /// In en, this message translates to:
  /// **'Vouchers'**
  String get navVoucherWallet;

  /// Bottom navigation and side menu label.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// Bottom navigation and side menu label.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get navSellerOverview;

  /// Bottom navigation and side menu label.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get navSellerProducts;

  /// Bottom navigation and side menu label.
  ///
  /// In en, this message translates to:
  /// **'My store'**
  String get navSellerStore;

  /// Onboarding slide copy.
  ///
  /// In en, this message translates to:
  /// **'See the data behind a product'**
  String get onboardingTitle1;

  /// Onboarding slide copy.
  ///
  /// In en, this message translates to:
  /// **'Every product carries a freshness score and a clear record of its history.'**
  String get onboardingBody1;

  /// Onboarding slide copy.
  ///
  /// In en, this message translates to:
  /// **'Check it with a photo'**
  String get onboardingTitle2;

  /// Onboarding slide copy.
  ///
  /// In en, this message translates to:
  /// **'Scan the label or take a photo at the counter to compare with the latest record.'**
  String get onboardingBody2;

  /// Onboarding slide copy.
  ///
  /// In en, this message translates to:
  /// **'Decide with confidence'**
  String get onboardingTitle3;

  /// Onboarding slide copy.
  ///
  /// In en, this message translates to:
  /// **'Comparing is easier when the information comes from real recorded checks.'**
  String get onboardingBody3;

  /// Seller dashboard copy.
  ///
  /// In en, this message translates to:
  /// **'Store status'**
  String get sellerShopStatusTitle;

  /// Seller dashboard copy.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get sellerStatusLabel;

  /// Seller dashboard copy.
  ///
  /// In en, this message translates to:
  /// **'Total records'**
  String get sellerTotalRecords;

  /// Seller dashboard copy.
  ///
  /// In en, this message translates to:
  /// **'Latest receipt'**
  String get sellerLatestReceipt;

  /// Seller dashboard copy.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get sellerNone;

  /// Seller dashboard copy.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get sellerNeedsReview;

  /// Seller dashboard copy.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get sellerStable;

  /// Seller dashboard copy.
  ///
  /// In en, this message translates to:
  /// **'Record a product'**
  String get sellerAddRecordTitle;

  /// Seller dashboard copy.
  ///
  /// In en, this message translates to:
  /// **'Pick a product and save its details at the counter.'**
  String get sellerAddRecordBody;

  /// Seller dashboard copy.
  ///
  /// In en, this message translates to:
  /// **'Create a product before recording.'**
  String get sellerNeedProductFirst;

  /// Seller dashboard copy.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get sellerProductsLabel;

  /// No description provided for @sellerPickProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Which product\'s history?'**
  String get sellerPickProductTitle;

  /// No description provided for @sellerReceiptCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied receipt {code}'**
  String sellerReceiptCopied(Object code);

  /// No description provided for @sellerHistoryNeedsProduct.
  ///
  /// In en, this message translates to:
  /// **'History appears once there is a product.'**
  String get sellerHistoryNeedsProduct;

  /// Seller dashboard copy.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get sellerHistoryLabel;

  /// Seller dashboard copy.
  ///
  /// In en, this message translates to:
  /// **'Trust'**
  String get sellerTrustLabel;

  /// Seller dashboard copy.
  ///
  /// In en, this message translates to:
  /// **'Records today'**
  String get sellerRecordsToday;

  /// Seller dashboard copy.
  ///
  /// In en, this message translates to:
  /// **'Buyer alerts'**
  String get sellerBuyerAlerts;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Save {value}%'**
  String voucherDiscountPercent(Object value);

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Save {amount}'**
  String voucherDiscountAmount(Object amount);

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Manually entered'**
  String get voucherManualInfo;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'From {amount}'**
  String voucherMinSpendFrom(Object amount);

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get voucherExpiredLabel;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Usable'**
  String get voucherUsableLabel;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Ready to use'**
  String get voucherReadyLabel;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Based on what you entered'**
  String get voucherPerYourInput;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Your QR code is ready'**
  String get qrLabelReadyTitle;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Print it and stick it on the packaging.'**
  String get qrLabelReadyBody;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Record: {id}'**
  String qrLabelRecordId(Object id);

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Scan to check this product'**
  String get qrLabelScanHint;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get qrLabelBackHome;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Add to list'**
  String get homeAddToCart;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Added {name}'**
  String homeAddedToCart(Object name);

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Recently checked products'**
  String get homeRecentChecks;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Product timeline'**
  String get pledgeTimelineTitle;

  /// No description provided for @historyShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more'**
  String historyShowMore(Object count);

  /// No description provided for @historyShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get historyShowLess;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get pledgeHistoryEmpty;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Original receipt: {id}'**
  String pledgeOriginalReceipt(Object id);

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'No camera found'**
  String get scannerNoCamera;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Opening the camera...'**
  String get scannerOpeningCamera;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Confidence: {percent}%'**
  String scannerConfidence(Object percent);

  /// Short status chip for a used voucher.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get voucherUsedShort;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get navScanShort;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Data from counters and the community'**
  String get sideMenuFootnote;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get roleSeller;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Buyer'**
  String get roleBuyer;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get voucherBarcode;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Stores near you'**
  String get exploreNearbyTitle;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'View store'**
  String get exploreViewStore;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Find stores near you'**
  String get exploreSearchNearby;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Scan a valid pledge label before checking.'**
  String get buyerCheckScanFirst;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled'**
  String get authErrorAccountDeleted;

  /// No description provided for @authErrorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'That email is already registered'**
  String get authErrorEmailTaken;

  /// No description provided for @authErrorInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Check the email and password. Passwords need at least 8 characters.'**
  String get authErrorInvalidInput;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check the connection and try again.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Sign in failed. Please try again.'**
  String get authErrorGeneric;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Could not get a Google ID token'**
  String get authGoogleTokenError;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Record history'**
  String get pledgeHistoryTitle;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get scoreLabel;

  /// App copy.
  ///
  /// In en, this message translates to:
  /// **'VnGrocery Check\nRecord: {pledgeId}\nScan the code to check this product'**
  String qrLabelClipboard(Object pledgeId);

  /// Subtitle under the seller dashboard heading.
  ///
  /// In en, this message translates to:
  /// **'Seller mode'**
  String get sellerModeSubtitle;

  /// AI confidence readout.
  ///
  /// In en, this message translates to:
  /// **'Confidence: {percent}%'**
  String scannerConfidenceValue(Object percent);

  /// Label for the fresh_produce category key.
  ///
  /// In en, this message translates to:
  /// **'Fresh produce'**
  String get homeCategoryFreshProduce;

  /// Label for the meat category key.
  ///
  /// In en, this message translates to:
  /// **'Meat'**
  String get homeCategoryMeat;

  /// Label for the vegetables category key.
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get homeCategoryVegetables;

  /// Label for the fruit category key.
  ///
  /// In en, this message translates to:
  /// **'Fruit'**
  String get homeCategoryFruit;

  /// Shown when posting a review fails.
  ///
  /// In en, this message translates to:
  /// **'Could not send your review. Please try again.'**
  String get reviewSubmitFailed;

  /// Title of the shared camera screen.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get cameraCaptureTitle;

  /// Shutter button label.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get cameraCaptureAction;

  /// Hint on the pledge capture screen.
  ///
  /// In en, this message translates to:
  /// **'Frame the products you are recording'**
  String get pledgeCaptureHint;

  /// Hint on the review photo screen.
  ///
  /// In en, this message translates to:
  /// **'Take a photo to attach to your review'**
  String get reviewPhotoHint;

  /// Shown after removing a review photo.
  ///
  /// In en, this message translates to:
  /// **'Photo removed'**
  String get reviewPhotoRemoved;

  /// Hint on the product photo screen.
  ///
  /// In en, this message translates to:
  /// **'Photograph the product for the listing'**
  String get sellerProductImageHint;

  /// Shown after adding a product photo.
  ///
  /// In en, this message translates to:
  /// **'Photo added'**
  String get sellerProductImageAttached;

  /// Shown after scanning a voucher code.
  ///
  /// In en, this message translates to:
  /// **'Scanned a {format} code'**
  String manualVoucherCodeScanned(Object format);

  /// Copies the label details to the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy label details'**
  String get qrLabelCopyAction;

  /// No description provided for @authPasswordReset.
  ///
  /// In en, this message translates to:
  /// **'Password reset'**
  String get authPasswordReset;

  /// No description provided for @authPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get authPasswordChanged;

  /// Timeline entry title when the server sent none.
  ///
  /// In en, this message translates to:
  /// **'Freshness record'**
  String get pledgeHistoryDefaultTitle;

  /// Timeline entry subtitle built from the pledged score and category.
  ///
  /// In en, this message translates to:
  /// **'Score {score}/10 · {category}'**
  String pledgeHistoryScoreLine(Object score, Object category);

  /// Timeline subtitle when the pledge has a score but no category.
  ///
  /// In en, this message translates to:
  /// **'Score {score}/10'**
  String pledgeHistoryScoreOnly(Object score);

  /// Line of the copied QR label text.
  ///
  /// In en, this message translates to:
  /// **'Pledge ID: {pledgeId}'**
  String qrLabelClipboardPledge(Object pledgeId);

  /// Line of the copied QR label text.
  ///
  /// In en, this message translates to:
  /// **'Bundle ID: {bundleId}'**
  String qrLabelClipboardBundle(Object bundleId);

  /// Line of the copied QR label text.
  ///
  /// In en, this message translates to:
  /// **'Token: {token}'**
  String qrLabelClipboardToken(Object token);

  /// Author label when the server sends no reviewer name.
  ///
  /// In en, this message translates to:
  /// **'A shopper'**
  String get reviewAnonymousAuthor;

  /// Home tab empty and error states.
  ///
  /// In en, this message translates to:
  /// **'Could not load data'**
  String get homeLoadFailedTitle;

  /// Home tab empty and error states.
  ///
  /// In en, this message translates to:
  /// **'Check the connection to the server and try again.'**
  String get homeLoadFailedMessage;

  /// Home tab empty and error states.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get homeRetryAction;

  /// Home tab empty and error states.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get homeEmptyTitle;

  /// Home tab empty and error states.
  ///
  /// In en, this message translates to:
  /// **'Products appear here once sellers record their freshness.'**
  String get homeEmptyMessage;

  /// Location-aware home copy.
  ///
  /// In en, this message translates to:
  /// **'Turn on location'**
  String get homeLocationUnknown;

  /// Location-aware home copy.
  ///
  /// In en, this message translates to:
  /// **'Finding you…'**
  String get homeLocationSearching;

  /// Location-aware home copy.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get homeLocationNearby;

  /// Location-aware home copy.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to see the shops closest to you first.'**
  String get homeLocationOffHint;

  /// Location-aware home copy.
  ///
  /// In en, this message translates to:
  /// **'Allow location for this app in Settings.'**
  String get homeLocationBlockedHint;

  /// Location-aware home copy.
  ///
  /// In en, this message translates to:
  /// **'No shops near you'**
  String get homeNoShopNearbyTitle;

  /// Location-aware home copy.
  ///
  /// In en, this message translates to:
  /// **'Nothing found within 20 km of where you are.'**
  String get homeNoShopNearbyMessage;

  /// Map location states.
  ///
  /// In en, this message translates to:
  /// **'Finding where you are'**
  String get mapLocatingTitle;

  /// Map location states.
  ///
  /// In en, this message translates to:
  /// **'The map will open right where you are standing.'**
  String get mapLocatingMessage;

  /// Map location states.
  ///
  /// In en, this message translates to:
  /// **'No location yet — showing the shops on file.'**
  String get mapLocationUnavailable;

  /// Shown when the nearest shops are past the search radius.
  ///
  /// In en, this message translates to:
  /// **'No shops within 20 km. These are the closest there are.'**
  String get homeOutsideRangeNotice;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Posted {when}'**
  String productDetailPostedAt(Object when);

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Sold by {shop}'**
  String productDetailSoldBy(Object shop);

  /// No description provided for @productHistoryUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'The history could not be read'**
  String get productHistoryUnavailableTitle;

  /// No description provided for @productHistoryUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'This product\'s signed record could not be fetched. Check the connection and try again.'**
  String get productHistoryUnavailableBody;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Change history'**
  String get productHistoryTitle;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Every change is signed and chained by hash, and cannot be rewritten'**
  String get productHistorySubtitle;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Chain intact'**
  String get productHistoryVerified;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Chain shows signs of tampering'**
  String get productHistoryBroken;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Copied {sha}'**
  String productHistoryCopied(Object sha);

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Product created'**
  String get productHistoryActionCreated;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get productHistoryActionUpdated;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Taken off the shelf'**
  String get productHistoryActionDeleted;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Moderated'**
  String get productHistoryActionModerated;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'No changes have been recorded yet.'**
  String get productHistoryEmpty;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Price over {days} days'**
  String productPriceChartTitle(Object days);

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'The price has not moved in {days} days.'**
  String productPriceChartFlat(Object days);

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get productFieldPrice;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get productFieldName;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get productFieldDescription;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get productFieldCategory;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Freshness score'**
  String get productFieldFreshnessScore;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Freshness note'**
  String get productFieldFreshnessNote;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get productFieldStatus;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get productFieldTags;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get productFieldImages;

  /// Product detail history and price copy.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get productFieldCurrency;

  /// Recommendation section copy.
  ///
  /// In en, this message translates to:
  /// **'Suggested for you'**
  String get homeForYouTitle;

  /// Recommendation section copy.
  ///
  /// In en, this message translates to:
  /// **'Widely trusted'**
  String get homePopularTitle;

  /// Recommendation section copy.
  ///
  /// In en, this message translates to:
  /// **'From {count} things you have done'**
  String homeForYouBasis(Object count);

  /// Recommendation section copy.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded for you yet — these are the most trusted choices'**
  String get homePopularBasis;

  /// Recommendation section copy.
  ///
  /// In en, this message translates to:
  /// **'Matches the {category} you look at'**
  String recommendReasonCategory(Object category);

  /// Recommendation section copy.
  ///
  /// In en, this message translates to:
  /// **'A shop you reviewed'**
  String get recommendReasonShopRated;

  /// Recommendation section copy.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get recommendReasonNear;

  /// Recommendation section copy.
  ///
  /// In en, this message translates to:
  /// **'High trust score'**
  String get recommendReasonTrust;

  /// Recommendation section copy.
  ///
  /// In en, this message translates to:
  /// **'Well rated'**
  String get recommendReasonRated;

  /// Cross-shop price comparison copy.
  ///
  /// In en, this message translates to:
  /// **'Average price across shops'**
  String get marketPriceTitle;

  /// Cross-shop price comparison copy.
  ///
  /// In en, this message translates to:
  /// **'Averaged over {count} shops selling the same item'**
  String marketPriceBasis(Object count);

  /// Cross-shop price comparison copy.
  ///
  /// In en, this message translates to:
  /// **'{percent}% below average'**
  String marketPriceCheaper(Object percent);

  /// Cross-shop price comparison copy.
  ///
  /// In en, this message translates to:
  /// **'{percent}% above average'**
  String marketPriceDearer(Object percent);

  /// Cross-shop price comparison copy.
  ///
  /// In en, this message translates to:
  /// **'In line with the average'**
  String get marketPriceInline;

  /// Cross-shop price comparison copy.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get marketPriceAverageLabel;

  /// Cross-shop price comparison copy.
  ///
  /// In en, this message translates to:
  /// **'This shop'**
  String get marketPriceThisShopLabel;

  /// Cross-shop price comparison copy.
  ///
  /// In en, this message translates to:
  /// **'Lowest {low} · Highest {high}'**
  String marketPriceRange(Object low, Object high);

  /// No description provided for @sellerDashboardNoShopTitle.
  ///
  /// In en, this message translates to:
  /// **'This account has no shop yet'**
  String get sellerDashboardNoShopTitle;

  /// No description provided for @sellerDashboardNoShopBody.
  ///
  /// In en, this message translates to:
  /// **'Create a shop first, then you can add products and records.'**
  String get sellerDashboardNoShopBody;

  /// No description provided for @sellerDashboardNoShopAction.
  ///
  /// In en, this message translates to:
  /// **'Create a shop'**
  String get sellerDashboardNoShopAction;

  /// No description provided for @sellerShopSetupExit.
  ///
  /// In en, this message translates to:
  /// **'Exit, back to buyer'**
  String get sellerShopSetupExit;

  /// No description provided for @sellerOnboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Create your own shop'**
  String get sellerOnboardingTitle1;

  /// No description provided for @sellerOnboardingBody1.
  ///
  /// In en, this message translates to:
  /// **'Set a name, description, and address so buyers can find you.'**
  String get sellerOnboardingBody1;

  /// No description provided for @sellerOnboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'List products & transparent prices'**
  String get sellerOnboardingTitle2;

  /// No description provided for @sellerOnboardingBody2.
  ///
  /// In en, this message translates to:
  /// **'Update unit prices, real counter photos, and printable crate QR labels so shoppers verify freshness.'**
  String get sellerOnboardingBody2;

  /// No description provided for @sellerOnboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Build trust'**
  String get sellerOnboardingTitle3;

  /// No description provided for @sellerOnboardingBody3.
  ///
  /// In en, this message translates to:
  /// **'Reply to comments and keep your trust score healthy for smoother sales.'**
  String get sellerOnboardingBody3;

  /// No description provided for @sellerDashboardFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load the shop figures'**
  String get sellerDashboardFailedTitle;

  /// No description provided for @sellerDashboardFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check the connection and try again.'**
  String get sellerDashboardFailedBody;

  /// No description provided for @sellerShopSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the shop. Check the connection and try again.'**
  String get sellerShopSaveFailed;

  /// No description provided for @sellerShopLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load the shop details'**
  String get sellerShopLoadFailedTitle;

  /// No description provided for @sellerShopStateActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get sellerShopStateActive;

  /// No description provided for @sellerShopStateSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get sellerShopStateSuspended;

  /// No description provided for @sellerShopStateDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get sellerShopStateDeleted;

  /// No description provided for @sellerIntegrityLabel.
  ///
  /// In en, this message translates to:
  /// **'Integrity'**
  String get sellerIntegrityLabel;

  /// No description provided for @homeOfferPercent.
  ///
  /// In en, this message translates to:
  /// **'{value}% off'**
  String homeOfferPercent(int value);

  /// No description provided for @homeOfferAmount.
  ///
  /// In en, this message translates to:
  /// **'{value} off'**
  String homeOfferAmount(String value);

  /// No description provided for @homeOfferMinSpend.
  ///
  /// In en, this message translates to:
  /// **'Spend from {value}'**
  String homeOfferMinSpend(String value);

  /// No description provided for @homeOfferExpiry.
  ///
  /// In en, this message translates to:
  /// **'Until {value}'**
  String homeOfferExpiry(String value);

  /// No description provided for @homeOffersTitle.
  ///
  /// In en, this message translates to:
  /// **'Offers on now'**
  String get homeOffersTitle;

  /// No description provided for @homeRankedTitle.
  ///
  /// In en, this message translates to:
  /// **'Picked for you'**
  String get homeRankedTitle;

  /// No description provided for @homeRankedPopularTitle.
  ///
  /// In en, this message translates to:
  /// **'Products people look at'**
  String get homeRankedPopularTitle;

  /// No description provided for @homeSpotlightTitle.
  ///
  /// In en, this message translates to:
  /// **'Most looked at'**
  String get homeSpotlightTitle;

  /// No description provided for @homeFilterResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get homeFilterResults;

  /// No description provided for @homeFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'No product matches that.'**
  String get homeFilterEmpty;

  /// No description provided for @accountMyChecks.
  ///
  /// In en, this message translates to:
  /// **'Products I checked'**
  String get accountMyChecks;

  /// No description provided for @myChecksTitle.
  ///
  /// In en, this message translates to:
  /// **'Products I checked'**
  String get myChecksTitle;

  /// No description provided for @myChecksEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You have not checked anything yet'**
  String get myChecksEmptyTitle;

  /// No description provided for @myChecksEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Scan a product code at the stall and photograph the goods — every check is saved here.'**
  String get myChecksEmptyBody;

  /// No description provided for @myChecksEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Scan a product'**
  String get myChecksEmptyAction;

  /// No description provided for @myChecksFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your checks.'**
  String get myChecksFailed;

  /// No description provided for @myChecksScores.
  ///
  /// In en, this message translates to:
  /// **'Pledged {pledged} · Measured {actual}'**
  String myChecksScores(String pledged, String actual);

  /// No description provided for @myChecksNoPledge.
  ///
  /// In en, this message translates to:
  /// **'No pledge to compare against'**
  String get myChecksNoPledge;

  /// Badge on a check whose photo the server AI has not scored yet.
  ///
  /// In en, this message translates to:
  /// **'Awaiting review'**
  String get myChecksPendingBadge;

  /// Explains what an unscored check does and does not mean.
  ///
  /// In en, this message translates to:
  /// **'Photo saved and awaiting review. Does not count towards the shop\'s score yet.'**
  String get myChecksPendingBody;

  /// Title of the screen showing one of the reader's own checks in full.
  ///
  /// In en, this message translates to:
  /// **'Check details'**
  String get myCheckDetailTitle;

  /// Opens the product page for the check being read.
  ///
  /// In en, this message translates to:
  /// **'View product'**
  String get myCheckDetailViewProduct;

  /// Label for the lot code the check was made against.
  ///
  /// In en, this message translates to:
  /// **'Lot code'**
  String get myCheckDetailLot;

  /// Label for when the check was made.
  ///
  /// In en, this message translates to:
  /// **'Checked at'**
  String get myCheckDetailCheckedAt;

  /// Reason code awaiting_ai_review.
  ///
  /// In en, this message translates to:
  /// **'This check photo is awaiting review'**
  String get trustReasonAwaitingAiReview;

  /// Reason code category_mismatch.
  ///
  /// In en, this message translates to:
  /// **'The goods in the photo are not the category the seller recorded'**
  String get trustReasonCategoryMismatch;

  /// Reason code low_ai_confidence.
  ///
  /// In en, this message translates to:
  /// **'The AI was not confident enough reading this photo'**
  String get trustReasonLowAiConfidence;

  /// Reason code score_gap_high.
  ///
  /// In en, this message translates to:
  /// **'The measured score is far from what was pledged'**
  String get trustReasonScoreGapHigh;

  /// Reason code score_gap_warning.
  ///
  /// In en, this message translates to:
  /// **'The measured score is a little below what was pledged'**
  String get trustReasonScoreGapWarning;

  /// Reason code no_seller_pledge.
  ///
  /// In en, this message translates to:
  /// **'This lot has no seller pledge'**
  String get trustReasonNoSellerPledge;

  /// No description provided for @commonProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get commonProduct;

  /// No description provided for @accountMyActivity.
  ///
  /// In en, this message translates to:
  /// **'My activity'**
  String get accountMyActivity;

  /// No description provided for @verdictTrusted.
  ///
  /// In en, this message translates to:
  /// **'Matches the pledge'**
  String get verdictTrusted;

  /// No description provided for @verdictWarning.
  ///
  /// In en, this message translates to:
  /// **'Slightly off'**
  String get verdictWarning;

  /// No description provided for @verdictHighRisk.
  ///
  /// In en, this message translates to:
  /// **'Well off'**
  String get verdictHighRisk;

  /// No description provided for @verdictNoPledge.
  ///
  /// In en, this message translates to:
  /// **'No pledge yet'**
  String get verdictNoPledge;

  /// No description provided for @verdictUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unclear'**
  String get verdictUnknown;

  /// No description provided for @sellerProductEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get sellerProductEditTitle;

  /// No description provided for @sellerProductActionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get sellerProductActionEdit;

  /// No description provided for @sellerProductActionPublish.
  ///
  /// In en, this message translates to:
  /// **'Put on sale'**
  String get sellerProductActionPublish;

  /// No description provided for @sellerProductActionArchive.
  ///
  /// In en, this message translates to:
  /// **'Hide from the shop'**
  String get sellerProductActionArchive;

  /// No description provided for @sellerProductActionRepublish.
  ///
  /// In en, this message translates to:
  /// **'Sell again'**
  String get sellerProductActionRepublish;

  /// No description provided for @sellerProductActionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete product'**
  String get sellerProductActionDelete;

  /// No description provided for @sellerProductPublishHint.
  ///
  /// In en, this message translates to:
  /// **'For example: stock arrived, selling again'**
  String get sellerProductPublishHint;

  /// No description provided for @sellerProductArchiveHint.
  ///
  /// In en, this message translates to:
  /// **'For example: sold out, pausing sales'**
  String get sellerProductArchiveHint;

  /// No description provided for @sellerProductDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'For example: listed the wrong product'**
  String get sellerProductDeleteHint;

  /// No description provided for @sellerProductStatusChanged.
  ///
  /// In en, this message translates to:
  /// **'Status updated'**
  String get sellerProductStatusChanged;

  /// No description provided for @sellerProductStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'The status could not be changed'**
  String get sellerProductStatusFailed;

  /// No description provided for @sellerProductDeleted.
  ///
  /// In en, this message translates to:
  /// **'Product deleted'**
  String get sellerProductDeleted;

  /// No description provided for @sellerProductDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'The product could not be deleted'**
  String get sellerProductDeleteFailed;

  /// No description provided for @sellerProductUpdated.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get sellerProductUpdated;

  /// No description provided for @voucherSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Offers from this shop'**
  String get voucherSectionTitle;

  /// No description provided for @voucherClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get voucherClaim;

  /// No description provided for @voucherClaimed.
  ///
  /// In en, this message translates to:
  /// **'Claimed'**
  String get voucherClaimed;

  /// No description provided for @voucherSoldOut.
  ///
  /// In en, this message translates to:
  /// **'All gone'**
  String get voucherSoldOut;

  /// No description provided for @voucherClaimedOk.
  ///
  /// In en, this message translates to:
  /// **'Saved to your voucher wallet'**
  String get voucherClaimedOk;

  /// No description provided for @voucherClaimFailed.
  ///
  /// In en, this message translates to:
  /// **'The offer could not be claimed'**
  String get voucherClaimFailed;

  /// No description provided for @voucherGoneNow.
  ///
  /// In en, this message translates to:
  /// **'That offer has just run out or been stopped'**
  String get voucherGoneNow;

  /// No description provided for @voucherRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String voucherRemaining(int count);

  /// No description provided for @voucherUnlimited.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get voucherUnlimited;

  /// No description provided for @voucherEmpty.
  ///
  /// In en, this message translates to:
  /// **'This shop is not running any offers.'**
  String get voucherEmpty;

  /// No description provided for @voucherFailed.
  ///
  /// In en, this message translates to:
  /// **'The offers could not be loaded.'**
  String get voucherFailed;

  /// No description provided for @voucherCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New offer'**
  String get voucherCreateTitle;

  /// No description provided for @voucherCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create offer'**
  String get voucherCreateAction;

  /// No description provided for @voucherFieldCode.
  ///
  /// In en, this message translates to:
  /// **'Offer code'**
  String get voucherFieldCode;

  /// No description provided for @voucherFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Offer name'**
  String get voucherFieldTitle;

  /// No description provided for @voucherFieldDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get voucherFieldDiscount;

  /// No description provided for @voucherFieldPercent.
  ///
  /// In en, this message translates to:
  /// **'Discount as a percentage'**
  String get voucherFieldPercent;

  /// No description provided for @voucherFieldMinSpend.
  ///
  /// In en, this message translates to:
  /// **'Minimum spend (đ)'**
  String get voucherFieldMinSpend;

  /// No description provided for @voucherFieldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get voucherFieldQuantity;

  /// No description provided for @voucherFieldQuantityHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank for no limit'**
  String get voucherFieldQuantityHint;

  /// No description provided for @voucherFieldExpiry.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get voucherFieldExpiry;

  /// No description provided for @voucherPickExpiry.
  ///
  /// In en, this message translates to:
  /// **'Pick an expiry date'**
  String get voucherPickExpiry;

  /// No description provided for @voucherCreated.
  ///
  /// In en, this message translates to:
  /// **'Offer created'**
  String get voucherCreated;

  /// No description provided for @voucherCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'The offer could not be created'**
  String get voucherCreateFailed;

  /// No description provided for @voucherCodeTaken.
  ///
  /// In en, this message translates to:
  /// **'That code is already taken'**
  String get voucherCodeTaken;

  /// No description provided for @sellerVouchersTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop offers'**
  String get sellerVouchersTitle;

  /// No description provided for @sellerVouchersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No offers yet'**
  String get sellerVouchersEmptyTitle;

  /// No description provided for @sellerVouchersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Create one and it shows on your shop page and in the offer slot on the home screen.'**
  String get sellerVouchersEmptyBody;

  /// No description provided for @sellerVouchersClaimedOf.
  ///
  /// In en, this message translates to:
  /// **'{claimed} of {total} claimed'**
  String sellerVouchersClaimedOf(int claimed, int total);

  /// No description provided for @sellerVouchersClaimedFree.
  ///
  /// In en, this message translates to:
  /// **'{claimed} claimed'**
  String sellerVouchersClaimedFree(int claimed);

  /// No description provided for @engagementFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get engagementFollow;

  /// No description provided for @engagementFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get engagementFollowing;

  /// No description provided for @engagementFollowers.
  ///
  /// In en, this message translates to:
  /// **'{count} followers'**
  String engagementFollowers(int count);

  /// No description provided for @engagementLikes.
  ///
  /// In en, this message translates to:
  /// **'{count} likes'**
  String engagementLikes(int count);

  /// No description provided for @engagementLoves.
  ///
  /// In en, this message translates to:
  /// **'{count} loves'**
  String engagementLoves(int count);

  /// No description provided for @engagementAnchored.
  ///
  /// In en, this message translates to:
  /// **'Written on chain'**
  String get engagementAnchored;

  /// No description provided for @engagementAnchorPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be written on chain'**
  String get engagementAnchorPending;

  /// No description provided for @engagementAnchoredAt.
  ///
  /// In en, this message translates to:
  /// **'Written at {time}'**
  String engagementAnchoredAt(String time);

  /// No description provided for @engagementFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the reactions'**
  String get engagementFailed;

  /// No description provided for @engagementActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not register, please try again'**
  String get engagementActionFailed;

  /// No description provided for @activityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity history'**
  String get activityTitle;

  /// No description provided for @activityEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get activityEmptyTitle;

  /// No description provided for @activityEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Every follow, like, comment and product check is signed and recorded here.'**
  String get activityEmptyBody;

  /// No description provided for @activityFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your activity history'**
  String get activityFailed;

  /// No description provided for @activityRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get activityRetry;

  /// No description provided for @activityVerifyAction.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get activityVerifyAction;

  /// No description provided for @activityVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not verify right now'**
  String get activityVerifyFailed;

  /// No description provided for @activityVerifiedOk.
  ///
  /// In en, this message translates to:
  /// **'Intact: signature, hash and chain link all match'**
  String get activityVerifiedOk;

  /// No description provided for @activityVerifiedBroken.
  ///
  /// In en, this message translates to:
  /// **'Mismatch — this entry was altered or a link is missing'**
  String get activityVerifiedBroken;

  /// No description provided for @activityUnsigned.
  ///
  /// In en, this message translates to:
  /// **'Older entry, no signature to verify'**
  String get activityUnsigned;

  /// No description provided for @activityVerifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'Intact'**
  String get activityVerifiedBadge;

  /// No description provided for @activityUnverifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'Not checked'**
  String get activityUnverifiedBadge;

  /// No description provided for @activityBrokenBadge.
  ///
  /// In en, this message translates to:
  /// **'Mismatch'**
  String get activityBrokenBadge;

  /// No description provided for @activityDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Entry details'**
  String get activityDetailTitle;

  /// No description provided for @activityDetailHash.
  ///
  /// In en, this message translates to:
  /// **'Content hash'**
  String get activityDetailHash;

  /// No description provided for @activityDetailSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get activityDetailSignature;

  /// No description provided for @activityDetailPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous link'**
  String get activityDetailPrevious;

  /// No description provided for @activityDetailContentMatch.
  ///
  /// In en, this message translates to:
  /// **'Content hash matches'**
  String get activityDetailContentMatch;

  /// No description provided for @activityDetailSignatureMatch.
  ///
  /// In en, this message translates to:
  /// **'Signature valid'**
  String get activityDetailSignatureMatch;

  /// No description provided for @activityDetailChainMatch.
  ///
  /// In en, this message translates to:
  /// **'Chain link matches'**
  String get activityDetailChainMatch;

  /// No description provided for @activitySequence.
  ///
  /// In en, this message translates to:
  /// **'Number {sequence} in the chain'**
  String activitySequence(int sequence);

  /// No description provided for @activityFollowAdded.
  ///
  /// In en, this message translates to:
  /// **'Followed a shop'**
  String get activityFollowAdded;

  /// No description provided for @activityFollowRemoved.
  ///
  /// In en, this message translates to:
  /// **'Unfollowed a shop'**
  String get activityFollowRemoved;

  /// No description provided for @activityLikeAdded.
  ///
  /// In en, this message translates to:
  /// **'Liked a product'**
  String get activityLikeAdded;

  /// No description provided for @activityLikeRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed a like'**
  String get activityLikeRemoved;

  /// No description provided for @activityLoveAdded.
  ///
  /// In en, this message translates to:
  /// **'Loved a product'**
  String get activityLoveAdded;

  /// No description provided for @activityLoveRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed a heart'**
  String get activityLoveRemoved;

  /// No description provided for @activityCheckCompleted.
  ///
  /// In en, this message translates to:
  /// **'Checked a product at the stall'**
  String get activityCheckCompleted;

  /// No description provided for @activityCommentCreated.
  ///
  /// In en, this message translates to:
  /// **'Commented on a product'**
  String get activityCommentCreated;

  /// No description provided for @activityCommentUpdated.
  ///
  /// In en, this message translates to:
  /// **'Edited a comment'**
  String get activityCommentUpdated;

  /// No description provided for @activityCommentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted a comment'**
  String get activityCommentDeleted;

  /// No description provided for @activityReviewCreated.
  ///
  /// In en, this message translates to:
  /// **'Reviewed a shop'**
  String get activityReviewCreated;

  /// No description provided for @activityReviewUpdated.
  ///
  /// In en, this message translates to:
  /// **'Edited a shop review'**
  String get activityReviewUpdated;

  /// No description provided for @activityReviewDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted a shop review'**
  String get activityReviewDeleted;

  /// No description provided for @activityPledgeCommitted.
  ///
  /// In en, this message translates to:
  /// **'Committed a pledge on chain'**
  String get activityPledgeCommitted;

  /// No description provided for @activityPledgeRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked a pledge'**
  String get activityPledgeRevoked;

  /// No description provided for @activityPledgeReanchored.
  ///
  /// In en, this message translates to:
  /// **'Re-anchored a pledge on chain'**
  String get activityPledgeReanchored;

  /// No description provided for @activityShopUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated the shop'**
  String get activityShopUpdated;

  /// No description provided for @activityAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Created the account'**
  String get activityAccountCreated;

  /// No description provided for @activityProductCreated.
  ///
  /// In en, this message translates to:
  /// **'Added a product'**
  String get activityProductCreated;

  /// No description provided for @activityProductUpdated.
  ///
  /// In en, this message translates to:
  /// **'Edited a product'**
  String get activityProductUpdated;

  /// No description provided for @activityProductDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted a product'**
  String get activityProductDeleted;

  /// No description provided for @activityProductModerated.
  ///
  /// In en, this message translates to:
  /// **'A moderator ruled on a product'**
  String get activityProductModerated;

  /// No description provided for @activityShopCreated.
  ///
  /// In en, this message translates to:
  /// **'Opened the shop'**
  String get activityShopCreated;

  /// No description provided for @activityShopDeleted.
  ///
  /// In en, this message translates to:
  /// **'Closed the shop'**
  String get activityShopDeleted;

  /// No description provided for @activityShopModerated.
  ///
  /// In en, this message translates to:
  /// **'A moderator ruled on the shop'**
  String get activityShopModerated;

  /// No description provided for @activityCommentApproved.
  ///
  /// In en, this message translates to:
  /// **'A comment was approved'**
  String get activityCommentApproved;

  /// No description provided for @activityCommentRejected.
  ///
  /// In en, this message translates to:
  /// **'A comment was held back'**
  String get activityCommentRejected;

  /// No description provided for @activityFreshnessCreated.
  ///
  /// In en, this message translates to:
  /// **'Reported freshness'**
  String get activityFreshnessCreated;

  /// No description provided for @activityFreshnessReviewed.
  ///
  /// In en, this message translates to:
  /// **'Freshness report re-scored'**
  String get activityFreshnessReviewed;

  /// No description provided for @activityFreshnessModerated.
  ///
  /// In en, this message translates to:
  /// **'A moderator ruled on a freshness report'**
  String get activityFreshnessModerated;

  /// No description provided for @activityCertificationReviewed.
  ///
  /// In en, this message translates to:
  /// **'A certification was reviewed'**
  String get activityCertificationReviewed;

  /// No description provided for @activityCheckModerated.
  ///
  /// In en, this message translates to:
  /// **'A moderator ruled on a check'**
  String get activityCheckModerated;

  /// No description provided for @activityAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted the account'**
  String get activityAccountDeleted;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'This is where a decision about your shop, product or comment shows up.'**
  String get notificationsEmptyBody;

  /// No description provided for @notificationsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications'**
  String get notificationsFailed;

  /// No description provided for @accountNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get accountNotifications;

  /// No description provided for @accountNotificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String accountNotificationsUnread(int count);

  /// No description provided for @accountActivityHistory.
  ///
  /// In en, this message translates to:
  /// **'Activity history'**
  String get accountActivityHistory;

  /// No description provided for @sellerCertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Certifications'**
  String get sellerCertsTitle;

  /// No description provided for @sellerCertsHint.
  ///
  /// In en, this message translates to:
  /// **'An admin checks each claim before buyers see it. Editing a claim that was already passed sends it back for review.'**
  String get sellerCertsHint;

  /// No description provided for @sellerCertsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a certification'**
  String get sellerCertsAdd;

  /// No description provided for @sellerCertsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this certification'**
  String get sellerCertsRemove;

  /// No description provided for @sellerCertsKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get sellerCertsKindLabel;

  /// No description provided for @sellerCertsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Certification name'**
  String get sellerCertsNameLabel;

  /// No description provided for @sellerCertsIssuerLabel.
  ///
  /// In en, this message translates to:
  /// **'Issued by'**
  String get sellerCertsIssuerLabel;

  /// No description provided for @sellerCertsNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Certificate number'**
  String get sellerCertsNumberLabel;

  /// No description provided for @sellerCertsStarsLabel.
  ///
  /// In en, this message translates to:
  /// **'OCOP rating'**
  String get sellerCertsStarsLabel;

  /// No description provided for @sellerCertsExpiryLabel.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get sellerCertsExpiryLabel;

  /// No description provided for @sellerCertsReviewedNote.
  ///
  /// In en, this message translates to:
  /// **'This claim was already reviewed. Changing it sends it back to the queue.'**
  String get sellerCertsReviewedNote;

  /// No description provided for @sellerClipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo clips'**
  String get sellerClipsTitle;

  /// No description provided for @sellerClipsHint.
  ///
  /// In en, this message translates to:
  /// **'A short clip of the goods, up to 30 seconds. Optional.'**
  String get sellerClipsHint;

  /// No description provided for @sellerClipsAdd.
  ///
  /// In en, this message translates to:
  /// **'Record a clip'**
  String get sellerClipsAdd;

  /// No description provided for @sellerClipsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this clip'**
  String get sellerClipsRemove;

  /// No description provided for @sellerClipUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'The clip could not be uploaded. Try again.'**
  String get sellerClipUploadFailed;

  /// No description provided for @sellerClipRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Record a demo clip'**
  String get sellerClipRecordTitle;

  /// No description provided for @sellerClipRecordStart.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get sellerClipRecordStart;

  /// No description provided for @sellerClipRecordStop.
  ///
  /// In en, this message translates to:
  /// **'Stop and use'**
  String get sellerClipRecordStop;

  /// No description provided for @sellerClipRecordHint.
  ///
  /// In en, this message translates to:
  /// **'Up to {seconds} seconds, with sound.'**
  String sellerClipRecordHint(int seconds);

  /// No description provided for @sellerClipRecordElapsed.
  ///
  /// In en, this message translates to:
  /// **'{elapsed}s of {total}s'**
  String sellerClipRecordElapsed(int elapsed, int total);

  /// No description provided for @sellerClipRecordFailed.
  ///
  /// In en, this message translates to:
  /// **'The camera is not available.'**
  String get sellerClipRecordFailed;

  /// No description provided for @sellerSpecsTitle.
  ///
  /// In en, this message translates to:
  /// **'Product specifications'**
  String get sellerSpecsTitle;

  /// No description provided for @sellerSpecsHint.
  ///
  /// In en, this message translates to:
  /// **'What buyers ask most: origin, weight, how to store it.'**
  String get sellerSpecsHint;

  /// No description provided for @sellerSpecsKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sellerSpecsKeyLabel;

  /// No description provided for @sellerSpecsValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get sellerSpecsValueLabel;

  /// No description provided for @sellerSpecsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add specification'**
  String get sellerSpecsAdd;

  /// No description provided for @sellerSpecsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove specification'**
  String get sellerSpecsRemove;

  /// No description provided for @sellerDescTitle.
  ///
  /// In en, this message translates to:
  /// **'Detailed description'**
  String get sellerDescTitle;

  /// No description provided for @sellerDescTemplate.
  ///
  /// In en, this message translates to:
  /// **'Use a template'**
  String get sellerDescTemplate;

  /// No description provided for @sellerDescAddHeading.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get sellerDescAddHeading;

  /// No description provided for @sellerDescAddParagraph.
  ///
  /// In en, this message translates to:
  /// **'Paragraph'**
  String get sellerDescAddParagraph;

  /// No description provided for @sellerDescAddBullets.
  ///
  /// In en, this message translates to:
  /// **'Bullet list'**
  String get sellerDescAddBullets;

  /// No description provided for @sellerDescRemoveBlock.
  ///
  /// In en, this message translates to:
  /// **'Remove block'**
  String get sellerDescRemoveBlock;

  /// No description provided for @sellerDescMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get sellerDescMoveUp;

  /// No description provided for @sellerDescMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get sellerDescMoveDown;

  /// No description provided for @sellerDescHeadingHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Highlights'**
  String get sellerDescHeadingHint;

  /// No description provided for @sellerDescParagraphHint.
  ///
  /// In en, this message translates to:
  /// **'Write a short paragraph about the product'**
  String get sellerDescParagraphHint;

  /// No description provided for @sellerDescBulletsHint.
  ///
  /// In en, this message translates to:
  /// **'One point per line'**
  String get sellerDescBulletsHint;

  /// No description provided for @sellerDescPledgeNotice.
  ///
  /// In en, this message translates to:
  /// **'The description introduces the product. A claim about freshness must be made as a Pledge so it is signed into the chain.'**
  String get sellerDescPledgeNotice;

  /// No description provided for @sellerDescTemplateHighlights.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get sellerDescTemplateHighlights;

  /// No description provided for @sellerDescTemplateUsage.
  ///
  /// In en, this message translates to:
  /// **'How to use'**
  String get sellerDescTemplateUsage;

  /// No description provided for @sellerDescTemplateStorage.
  ///
  /// In en, this message translates to:
  /// **'Care & storage'**
  String get sellerDescTemplateStorage;

  /// No description provided for @sellerDescTemplatePackaging.
  ///
  /// In en, this message translates to:
  /// **'Packaging'**
  String get sellerDescTemplatePackaging;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
