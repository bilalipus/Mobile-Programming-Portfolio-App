import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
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
    Locale('tr'),
  ];

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navAddAsset.
  ///
  /// In en, this message translates to:
  /// **'Add Asset'**
  String get navAddAsset;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @greetingWithName.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String greetingWithName(String greeting, String name);

  /// No description provided for @yourAssets.
  ///
  /// In en, this message translates to:
  /// **'Your Assets'**
  String get yourAssets;

  /// No description provided for @noAssets.
  ///
  /// In en, this message translates to:
  /// **'No assets yet.\nAdd your first one from the Add Asset tab.'**
  String get noAssets;

  /// No description provided for @trySamplePortfolio.
  ///
  /// In en, this message translates to:
  /// **'Try a sample portfolio'**
  String get trySamplePortfolio;

  /// No description provided for @pricesLive.
  ///
  /// In en, this message translates to:
  /// **'Live prices · updated {time}'**
  String pricesLive(String time);

  /// No description provided for @pricesSample.
  ///
  /// In en, this message translates to:
  /// **'Live prices unavailable, showing sample prices. {time}'**
  String pricesSample(String time);

  /// No description provided for @boughtAtNow.
  ///
  /// In en, this message translates to:
  /// **'Bought at {paid} · Now {now}'**
  String boughtAtNow(String paid, String now);

  /// No description provided for @depositedAmount.
  ///
  /// In en, this message translates to:
  /// **'Deposited {amount}'**
  String depositedAmount(String amount);

  /// No description provided for @deleteAssetTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete asset?'**
  String get deleteAssetTitle;

  /// No description provided for @deleteAssetBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed from your portfolio.'**
  String deleteAssetBody(String name);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @assetAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String assetAdded(String name);

  /// No description provided for @pastYear.
  ///
  /// In en, this message translates to:
  /// **'Past year'**
  String get pastYear;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @valueHistoryNote.
  ///
  /// In en, this message translates to:
  /// **'Value of your current holdings over time.'**
  String get valueHistoryNote;

  /// No description provided for @totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Balance'**
  String get totalBalance;

  /// No description provided for @loadingHistory.
  ///
  /// In en, this message translates to:
  /// **'Loading price history…'**
  String get loadingHistory;

  /// No description provided for @otherSlice.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherSlice;

  /// No description provided for @gainToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get gainToday;

  /// No description provided for @gainThisWeek.
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get gainThisWeek;

  /// No description provided for @gainAllTime.
  ///
  /// In en, this message translates to:
  /// **'all time'**
  String get gainAllTime;

  /// No description provided for @period1D.
  ///
  /// In en, this message translates to:
  /// **'1D'**
  String get period1D;

  /// No description provided for @period1W.
  ///
  /// In en, this message translates to:
  /// **'1W'**
  String get period1W;

  /// No description provided for @periodAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get periodAll;

  /// No description provided for @typeBist.
  ///
  /// In en, this message translates to:
  /// **'BIST'**
  String get typeBist;

  /// No description provided for @typeUs.
  ///
  /// In en, this message translates to:
  /// **'US Stock'**
  String get typeUs;

  /// No description provided for @typeCrypto.
  ///
  /// In en, this message translates to:
  /// **'Crypto'**
  String get typeCrypto;

  /// No description provided for @typeGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get typeGold;

  /// No description provided for @typeSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get typeSilver;

  /// No description provided for @typeForex.
  ///
  /// In en, this message translates to:
  /// **'Forex'**
  String get typeForex;

  /// No description provided for @typeDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get typeDeposit;

  /// No description provided for @unitGram.
  ///
  /// In en, this message translates to:
  /// **'Gram'**
  String get unitGram;

  /// No description provided for @unitQuarter.
  ///
  /// In en, this message translates to:
  /// **'Quarter'**
  String get unitQuarter;

  /// No description provided for @unitHalf.
  ///
  /// In en, this message translates to:
  /// **'Half'**
  String get unitHalf;

  /// No description provided for @unitFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get unitFull;

  /// No description provided for @goldName.
  ///
  /// In en, this message translates to:
  /// **'{unit} Gold'**
  String goldName(String unit);

  /// No description provided for @silverName.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get silverName;

  /// No description provided for @depositName.
  ///
  /// In en, this message translates to:
  /// **'Deposit {rate}%'**
  String depositName(String rate);

  /// No description provided for @qtyShares.
  ///
  /// In en, this message translates to:
  /// **'shares'**
  String get qtyShares;

  /// No description provided for @qtyPieces.
  ///
  /// In en, this message translates to:
  /// **'pcs'**
  String get qtyPieces;

  /// No description provided for @qtyGrams.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get qtyGrams;

  /// No description provided for @assetTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Asset type'**
  String get assetTypeLabel;

  /// No description provided for @addAssetButton.
  ///
  /// In en, this message translates to:
  /// **'Add Asset'**
  String get addAssetButton;

  /// No description provided for @quantityShares.
  ///
  /// In en, this message translates to:
  /// **'Quantity (shares)'**
  String get quantityShares;

  /// No description provided for @pricePerShareTry.
  ///
  /// In en, this message translates to:
  /// **'Purchase price per share (₺)'**
  String get pricePerShareTry;

  /// No description provided for @pricePerShareUsd.
  ///
  /// In en, this message translates to:
  /// **'Purchase price per share (\$)'**
  String get pricePerShareUsd;

  /// No description provided for @quantityCoins.
  ///
  /// In en, this message translates to:
  /// **'Quantity (coins)'**
  String get quantityCoins;

  /// No description provided for @pricePerCoinUsd.
  ///
  /// In en, this message translates to:
  /// **'Purchase price per coin (\$)'**
  String get pricePerCoinUsd;

  /// No description provided for @cryptoNote.
  ///
  /// In en, this message translates to:
  /// **'Crypto is tracked in dollars. Prices can swing a lot.'**
  String get cryptoNote;

  /// No description provided for @quantityGrams.
  ///
  /// In en, this message translates to:
  /// **'Quantity (grams)'**
  String get quantityGrams;

  /// No description provided for @quantityPieces.
  ///
  /// In en, this message translates to:
  /// **'Quantity (pieces)'**
  String get quantityPieces;

  /// No description provided for @pricePerGramTry.
  ///
  /// In en, this message translates to:
  /// **'Purchase price per gram (₺)'**
  String get pricePerGramTry;

  /// No description provided for @pricePerGoldUnitTry.
  ///
  /// In en, this message translates to:
  /// **'Purchase price per {unit} (₺)'**
  String pricePerGoldUnitTry(String unit);

  /// No description provided for @amountDeposited.
  ///
  /// In en, this message translates to:
  /// **'Amount deposited (₺)'**
  String get amountDeposited;

  /// No description provided for @yearlyInterestRate.
  ///
  /// In en, this message translates to:
  /// **'Yearly interest rate (%)'**
  String get yearlyInterestRate;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @depositNote.
  ///
  /// In en, this message translates to:
  /// **'Interest is added daily: amount × rate × days / 365. Use the rate after tax to see what you will actually get.'**
  String get depositNote;

  /// No description provided for @unitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitLabel;

  /// No description provided for @currencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyLabel;

  /// No description provided for @amountInCurrency.
  ///
  /// In en, this message translates to:
  /// **'Amount ({currency})'**
  String amountInCurrency(String currency);

  /// No description provided for @purchaseRate.
  ///
  /// In en, this message translates to:
  /// **'Purchase rate (₺ per 1 {currency})'**
  String purchaseRate(String currency);

  /// No description provided for @usNote.
  ///
  /// In en, this message translates to:
  /// **'US stocks are tracked in dollars, so no exchange rate is needed.'**
  String get usNote;

  /// No description provided for @enterNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get enterNumber;

  /// No description provided for @mustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Must be greater than 0'**
  String get mustBePositive;

  /// No description provided for @symbolLabel.
  ///
  /// In en, this message translates to:
  /// **'Symbol'**
  String get symbolLabel;

  /// No description provided for @symbolHintBist.
  ///
  /// In en, this message translates to:
  /// **'Ticker or company, e.g. THYAO'**
  String get symbolHintBist;

  /// No description provided for @symbolHintCrypto.
  ///
  /// In en, this message translates to:
  /// **'Coin or name, e.g. BTC'**
  String get symbolHintCrypto;

  /// No description provided for @symbolHintUs.
  ///
  /// In en, this message translates to:
  /// **'Ticker or company, e.g. AAPL'**
  String get symbolHintUs;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @noSymbolMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches. You can still add the ticker as typed.'**
  String get noSymbolMatches;

  /// No description provided for @currencyUSD.
  ///
  /// In en, this message translates to:
  /// **'US Dollar'**
  String get currencyUSD;

  /// No description provided for @currencyEUR.
  ///
  /// In en, this message translates to:
  /// **'Euro'**
  String get currencyEUR;

  /// No description provided for @currencyGBP.
  ///
  /// In en, this message translates to:
  /// **'British Pound'**
  String get currencyGBP;

  /// No description provided for @currencyCHF.
  ///
  /// In en, this message translates to:
  /// **'Swiss Franc'**
  String get currencyCHF;

  /// No description provided for @currencyJPY.
  ///
  /// In en, this message translates to:
  /// **'Japanese Yen'**
  String get currencyJPY;

  /// No description provided for @currencyCAD.
  ///
  /// In en, this message translates to:
  /// **'Canadian Dollar'**
  String get currencyCAD;

  /// No description provided for @currencyAUD.
  ///
  /// In en, this message translates to:
  /// **'Australian Dollar'**
  String get currencyAUD;

  /// No description provided for @currencySAR.
  ///
  /// In en, this message translates to:
  /// **'Saudi Riyal'**
  String get currencySAR;

  /// No description provided for @riskAssessment.
  ///
  /// In en, this message translates to:
  /// **'Risk Assessment'**
  String get riskAssessment;

  /// No description provided for @questionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total} · {dimension}'**
  String questionProgress(String current, String total, String dimension);

  /// No description provided for @nextButton.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextButton;

  /// No description provided for @seeMyResult.
  ///
  /// In en, this message translates to:
  /// **'See My Result'**
  String get seeMyResult;

  /// No description provided for @dimensionCapacity.
  ///
  /// In en, this message translates to:
  /// **'Your situation'**
  String get dimensionCapacity;

  /// No description provided for @dimensionTolerance.
  ///
  /// In en, this message translates to:
  /// **'Your comfort with risk'**
  String get dimensionTolerance;

  /// No description provided for @q1.
  ///
  /// In en, this message translates to:
  /// **'How old are you?'**
  String get q1;

  /// No description provided for @q1Hint.
  ///
  /// In en, this message translates to:
  /// **'Younger investors have more years to recover from a loss.'**
  String get q1Hint;

  /// No description provided for @q1o1.
  ///
  /// In en, this message translates to:
  /// **'Under 30'**
  String get q1o1;

  /// No description provided for @q1o2.
  ///
  /// In en, this message translates to:
  /// **'30–39'**
  String get q1o2;

  /// No description provided for @q1o3.
  ///
  /// In en, this message translates to:
  /// **'40–49'**
  String get q1o3;

  /// No description provided for @q1o4.
  ///
  /// In en, this message translates to:
  /// **'50–59'**
  String get q1o4;

  /// No description provided for @q1o5.
  ///
  /// In en, this message translates to:
  /// **'60–69'**
  String get q1o5;

  /// No description provided for @q1o6.
  ///
  /// In en, this message translates to:
  /// **'70 or older'**
  String get q1o6;

  /// No description provided for @q2.
  ///
  /// In en, this message translates to:
  /// **'When will you need most of this money?'**
  String get q2;

  /// No description provided for @q2Hint.
  ///
  /// In en, this message translates to:
  /// **'Riskier assets need more time to make up for bad years.'**
  String get q2Hint;

  /// No description provided for @q2o1.
  ///
  /// In en, this message translates to:
  /// **'Within 1 year'**
  String get q2o1;

  /// No description provided for @q2o2.
  ///
  /// In en, this message translates to:
  /// **'In 1–2 years'**
  String get q2o2;

  /// No description provided for @q2o3.
  ///
  /// In en, this message translates to:
  /// **'In 2–3 years'**
  String get q2o3;

  /// No description provided for @q2o4.
  ///
  /// In en, this message translates to:
  /// **'In 3–5 years'**
  String get q2o4;

  /// No description provided for @q2o5.
  ///
  /// In en, this message translates to:
  /// **'In 5–10 years'**
  String get q2o5;

  /// No description provided for @q2o6.
  ///
  /// In en, this message translates to:
  /// **'In more than 10 years'**
  String get q2o6;

  /// No description provided for @q3.
  ///
  /// In en, this message translates to:
  /// **'How many months of expenses do you have saved for emergencies?'**
  String get q3;

  /// No description provided for @q3Hint.
  ///
  /// In en, this message translates to:
  /// **'Without a cushion you may have to sell at a loss.'**
  String get q3Hint;

  /// No description provided for @q3o1.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get q3o1;

  /// No description provided for @q3o2.
  ///
  /// In en, this message translates to:
  /// **'Less than 3 months'**
  String get q3o2;

  /// No description provided for @q3o3.
  ///
  /// In en, this message translates to:
  /// **'3–6 months'**
  String get q3o3;

  /// No description provided for @q3o4.
  ///
  /// In en, this message translates to:
  /// **'More than 6 months'**
  String get q3o4;

  /// No description provided for @q4.
  ///
  /// In en, this message translates to:
  /// **'What share of your total savings is this portfolio?'**
  String get q4;

  /// No description provided for @q4o1.
  ///
  /// In en, this message translates to:
  /// **'More than 75%'**
  String get q4o1;

  /// No description provided for @q4o2.
  ///
  /// In en, this message translates to:
  /// **'50–75%'**
  String get q4o2;

  /// No description provided for @q4o3.
  ///
  /// In en, this message translates to:
  /// **'25–50%'**
  String get q4o3;

  /// No description provided for @q4o4.
  ///
  /// In en, this message translates to:
  /// **'Less than 25%'**
  String get q4o4;

  /// No description provided for @q5.
  ///
  /// In en, this message translates to:
  /// **'How would you describe your income?'**
  String get q5;

  /// No description provided for @q5o1.
  ///
  /// In en, this message translates to:
  /// **'No regular income'**
  String get q5o1;

  /// No description provided for @q5o2.
  ///
  /// In en, this message translates to:
  /// **'Irregular'**
  String get q5o2;

  /// No description provided for @q5o3.
  ///
  /// In en, this message translates to:
  /// **'Regular, but it could change'**
  String get q5o3;

  /// No description provided for @q5o4.
  ///
  /// In en, this message translates to:
  /// **'Regular and secure'**
  String get q5o4;

  /// No description provided for @q6.
  ///
  /// In en, this message translates to:
  /// **'In a bad year, what is the largest loss you could accept without selling?'**
  String get q6;

  /// No description provided for @q6Hint.
  ///
  /// In en, this message translates to:
  /// **'A \"bad year\" is one of the worst 1 in 20 years.'**
  String get q6Hint;

  /// No description provided for @q6o1.
  ///
  /// In en, this message translates to:
  /// **'I do not want any loss'**
  String get q6o1;

  /// No description provided for @q6o2.
  ///
  /// In en, this message translates to:
  /// **'Up to 3%'**
  String get q6o2;

  /// No description provided for @q6o3.
  ///
  /// In en, this message translates to:
  /// **'Up to 7%'**
  String get q6o3;

  /// No description provided for @q6o4.
  ///
  /// In en, this message translates to:
  /// **'Up to 15%'**
  String get q6o4;

  /// No description provided for @q6o5.
  ///
  /// In en, this message translates to:
  /// **'Up to 22%'**
  String get q6o5;

  /// No description provided for @q6o6.
  ///
  /// In en, this message translates to:
  /// **'Up to 35%'**
  String get q6o6;

  /// No description provided for @q6o7.
  ///
  /// In en, this message translates to:
  /// **'More than 35%'**
  String get q6o7;

  /// No description provided for @q7.
  ///
  /// In en, this message translates to:
  /// **'You invest ₺100,000 for one year. Which range of outcomes would you choose?'**
  String get q7;

  /// No description provided for @q7Hint.
  ///
  /// In en, this message translates to:
  /// **'Worst and best case in 19 out of 20 years. Higher possible gains come with deeper possible losses.'**
  String get q7Hint;

  /// No description provided for @q7o1.
  ///
  /// In en, this message translates to:
  /// **'₺100,500 to ₺105,500'**
  String get q7o1;

  /// No description provided for @q7o2.
  ///
  /// In en, this message translates to:
  /// **'₺98,500 to ₺111,500'**
  String get q7o2;

  /// No description provided for @q7o3.
  ///
  /// In en, this message translates to:
  /// **'₺94,000 to ₺120,000'**
  String get q7o3;

  /// No description provided for @q7o4.
  ///
  /// In en, this message translates to:
  /// **'₺89,000 to ₺129,000'**
  String get q7o4;

  /// No description provided for @q7o5.
  ///
  /// In en, this message translates to:
  /// **'₺78,000 to ₺144,000'**
  String get q7o5;

  /// No description provided for @q7o6.
  ///
  /// In en, this message translates to:
  /// **'₺64,000 to ₺162,000'**
  String get q7o6;

  /// No description provided for @q8.
  ///
  /// In en, this message translates to:
  /// **'Your ₺100,000 falls to ₺80,000 in two months. What do you do?'**
  String get q8;

  /// No description provided for @q8o1.
  ///
  /// In en, this message translates to:
  /// **'Sell everything'**
  String get q8o1;

  /// No description provided for @q8o2.
  ///
  /// In en, this message translates to:
  /// **'Sell some of it'**
  String get q8o2;

  /// No description provided for @q8o3.
  ///
  /// In en, this message translates to:
  /// **'Wait and do nothing'**
  String get q8o3;

  /// No description provided for @q8o4.
  ///
  /// In en, this message translates to:
  /// **'Buy more while it is cheap'**
  String get q8o4;

  /// No description provided for @q9.
  ///
  /// In en, this message translates to:
  /// **'What have you invested in before?'**
  String get q9;

  /// No description provided for @q9o1.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get q9o1;

  /// No description provided for @q9o2.
  ///
  /// In en, this message translates to:
  /// **'Deposits, gold or foreign currency'**
  String get q9o2;

  /// No description provided for @q9o3.
  ///
  /// In en, this message translates to:
  /// **'Funds or a few stocks'**
  String get q9o3;

  /// No description provided for @q9o4.
  ///
  /// In en, this message translates to:
  /// **'Stocks regularly, crypto or derivatives'**
  String get q9o4;

  /// No description provided for @q10.
  ///
  /// In en, this message translates to:
  /// **'What is your main goal?'**
  String get q10;

  /// No description provided for @q10o1.
  ///
  /// In en, this message translates to:
  /// **'Keep up with inflation without losing money'**
  String get q10o1;

  /// No description provided for @q10o2.
  ///
  /// In en, this message translates to:
  /// **'A steady income'**
  String get q10o2;

  /// No description provided for @q10o3.
  ///
  /// In en, this message translates to:
  /// **'Balanced growth'**
  String get q10o3;

  /// No description provided for @q10o4.
  ///
  /// In en, this message translates to:
  /// **'Long-term growth'**
  String get q10o4;

  /// No description provided for @q10o5.
  ///
  /// In en, this message translates to:
  /// **'Maximum growth, even with big swings'**
  String get q10o5;

  /// No description provided for @yourRiskLevel.
  ///
  /// In en, this message translates to:
  /// **'Your Risk Level'**
  String get yourRiskLevel;

  /// No description provided for @outOf7.
  ///
  /// In en, this message translates to:
  /// **'out of 7'**
  String get outOf7;

  /// No description provided for @levelSwings.
  ///
  /// In en, this message translates to:
  /// **'Portfolios at this level typically swing {range} a year.'**
  String levelSwings(String range);

  /// No description provided for @swing1.
  ///
  /// In en, this message translates to:
  /// **'under 0.5%'**
  String get swing1;

  /// No description provided for @swing2.
  ///
  /// In en, this message translates to:
  /// **'0.5–2%'**
  String get swing2;

  /// No description provided for @swing3.
  ///
  /// In en, this message translates to:
  /// **'2–5%'**
  String get swing3;

  /// No description provided for @swing4.
  ///
  /// In en, this message translates to:
  /// **'5–10%'**
  String get swing4;

  /// No description provided for @swing5.
  ///
  /// In en, this message translates to:
  /// **'10–15%'**
  String get swing5;

  /// No description provided for @swing6.
  ///
  /// In en, this message translates to:
  /// **'15–25%'**
  String get swing6;

  /// No description provided for @swing7.
  ///
  /// In en, this message translates to:
  /// **'over 25%'**
  String get swing7;

  /// No description provided for @abilityToTakeRisk.
  ///
  /// In en, this message translates to:
  /// **'Ability to take risk'**
  String get abilityToTakeRisk;

  /// No description provided for @willingnessToTakeRisk.
  ///
  /// In en, this message translates to:
  /// **'Willingness to take risk'**
  String get willingnessToTakeRisk;

  /// No description provided for @lowerOfTwo.
  ///
  /// In en, this message translates to:
  /// **'Your level is the lower of the two.'**
  String get lowerOfTwo;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @riskShort.
  ///
  /// In en, this message translates to:
  /// **'Risk'**
  String get riskShort;

  /// No description provided for @measuringRisk.
  ///
  /// In en, this message translates to:
  /// **'Measuring portfolio risk…'**
  String get measuringRisk;

  /// No description provided for @riskNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Portfolio risk is not available yet.'**
  String get riskNotAvailable;

  /// No description provided for @riskErrorNoHistory.
  ///
  /// In en, this message translates to:
  /// **'Could not load price history.'**
  String get riskErrorNoHistory;

  /// No description provided for @riskErrorNotEnough.
  ///
  /// In en, this message translates to:
  /// **'Not enough price history to measure risk.'**
  String get riskErrorNotEnough;

  /// No description provided for @riskSummary.
  ///
  /// In en, this message translates to:
  /// **'You {profile} · Portfolio {portfolio}'**
  String riskSummary(String profile, String portfolio);

  /// No description provided for @fitsShort.
  ///
  /// In en, this message translates to:
  /// **'Fits you'**
  String get fitsShort;

  /// No description provided for @fitsLong.
  ///
  /// In en, this message translates to:
  /// **'Fits your profile'**
  String get fitsLong;

  /// No description provided for @riskierShort.
  ///
  /// In en, this message translates to:
  /// **'Riskier'**
  String get riskierShort;

  /// No description provided for @riskierLong.
  ///
  /// In en, this message translates to:
  /// **'Riskier than your profile'**
  String get riskierLong;

  /// No description provided for @saferShort.
  ///
  /// In en, this message translates to:
  /// **'More cautious'**
  String get saferShort;

  /// No description provided for @saferLong.
  ///
  /// In en, this message translates to:
  /// **'More cautious than your profile'**
  String get saferLong;

  /// No description provided for @riskCheck.
  ///
  /// In en, this message translates to:
  /// **'Risk Check'**
  String get riskCheck;

  /// No description provided for @yourRiskProfile.
  ///
  /// In en, this message translates to:
  /// **'Your risk profile'**
  String get yourRiskProfile;

  /// No description provided for @yourPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Your portfolio'**
  String get yourPortfolio;

  /// No description provided for @howMeasured.
  ///
  /// In en, this message translates to:
  /// **'How it is measured'**
  String get howMeasured;

  /// No description provided for @annualVolatility.
  ///
  /// In en, this message translates to:
  /// **'Annual volatility: {value}'**
  String annualVolatility(String value);

  /// No description provided for @howMeasuredBody.
  ///
  /// In en, this message translates to:
  /// **'We take the daily price changes of your assets over the last {days} trading days, combine them by each asset\'s share of your portfolio, and place the yearly swing on the 1–7 scale used for investment funds.'**
  String howMeasuredBody(String days);

  /// No description provided for @sampleHistoryNote.
  ///
  /// In en, this message translates to:
  /// **'Live prices were unavailable, so this uses sample price history.'**
  String get sampleHistoryNote;

  /// No description provided for @fitExplainFits.
  ///
  /// In en, this message translates to:
  /// **'The two levels are less than {steps} steps apart.'**
  String fitExplainFits(String steps);

  /// No description provided for @fitExplainRiskier.
  ///
  /// In en, this message translates to:
  /// **'Your portfolio swings more than you said you are comfortable with. Lower-risk assets would bring it closer to your profile.'**
  String get fitExplainRiskier;

  /// No description provided for @fitExplainSafer.
  ///
  /// In en, this message translates to:
  /// **'You are taking less risk than you said you are comfortable with.'**
  String get fitExplainSafer;

  /// No description provided for @suggestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get suggestionsTitle;

  /// No description provided for @insightsDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'General information based on your answers and holdings, not investment advice.'**
  String get insightsDisclaimer;

  /// No description provided for @insRiskierTitle.
  ///
  /// In en, this message translates to:
  /// **'Riskier than your profile'**
  String get insRiskierTitle;

  /// No description provided for @insRiskierBody.
  ///
  /// In en, this message translates to:
  /// **'Your portfolio swings about {swing} a year (level {portfolio}), more than your level {profile}. Moving some money from stocks or crypto into a deposit, gold or foreign currency would lower the swings.'**
  String insRiskierBody(String swing, String portfolio, String profile);

  /// No description provided for @insSaferTitle.
  ///
  /// In en, this message translates to:
  /// **'You could take more risk'**
  String get insSaferTitle;

  /// No description provided for @insSaferBody.
  ///
  /// In en, this message translates to:
  /// **'Your portfolio is at level {portfolio}, below your level {profile}. Over long periods, a larger share of stocks has usually grown more, with bigger swings on the way.'**
  String insSaferBody(String portfolio, String profile);

  /// No description provided for @insConcentrationTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} is {share} of your portfolio'**
  String insConcentrationTitle(String name, String share);

  /// No description provided for @insConcentrationBody.
  ///
  /// In en, this message translates to:
  /// **'If {name} fell 20%, your whole portfolio would fall about {drop}. Spreading money over more holdings reduces the damage one of them can do.'**
  String insConcentrationBody(String name, String drop);

  /// No description provided for @insOneTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'All your money is in {type}'**
  String insOneTypeTitle(String type);

  /// No description provided for @insOneTypeBody.
  ///
  /// In en, this message translates to:
  /// **'Assets of one kind tend to rise and fall together. Consider spreading into {suggestion}.'**
  String insOneTypeBody(String suggestion);

  /// No description provided for @spreadFromStocks.
  ///
  /// In en, this message translates to:
  /// **'gold, foreign currency or a deposit, which often move differently'**
  String get spreadFromStocks;

  /// No description provided for @spreadFromMetals.
  ///
  /// In en, this message translates to:
  /// **'stocks or foreign currency'**
  String get spreadFromMetals;

  /// No description provided for @spreadFromForex.
  ///
  /// In en, this message translates to:
  /// **'gold or stocks'**
  String get spreadFromForex;

  /// No description provided for @spreadFromDeposit.
  ///
  /// In en, this message translates to:
  /// **'stocks or gold for long-term growth'**
  String get spreadFromDeposit;

  /// No description provided for @kindBist.
  ///
  /// In en, this message translates to:
  /// **'BIST stocks'**
  String get kindBist;

  /// No description provided for @kindUs.
  ///
  /// In en, this message translates to:
  /// **'US stocks'**
  String get kindUs;

  /// No description provided for @kindCrypto.
  ///
  /// In en, this message translates to:
  /// **'crypto'**
  String get kindCrypto;

  /// No description provided for @kindGold.
  ///
  /// In en, this message translates to:
  /// **'gold'**
  String get kindGold;

  /// No description provided for @kindSilver.
  ///
  /// In en, this message translates to:
  /// **'silver'**
  String get kindSilver;

  /// No description provided for @kindForex.
  ///
  /// In en, this message translates to:
  /// **'foreign currency'**
  String get kindForex;

  /// No description provided for @kindDeposit.
  ///
  /// In en, this message translates to:
  /// **'deposits'**
  String get kindDeposit;

  /// No description provided for @insCryptoTitle.
  ///
  /// In en, this message translates to:
  /// **'Crypto is {share} of your portfolio'**
  String insCryptoTitle(String share);

  /// No description provided for @insCryptoBody.
  ///
  /// In en, this message translates to:
  /// **'Crypto prices often swing more than 50% in a year. For level {level}, keeping it under {limit} limits the damage of a crash.'**
  String insCryptoBody(String level, String limit);

  /// No description provided for @insStocksHighTitle.
  ///
  /// In en, this message translates to:
  /// **'{share} of your money is in stocks and crypto'**
  String insStocksHighTitle(String share);

  /// No description provided for @insStocksHighBody.
  ///
  /// In en, this message translates to:
  /// **'A typical mix for level {level} has about {target} in stocks and the rest in lower-risk assets like a deposit, gold or foreign currency.'**
  String insStocksHighBody(String level, String target);

  /// No description provided for @insStocksLowTitle.
  ///
  /// In en, this message translates to:
  /// **'Only {share} of your money is in stocks and crypto'**
  String insStocksLowTitle(String share);

  /// No description provided for @insStocksLowBody.
  ///
  /// In en, this message translates to:
  /// **'A typical mix for level {level} has about {target} in stocks, which has usually grown more over the long run.'**
  String insStocksLowBody(String level, String target);

  /// No description provided for @insLiraTitle.
  ///
  /// In en, this message translates to:
  /// **'All your assets are priced in lira'**
  String get insLiraTitle;

  /// No description provided for @insLiraBody.
  ///
  /// In en, this message translates to:
  /// **'Gold, foreign currency or US stocks can protect part of your savings when the lira loses value; a deposit only does so if its rate beats inflation.'**
  String get insLiraBody;

  /// No description provided for @insGoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Well spread for your profile'**
  String get insGoodTitle;

  /// No description provided for @insGoodBody.
  ///
  /// In en, this message translates to:
  /// **'Your portfolio matches your risk level and is not tied to a single holding.'**
  String get insGoodBody;

  /// No description provided for @ageValue.
  ///
  /// In en, this message translates to:
  /// **'Age {age}'**
  String ageValue(String age);

  /// No description provided for @investor.
  ///
  /// In en, this message translates to:
  /// **'Investor'**
  String get investor;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @retakeRiskTest.
  ///
  /// In en, this message translates to:
  /// **'Retake Risk Test'**
  String get retakeRiskTest;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Name and age'**
  String get settingsSubtitle;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @nameHelper.
  ///
  /// In en, this message translates to:
  /// **'Used in the greeting on Home'**
  String get nameHelper;

  /// No description provided for @ageLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get ageLabel;

  /// No description provided for @ageHelper.
  ///
  /// In en, this message translates to:
  /// **'Fills in the age question when you retake the risk test'**
  String get ageHelper;

  /// No description provided for @settingsNote.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone only. Leave a field empty to remove it.'**
  String get settingsNote;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get settingsSaved;

  /// No description provided for @ageWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number'**
  String get ageWholeNumber;

  /// No description provided for @ageRange.
  ///
  /// In en, this message translates to:
  /// **'Between {min} and {max}'**
  String ageRange(String min, String max);

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Know what you own. Know what you can handle.'**
  String get tagline;

  /// No description provided for @createYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createYourAccount;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'E-mail'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @atLeastCharacters.
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters'**
  String atLeastCharacters(String count);

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @repeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get repeatPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @createAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccountButton;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInButton;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get haveAccount;

  /// No description provided for @newHere.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get newHere;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get continueAsGuest;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your e-mail'**
  String get enterEmail;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid e-mail'**
  String get enterValidEmail;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter a password'**
  String get enterPassword;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterName;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That e-mail address is not valid.'**
  String get authInvalidEmail;

  /// No description provided for @authUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get authUserDisabled;

  /// No description provided for @authWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'E-mail or password is incorrect.'**
  String get authWrongCredentials;

  /// No description provided for @authEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account with this e-mail already exists. Sign in instead.'**
  String get authEmailInUse;

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a stronger password.'**
  String get authWeakPassword;

  /// No description provided for @authTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in a few minutes.'**
  String get authTooManyRequests;

  /// No description provided for @authNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get authNoInternet;

  /// No description provided for @authEmailSignInOff.
  ///
  /// In en, this message translates to:
  /// **'E-mail sign-in is not turned on for this app yet.'**
  String get authEmailSignInOff;

  /// No description provided for @authUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authUnknownError;

  /// No description provided for @authResetNeedsEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your e-mail above, then tap \"Forgot password?\".'**
  String get authResetNeedsEmail;

  /// No description provided for @authResetSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to reset your password to {email}.'**
  String authResetSent(String email);

  /// No description provided for @authActionFailed.
  ///
  /// In en, this message translates to:
  /// **'{action} failed. Please try again.'**
  String authActionFailed(String action);

  /// No description provided for @actionGoogleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in'**
  String get actionGoogleSignIn;

  /// No description provided for @actionSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign-in'**
  String get actionSignIn;

  /// No description provided for @actionSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign-up'**
  String get actionSignUp;

  /// No description provided for @actionReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get actionReset;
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
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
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
