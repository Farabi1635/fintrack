class CurrencyInfo {
  final String code, name, symbol, locale;
  const CurrencyInfo(this.code, this.name, this.symbol, this.locale);
  String get label => symbol.trim();
}

const kCurrencies = [
  CurrencyInfo('IDR', 'Rupiah Indonesia', 'Rp ', 'id_ID'),
  CurrencyInfo('USD', 'Dolar Amerika', '\$', 'en_US'),
  CurrencyInfo('EUR', 'Euro', '€', 'de_DE'),
  CurrencyInfo('GBP', 'Pound Inggris', '£', 'en_GB'),
  CurrencyInfo('JPY', 'Yen Jepang', '¥', 'ja_JP'),
  CurrencyInfo('CNY', 'Yuan Tiongkok', 'CN¥', 'zh_CN'),
  CurrencyInfo('KRW', 'Won Korea', '₩', 'ko_KR'),
  CurrencyInfo('SGD', 'Dolar Singapura', 'S\$', 'en_SG'),
  CurrencyInfo('MYR', 'Ringgit Malaysia', 'RM ', 'ms_MY'),
  CurrencyInfo('AUD', 'Dolar Australia', 'A\$', 'en_AU'),
  CurrencyInfo('THB', 'Baht Thailand', '฿', 'th_TH'),
  CurrencyInfo('SAR', 'Riyal Saudi', 'SAR ', 'en_US'),
  CurrencyInfo('INR', 'Rupee India', '₹', 'en_IN'),
];

/// Mata uang yang sedang dipakai (diatur oleh AppState).
CurrencyInfo currentCurrency = kCurrencies.first;

CurrencyInfo currencyByCode(String code) =>
    kCurrencies.firstWhere((c) => c.code == code, orElse: () => kCurrencies.first);
