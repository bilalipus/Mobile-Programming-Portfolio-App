/// Foreign currencies the user can hold. Yahoo quotes each one against
/// the lira as `<code>TRY=X`, e.g. GBPTRY=X.
class Currency {
  const Currency(this.code, this.name);

  final String code;
  final String name;
}

const currencies = [
  Currency('USD', 'US Dollar'),
  Currency('EUR', 'Euro'),
  Currency('GBP', 'British Pound'),
  Currency('CHF', 'Swiss Franc'),
  Currency('JPY', 'Japanese Yen'),
  Currency('CAD', 'Canadian Dollar'),
  Currency('AUD', 'Australian Dollar'),
  Currency('SAR', 'Saudi Riyal'),
];
