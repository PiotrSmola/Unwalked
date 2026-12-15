/// Stable identifiers for the included city centre extracts.
enum City {
  bialystok('Białystok'),
  bydgoszcz('Bydgoszcz'),
  gdansk('Gdańsk'),
  gorzow('Gorzów Wielkopolski'),
  katowice('Katowice'),
  kielce('Kielce'),
  krakow('Kraków'),
  lublin('Lublin'),
  lodz('Łódź'),
  olsztyn('Olsztyn'),
  opole('Opole'),
  poznan('Poznań'),
  rzeszow('Rzeszów'),
  szczecin('Szczecin'),
  torun('Toruń'),
  warszawa('Warszawa'),
  wroclaw('Wrocław'),
  zielonaGora('Zielona Góra');

  const City(this.title);
  final String title;
  String get folder =>
      this == rzeszow ? 'assets/rzeszow' : 'assets/cities/$name';
  String get key => '$name@2026-12-12-1';
  static final _byKey = {for (final city in values) city.key: city};
  static City? forKey(String key) => _byKey[key];
}
