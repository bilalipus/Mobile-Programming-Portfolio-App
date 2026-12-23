// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get navHome => 'Ana Sayfa';

  @override
  String get navAddAsset => 'Varlık Ekle';

  @override
  String get navProfile => 'Profil';

  @override
  String get greetingMorning => 'Günaydın';

  @override
  String get greetingAfternoon => 'İyi günler';

  @override
  String get greetingEvening => 'İyi akşamlar';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get yourAssets => 'Varlıklarım';

  @override
  String get noAssets =>
      'Henüz varlık yok.\nİlkini Varlık Ekle sekmesinden ekleyebilirsin.';

  @override
  String get trySamplePortfolio => 'Örnek portföyle dene';

  @override
  String pricesLive(String time) {
    return 'Canlı fiyatlar · $time itibarıyla';
  }

  @override
  String pricesSample(String time) {
    return 'Canlı fiyatlara ulaşılamadı, örnek fiyatlar gösteriliyor. $time';
  }

  @override
  String boughtAtNow(String paid, String now) {
    return 'Alış $paid · Şimdi $now';
  }

  @override
  String depositedAmount(String amount) {
    return 'Yatırılan $amount';
  }

  @override
  String get deleteAssetTitle => 'Varlık silinsin mi?';

  @override
  String deleteAssetBody(String name) {
    return '$name portföyünden çıkarılacak.';
  }

  @override
  String get cancel => 'Vazgeç';

  @override
  String get delete => 'Sil';

  @override
  String assetAdded(String name) {
    return '$name eklendi';
  }

  @override
  String get pastYear => 'Son 1 yıl';

  @override
  String get today => 'Bugün';

  @override
  String get valueHistoryNote => 'Bugünkü varlıklarının zaman içindeki değeri.';

  @override
  String get totalBalance => 'Toplam Değer';

  @override
  String get loadingHistory => 'Fiyat geçmişi yükleniyor…';

  @override
  String get otherSlice => 'Diğer';

  @override
  String get gainToday => 'bugün';

  @override
  String get gainThisWeek => 'bu hafta';

  @override
  String get gainAllTime => 'toplam';

  @override
  String get period1D => '1G';

  @override
  String get period1W => '1H';

  @override
  String get periodAll => 'Tümü';

  @override
  String get typeBist => 'BIST';

  @override
  String get typeUs => 'ABD Hissesi';

  @override
  String get typeCrypto => 'Kripto';

  @override
  String get typeGold => 'Altın';

  @override
  String get typeSilver => 'Gümüş';

  @override
  String get typeForex => 'Döviz';

  @override
  String get typeDeposit => 'Mevduat';

  @override
  String get unitGram => 'Gram';

  @override
  String get unitQuarter => 'Çeyrek';

  @override
  String get unitHalf => 'Yarım';

  @override
  String get unitFull => 'Tam';

  @override
  String goldName(String unit) {
    return '$unit Altın';
  }

  @override
  String get silverName => 'Gümüş';

  @override
  String depositName(String rate) {
    return 'Mevduat %$rate';
  }

  @override
  String get qtyShares => 'adet';

  @override
  String get qtyPieces => 'adet';

  @override
  String get qtyGrams => 'g';

  @override
  String get assetTypeLabel => 'Varlık türü';

  @override
  String get addAssetButton => 'Varlığı Ekle';

  @override
  String get quantityShares => 'Miktar (adet)';

  @override
  String get pricePerShareTry => 'Hisse başı alış fiyatı (₺)';

  @override
  String get pricePerShareUsd => 'Hisse başı alış fiyatı (\$)';

  @override
  String get quantityCoins => 'Miktar (adet)';

  @override
  String get pricePerCoinUsd => 'Coin başı alış fiyatı (\$)';

  @override
  String get cryptoNote =>
      'Kripto dolar üzerinden izlenir. Fiyatlar çok dalgalanabilir.';

  @override
  String get quantityGrams => 'Miktar (gram)';

  @override
  String get quantityPieces => 'Miktar (adet)';

  @override
  String get pricePerGramTry => 'Gram başı alış fiyatı (₺)';

  @override
  String pricePerGoldUnitTry(String unit) {
    return '$unit başı alış fiyatı (₺)';
  }

  @override
  String get amountDeposited => 'Yatırılan tutar (₺)';

  @override
  String get yearlyInterestRate => 'Yıllık faiz oranı (%)';

  @override
  String get startDate => 'Başlangıç tarihi';

  @override
  String get depositNote =>
      'Faiz günlük işler: tutar × oran × gün / 365. Eline geçecek tutarı görmek için vergi sonrası oranı gir.';

  @override
  String get unitLabel => 'Birim';

  @override
  String get currencyLabel => 'Para birimi';

  @override
  String amountInCurrency(String currency) {
    return 'Miktar ($currency)';
  }

  @override
  String purchaseRate(String currency) {
    return 'Alış kuru (1 $currency için ₺)';
  }

  @override
  String get usNote =>
      'ABD hisseleri dolar üzerinden izlenir, bu yüzden kur girmene gerek yok.';

  @override
  String get enterNumber => 'Bir sayı gir';

  @override
  String get mustBePositive => '0\'dan büyük olmalı';

  @override
  String get symbolLabel => 'Sembol';

  @override
  String get symbolHintBist => 'Kod veya şirket, ör. THYAO';

  @override
  String get symbolHintCrypto => 'Coin veya ad, ör. BTC';

  @override
  String get symbolHintUs => 'Kod veya şirket, ör. AAPL';

  @override
  String get fieldRequired => 'Zorunlu';

  @override
  String get noSymbolMatches =>
      'Eşleşme yok. Kodu yazdığın gibi yine de ekleyebilirsin.';

  @override
  String get currencyUSD => 'ABD Doları';

  @override
  String get currencyEUR => 'Euro';

  @override
  String get currencyGBP => 'İngiliz Sterlini';

  @override
  String get currencyCHF => 'İsviçre Frangı';

  @override
  String get currencyJPY => 'Japon Yeni';

  @override
  String get currencyCAD => 'Kanada Doları';

  @override
  String get currencyAUD => 'Avustralya Doları';

  @override
  String get currencySAR => 'Suudi Riyali';

  @override
  String get riskAssessment => 'Risk Testi';

  @override
  String questionProgress(String current, String total, String dimension) {
    return 'Soru $current/$total · $dimension';
  }

  @override
  String get nextButton => 'İleri';

  @override
  String get seeMyResult => 'Sonucumu Gör';

  @override
  String get dimensionCapacity => 'Durumun';

  @override
  String get dimensionTolerance => 'Riske bakışın';

  @override
  String get q1 => 'Kaç yaşındasın?';

  @override
  String get q1Hint =>
      'Genç yatırımcıların bir kaybı telafi etmek için daha çok yılı vardır.';

  @override
  String get q1o1 => '30\'un altı';

  @override
  String get q1o2 => '30–39';

  @override
  String get q1o3 => '40–49';

  @override
  String get q1o4 => '50–59';

  @override
  String get q1o5 => '60–69';

  @override
  String get q1o6 => '70 ve üzeri';

  @override
  String get q2 => 'Bu paranın büyük kısmına ne zaman ihtiyacın olacak?';

  @override
  String get q2Hint =>
      'Riskli varlıkların kötü yılları telafi etmesi için daha çok zaman gerekir.';

  @override
  String get q2o1 => '1 yıl içinde';

  @override
  String get q2o2 => '1–2 yıl içinde';

  @override
  String get q2o3 => '2–3 yıl içinde';

  @override
  String get q2o4 => '3–5 yıl içinde';

  @override
  String get q2o5 => '5–10 yıl içinde';

  @override
  String get q2o6 => '10 yıldan sonra';

  @override
  String get q3 => 'Acil durumlar için kaç aylık giderin kadar birikimin var?';

  @override
  String get q3Hint =>
      'Bir yedeğin yoksa zararına satmak zorunda kalabilirsin.';

  @override
  String get q3o1 => 'Hiç yok';

  @override
  String get q3o2 => '3 aydan az';

  @override
  String get q3o3 => '3–6 ay';

  @override
  String get q3o4 => '6 aydan fazla';

  @override
  String get q4 => 'Bu portföy toplam birikiminin ne kadarı?';

  @override
  String get q4o1 => '%75\'ten fazla';

  @override
  String get q4o2 => '%50–75';

  @override
  String get q4o3 => '%25–50';

  @override
  String get q4o4 => '%25\'ten az';

  @override
  String get q5 => 'Gelirini nasıl tanımlarsın?';

  @override
  String get q5o1 => 'Düzenli gelirim yok';

  @override
  String get q5o2 => 'Düzensiz';

  @override
  String get q5o3 => 'Düzenli ama değişebilir';

  @override
  String get q5o4 => 'Düzenli ve güvenceli';

  @override
  String get q6 =>
      'Kötü bir yılda satmadan kabul edebileceğin en büyük kayıp ne olur?';

  @override
  String get q6Hint => '\"Kötü yıl\", her 20 yılın en kötüsü demek.';

  @override
  String get q6o1 => 'Hiç kayıp istemem';

  @override
  String get q6o2 => '%3\'e kadar';

  @override
  String get q6o3 => '%7\'ye kadar';

  @override
  String get q6o4 => '%15\'e kadar';

  @override
  String get q6o5 => '%22\'ye kadar';

  @override
  String get q6o6 => '%35\'e kadar';

  @override
  String get q6o7 => '%35\'ten fazla';

  @override
  String get q7 =>
      '₺100.000\'i bir yıllığına yatırıyorsun. Hangi sonuç aralığını seçerdin?';

  @override
  String get q7Hint =>
      '20 yılın 19\'undaki en kötü ve en iyi durum. Daha yüksek olası kazanç, daha derin olası kayıpla gelir.';

  @override
  String get q7o1 => '₺100.500 – ₺105.500';

  @override
  String get q7o2 => '₺98.500 – ₺111.500';

  @override
  String get q7o3 => '₺94.000 – ₺120.000';

  @override
  String get q7o4 => '₺89.000 – ₺129.000';

  @override
  String get q7o5 => '₺78.000 – ₺144.000';

  @override
  String get q7o6 => '₺64.000 – ₺162.000';

  @override
  String get q8 => '₺100.000\'in iki ayda ₺80.000\'e düştü. Ne yaparsın?';

  @override
  String get q8o1 => 'Hepsini satarım';

  @override
  String get q8o2 => 'Bir kısmını satarım';

  @override
  String get q8o3 => 'Beklerim, bir şey yapmam';

  @override
  String get q8o4 => 'Ucuzken daha fazla alırım';

  @override
  String get q9 => 'Daha önce nelere yatırım yaptın?';

  @override
  String get q9o1 => 'Henüz hiçbir şeye';

  @override
  String get q9o2 => 'Mevduat, altın veya döviz';

  @override
  String get q9o3 => 'Fonlar veya birkaç hisse';

  @override
  String get q9o4 => 'Düzenli hisse, kripto veya türev ürünler';

  @override
  String get q10 => 'Ana hedefin ne?';

  @override
  String get q10o1 => 'Para kaybetmeden enflasyona yetişmek';

  @override
  String get q10o2 => 'Düzenli bir gelir';

  @override
  String get q10o3 => 'Dengeli büyüme';

  @override
  String get q10o4 => 'Uzun vadeli büyüme';

  @override
  String get q10o5 => 'Büyük dalgalanmalara rağmen en yüksek büyüme';

  @override
  String get yourRiskLevel => 'Risk Seviyen';

  @override
  String get outOf7 => '7 üzerinden';

  @override
  String levelSwings(String range) {
    return 'Bu seviyedeki portföyler yılda genellikle $range dalgalanır.';
  }

  @override
  String get swing1 => '%0,5\'ten az';

  @override
  String get swing2 => '%0,5–2';

  @override
  String get swing3 => '%2–5';

  @override
  String get swing4 => '%5–10';

  @override
  String get swing5 => '%10–15';

  @override
  String get swing6 => '%15–25';

  @override
  String get swing7 => '%25\'ten fazla';

  @override
  String get abilityToTakeRisk => 'Risk alma gücü';

  @override
  String get willingnessToTakeRisk => 'Risk alma isteği';

  @override
  String get lowerOfTwo => 'Seviyen, bu ikisinden düşük olanıdır.';

  @override
  String get continueButton => 'Devam';

  @override
  String get riskShort => 'Risk';

  @override
  String get measuringRisk => 'Portföy riski ölçülüyor…';

  @override
  String get riskNotAvailable => 'Portföy riski henüz hesaplanamadı.';

  @override
  String get riskErrorNoHistory => 'Fiyat geçmişi yüklenemedi.';

  @override
  String get riskErrorNotEnough =>
      'Riski ölçmek için yeterli fiyat geçmişi yok.';

  @override
  String riskSummary(String profile, String portfolio) {
    return 'Sen $profile · Portföy $portfolio';
  }

  @override
  String get fitsShort => 'Sana uygun';

  @override
  String get fitsLong => 'Profiline uygun';

  @override
  String get riskierShort => 'Daha riskli';

  @override
  String get riskierLong => 'Profilinden daha riskli';

  @override
  String get saferShort => 'Daha temkinli';

  @override
  String get saferLong => 'Profilinden daha temkinli';

  @override
  String get riskCheck => 'Risk Kontrolü';

  @override
  String get yourRiskProfile => 'Risk profilin';

  @override
  String get yourPortfolio => 'Portföyün';

  @override
  String get howMeasured => 'Nasıl ölçülüyor?';

  @override
  String annualVolatility(String value) {
    return 'Yıllık oynaklık: $value';
  }

  @override
  String howMeasuredBody(String days) {
    return 'Varlıklarının son $days işlem günündeki günlük fiyat değişimlerini alıyor, her varlığın portföydeki payına göre birleştiriyor ve yıllık dalgalanmayı yatırım fonlarının kullandığı 1–7 ölçeğine yerleştiriyoruz.';
  }

  @override
  String get sampleHistoryNote =>
      'Canlı fiyatlara ulaşılamadığı için örnek fiyat geçmişi kullanıldı.';

  @override
  String fitExplainFits(String steps) {
    return 'İki seviye arasındaki fark $steps adımdan az.';
  }

  @override
  String get fitExplainRiskier =>
      'Portföyün, rahat olduğunu söylediğinden daha fazla dalgalanıyor. Daha düşük riskli varlıklar onu profiline yaklaştırır.';

  @override
  String get fitExplainSafer =>
      'Rahat olduğunu söylediğinden daha az risk alıyorsun.';

  @override
  String get suggestionsTitle => 'Öneriler';

  @override
  String get insightsDisclaimer =>
      'Cevaplarına ve varlıklarına dayanan genel bilgidir, yatırım tavsiyesi değildir.';

  @override
  String get insRiskierTitle => 'Profilinden daha riskli';

  @override
  String insRiskierBody(String swing, String portfolio, String profile) {
    return 'Portföyün yılda yaklaşık $swing dalgalanıyor (seviye $portfolio), bu senin $profile seviyenden fazla. Paranın bir kısmını hisse veya kriptodan mevduata, altına ya da dövize kaydırmak dalgalanmayı azaltır.';
  }

  @override
  String get insSaferTitle => 'Daha fazla risk alabilirsin';

  @override
  String insSaferBody(String portfolio, String profile) {
    return 'Portföyün $portfolio seviyesinde, senin $profile seviyenin altında. Uzun dönemde hisse payı daha yüksek portföyler genellikle daha çok büyüdü, yol boyunca daha büyük dalgalanmalarla.';
  }

  @override
  String insConcentrationTitle(String name, String share) {
    return 'Portföyünün $share kadarı $name';
  }

  @override
  String insConcentrationBody(String name, String drop) {
    return '$name %20 düşerse tüm portföyün yaklaşık $drop düşer. Parayı daha fazla varlığa yaymak, tek bir varlığın verebileceği zararı azaltır.';
  }

  @override
  String insOneTypeTitle(String type) {
    return 'Paranın tamamı tek türde: $type';
  }

  @override
  String insOneTypeBody(String suggestion) {
    return 'Aynı türden varlıklar genellikle birlikte yükselip düşer. $suggestion gibi varlıklara yaymayı düşünebilirsin.';
  }

  @override
  String get spreadFromStocks =>
      'farklı hareket eden altın, döviz veya mevduat';

  @override
  String get spreadFromMetals => 'hisse veya döviz';

  @override
  String get spreadFromForex => 'altın veya hisse';

  @override
  String get spreadFromDeposit => 'uzun vadeli büyüme için hisse veya altın';

  @override
  String get kindBist => 'BIST hissesi';

  @override
  String get kindUs => 'ABD hissesi';

  @override
  String get kindCrypto => 'kripto';

  @override
  String get kindGold => 'altın';

  @override
  String get kindSilver => 'gümüş';

  @override
  String get kindForex => 'döviz';

  @override
  String get kindDeposit => 'mevduat';

  @override
  String insCryptoTitle(String share) {
    return 'Portföyünün $share kadarı kripto';
  }

  @override
  String insCryptoBody(String level, String limit) {
    return 'Kripto fiyatları bir yılda sık sık %50\'den fazla dalgalanır. $level seviyesi için payını $limit altında tutmak bir çöküşün zararını sınırlar.';
  }

  @override
  String insStocksHighTitle(String share) {
    return 'Paranın $share kadarı hisse ve kriptoda';
  }

  @override
  String insStocksHighBody(String level, String target) {
    return '$level seviyesi için tipik bir dağılımda yaklaşık $target hisse, kalanı ise mevduat, altın veya döviz gibi daha düşük riskli varlıklar olur.';
  }

  @override
  String insStocksLowTitle(String share) {
    return 'Paranın yalnızca $share kadarı hisse ve kriptoda';
  }

  @override
  String insStocksLowBody(String level, String target) {
    return '$level seviyesi için tipik bir dağılımda yaklaşık $target hisse olur; hisseler uzun vadede genellikle daha çok büyümüştür.';
  }

  @override
  String get insLiraTitle => 'Tüm varlıkların Türk lirası cinsinden';

  @override
  String get insLiraBody =>
      'Altın, döviz veya ABD hisseleri, lira değer kaybettiğinde birikiminin bir kısmını korur; mevduat bunu ancak faizi enflasyonu geçerse yapar.';

  @override
  String get insGoodTitle => 'Profiline göre iyi dağılmış';

  @override
  String get insGoodBody =>
      'Portföyün risk seviyene uyuyor ve tek bir varlığa bağlı değil.';

  @override
  String ageValue(String age) {
    return 'Yaş $age';
  }

  @override
  String get investor => 'Yatırımcı';

  @override
  String get notSet => 'Belirlenmedi';

  @override
  String get retakeRiskTest => 'Risk Testini Yeniden Çöz';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsSubtitle => 'Ad ve yaş';

  @override
  String get signOut => 'Çıkış Yap';

  @override
  String get languageTitle => 'Dil';

  @override
  String get nameLabel => 'Ad';

  @override
  String get nameHelper => 'Ana sayfadaki selamlamada kullanılır';

  @override
  String get ageLabel => 'Yaş';

  @override
  String get ageHelper => 'Risk testini yeniden çözerken yaş sorusunu doldurur';

  @override
  String get settingsNote =>
      'Yalnızca bu telefonda saklanır. Silmek için alanı boş bırak.';

  @override
  String get saveButton => 'Kaydet';

  @override
  String get settingsSaved => 'Ayarlar kaydedildi';

  @override
  String get ageWholeNumber => 'Tam sayı gir';

  @override
  String ageRange(String min, String max) {
    return '$min ile $max arasında';
  }

  @override
  String get tagline => 'Neye sahip olduğunu bil. Neyi kaldırabileceğini bil.';

  @override
  String get createYourAccount => 'Hesabını oluştur';

  @override
  String get emailLabel => 'E-posta';

  @override
  String get passwordLabel => 'Şifre';

  @override
  String atLeastCharacters(String count) {
    return 'En az $count karakter';
  }

  @override
  String get hidePassword => 'Şifreyi gizle';

  @override
  String get showPassword => 'Şifreyi göster';

  @override
  String get repeatPassword => 'Şifreyi tekrarla';

  @override
  String get passwordsDoNotMatch => 'Şifreler eşleşmiyor';

  @override
  String get forgotPassword => 'Şifremi unuttum';

  @override
  String get createAccountButton => 'Hesap Oluştur';

  @override
  String get signInButton => 'Giriş Yap';

  @override
  String get haveAccount => 'Zaten hesabın var mı? Giriş yap';

  @override
  String get newHere => 'Yeni misin? Hesap oluştur';

  @override
  String get orDivider => 'veya';

  @override
  String get continueWithGoogle => 'Google ile devam et';

  @override
  String get continueAsGuest => 'Misafir olarak devam et';

  @override
  String get enterEmail => 'E-postanı gir';

  @override
  String get enterValidEmail => 'Geçerli bir e-posta gir';

  @override
  String get enterPassword => 'Bir şifre gir';

  @override
  String get enterName => 'Adını gir';

  @override
  String get authInvalidEmail => 'Bu e-posta adresi geçerli değil.';

  @override
  String get authUserDisabled => 'Bu hesap devre dışı bırakılmış.';

  @override
  String get authWrongCredentials => 'E-posta veya şifre hatalı.';

  @override
  String get authEmailInUse =>
      'Bu e-postayla bir hesap zaten var. Bunun yerine giriş yap.';

  @override
  String get authWeakPassword => 'Daha güçlü bir şifre seç.';

  @override
  String get authTooManyRequests =>
      'Çok fazla deneme yapıldı. Birkaç dakika sonra tekrar dene.';

  @override
  String get authNoInternet => 'İnternet bağlantısı yok.';

  @override
  String get authEmailSignInOff =>
      'Bu uygulamada e-posta ile giriş henüz açık değil.';

  @override
  String get authUnknownError => 'Bir şeyler ters gitti. Lütfen tekrar dene.';

  @override
  String get authResetNeedsEmail =>
      'Önce yukarıya e-postanı gir, sonra \"Şifremi unuttum\"a dokun.';

  @override
  String authResetSent(String email) {
    return 'Şifre sıfırlama bağlantısını $email adresine gönderdik.';
  }

  @override
  String authActionFailed(String action) {
    return '$action başarısız oldu. Lütfen tekrar dene.';
  }

  @override
  String get actionGoogleSignIn => 'Google ile giriş';

  @override
  String get actionSignIn => 'Giriş';

  @override
  String get actionSignUp => 'Kayıt';

  @override
  String get actionReset => 'Şifre sıfırlama';
}
