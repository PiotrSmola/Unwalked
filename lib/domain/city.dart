/// Stable identifiers for the included city centre extracts.
enum City {
  bialystok('Białystok', 'Pałac Branickich'),
  bydgoszcz('Bydgoszcz', 'Spichrze nad Brdą'),
  gdansk('Gdańsk', 'Żuraw'),
  gorzow('Gorzów Wielkopolski', 'Estakada nad Wartą'),
  katowice('Katowice', 'Spodek'),
  kielce('Kielce', 'Kadzielnia'),
  krakow('Kraków', 'Smok wawelski'),
  lublin('Lublin', 'Brama Krakowska'),
  lodz('Łódź', 'Fabryki włókiennicze'),
  olsztyn('Olsztyn', 'Ukiel'),
  opole('Opole', 'Wieża Piastowska'),
  poznan('Poznań', 'Poznańskie koziołki'),
  rzeszow('Rzeszów', 'Most Mazowieckiego'),
  szczecin('Szczecin', 'Dźwigi portowe'),
  torun('Toruń', 'Toruński piernik'),
  warszawa('Warszawa', 'Pałac Kultury i Nauki'),
  wroclaw('Wrocław', 'Wrocławski krasnal'),
  zielonaGora('Zielona Góra', 'Winobranie');

  const City(this.title, this.motif);
  final String title, motif;
  String get folder =>
      this == rzeszow ? 'assets/rzeszow' : 'assets/cities/$name';
  String get key => '$name@2026-12-12-1';
  static final _byKey = {for (final city in values) city.key: city};
  static City? forKey(String key) => _byKey[key];
}
