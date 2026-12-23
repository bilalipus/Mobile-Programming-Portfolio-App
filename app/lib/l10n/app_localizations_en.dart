// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navAddAsset => 'Add Asset';

  @override
  String get navProfile => 'Profile';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get yourAssets => 'Your Assets';

  @override
  String get noAssets =>
      'No assets yet.\nAdd your first one from the Add Asset tab.';

  @override
  String get trySamplePortfolio => 'Try a sample portfolio';

  @override
  String pricesLive(String time) {
    return 'Live prices · updated $time';
  }

  @override
  String pricesSample(String time) {
    return 'Live prices unavailable, showing sample prices. $time';
  }

  @override
  String boughtAtNow(String paid, String now) {
    return 'Bought at $paid · Now $now';
  }

  @override
  String depositedAmount(String amount) {
    return 'Deposited $amount';
  }

  @override
  String get deleteAssetTitle => 'Delete asset?';

  @override
  String deleteAssetBody(String name) {
    return '$name will be removed from your portfolio.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String assetAdded(String name) {
    return '$name added';
  }

  @override
  String get pastYear => 'Past year';

  @override
  String get today => 'Today';

  @override
  String get valueHistoryNote => 'Value of your current holdings over time.';

  @override
  String get totalBalance => 'Total Balance';

  @override
  String get loadingHistory => 'Loading price history…';

  @override
  String get otherSlice => 'Other';

  @override
  String get gainToday => 'today';

  @override
  String get gainThisWeek => 'this week';

  @override
  String get gainAllTime => 'all time';

  @override
  String get period1D => '1D';

  @override
  String get period1W => '1W';

  @override
  String get periodAll => 'All';

  @override
  String get typeBist => 'BIST';

  @override
  String get typeUs => 'US Stock';

  @override
  String get typeCrypto => 'Crypto';

  @override
  String get typeGold => 'Gold';

  @override
  String get typeSilver => 'Silver';

  @override
  String get typeForex => 'Forex';

  @override
  String get typeDeposit => 'Deposit';

  @override
  String get unitGram => 'Gram';

  @override
  String get unitQuarter => 'Quarter';

  @override
  String get unitHalf => 'Half';

  @override
  String get unitFull => 'Full';

  @override
  String goldName(String unit) {
    return '$unit Gold';
  }

  @override
  String get silverName => 'Silver';

  @override
  String depositName(String rate) {
    return 'Deposit $rate%';
  }

  @override
  String get qtyShares => 'shares';

  @override
  String get qtyPieces => 'pcs';

  @override
  String get qtyGrams => 'g';

  @override
  String get assetTypeLabel => 'Asset type';

  @override
  String get addAssetButton => 'Add Asset';

  @override
  String get quantityShares => 'Quantity (shares)';

  @override
  String get pricePerShareTry => 'Purchase price per share (₺)';

  @override
  String get pricePerShareUsd => 'Purchase price per share (\$)';

  @override
  String get quantityCoins => 'Quantity (coins)';

  @override
  String get pricePerCoinUsd => 'Purchase price per coin (\$)';

  @override
  String get cryptoNote =>
      'Crypto is tracked in dollars. Prices can swing a lot.';

  @override
  String get quantityGrams => 'Quantity (grams)';

  @override
  String get quantityPieces => 'Quantity (pieces)';

  @override
  String get pricePerGramTry => 'Purchase price per gram (₺)';

  @override
  String pricePerGoldUnitTry(String unit) {
    return 'Purchase price per $unit (₺)';
  }

  @override
  String get amountDeposited => 'Amount deposited (₺)';

  @override
  String get yearlyInterestRate => 'Yearly interest rate (%)';

  @override
  String get startDate => 'Start date';

  @override
  String get depositNote =>
      'Interest is added daily: amount × rate × days / 365. Use the rate after tax to see what you will actually get.';

  @override
  String get unitLabel => 'Unit';

  @override
  String get currencyLabel => 'Currency';

  @override
  String amountInCurrency(String currency) {
    return 'Amount ($currency)';
  }

  @override
  String purchaseRate(String currency) {
    return 'Purchase rate (₺ per 1 $currency)';
  }

  @override
  String get usNote =>
      'US stocks are tracked in dollars, so no exchange rate is needed.';

  @override
  String get enterNumber => 'Enter a number';

  @override
  String get mustBePositive => 'Must be greater than 0';

  @override
  String get symbolLabel => 'Symbol';

  @override
  String get symbolHintBist => 'Ticker or company, e.g. THYAO';

  @override
  String get symbolHintCrypto => 'Coin or name, e.g. BTC';

  @override
  String get symbolHintUs => 'Ticker or company, e.g. AAPL';

  @override
  String get fieldRequired => 'Required';

  @override
  String get noSymbolMatches =>
      'No matches. You can still add the ticker as typed.';

  @override
  String get currencyUSD => 'US Dollar';

  @override
  String get currencyEUR => 'Euro';

  @override
  String get currencyGBP => 'British Pound';

  @override
  String get currencyCHF => 'Swiss Franc';

  @override
  String get currencyJPY => 'Japanese Yen';

  @override
  String get currencyCAD => 'Canadian Dollar';

  @override
  String get currencyAUD => 'Australian Dollar';

  @override
  String get currencySAR => 'Saudi Riyal';

  @override
  String get riskAssessment => 'Risk Assessment';

  @override
  String questionProgress(String current, String total, String dimension) {
    return 'Question $current of $total · $dimension';
  }

  @override
  String get nextButton => 'Next';

  @override
  String get seeMyResult => 'See My Result';

  @override
  String get dimensionCapacity => 'Your situation';

  @override
  String get dimensionTolerance => 'Your comfort with risk';

  @override
  String get q1 => 'How old are you?';

  @override
  String get q1Hint =>
      'Younger investors have more years to recover from a loss.';

  @override
  String get q1o1 => 'Under 30';

  @override
  String get q1o2 => '30–39';

  @override
  String get q1o3 => '40–49';

  @override
  String get q1o4 => '50–59';

  @override
  String get q1o5 => '60–69';

  @override
  String get q1o6 => '70 or older';

  @override
  String get q2 => 'When will you need most of this money?';

  @override
  String get q2Hint =>
      'Riskier assets need more time to make up for bad years.';

  @override
  String get q2o1 => 'Within 1 year';

  @override
  String get q2o2 => 'In 1–2 years';

  @override
  String get q2o3 => 'In 2–3 years';

  @override
  String get q2o4 => 'In 3–5 years';

  @override
  String get q2o5 => 'In 5–10 years';

  @override
  String get q2o6 => 'In more than 10 years';

  @override
  String get q3 =>
      'How many months of expenses do you have saved for emergencies?';

  @override
  String get q3Hint => 'Without a cushion you may have to sell at a loss.';

  @override
  String get q3o1 => 'None';

  @override
  String get q3o2 => 'Less than 3 months';

  @override
  String get q3o3 => '3–6 months';

  @override
  String get q3o4 => 'More than 6 months';

  @override
  String get q4 => 'What share of your total savings is this portfolio?';

  @override
  String get q4o1 => 'More than 75%';

  @override
  String get q4o2 => '50–75%';

  @override
  String get q4o3 => '25–50%';

  @override
  String get q4o4 => 'Less than 25%';

  @override
  String get q5 => 'How would you describe your income?';

  @override
  String get q5o1 => 'No regular income';

  @override
  String get q5o2 => 'Irregular';

  @override
  String get q5o3 => 'Regular, but it could change';

  @override
  String get q5o4 => 'Regular and secure';

  @override
  String get q6 =>
      'In a bad year, what is the largest loss you could accept without selling?';

  @override
  String get q6Hint => 'A \"bad year\" is one of the worst 1 in 20 years.';

  @override
  String get q6o1 => 'I do not want any loss';

  @override
  String get q6o2 => 'Up to 3%';

  @override
  String get q6o3 => 'Up to 7%';

  @override
  String get q6o4 => 'Up to 15%';

  @override
  String get q6o5 => 'Up to 22%';

  @override
  String get q6o6 => 'Up to 35%';

  @override
  String get q6o7 => 'More than 35%';

  @override
  String get q7 =>
      'You invest ₺100,000 for one year. Which range of outcomes would you choose?';

  @override
  String get q7Hint =>
      'Worst and best case in 19 out of 20 years. Higher possible gains come with deeper possible losses.';

  @override
  String get q7o1 => '₺100,500 to ₺105,500';

  @override
  String get q7o2 => '₺98,500 to ₺111,500';

  @override
  String get q7o3 => '₺94,000 to ₺120,000';

  @override
  String get q7o4 => '₺89,000 to ₺129,000';

  @override
  String get q7o5 => '₺78,000 to ₺144,000';

  @override
  String get q7o6 => '₺64,000 to ₺162,000';

  @override
  String get q8 =>
      'Your ₺100,000 falls to ₺80,000 in two months. What do you do?';

  @override
  String get q8o1 => 'Sell everything';

  @override
  String get q8o2 => 'Sell some of it';

  @override
  String get q8o3 => 'Wait and do nothing';

  @override
  String get q8o4 => 'Buy more while it is cheap';

  @override
  String get q9 => 'What have you invested in before?';

  @override
  String get q9o1 => 'Nothing yet';

  @override
  String get q9o2 => 'Deposits, gold or foreign currency';

  @override
  String get q9o3 => 'Funds or a few stocks';

  @override
  String get q9o4 => 'Stocks regularly, crypto or derivatives';

  @override
  String get q10 => 'What is your main goal?';

  @override
  String get q10o1 => 'Keep up with inflation without losing money';

  @override
  String get q10o2 => 'A steady income';

  @override
  String get q10o3 => 'Balanced growth';

  @override
  String get q10o4 => 'Long-term growth';

  @override
  String get q10o5 => 'Maximum growth, even with big swings';

  @override
  String get yourRiskLevel => 'Your Risk Level';

  @override
  String get outOf7 => 'out of 7';

  @override
  String levelSwings(String range) {
    return 'Portfolios at this level typically swing $range a year.';
  }

  @override
  String get swing1 => 'under 0.5%';

  @override
  String get swing2 => '0.5–2%';

  @override
  String get swing3 => '2–5%';

  @override
  String get swing4 => '5–10%';

  @override
  String get swing5 => '10–15%';

  @override
  String get swing6 => '15–25%';

  @override
  String get swing7 => 'over 25%';

  @override
  String get abilityToTakeRisk => 'Ability to take risk';

  @override
  String get willingnessToTakeRisk => 'Willingness to take risk';

  @override
  String get lowerOfTwo => 'Your level is the lower of the two.';

  @override
  String get continueButton => 'Continue';

  @override
  String get riskShort => 'Risk';

  @override
  String get measuringRisk => 'Measuring portfolio risk…';

  @override
  String get riskNotAvailable => 'Portfolio risk is not available yet.';

  @override
  String get riskErrorNoHistory => 'Could not load price history.';

  @override
  String get riskErrorNotEnough => 'Not enough price history to measure risk.';

  @override
  String riskSummary(String profile, String portfolio) {
    return 'You $profile · Portfolio $portfolio';
  }

  @override
  String get fitsShort => 'Fits you';

  @override
  String get fitsLong => 'Fits your profile';

  @override
  String get riskierShort => 'Riskier';

  @override
  String get riskierLong => 'Riskier than your profile';

  @override
  String get saferShort => 'More cautious';

  @override
  String get saferLong => 'More cautious than your profile';

  @override
  String get riskCheck => 'Risk Check';

  @override
  String get yourRiskProfile => 'Your risk profile';

  @override
  String get yourPortfolio => 'Your portfolio';

  @override
  String get howMeasured => 'How it is measured';

  @override
  String annualVolatility(String value) {
    return 'Annual volatility: $value';
  }

  @override
  String howMeasuredBody(String days) {
    return 'We take the daily price changes of your assets over the last $days trading days, combine them by each asset\'s share of your portfolio, and place the yearly swing on the 1–7 scale used for investment funds.';
  }

  @override
  String get sampleHistoryNote =>
      'Live prices were unavailable, so this uses sample price history.';

  @override
  String fitExplainFits(String steps) {
    return 'The two levels are less than $steps steps apart.';
  }

  @override
  String get fitExplainRiskier =>
      'Your portfolio swings more than you said you are comfortable with. Lower-risk assets would bring it closer to your profile.';

  @override
  String get fitExplainSafer =>
      'You are taking less risk than you said you are comfortable with.';

  @override
  String get suggestionsTitle => 'Suggestions';

  @override
  String get insightsDisclaimer =>
      'General information based on your answers and holdings, not investment advice.';

  @override
  String get insRiskierTitle => 'Riskier than your profile';

  @override
  String insRiskierBody(String swing, String portfolio, String profile) {
    return 'Your portfolio swings about $swing a year (level $portfolio), more than your level $profile. Moving some money from stocks or crypto into a deposit, gold or foreign currency would lower the swings.';
  }

  @override
  String get insSaferTitle => 'You could take more risk';

  @override
  String insSaferBody(String portfolio, String profile) {
    return 'Your portfolio is at level $portfolio, below your level $profile. Over long periods, a larger share of stocks has usually grown more, with bigger swings on the way.';
  }

  @override
  String insConcentrationTitle(String name, String share) {
    return '$name is $share of your portfolio';
  }

  @override
  String insConcentrationBody(String name, String drop) {
    return 'If $name fell 20%, your whole portfolio would fall about $drop. Spreading money over more holdings reduces the damage one of them can do.';
  }

  @override
  String insOneTypeTitle(String type) {
    return 'All your money is in $type';
  }

  @override
  String insOneTypeBody(String suggestion) {
    return 'Assets of one kind tend to rise and fall together. Consider spreading into $suggestion.';
  }

  @override
  String get spreadFromStocks =>
      'gold, foreign currency or a deposit, which often move differently';

  @override
  String get spreadFromMetals => 'stocks or foreign currency';

  @override
  String get spreadFromForex => 'gold or stocks';

  @override
  String get spreadFromDeposit => 'stocks or gold for long-term growth';

  @override
  String get kindBist => 'BIST stocks';

  @override
  String get kindUs => 'US stocks';

  @override
  String get kindCrypto => 'crypto';

  @override
  String get kindGold => 'gold';

  @override
  String get kindSilver => 'silver';

  @override
  String get kindForex => 'foreign currency';

  @override
  String get kindDeposit => 'deposits';

  @override
  String insCryptoTitle(String share) {
    return 'Crypto is $share of your portfolio';
  }

  @override
  String insCryptoBody(String level, String limit) {
    return 'Crypto prices often swing more than 50% in a year. For level $level, keeping it under $limit limits the damage of a crash.';
  }

  @override
  String insStocksHighTitle(String share) {
    return '$share of your money is in stocks and crypto';
  }

  @override
  String insStocksHighBody(String level, String target) {
    return 'A typical mix for level $level has about $target in stocks and the rest in lower-risk assets like a deposit, gold or foreign currency.';
  }

  @override
  String insStocksLowTitle(String share) {
    return 'Only $share of your money is in stocks and crypto';
  }

  @override
  String insStocksLowBody(String level, String target) {
    return 'A typical mix for level $level has about $target in stocks, which has usually grown more over the long run.';
  }

  @override
  String get insLiraTitle => 'All your assets are priced in lira';

  @override
  String get insLiraBody =>
      'Gold, foreign currency or US stocks can protect part of your savings when the lira loses value; a deposit only does so if its rate beats inflation.';

  @override
  String get insGoodTitle => 'Well spread for your profile';

  @override
  String get insGoodBody =>
      'Your portfolio matches your risk level and is not tied to a single holding.';

  @override
  String ageValue(String age) {
    return 'Age $age';
  }

  @override
  String get investor => 'Investor';

  @override
  String get notSet => 'Not set';

  @override
  String get retakeRiskTest => 'Retake Risk Test';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle => 'Name and age';

  @override
  String get signOut => 'Sign Out';

  @override
  String get languageTitle => 'Language';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameHelper => 'Used in the greeting on Home';

  @override
  String get ageLabel => 'Age';

  @override
  String get ageHelper =>
      'Fills in the age question when you retake the risk test';

  @override
  String get settingsNote =>
      'Saved on this phone only. Leave a field empty to remove it.';

  @override
  String get saveButton => 'Save';

  @override
  String get settingsSaved => 'Settings saved';

  @override
  String get ageWholeNumber => 'Enter a whole number';

  @override
  String ageRange(String min, String max) {
    return 'Between $min and $max';
  }

  @override
  String get tagline => 'Know what you own. Know what you can handle.';

  @override
  String get createYourAccount => 'Create your account';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Password';

  @override
  String atLeastCharacters(String count) {
    return 'At least $count characters';
  }

  @override
  String get hidePassword => 'Hide password';

  @override
  String get showPassword => 'Show password';

  @override
  String get repeatPassword => 'Repeat password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get createAccountButton => 'Create Account';

  @override
  String get signInButton => 'Sign In';

  @override
  String get haveAccount => 'Already have an account? Sign in';

  @override
  String get newHere => 'New here? Create an account';

  @override
  String get orDivider => 'or';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueAsGuest => 'Continue as guest';

  @override
  String get enterEmail => 'Enter your e-mail';

  @override
  String get enterValidEmail => 'Enter a valid e-mail';

  @override
  String get enterPassword => 'Enter a password';

  @override
  String get enterName => 'Enter your name';

  @override
  String get authInvalidEmail => 'That e-mail address is not valid.';

  @override
  String get authUserDisabled => 'This account has been disabled.';

  @override
  String get authWrongCredentials => 'E-mail or password is incorrect.';

  @override
  String get authEmailInUse =>
      'An account with this e-mail already exists. Sign in instead.';

  @override
  String get authWeakPassword => 'Choose a stronger password.';

  @override
  String get authTooManyRequests =>
      'Too many attempts. Try again in a few minutes.';

  @override
  String get authNoInternet => 'No internet connection.';

  @override
  String get authEmailSignInOff =>
      'E-mail sign-in is not turned on for this app yet.';

  @override
  String get authUnknownError => 'Something went wrong. Please try again.';

  @override
  String get authResetNeedsEmail =>
      'Enter your e-mail above, then tap \"Forgot password?\".';

  @override
  String authResetSent(String email) {
    return 'We sent a link to reset your password to $email.';
  }

  @override
  String authActionFailed(String action) {
    return '$action failed. Please try again.';
  }

  @override
  String get actionGoogleSignIn => 'Google sign-in';

  @override
  String get actionSignIn => 'Sign-in';

  @override
  String get actionSignUp => 'Sign-up';

  @override
  String get actionReset => 'Reset';
}
