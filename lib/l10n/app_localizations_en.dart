// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String a11yPriceChart(Object days, Object low, Object high) {
    return 'Price chart over $days days, low $low, high $high';
  }

  @override
  String get a11yCopyHash => 'Copy the full hash';

  @override
  String a11yFreshnessScore(Object score) {
    return 'Freshness score $score out of 10';
  }

  @override
  String get a11yBack => 'Back';

  @override
  String get searchClearTooltip => 'Clear search';

  @override
  String get storeShareTooltip => 'Share';

  @override
  String get sellerProductMoreTooltip => 'More options';

  @override
  String get a11yToggleFlash => 'Toggle the flash';

  @override
  String get a11yCloseCamera => 'Close the camera';

  @override
  String get a11yShowPassword => 'Show the password';

  @override
  String get a11yHidePassword => 'Hide the password';

  @override
  String a11yRateStars(Object count) {
    return 'Rate $count stars';
  }

  @override
  String get appTitle => 'VnGrocery';

  @override
  String get authLoginTab => 'Sign in';

  @override
  String get authRegisterTab => 'Create account';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authWelcomeBack => 'Welcome back';

  @override
  String get authRegisterSubtitle => 'Create an account to save product checks';

  @override
  String get authLoginInfo =>
      'Sign in to check products, view maps and compare store prices.';

  @override
  String get authRegisterInfo =>
      'Create an account to check products and keep your reviews.';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authConfirmPasswordLabel => 'Confirm password';

  @override
  String get authDisplayNameLabel => 'Display name';

  @override
  String get validationEmailRequired => 'Enter email';

  @override
  String get validationEmailInvalid => 'Invalid email';

  @override
  String get validationDisplayNameTooShort =>
      'Enter a display name with at least 2 characters';

  @override
  String get validationPasswordTooShort =>
      'Password must be at least 8 characters';

  @override
  String get validationPasswordRequired => 'Enter password';

  @override
  String get validationNewPasswordTooShort =>
      'New password must be at least 8 characters';

  @override
  String get validationCurrentPasswordRequired => 'Enter current password';

  @override
  String get validationCurrentPasswordLabel => 'Current password';

  @override
  String get validationPasswordMustDiffer =>
      'New password must be different from current password';

  @override
  String get validationConfirmPasswordMismatch => 'Passwords do not match';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authPasswordStrength => 'Password strength';

  @override
  String get authPasswordStrong => 'Strong';

  @override
  String get authPasswordMedium => 'Medium';

  @override
  String get authPasswordWeak => 'Weak';

  @override
  String get authForgotPasswordTitle => 'Forgot password';

  @override
  String get authResetPasswordTitle => 'Reset password';

  @override
  String get authForgotPasswordSubtitle =>
      'Enter your account email to get a reset code.';

  @override
  String get authResetPasswordSubtitle =>
      'Create a new password to continue signing in.';

  @override
  String get authNewPasswordLabel => 'New password';

  @override
  String get authConfirmNewPasswordLabel => 'Confirm new password';

  @override
  String get authContinue => 'Continue';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get authChangePassword => 'Change password';

  @override
  String get authPasswordSecurityTitle => 'Account security';

  @override
  String get authPasswordRuleTitle => 'Password requirements';

  @override
  String get authPasswordRuleMinLength => 'At least 8 characters';

  @override
  String get authPasswordRuleComplexity =>
      'Should include uppercase letters, numbers, and special characters';

  @override
  String get authPasswordRuleDifferentFromCurrent =>
      'Do not reuse your current password';

  @override
  String get authPasswordStrengthWeakHint => 'New password is still weak';

  @override
  String get authPasswordStrengthMediumHint => 'New password is moderate';

  @override
  String get authPasswordStrengthStrongHint => 'New password is strong';

  @override
  String get authPasswordUpdateSaving => 'Updating...';

  @override
  String get authPasswordUpdateSubmit => 'Update password';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSave => 'Save';

  @override
  String get commonClose => 'Close';

  @override
  String get commonDate => 'Date';

  @override
  String get commonDecreaseQuantity => 'Decrease quantity';

  @override
  String get cartTitle => 'Shopping list';

  @override
  String get cartClearTooltip => 'Clear list';

  @override
  String get cartEmptyBody =>
      'Your shopping list is empty.\nAdd items by stall to estimate your market trip and check vouchers.';

  @override
  String get cartExpiryNotice =>
      'Items in your shopping list are kept for 24 hours to estimate stall costs and check offers.';

  @override
  String get cartGrandSubtotal => 'Grand subtotal';

  @override
  String get cartGrandDiscount => 'Total voucher discount';

  @override
  String get cartGrandTotal => 'Estimated grand total';

  @override
  String get cartUnavailableShopName => 'Store unavailable';

  @override
  String cartAppliedVoucher(Object code) {
    return 'Applied: $code';
  }

  @override
  String get cartRemoveVoucher => 'Remove code';

  @override
  String get cartVoucherFieldLabel => 'Store voucher code';

  @override
  String get cartCheckVoucher => 'Check';

  @override
  String get cartShopSubtotal => 'Subtotal';

  @override
  String get cartShopDiscount => 'Voucher discount';

  @override
  String get cartShopTotal => 'Remaining';

  @override
  String get cartBadgeTooltip => 'Shopping list';

  @override
  String get buyerCheckResultTitle => 'Check result';

  @override
  String get buyerCheckViewStore => 'View store';

  @override
  String get buyerCheckRetake => 'Retake';

  @override
  String get buyerCheckVoucherSaved => 'Voucher saved to wallet';

  @override
  String get buyerCheckLocationNear => 'Recorded at the counter';

  @override
  String get buyerCheckLocationNeedsMore => 'More confirmations needed';

  @override
  String get buyerCheckLocationNearBody =>
      'You are near the store. This check is counted in recent store data.';

  @override
  String get buyerCheckLocationNeedsMoreBody =>
      'You are not near the store. This check is for reference only.';

  @override
  String get buyerCheckVerdictTitle => 'Compared with the latest data';

  @override
  String buyerCheckVerdictValue(Object verdict) {
    return 'Result: $verdict';
  }

  @override
  String get buyerCheckVerdictBody =>
      'This result is based on the photo you submitted and the recorded information.';

  @override
  String get buyerCheckVoucherTitle => 'Check voucher';

  @override
  String get buyerCheckVoucherCodeHint => 'E.g. FRESH20';

  @override
  String get buyerCheckVoucherDiscount => 'Discount';

  @override
  String get buyerCheckVoucherRemaining => 'Remaining';

  @override
  String get buyerCheckOpenWallet => 'Open wallet';

  @override
  String get exploreTitle => 'Explore stores';

  @override
  String get exploreStoreTitle => 'Stores';

  @override
  String get exploreNearbyStoresTitle => 'Stores near you';

  @override
  String get exploreAllStoresTitle => 'All stores';

  @override
  String get exploreNoResults => 'No matching stores found';

  @override
  String get exploreSearchHint => 'Search by store name or address...';

  @override
  String get exploreDirections => 'Directions';

  @override
  String get exploreYourLocation => 'Your location';

  @override
  String get exploreOpenMap => 'Open map';

  @override
  String get exploreTopRatedBadge => 'Top rated';

  @override
  String exploreRatingLabel(Object rating) {
    return ' $rating rating points';
  }

  @override
  String get exploreFilterTopRated => 'Top rated';

  @override
  String get exploreFilterRecorded => 'Recorded';

  @override
  String get exploreFilterNearby => 'Near you';

  @override
  String get exploreFilterNewest => 'Newest';

  @override
  String get commonIncreaseQuantity => 'Increase quantity';

  @override
  String get accountProfileTitle => 'Profile';

  @override
  String get accountProfileUpdated => 'Profile updated';

  @override
  String get accountLogoutTitle => 'Sign out';

  @override
  String get accountLogoutPrompt => 'Are you sure you want to sign out?';

  @override
  String get accountModeSwitchedSeller => 'Switched to seller mode';

  @override
  String get accountModeSwitchedBuyer => 'Switched to buyer mode';

  @override
  String get accountCurrentMode => 'Current mode';

  @override
  String get accountSellerNotApproved =>
      'Want to open a stall? Enable seller mode below to create your shop and publish transparent prices.';

  @override
  String get accountSellerManagement => 'Seller management';

  @override
  String get accountBuyerActivity => 'Buyer activity';

  @override
  String get accountSettings => 'Settings';

  @override
  String get accountMyProducts => 'My products';

  @override
  String get accountStoreInfo => 'Store information';

  @override
  String get sellerShopSaved => 'Store details saved';

  @override
  String get changeReasonLabel => 'Reason for the change';

  @override
  String get changeReasonHint => 'For example: moved to a new stall';

  @override
  String get changeReasonTooShort =>
      'Write at least 5 characters so a buyer understands why';

  @override
  String get changeReasonExplainer =>
      'The reason is signed with the change and shown in the product history — it cannot be edited later.';

  @override
  String get commentsTitle => 'Buyer comments';

  @override
  String get commentsEmpty => 'Nobody has commented on this product yet.';

  @override
  String get commentsFailed => 'Could not load the comments.';

  @override
  String get commentsFailedBody => 'Check your connection and try again.';

  @override
  String get commentsNeedCheck =>
      'Check the product at the stall before commenting — a comment needs evidence behind it.';

  @override
  String get commentsWriteHint => 'How were the goods?';

  @override
  String get commentsSend => 'Post comment';

  @override
  String get commentsTooShort => 'Write at least 5 characters';

  @override
  String get commentsSent => 'Comment posted';

  @override
  String get commentsSendFailed => 'The comment could not be posted';

  @override
  String get commentsPendingMine => 'Waiting for the shop to review it';

  @override
  String get commentsRejectedMine => 'The shop rejected this comment';

  @override
  String get commentsVerifiedBadge => 'Checked at the stall';

  @override
  String get commentsModerationOn =>
      'This shop reviews comments before they appear';

  @override
  String commentsWithheld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments are not being shown',
    );
    return '$_temp0';
  }

  @override
  String get commentsModerationEffect =>
      'Comments held back lower the shop\'s trust score.';

  @override
  String get commentsWithdraw => 'Withdraw my comment';

  @override
  String get commentsWithdrawReason => 'Why withdraw it?';

  @override
  String get commentsWithdrawn => 'Comment withdrawn';

  @override
  String get sellerCommentsTitle => 'Review comments';

  @override
  String get sellerCommentsModerationLabel =>
      'Review comments before they appear';

  @override
  String get sellerCommentsModerationExplainer =>
      'With this on, new comments wait for you. Buyers still see how many are being held, and the comment part of your trust score is reduced by the share you do not publish.';

  @override
  String get sellerCommentsApprove => 'Publish';

  @override
  String get sellerCommentsReject => 'Do not publish';

  @override
  String get sellerCommentsReasonLabel => 'Reason for the decision';

  @override
  String get sellerCommentsApproveHint => 'For example: matches today\'s goods';

  @override
  String get sellerCommentsReasonHint =>
      'For example: posted on the wrong product';

  @override
  String get sellerCommentsEmpty => 'Nothing is waiting for review.';

  @override
  String get sellerCommentsEmptyBody =>
      'New comments wait here while you have review turned on. Turn it off and they appear straight away, with nothing taken off your trust score.';

  @override
  String get sellerCommentsEmptyAction => 'Back to shop settings';

  @override
  String get sellerCommentsDone => 'Decision saved';

  @override
  String get sellerCommentsFailed => 'The decision could not be saved';

  @override
  String get sellerCommentsStatusPending => 'Pending';

  @override
  String get sellerCommentsStatusApproved => 'Published';

  @override
  String get sellerCommentsReply => 'Reply';

  @override
  String get sellerCommentsReplyHint =>
      'For example: thanks for the feedback, price fixed';

  @override
  String get sellerCommentsReplySent => 'Reply sent';

  @override
  String get sellerCommentsReplyFailed => 'The reply could not be sent';

  @override
  String get commentsShopReplyLabel => 'Reply from the shop';

  @override
  String get sellerPledgeNoteLabel => 'Why this score?';

  @override
  String get sellerPledgeNoteHint =>
      'For example: delivered fresh this morning';

  @override
  String get sellerShopNameLabel => 'Store name';

  @override
  String get sellerShopDescriptionLabel => 'Description';

  @override
  String get sellerShopAddressLabel => 'Address';

  @override
  String get sellerShopFootnote =>
      'This information is shown on the store page and product labels.';

  @override
  String get sellerShopNotRatedYet => 'Not rated yet';

  @override
  String sellerShopGradeSummary(Object grade, Object rating) {
    return 'Grade $grade - $rating points';
  }

  @override
  String get sellerShopPledgesMetric => 'Pledges';

  @override
  String get sellerShopWarningsMetric => 'Warnings';

  @override
  String get sellerProductNoShop => 'Your account does not have a store yet.';

  @override
  String get sellerProductCreateTitle => 'Add new product';

  @override
  String get sellerProductSaved => 'Product published';

  @override
  String get sellerProductSaveFailed =>
      'Could not save the product. Check the connection and try again.';

  @override
  String get sellerProductImageUploadFailed =>
      'The photo could not be uploaded. The product was saved without it.';

  @override
  String get sellerProductImageRemoved => 'Product image removed';

  @override
  String get sellerProductStateAll => 'All';

  @override
  String get sellerProductStatePublished => 'Published';

  @override
  String get sellerProductStateDraft => 'Draft';

  @override
  String get sellerProductStateArchived => 'Archived';

  @override
  String get sellerCategoryBeef => 'Beef';

  @override
  String get sellerCategoryPork => 'Pork';

  @override
  String get sellerCategoryChicken => 'Chicken';

  @override
  String get sellerCategorySeafood => 'Seafood';

  @override
  String get sellerCategoryPoultry => 'Poultry';

  @override
  String get sellerCategoryOther => 'Other';

  @override
  String get sellerProductFreshnessWithImage => 'New product, photo attached.';

  @override
  String get sellerProductFreshnessWithoutImage => 'Newly created product.';

  @override
  String get sellerProductImageTitle => 'Product image';

  @override
  String get sellerProductImageReady => 'Photo attached';

  @override
  String get sellerProductImageSelect => 'Take a product photo';

  @override
  String get sellerProductNameLabel => 'Product name';

  @override
  String get sellerProductPriceLabel => 'Price';

  @override
  String get sellerProductCategoryLabel => 'Category';

  @override
  String get sellerProductDescriptionLabel => 'Description';

  @override
  String get sellerProductTagsLabel => 'Tags';

  @override
  String get sellerProductTagsHint => 'E.g. fresh, clean, organic';

  @override
  String get sellerProductSave => 'Save product';

  @override
  String get sellerProductActionViewDetail => 'View details';

  @override
  String get sellerProductActionViewHistory => 'View history';

  @override
  String get sellerProductActionAddPledge => 'Add pledge';

  @override
  String get sellerProductEmpty => 'No products yet';

  @override
  String sellerProductCategoryValue(Object category) {
    return 'Category: $category';
  }

  @override
  String get sellerProductHistoryShort => 'History';

  @override
  String get sellerProductAddPledgeShort => 'Add pledge';

  @override
  String get sellerPledgeCategoryBeef => 'Beef';

  @override
  String get sellerPledgeCategoryPork => 'Pork';

  @override
  String get sellerPledgeCategoryChicken => 'Chicken';

  @override
  String get sellerPledgeCategorySeafood => 'Seafood';

  @override
  String get sellerPledgeCategoryOther => 'Other';

  @override
  String get sellerPledgeStepCapture => 'Step 1: Capture product photo';

  @override
  String get sellerPledgeStepEvaluate => 'Step 2: Evaluate product';

  @override
  String get sellerPledgeStepConfirm => 'Step 3: Confirm pledge';

  @override
  String get sellerPledgeRecordTimeJustNow => 'Just now';

  @override
  String get sellerPledgeRecordTitle => 'Seller added a new pledge';

  @override
  String sellerPledgeRecordDescription(Object score, Object category) {
    return 'Score $score/10 for category: $category.';
  }

  @override
  String get sellerPledgeCaptureInvalidImage =>
      'That photo could not be used. Take a clearer one.';

  @override
  String get sellerPledgeCaptureUnavailable =>
      'The scoring service is unavailable. Try again in a few minutes.';

  @override
  String get sellerPledgeCaptureFailed =>
      'The photo could not be scored. Check the connection and try again.';

  @override
  String get sellerPledgeCaptureAction => 'Capture product photo';

  @override
  String get sellerPledgeSuggestedScoreTitle => 'SUGGESTED SCORE FROM IMAGE';

  @override
  String get sellerPledgeSellerScoreTitle => 'SELLER SCORE';

  @override
  String get sellerPledgeScoreRange => 'A score from 0 to 10';

  @override
  String get sellerPledgeSaveFailed =>
      'Could not save the record. Check the connection and try again.';

  @override
  String get sellerPledgeSellerScoreLabel => 'Enter score (0-10)';

  @override
  String get sellerPledgeContinueConfirm => 'Continue to confirm';

  @override
  String sellerPledgeCategoryValue(Object category) {
    return 'Category: $category';
  }

  @override
  String get sellerPledgeRecordContentTitle => 'PLEDGE CONTENT';

  @override
  String sellerPledgeRecordPreview(Object score) {
    return 'I recorded this product at the counter with a score of $score.';
  }

  @override
  String get sellerPledgeConfirmSave => 'Confirm & save pledge';

  @override
  String get sellerPledgeSaved => 'Product pledge saved.';

  @override
  String get accountExploreStores => 'Explore stores';

  @override
  String get accountScanProducts => 'Scan products';

  @override
  String get scannerFrameHint =>
      'Put the product in the frame, then take a photo';

  @override
  String get scannerCheckingAction => 'Checking...';

  @override
  String get scannerSimulateAction => 'Capture & analyse on device';

  @override
  String get scannerCaptureAction => 'Capture & send for checking';

  @override
  String get scannerNeedsCodeHint =>
      'Scan the code on the seller\'s tag first, then take a photo to compare against it.';

  @override
  String get scannerLocalAiFailed =>
      'Could not run the on-device AI model. Please retake a clearer photo or restart the app.';

  @override
  String get scannerCaptureFailed =>
      'Could not take the photo. Please try again.';

  @override
  String get scannerStatusVerifying => 'Checking counter location...';

  @override
  String get scannerStatusReady => 'Ready to verify product';

  @override
  String get scannerOverlayVerifying => 'Checking product...';

  @override
  String get accountDarkMode => 'Dark mode';

  @override
  String get accountLanguage => 'Language';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSelect => 'Select language';

  @override
  String languageChanged(Object language) {
    return 'Language changed to $language';
  }

  @override
  String get accountEditProfile => 'Edit profile';

  @override
  String get accountHelpAndSupport => 'Help & support';

  @override
  String get accountSaveProfileChanges => 'Save changes';

  @override
  String get accountHelpTitle => 'Help';

  @override
  String get accountHelpScanTitle => 'Scan products';

  @override
  String get accountHelpScanBody =>
      'Capture products and QR codes to verify recorded data.';

  @override
  String get accountHelpStoreTitle => 'Stores';

  @override
  String get accountHelpStoreBody =>
      'Browse stores, ratings, and recent products.';

  @override
  String get accountHelpContactTitle => 'Contact';

  @override
  String get accountHelpContactBody =>
      'Email support@vngrocery.local when you need help.';

  @override
  String get commonBuyer => 'Buyer';

  @override
  String get commonSeller => 'Seller';

  @override
  String get accountSellerModeBody =>
      'Seller mode: manage store, products, and pledges.';

  @override
  String get accountBuyerModeBody =>
      'Buyer mode: explore, scan codes, and check products.';

  @override
  String get homeGreeting => 'Hello,';

  @override
  String get homeLocationDistrict1 => 'District 1';

  @override
  String get homeSearchHint => 'Search stores, products...';

  @override
  String get homeScanHeroBody => 'Check against recorded data';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeCategoriesTitle => 'Categories';

  @override
  String get homeCategoryPork => 'Pork';

  @override
  String get homeCategoryBeef => 'Beef';

  @override
  String get homeCategoryPoultry => 'Poultry';

  @override
  String get homeCategorySeafood => 'Seafood';

  @override
  String get homeTopRatedStoresTitle => 'Top-rated stores';

  @override
  String get homeRecentChecksTitle => 'Recently checked products';

  @override
  String homeShopRatingValue(Object rating) {
    return ' $rating';
  }

  @override
  String homeShopReviewCount(Object count) {
    return '$count reviews';
  }

  @override
  String get aiFreshnessTitle => 'Submit check photo';

  @override
  String get aiFreshnessHeading => 'Take a product photo at the counter';

  @override
  String get aiFreshnessBody =>
      'This photo helps compare with recently recorded information.';

  @override
  String get aiFreshnessAnalyzing => 'Comparing with latest data...';

  @override
  String get aiFreshnessAction => 'Take photo & check';

  @override
  String get pledgeOverviewTitle => 'Seller overview';

  @override
  String get pledgeOverviewMetricsTitle => 'Store metrics';

  @override
  String get pledgeOverviewHint =>
      'Shoot in good light so the score is stable. Each record is anchored on the blockchain.';

  @override
  String get voucherWalletTitle => 'Voucher wallet';

  @override
  String get voucherWalletAddManualTooltip => 'Add manually';

  @override
  String get qrLabelTitle => 'Product QR code';

  @override
  String get qrLabelCopied => 'QR label content copied';

  @override
  String get splashSubtitle => 'Check prices and products near you';

  @override
  String get splashFootnote => 'Data from store counters and the community';

  @override
  String voucherWalletUsableCount(Object count) {
    return '$count vouchers ready to use';
  }

  @override
  String voucherWalletTotalCount(Object count) {
    return '$count vouchers in wallet';
  }

  @override
  String get voucherWalletEmptyTitle => 'No matching vouchers yet';

  @override
  String get voucherWalletEmptyBody =>
      'Scan products, enter a code, or add vouchers manually to save them here.';

  @override
  String get voucherWalletSectionTitle => 'Your vouchers';

  @override
  String get voucherWalletShowUsed => 'Show used';

  @override
  String voucherCodeLabelInline(Object code) {
    return 'Code: $code';
  }

  @override
  String get manualVoucherTitle => 'Add manual voucher';

  @override
  String get manualVoucherSaved => 'Manual voucher added to wallet';

  @override
  String get manualVoucherNotice =>
      'Manual vouchers are details you enter yourself to save and use directly at the stall. This content has not been verified by the store, so please confirm usage conditions at the counter.';

  @override
  String get manualVoucherShopLabel => 'Applicable store';

  @override
  String get manualVoucherScanQr => 'Scan QR';

  @override
  String get manualVoucherScanBarcode => 'Scan barcode';

  @override
  String get manualVoucherCodeLabel => 'Voucher code';

  @override
  String get manualVoucherCodeRequired => 'Enter voucher code';

  @override
  String get manualVoucherTitleLabel => 'Reference title';

  @override
  String get manualVoucherTitleHint => 'E.g. 20% off weekend meat purchase';

  @override
  String get manualVoucherNoteLabel => 'Your notes';

  @override
  String get manualVoucherNoteHint =>
      'Usage conditions, where you got the code, checkout notes...';

  @override
  String get manualVoucherExpiryLabel => 'Expiry date';

  @override
  String get manualVoucherChangeDate => 'Change date';

  @override
  String get manualVoucherSaveToWallet => 'Save to wallet';

  @override
  String get storeDetailTitle => 'Store details';

  @override
  String get storeDetailRecentCheckedProducts => 'Recently checked products';

  @override
  String get storeDetailCopied => 'Store details copied';

  @override
  String get storeDetailNoReceipt => 'This store has no product receipt yet';

  @override
  String get storeDetailLatestReceiptTitle => 'Recently verified product';

  @override
  String get storeDetailLatestReceiptSubtitle => 'Receipt available in history';

  @override
  String get storeDetailViewReceipt => 'View receipt';

  @override
  String get storeDetailProductsTab => 'Products';

  @override
  String get storeDetailReviewsTab => 'Reviews';

  @override
  String get storeDetailWriteReview => 'Write review';

  @override
  String storeShareSummary(Object rating, Object reviewCount) {
    return '$rating rating points - $reviewCount reviews';
  }

  @override
  String storeProductShopLabel(Object shopId) {
    return 'Store: $shopId';
  }

  @override
  String storeProductScore(Object score) {
    return '$score points';
  }

  @override
  String get productDetailTitle => 'Product details';

  @override
  String productDetailAddedToCart(Object productName) {
    return 'Added $productName';
  }

  @override
  String get productDetailAddToCart => 'Add to list';

  @override
  String get productDetailCounterImage => 'Counter image';

  @override
  String productDetailPricePerKg(Object price) {
    return 'Price: $price /kg';
  }

  @override
  String get productDetailLatestScoreTitle => 'LATEST SCORE';

  @override
  String get productDetailLatestScoreSubtitle =>
      'Based on recorded images and product details';

  @override
  String get productDetailCheckAction => 'Submit product photo for review';

  @override
  String get productDetailCheckActionHint =>
      'Take a photo of the price board or product to compare with the latest recorded data.';

  @override
  String get productDetailSpecsTitle => 'Product information';

  @override
  String get productDetailDescriptionTitle => 'Product description';

  @override
  String get productDetailDescriptionExpand => 'Read more';

  @override
  String get productDetailDescriptionCollapse => 'Show less';

  @override
  String get productDetailCounterInfoTitle => 'Counter information';

  @override
  String get productDetailShopCodeLabel => 'Store code';

  @override
  String get productDetailFreshnessNoteLabel => 'Product note';

  @override
  String get productDetailViewStoreInfo => 'View store details';

  @override
  String get productCertificationsTitle => 'Certifications';

  @override
  String get productCertificationsPendingNote =>
      'Awaiting review — not verified yet.';

  @override
  String get productCertificationsExpiredNote =>
      'This certificate has expired.';

  @override
  String productCertificationsIssuer(String issuer) {
    return 'Issued by $issuer';
  }

  @override
  String productCertificationsNumber(String number) {
    return 'No. $number';
  }

  @override
  String productCertificationsValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String productCertificationsOcopStars(int stars) {
    return 'OCOP $stars star';
  }

  @override
  String get productCertKindOcop => 'OCOP';

  @override
  String get productCertKindVietgap => 'VietGAP';

  @override
  String get productCertKindGlobalgap => 'GlobalG.A.P.';

  @override
  String get productCertKindOrganic => 'Organic';

  @override
  String get productCertKindHaccp => 'HACCP';

  @override
  String get productCertKindOther => 'Certification';

  @override
  String get productMediaTitle => 'Demo clips';

  @override
  String get productMediaVideo => 'Video';

  @override
  String get productMediaAudio => 'Audio';

  @override
  String get productMediaUnavailable => 'This clip could not be played.';

  @override
  String get reviewTitle => 'Store review';

  @override
  String get reviewIntroTitle => 'How was your experience?';

  @override
  String get reviewIntroBody =>
      'Your review helps the community choose better products.';

  @override
  String get reviewCommentHint => 'Enter your comments here...';

  @override
  String get reviewPhotoAttached => 'Photo attached';

  @override
  String get reviewPhotoAdd => 'Add image';

  @override
  String get reviewSubmit => 'Submit review';

  @override
  String get reviewUpdate => 'Update review';

  @override
  String reviewCooldownNotice(int hours) {
    return 'You just reviewed this shop. You can change it in $hours hours.';
  }

  @override
  String get reviewSubmitted => 'Review submitted. Thank you!';

  @override
  String get reviewSubmittedWithPhoto =>
      'Review with photo submitted. Thank you!';

  @override
  String get scoreBadgeLabel => 'Score';

  @override
  String get voucherManualBadge => 'Manual';

  @override
  String get voucherUseTitle => 'Use voucher';

  @override
  String get voucherManualUseWarning =>
      'This voucher information was entered manually and has not been verified by the store. Please re-check the conditions at the stall before using it.';

  @override
  String get voucherUsed => 'Voucher used';

  @override
  String get voucherMarkUsed => 'Mark as used';

  @override
  String get voucherViewStore => 'View applicable store';

  @override
  String get voucherConfirmUseTitle => 'Confirm voucher use';

  @override
  String get voucherConfirmUseBody =>
      'A voucher can only be used once. After confirmation, it will move to the used state.';

  @override
  String get voucherMarkedUsed => 'Voucher marked as used';

  @override
  String get voucherUsageConditions => 'Usage conditions';

  @override
  String voucherRuleStore(Object shopName) {
    return 'Only valid at $shopName';
  }

  @override
  String voucherRuleMinSpend(Object amount) {
    return 'Spend from $amount';
  }

  @override
  String get trustProofVerifiedLabel => 'Verified on blockchain';

  @override
  String get trustProofPendingLabel => 'Anchoring to blockchain';

  @override
  String get trustProofWarningLabel => 'Mismatch detected';

  @override
  String get trustProofRevokedLabel => 'Pledge revoked';

  @override
  String get trustProofUnknownLabel => 'Not verified yet';

  @override
  String get trustProofVerifiedSummary =>
      'The freshness pledge was anchored on the blockchain and still matches.';

  @override
  String get trustProofPendingSummary =>
      'The pledge was created but has not finished anchoring yet.';

  @override
  String get trustProofWarningSummary =>
      'The stored data no longer matches the record on the blockchain.';

  @override
  String get trustProofRevokedSummary =>
      'This pledge was withdrawn and should no longer be trusted.';

  @override
  String get trustProofUnknownSummary =>
      'The blockchain record for this pledge could not be checked.';

  @override
  String get trustGradeExcellent => 'Excellent';

  @override
  String get trustGradeGood => 'Good';

  @override
  String get trustGradeWatch => 'Needs watching';

  @override
  String get trustGradeRisk => 'Risky';

  @override
  String get trustScoreTitle => 'Trust score';

  @override
  String get trustScoreNoData => 'Not enough data to rate this shop yet.';

  @override
  String get trustScoreBreakdown => 'How this score is made up';

  @override
  String get trustScoreReasons => 'Why';

  @override
  String trustScoreFormula(Object version) {
    return 'Formula $version';
  }

  @override
  String get trustComponentPledge => 'Seller pledges';

  @override
  String get trustComponentReview => 'Customer reviews';

  @override
  String get trustComponentBuyerCheck => 'Buyer checks';

  @override
  String get trustComponentConsistency => 'Consistency';

  @override
  String get trustComponentRecency => 'Recent activity';

  @override
  String get trustComponentCoverage => 'Signal coverage';

  @override
  String get trustReasonPartialTrustData =>
      'Only part of the trust data is available';

  @override
  String get trustReasonNoCustomerReviews => 'No customer reviews yet';

  @override
  String get trustReasonNoBuyerChecks => 'No buyer has verified a product yet';

  @override
  String get trustReasonNoEligibleBuyerChecks =>
      'No buyer check counted towards the score';

  @override
  String get trustReasonBuyerChecksConfirmed =>
      'Buyer checks confirmed the seller pledges';

  @override
  String get trustReasonBuyerChecksHighRisk =>
      'Buyer checks flagged a high risk';

  @override
  String get trustReasonBuyerChecksConsistencyIssues =>
      'Buyer checks disagree with the pledges';

  @override
  String get trustReasonDuplicateBuyerChecks =>
      'Duplicate buyer checks were discounted';

  @override
  String get trustReasonPledgesConsistent =>
      'Pledges are consistent with buyer checks';

  @override
  String get trustReasonLimitedConsistencyData =>
      'Not enough data to judge consistency';

  @override
  String get trustReasonNoConsistencySignals =>
      'No consistency signals available';

  @override
  String get trustReasonLimitedSignalCoverage =>
      'Trust signals cover only a few products';

  @override
  String get trustReasonRecentActivity => 'The shop has been active recently';

  @override
  String get trustReasonNoRecentActivity => 'No recent activity from this shop';

  @override
  String get trustReasonNoPledge => 'This product has no freshness pledge';

  @override
  String get trustReasonNoSellerPledges =>
      'The seller has not made any pledge yet';

  @override
  String get trustReasonSomePledgesLowConfidence =>
      'Some pledges have low confidence';

  @override
  String get blockchainProofTitle => 'Blockchain certificate';

  @override
  String get blockchainProofPledge => 'Pledge';

  @override
  String get blockchainProofTxHash => 'Transaction';

  @override
  String get blockchainProofBlock => 'Block';

  @override
  String get blockchainProofDataHash => 'Data hash';

  @override
  String get blockchainProofAnchoredAt => 'Anchored at';

  @override
  String get blockchainProofMatch => 'Hash matches the chain';

  @override
  String get blockchainProofYes => 'Yes';

  @override
  String get blockchainProofNo => 'No';

  @override
  String get blockchainProofNoRecord =>
      'This pledge has no record on the blockchain yet.';

  @override
  String get blockchainProofRefresh => 'Refresh';

  @override
  String get blockchainProofCopied => 'Copied';

  @override
  String get blockchainProofCopyHint => 'Tap a value to copy it';

  @override
  String get blockchainProofScore => 'Pledged freshness';

  @override
  String get buyerCheckCompareTitle => 'Pledge vs. what we measured';

  @override
  String get buyerCheckPledged => 'Seller pledged';

  @override
  String get buyerCheckMeasured => 'Measured now';

  @override
  String get buyerCheckDelta => 'Difference';

  @override
  String get buyerCheckCategoryMatch => 'Product type matches';

  @override
  String get buyerCheckNoPledge =>
      'This product has no pledge to compare against.';

  @override
  String get buyerCheckTrusted => 'Consistent with the pledge';

  @override
  String get buyerCheckNotTrusted => 'Does not match the pledge';

  @override
  String buyerCheckConfidence(Object percent) {
    return 'AI confidence $percent%';
  }

  @override
  String get qrScanTitle => 'Scan bundle code';

  @override
  String get qrScanHint => 'Point the camera at the code on the label';

  @override
  String get qrScanNotOurCode => 'This is not a VnGrocery code';

  @override
  String get qrScanExpired =>
      'This code has expired, ask the seller for a new label';

  @override
  String get qrScanUnsupported => 'This code needs a newer app version';

  @override
  String get qrScanCameraError => 'Cannot open the camera';

  @override
  String get qrScanChecking => 'Checking...';

  @override
  String buyerCheckErrorRateLimited(int minutes) {
    return 'You have checked a lot in a short time. Try again in $minutes minutes.';
  }

  @override
  String get buyerCheckErrorNetwork =>
      'Could not reach the server. Check your connection and try again.';

  @override
  String get buyerCheckErrorGeneric =>
      'Could not check this code. Please try again.';

  @override
  String get lotNotFound =>
      'No such lot code. The label may be old or misprinted.';

  @override
  String get lotLookupFailed =>
      'Could not look up the lot code. Check your connection and try again.';

  @override
  String get qrLabelExportAction => 'Save / print label';

  @override
  String get qrLabelExporting => 'Rendering the label...';

  @override
  String get qrLabelExportFailed =>
      'Could not export the label image. Please try again.';

  @override
  String get scannedLotTitle => 'THE LOT YOU SCANNED';

  @override
  String scannedLotCommitted(String date) {
    return 'Recorded by the seller on $date';
  }

  @override
  String get freshnessReportAction => 'Rate freshness';

  @override
  String get freshnessReportTitle => 'How was the produce?';

  @override
  String get freshnessReportSelfReportedNote =>
      'Buyer self-reported. This is your impression, not an inspection result.';

  @override
  String get freshnessModeTitle => 'How should this be scored?';

  @override
  String get freshnessModeManual => 'I score it myself';

  @override
  String get freshnessModeManualHint =>
      'You set the number. Manual reports wait for admin review before being anchored on the blockchain.';

  @override
  String get freshnessModeDevice => 'Let the AI on this phone score it';

  @override
  String get freshnessModeDeviceHint =>
      'The ONNX model runs directly on your phone with zero server AI; verified scores are anchored to the blockchain.';

  @override
  String get freshnessModeDeviceRunning => 'Scoring on this phone...';

  @override
  String get freshnessModeDeviceUnavailable =>
      'The on-device AI model could not run, so nothing was scored automatically. You can still score it yourself for review.';

  @override
  String get freshnessModeDeviceNotFood =>
      'The model does not see produce or meat in this photo, so it did not score it. Take it again, or score it yourself.';

  @override
  String get freshnessModeDeviceTooFar =>
      'The produce fills too little of the frame for the model to judge. Move closer and take it again, or score it yourself.';

  @override
  String get freshnessReportDeviceScored =>
      'Scored by the on-device ONNX model. You can still adjust the score before submitting and anchoring on chain.';

  @override
  String freshnessReportDeviceConfidence(String percent) {
    return 'Model confidence $percent%';
  }

  @override
  String get freshnessReportPhotoHint =>
      'Photograph the part of the goods you mean';

  @override
  String get freshnessCategoryFresh => 'Fresh';

  @override
  String get freshnessCategoryBruised => 'Bruised';

  @override
  String get freshnessCategoryWilted => 'Wilted';

  @override
  String get freshnessCategorySpoiled => 'Spoiled';

  @override
  String get freshnessReportCommentLabel => 'Comment (optional)';

  @override
  String get freshnessReportCommentHint =>
      'For example: bruised on one side, the rest is fresh';

  @override
  String get freshnessReportSubmit => 'Send rating';

  @override
  String get freshnessReportSending => 'Sending...';

  @override
  String get freshnessReportSent => 'Your rating was recorded';

  @override
  String freshnessReportErrorRateLimited(int minutes) {
    return 'You have rated a lot in a short time. Try again in $minutes minutes.';
  }

  @override
  String get freshnessReportErrorNetwork =>
      'Could not reach the server. Check your connection and try again.';

  @override
  String get freshnessReportErrorGeneric =>
      'Could not send your rating. Please try again.';

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Explore';

  @override
  String get navScanProducts => 'Scan';

  @override
  String get navStores => 'Stores';

  @override
  String get navVoucherWallet => 'Vouchers';

  @override
  String get navAccount => 'Account';

  @override
  String get navSellerOverview => 'Overview';

  @override
  String get navSellerProducts => 'Products';

  @override
  String get navSellerStore => 'My store';

  @override
  String get onboardingTitle1 => 'See the data behind a product';

  @override
  String get onboardingBody1 =>
      'Every product carries a freshness score and a clear record of its history.';

  @override
  String get onboardingTitle2 => 'Check it with a photo';

  @override
  String get onboardingBody2 =>
      'Scan the label or take a photo at the counter to compare with the latest record.';

  @override
  String get onboardingTitle3 => 'Decide with confidence';

  @override
  String get onboardingBody3 =>
      'Comparing is easier when the information comes from real recorded checks.';

  @override
  String get sellerShopStatusTitle => 'Store status';

  @override
  String get sellerStatusLabel => 'Status';

  @override
  String get sellerTotalRecords => 'Total records';

  @override
  String get sellerLatestReceipt => 'Latest receipt';

  @override
  String get sellerNone => 'None yet';

  @override
  String get sellerNeedsReview => 'Needs review';

  @override
  String get sellerStable => 'Stable';

  @override
  String get sellerAddRecordTitle => 'Record a product';

  @override
  String get sellerAddRecordBody =>
      'Pick a product and save its details at the counter.';

  @override
  String get sellerNeedProductFirst => 'Create a product before recording.';

  @override
  String get sellerProductsLabel => 'Products';

  @override
  String get sellerPickProductTitle => 'Which product\'s history?';

  @override
  String sellerReceiptCopied(Object code) {
    return 'Copied receipt $code';
  }

  @override
  String get sellerHistoryNeedsProduct =>
      'History appears once there is a product.';

  @override
  String get sellerHistoryLabel => 'History';

  @override
  String get sellerTrustLabel => 'Trust';

  @override
  String get sellerRecordsToday => 'Records today';

  @override
  String get sellerBuyerAlerts => 'Buyer alerts';

  @override
  String voucherDiscountPercent(Object value) {
    return 'Save $value%';
  }

  @override
  String voucherDiscountAmount(Object amount) {
    return 'Save $amount';
  }

  @override
  String get voucherManualInfo => 'Manually entered';

  @override
  String voucherMinSpendFrom(Object amount) {
    return 'From $amount';
  }

  @override
  String get voucherExpiredLabel => 'Expired';

  @override
  String get voucherUsableLabel => 'Usable';

  @override
  String get voucherReadyLabel => 'Ready to use';

  @override
  String get voucherPerYourInput => 'Based on what you entered';

  @override
  String get qrLabelReadyTitle => 'Your QR code is ready';

  @override
  String get qrLabelReadyBody => 'Print it and stick it on the packaging.';

  @override
  String qrLabelRecordId(Object id) {
    return 'Record: $id';
  }

  @override
  String get qrLabelScanHint => 'Scan to check this product';

  @override
  String get qrLabelBackHome => 'Back to home';

  @override
  String get homeAddToCart => 'Add to list';

  @override
  String homeAddedToCart(Object name) {
    return 'Added $name';
  }

  @override
  String get homeRecentChecks => 'Recently checked products';

  @override
  String get pledgeTimelineTitle => 'Product timeline';

  @override
  String historyShowMore(Object count) {
    return 'Show $count more';
  }

  @override
  String get historyShowLess => 'Show less';

  @override
  String get pledgeHistoryEmpty => 'No records yet';

  @override
  String pledgeOriginalReceipt(Object id) {
    return 'Original receipt: $id';
  }

  @override
  String get scannerNoCamera => 'No camera found';

  @override
  String get scannerOpeningCamera => 'Opening the camera...';

  @override
  String scannerConfidence(Object percent) {
    return 'Confidence: $percent%';
  }

  @override
  String get voucherUsedShort => 'Used';

  @override
  String get navScanShort => 'Scan';

  @override
  String get sideMenuFootnote => 'Data from counters and the community';

  @override
  String get roleSeller => 'Seller';

  @override
  String get roleBuyer => 'Buyer';

  @override
  String get voucherBarcode => 'Barcode';

  @override
  String get exploreNearbyTitle => 'Stores near you';

  @override
  String get exploreViewStore => 'View store';

  @override
  String get exploreSearchNearby => 'Find stores near you';

  @override
  String get buyerCheckScanFirst =>
      'Scan a valid pledge label before checking.';

  @override
  String get authErrorInvalidCredentials => 'Wrong email or password';

  @override
  String get authErrorAccountDeleted => 'This account has been disabled';

  @override
  String get authErrorEmailTaken => 'That email is already registered';

  @override
  String get authErrorInvalidInput =>
      'Check the email and password. Passwords need at least 8 characters.';

  @override
  String get authErrorNetwork =>
      'Could not reach the server. Check the connection and try again.';

  @override
  String get authErrorGeneric => 'Sign in failed. Please try again.';

  @override
  String get authGoogleTokenError => 'Could not get a Google ID token';

  @override
  String get pledgeHistoryTitle => 'Record history';

  @override
  String get scoreLabel => 'Score';

  @override
  String qrLabelClipboard(Object pledgeId) {
    return 'VnGrocery Check\nRecord: $pledgeId\nScan the code to check this product';
  }

  @override
  String get sellerModeSubtitle => 'Seller mode';

  @override
  String scannerConfidenceValue(Object percent) {
    return 'Confidence: $percent%';
  }

  @override
  String get homeCategoryFreshProduce => 'Fresh produce';

  @override
  String get homeCategoryMeat => 'Meat';

  @override
  String get homeCategoryVegetables => 'Vegetables';

  @override
  String get homeCategoryFruit => 'Fruit';

  @override
  String get reviewSubmitFailed =>
      'Could not send your review. Please try again.';

  @override
  String get cameraCaptureTitle => 'Take a photo';

  @override
  String get cameraCaptureAction => 'Capture';

  @override
  String get pledgeCaptureHint => 'Frame the products you are recording';

  @override
  String get reviewPhotoHint => 'Take a photo to attach to your review';

  @override
  String get reviewPhotoRemoved => 'Photo removed';

  @override
  String get sellerProductImageHint => 'Photograph the product for the listing';

  @override
  String get sellerProductImageAttached => 'Photo added';

  @override
  String manualVoucherCodeScanned(Object format) {
    return 'Scanned a $format code';
  }

  @override
  String get qrLabelCopyAction => 'Copy label details';

  @override
  String get authPasswordReset => 'Password reset';

  @override
  String get authPasswordChanged => 'Password changed';

  @override
  String get pledgeHistoryDefaultTitle => 'Freshness record';

  @override
  String pledgeHistoryScoreLine(Object score, Object category) {
    return 'Score $score/10 · $category';
  }

  @override
  String pledgeHistoryScoreOnly(Object score) {
    return 'Score $score/10';
  }

  @override
  String qrLabelClipboardPledge(Object pledgeId) {
    return 'Pledge ID: $pledgeId';
  }

  @override
  String qrLabelClipboardBundle(Object bundleId) {
    return 'Bundle ID: $bundleId';
  }

  @override
  String qrLabelClipboardToken(Object token) {
    return 'Token: $token';
  }

  @override
  String get reviewAnonymousAuthor => 'A shopper';

  @override
  String get homeLoadFailedTitle => 'Could not load data';

  @override
  String get homeLoadFailedMessage =>
      'Check the connection to the server and try again.';

  @override
  String get homeRetryAction => 'Try again';

  @override
  String get homeEmptyTitle => 'No products yet';

  @override
  String get homeEmptyMessage =>
      'Products appear here once sellers record their freshness.';

  @override
  String get homeLocationUnknown => 'Turn on location';

  @override
  String get homeLocationSearching => 'Finding you…';

  @override
  String get homeLocationNearby => 'Near you';

  @override
  String get homeLocationOffHint =>
      'Turn on location to see the shops closest to you first.';

  @override
  String get homeLocationBlockedHint =>
      'Allow location for this app in Settings.';

  @override
  String get homeNoShopNearbyTitle => 'No shops near you';

  @override
  String get homeNoShopNearbyMessage =>
      'Nothing found within 20 km of where you are.';

  @override
  String get mapLocatingTitle => 'Finding where you are';

  @override
  String get mapLocatingMessage =>
      'The map will open right where you are standing.';

  @override
  String get mapLocationUnavailable =>
      'No location yet — showing the shops on file.';

  @override
  String get homeOutsideRangeNotice =>
      'No shops within 20 km. These are the closest there are.';

  @override
  String productDetailPostedAt(Object when) {
    return 'Posted $when';
  }

  @override
  String productDetailSoldBy(Object shop) {
    return 'Sold by $shop';
  }

  @override
  String get productHistoryUnavailableTitle => 'The history could not be read';

  @override
  String get productHistoryUnavailableBody =>
      'This product\'s signed record could not be fetched. Check the connection and try again.';

  @override
  String get productHistoryTitle => 'Change history';

  @override
  String get productHistorySubtitle =>
      'Every change is signed and chained by hash, and cannot be rewritten';

  @override
  String get productHistoryVerified => 'Chain intact';

  @override
  String get productHistoryBroken => 'Chain shows signs of tampering';

  @override
  String productHistoryCopied(Object sha) {
    return 'Copied $sha';
  }

  @override
  String get productHistoryActionCreated => 'Product created';

  @override
  String get productHistoryActionUpdated => 'Updated';

  @override
  String get productHistoryActionDeleted => 'Taken off the shelf';

  @override
  String get productHistoryActionModerated => 'Moderated';

  @override
  String get productHistoryEmpty => 'No changes have been recorded yet.';

  @override
  String productPriceChartTitle(Object days) {
    return 'Price over $days days';
  }

  @override
  String productPriceChartFlat(Object days) {
    return 'The price has not moved in $days days.';
  }

  @override
  String get productFieldPrice => 'Price';

  @override
  String get productFieldName => 'Name';

  @override
  String get productFieldDescription => 'Description';

  @override
  String get productFieldCategory => 'Category';

  @override
  String get productFieldFreshnessScore => 'Freshness score';

  @override
  String get productFieldFreshnessNote => 'Freshness note';

  @override
  String get productFieldStatus => 'Status';

  @override
  String get productFieldTags => 'Tags';

  @override
  String get productFieldImages => 'Images';

  @override
  String get productFieldCurrency => 'Currency';

  @override
  String get homeForYouTitle => 'Suggested for you';

  @override
  String get homePopularTitle => 'Widely trusted';

  @override
  String homeForYouBasis(Object count) {
    return 'From $count things you have done';
  }

  @override
  String get homePopularBasis =>
      'Nothing recorded for you yet — these are the most trusted choices';

  @override
  String recommendReasonCategory(Object category) {
    return 'Matches the $category you look at';
  }

  @override
  String get recommendReasonShopRated => 'A shop you reviewed';

  @override
  String get recommendReasonNear => 'Near you';

  @override
  String get recommendReasonTrust => 'High trust score';

  @override
  String get recommendReasonRated => 'Well rated';

  @override
  String get marketPriceTitle => 'Average price across shops';

  @override
  String marketPriceBasis(Object count) {
    return 'Averaged over $count shops selling the same item';
  }

  @override
  String marketPriceCheaper(Object percent) {
    return '$percent% below average';
  }

  @override
  String marketPriceDearer(Object percent) {
    return '$percent% above average';
  }

  @override
  String get marketPriceInline => 'In line with the average';

  @override
  String get marketPriceAverageLabel => 'Average';

  @override
  String get marketPriceThisShopLabel => 'This shop';

  @override
  String marketPriceRange(Object low, Object high) {
    return 'Lowest $low · Highest $high';
  }

  @override
  String get sellerDashboardNoShopTitle => 'This account has no shop yet';

  @override
  String get sellerDashboardNoShopBody =>
      'Create a shop first, then you can add products and records.';

  @override
  String get sellerDashboardNoShopAction => 'Create a shop';

  @override
  String get sellerShopSetupExit => 'Exit, back to buyer';

  @override
  String get sellerOnboardingTitle1 => 'Create your own shop';

  @override
  String get sellerOnboardingBody1 =>
      'Set a name, description, and address so buyers can find you.';

  @override
  String get sellerOnboardingTitle2 => 'List products & transparent prices';

  @override
  String get sellerOnboardingBody2 =>
      'Update unit prices, real counter photos, and printable crate QR labels so shoppers verify freshness.';

  @override
  String get sellerOnboardingTitle3 => 'Build trust';

  @override
  String get sellerOnboardingBody3 =>
      'Reply to comments and keep your trust score healthy for smoother sales.';

  @override
  String get sellerDashboardFailedTitle => 'Could not load the shop figures';

  @override
  String get sellerDashboardFailedBody => 'Check the connection and try again.';

  @override
  String get sellerShopSaveFailed =>
      'Could not save the shop. Check the connection and try again.';

  @override
  String get sellerShopLoadFailedTitle => 'Could not load the shop details';

  @override
  String get sellerShopStateActive => 'Active';

  @override
  String get sellerShopStateSuspended => 'Suspended';

  @override
  String get sellerShopStateDeleted => 'Deleted';

  @override
  String get sellerIntegrityLabel => 'Integrity';

  @override
  String homeOfferPercent(int value) {
    return '$value% off';
  }

  @override
  String homeOfferAmount(String value) {
    return '$value off';
  }

  @override
  String homeOfferMinSpend(String value) {
    return 'Spend from $value';
  }

  @override
  String homeOfferExpiry(String value) {
    return 'Until $value';
  }

  @override
  String get homeOffersTitle => 'Offers on now';

  @override
  String get homeRankedTitle => 'Picked for you';

  @override
  String get homeRankedPopularTitle => 'Products people look at';

  @override
  String get homeSpotlightTitle => 'Most looked at';

  @override
  String get homeFilterResults => 'Results';

  @override
  String get homeFilterEmpty => 'No product matches that.';

  @override
  String get accountMyChecks => 'Products I checked';

  @override
  String get myChecksTitle => 'Products I checked';

  @override
  String get myChecksEmptyTitle => 'You have not checked anything yet';

  @override
  String get myChecksEmptyBody =>
      'Scan a product code at the stall and photograph the goods — every check is saved here.';

  @override
  String get myChecksEmptyAction => 'Scan a product';

  @override
  String get myChecksFailed => 'Could not load your checks.';

  @override
  String myChecksScores(String pledged, String actual) {
    return 'Pledged $pledged · Measured $actual';
  }

  @override
  String get myChecksNoPledge => 'No pledge to compare against';

  @override
  String get myChecksPendingBadge => 'Awaiting review';

  @override
  String get myChecksPendingBody =>
      'Photo saved and awaiting review. Does not count towards the shop\'s score yet.';

  @override
  String get myCheckDetailTitle => 'Check details';

  @override
  String get myCheckDetailViewProduct => 'View product';

  @override
  String get myCheckDetailLot => 'Lot code';

  @override
  String get myCheckDetailCheckedAt => 'Checked at';

  @override
  String get trustReasonAwaitingAiReview =>
      'This check photo is awaiting review';

  @override
  String get trustReasonCategoryMismatch =>
      'The goods in the photo are not the category the seller recorded';

  @override
  String get trustReasonLowAiConfidence =>
      'The AI was not confident enough reading this photo';

  @override
  String get trustReasonScoreGapHigh =>
      'The measured score is far from what was pledged';

  @override
  String get trustReasonScoreGapWarning =>
      'The measured score is a little below what was pledged';

  @override
  String get trustReasonNoSellerPledge => 'This lot has no seller pledge';

  @override
  String get commonProduct => 'Product';

  @override
  String get accountMyActivity => 'My activity';

  @override
  String get verdictTrusted => 'Matches the pledge';

  @override
  String get verdictWarning => 'Slightly off';

  @override
  String get verdictHighRisk => 'Well off';

  @override
  String get verdictNoPledge => 'No pledge yet';

  @override
  String get verdictUnknown => 'Unclear';

  @override
  String get sellerProductEditTitle => 'Edit product';

  @override
  String get sellerProductActionEdit => 'Edit details';

  @override
  String get sellerProductActionPublish => 'Put on sale';

  @override
  String get sellerProductActionArchive => 'Hide from the shop';

  @override
  String get sellerProductActionRepublish => 'Sell again';

  @override
  String get sellerProductActionDelete => 'Delete product';

  @override
  String get sellerProductPublishHint =>
      'For example: stock arrived, selling again';

  @override
  String get sellerProductArchiveHint => 'For example: sold out, pausing sales';

  @override
  String get sellerProductDeleteHint => 'For example: listed the wrong product';

  @override
  String get sellerProductStatusChanged => 'Status updated';

  @override
  String get sellerProductStatusFailed => 'The status could not be changed';

  @override
  String get sellerProductDeleted => 'Product deleted';

  @override
  String get sellerProductDeleteFailed => 'The product could not be deleted';

  @override
  String get sellerProductUpdated => 'Changes saved';

  @override
  String get voucherSectionTitle => 'Offers from this shop';

  @override
  String get voucherClaim => 'Claim';

  @override
  String get voucherClaimed => 'Claimed';

  @override
  String get voucherSoldOut => 'All gone';

  @override
  String get voucherClaimedOk => 'Saved to your voucher wallet';

  @override
  String get voucherClaimFailed => 'The offer could not be claimed';

  @override
  String get voucherGoneNow => 'That offer has just run out or been stopped';

  @override
  String voucherRemaining(int count) {
    return '$count left';
  }

  @override
  String get voucherUnlimited => 'No limit';

  @override
  String get voucherEmpty => 'This shop is not running any offers.';

  @override
  String get voucherFailed => 'The offers could not be loaded.';

  @override
  String get voucherCreateTitle => 'New offer';

  @override
  String get voucherCreateAction => 'Create offer';

  @override
  String get voucherFieldCode => 'Offer code';

  @override
  String get voucherFieldTitle => 'Offer name';

  @override
  String get voucherFieldDiscount => 'Discount';

  @override
  String get voucherFieldPercent => 'Discount as a percentage';

  @override
  String get voucherFieldMinSpend => 'Minimum spend (đ)';

  @override
  String get voucherFieldQuantity => 'Quantity';

  @override
  String get voucherFieldQuantityHint => 'Leave blank for no limit';

  @override
  String get voucherFieldExpiry => 'Valid until';

  @override
  String get voucherPickExpiry => 'Pick an expiry date';

  @override
  String get voucherCreated => 'Offer created';

  @override
  String get voucherCreateFailed => 'The offer could not be created';

  @override
  String get voucherCodeTaken => 'That code is already taken';

  @override
  String get sellerVouchersTitle => 'Shop offers';

  @override
  String get sellerVouchersEmptyTitle => 'No offers yet';

  @override
  String get sellerVouchersEmptyBody =>
      'Create one and it shows on your shop page and in the offer slot on the home screen.';

  @override
  String sellerVouchersClaimedOf(int claimed, int total) {
    return '$claimed of $total claimed';
  }

  @override
  String sellerVouchersClaimedFree(int claimed) {
    return '$claimed claimed';
  }

  @override
  String get engagementFollow => 'Follow';

  @override
  String get engagementFollowing => 'Following';

  @override
  String engagementFollowers(int count) {
    return '$count followers';
  }

  @override
  String engagementLikes(int count) {
    return '$count likes';
  }

  @override
  String engagementLoves(int count) {
    return '$count loves';
  }

  @override
  String get engagementAnchored => 'Written on chain';

  @override
  String get engagementAnchorPending => 'Waiting to be written on chain';

  @override
  String engagementAnchoredAt(String time) {
    return 'Written at $time';
  }

  @override
  String get engagementFailed => 'Could not read the reactions';

  @override
  String get engagementActionFailed =>
      'That did not register, please try again';

  @override
  String get activityTitle => 'Activity history';

  @override
  String get activityEmptyTitle => 'Nothing here yet';

  @override
  String get activityEmptyBody =>
      'Every follow, like, comment and product check is signed and recorded here.';

  @override
  String get activityFailed => 'Could not load your activity history';

  @override
  String get activityRetry => 'Try again';

  @override
  String get activityVerifyAction => 'Verify';

  @override
  String get activityVerifyFailed => 'Could not verify right now';

  @override
  String get activityVerifiedOk =>
      'Intact: signature, hash and chain link all match';

  @override
  String get activityVerifiedBroken =>
      'Mismatch — this entry was altered or a link is missing';

  @override
  String get activityUnsigned => 'Older entry, no signature to verify';

  @override
  String get activityVerifiedBadge => 'Intact';

  @override
  String get activityUnverifiedBadge => 'Not checked';

  @override
  String get activityBrokenBadge => 'Mismatch';

  @override
  String get activityDetailTitle => 'Entry details';

  @override
  String get activityDetailHash => 'Content hash';

  @override
  String get activityDetailSignature => 'Signature';

  @override
  String get activityDetailPrevious => 'Previous link';

  @override
  String get activityDetailContentMatch => 'Content hash matches';

  @override
  String get activityDetailSignatureMatch => 'Signature valid';

  @override
  String get activityDetailChainMatch => 'Chain link matches';

  @override
  String activitySequence(int sequence) {
    return 'Number $sequence in the chain';
  }

  @override
  String get activityFollowAdded => 'Followed a shop';

  @override
  String get activityFollowRemoved => 'Unfollowed a shop';

  @override
  String get activityLikeAdded => 'Liked a product';

  @override
  String get activityLikeRemoved => 'Removed a like';

  @override
  String get activityLoveAdded => 'Loved a product';

  @override
  String get activityLoveRemoved => 'Removed a heart';

  @override
  String get activityCheckCompleted => 'Checked a product at the stall';

  @override
  String get activityCommentCreated => 'Commented on a product';

  @override
  String get activityCommentUpdated => 'Edited a comment';

  @override
  String get activityCommentDeleted => 'Deleted a comment';

  @override
  String get activityReviewCreated => 'Reviewed a shop';

  @override
  String get activityReviewUpdated => 'Edited a shop review';

  @override
  String get activityReviewDeleted => 'Deleted a shop review';

  @override
  String get activityPledgeCommitted => 'Committed a pledge on chain';

  @override
  String get activityPledgeRevoked => 'Revoked a pledge';

  @override
  String get activityPledgeReanchored => 'Re-anchored a pledge on chain';

  @override
  String get activityShopUpdated => 'Updated the shop';

  @override
  String get activityAccountCreated => 'Created the account';

  @override
  String get activityProductCreated => 'Added a product';

  @override
  String get activityProductUpdated => 'Edited a product';

  @override
  String get activityProductDeleted => 'Deleted a product';

  @override
  String get activityProductModerated => 'A moderator ruled on a product';

  @override
  String get activityShopCreated => 'Opened the shop';

  @override
  String get activityShopDeleted => 'Closed the shop';

  @override
  String get activityShopModerated => 'A moderator ruled on the shop';

  @override
  String get activityCommentApproved => 'A comment was approved';

  @override
  String get activityCommentRejected => 'A comment was held back';

  @override
  String get activityFreshnessCreated => 'Reported freshness';

  @override
  String get activityFreshnessReviewed => 'Freshness report re-scored';

  @override
  String get activityFreshnessModerated =>
      'A moderator ruled on a freshness report';

  @override
  String get activityCertificationReviewed => 'A certification was reviewed';

  @override
  String get activityCheckModerated => 'A moderator ruled on a check';

  @override
  String get activityAccountDeleted => 'Deleted the account';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptyBody =>
      'This is where a decision about your shop, product or comment shows up.';

  @override
  String get notificationsFailed => 'Could not load notifications';

  @override
  String get accountNotifications => 'Notifications';

  @override
  String accountNotificationsUnread(int count) {
    return '$count unread';
  }

  @override
  String get accountActivityHistory => 'Activity history';

  @override
  String get sellerCertsTitle => 'Certifications';

  @override
  String get sellerCertsHint =>
      'An admin checks each claim before buyers see it. Editing a claim that was already passed sends it back for review.';

  @override
  String get sellerCertsAdd => 'Add a certification';

  @override
  String get sellerCertsRemove => 'Remove this certification';

  @override
  String get sellerCertsKindLabel => 'Type';

  @override
  String get sellerCertsNameLabel => 'Certification name';

  @override
  String get sellerCertsIssuerLabel => 'Issued by';

  @override
  String get sellerCertsNumberLabel => 'Certificate number';

  @override
  String get sellerCertsStarsLabel => 'OCOP rating';

  @override
  String get sellerCertsExpiryLabel => 'Valid until';

  @override
  String get sellerCertsReviewedNote =>
      'This claim was already reviewed. Changing it sends it back to the queue.';

  @override
  String get sellerClipsTitle => 'Demo clips';

  @override
  String get sellerClipsHint =>
      'A short clip of the goods, up to 30 seconds. Optional.';

  @override
  String get sellerClipsAdd => 'Record a clip';

  @override
  String get sellerClipsRemove => 'Remove this clip';

  @override
  String get sellerClipUploadFailed =>
      'The clip could not be uploaded. Try again.';

  @override
  String get sellerClipRecordTitle => 'Record a demo clip';

  @override
  String get sellerClipRecordStart => 'Start recording';

  @override
  String get sellerClipRecordStop => 'Stop and use';

  @override
  String sellerClipRecordHint(int seconds) {
    return 'Up to $seconds seconds, with sound.';
  }

  @override
  String sellerClipRecordElapsed(int elapsed, int total) {
    return '${elapsed}s of ${total}s';
  }

  @override
  String get sellerClipRecordFailed => 'The camera is not available.';

  @override
  String get sellerSpecsTitle => 'Product specifications';

  @override
  String get sellerSpecsHint =>
      'What buyers ask most: origin, weight, how to store it.';

  @override
  String get sellerSpecsKeyLabel => 'Name';

  @override
  String get sellerSpecsValueLabel => 'Value';

  @override
  String get sellerSpecsAdd => 'Add specification';

  @override
  String get sellerSpecsRemove => 'Remove specification';

  @override
  String get sellerDescTitle => 'Detailed description';

  @override
  String get sellerDescTemplate => 'Use a template';

  @override
  String get sellerDescAddHeading => 'Heading';

  @override
  String get sellerDescAddParagraph => 'Paragraph';

  @override
  String get sellerDescAddBullets => 'Bullet list';

  @override
  String get sellerDescRemoveBlock => 'Remove block';

  @override
  String get sellerDescMoveUp => 'Move up';

  @override
  String get sellerDescMoveDown => 'Move down';

  @override
  String get sellerDescHeadingHint => 'For example: Highlights';

  @override
  String get sellerDescParagraphHint =>
      'Write a short paragraph about the product';

  @override
  String get sellerDescBulletsHint => 'One point per line';

  @override
  String get sellerDescPledgeNotice =>
      'The description introduces the product. A claim about freshness must be made as a Pledge so it is signed into the chain.';

  @override
  String get sellerDescTemplateHighlights => 'Highlights';

  @override
  String get sellerDescTemplateUsage => 'How to use';

  @override
  String get sellerDescTemplateStorage => 'Care & storage';

  @override
  String get sellerDescTemplatePackaging => 'Packaging';
}
