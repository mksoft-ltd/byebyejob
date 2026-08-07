enum Country {
  uk('United Kingdom', 'GBP', '£'),
  us('United States', 'USD', '\$');

  const Country(this.displayName, this.currencyCode, this.currencySymbol);

  final String displayName;
  final String currencyCode;
  final String currencySymbol;
}
