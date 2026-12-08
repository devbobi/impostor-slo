import 'dart:math';

/// Premešan kupček kartic: vsaka kartica pride enkrat, šele ko zmanjka
/// vseh, se kupček znova premeša. Ista kartica nikoli ne pride dvakrat
/// zapored, niti ob ponovnem mešanju.
class Kupcek<T> {
  Kupcek(Iterable<T> elementi, {Random? random})
      : _vsi = List.unmodifiable(elementi),
        _random = random ?? Random() {
    assert(_vsi.isNotEmpty, 'Kupček ne sme biti prazen.');
  }

  final List<T> _vsi;
  final Random _random;
  final List<T> _vrsta = [];
  T? _zadnji;

  int get velikost => _vsi.length;

  T vleci() {
    if (_vrsta.isEmpty) _premesaj();
    final x = _vrsta.removeLast();
    _zadnji = x;
    return x;
  }

  List<T> vleciVec(int koliko) => [for (var i = 0; i < koliko; i++) vleci()];

  void _premesaj() {
    _vrsta
      ..addAll(_vsi)
      ..shuffle(_random);
    if (_vrsta.length > 1 && _vrsta.last == _zadnji) {
      _vrsta.insert(0, _vrsta.removeLast());
    }
  }
}

/// Hrani po en kupček za vsak vir (npr. kategorijo). Ko se vir zamenja
/// (drug seznam, npr. ob vklopu vsebin za odrasle), se kupček ustvari na novo.
class Kupcki<K, T> {
  Kupcki(this._random);

  final Random _random;
  final Map<K, (List<T>, Kupcek<T>)> _kupcki = {};

  Kupcek<T> za(K kljuc, List<T> vir) {
    final obstojeci = _kupcki[kljuc];
    if (obstojeci != null && identical(obstojeci.$1, vir)) return obstojeci.$2;
    final nov = Kupcek<T>(vir, random: _random);
    _kupcki[kljuc] = (vir, nov);
    return nov;
  }
}

/// Element z izbranim [id], sicer (ali če ga ni) naključen element.
T izberiAliNakljucno<T>(
  List<T> vse,
  String? id,
  String Function(T) idOd,
  Random random,
) {
  if (id != null) {
    for (final e in vse) {
      if (idOd(e) == id) return e;
    }
  }
  return vse[random.nextInt(vse.length)];
}
