import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ime igralca z indeksom [i] (0-osnovan) iz seznama neobveznih imen.
/// Če ime ni vneseno, vrne privzeto "Igralec N".
String imeIgralca(List<String> imena, int i) {
  if (i >= 0 && i < imena.length) {
    final t = imena[i].trim();
    if (t.isNotEmpty) return t;
  }
  return 'Igralec ${i + 1}';
}

/// Nastavitve, ki veljajo za vse igre in se ohranijo med zagoni:
/// imena igralcev (vpišeš jih enkrat) in vklop vsebin za odrasle.
class AplikacijaNastavitve {
  const AplikacijaNastavitve({this.imena = const [], this.odrasli = false});

  final List<String> imena;
  final bool odrasli;

  /// Vnesena imena za prvih [stevilo] igralcev (prazna mesta ostanejo prazna).
  List<String> imenaZa(int stevilo) =>
      [for (var i = 0; i < stevilo; i++) i < imena.length ? imena[i] : ''];
}

class AplikacijaController extends StateNotifier<AplikacijaNastavitve> {
  AplikacijaController(this._prefs)
      : super(AplikacijaNastavitve(
          imena: _prefs.getStringList(_kljucImena) ?? const [],
          odrasli: _prefs.getBool(_kljucOdrasli) ?? false,
        ));

  static const _kljucImena = 'imena';
  static const _kljucOdrasli = 'odrasli';

  final SharedPreferences _prefs;

  void nastaviIme(int i, String ime) {
    final imena = [...state.imena];
    while (imena.length <= i) {
      imena.add('');
    }
    imena[i] = ime;
    while (imena.isNotEmpty && imena.last.trim().isEmpty) {
      imena.removeLast();
    }
    state = AplikacijaNastavitve(imena: imena, odrasli: state.odrasli);
    _prefs.setStringList(_kljucImena, imena);
  }

  void pobrisiImena() {
    state = AplikacijaNastavitve(odrasli: state.odrasli);
    _prefs.remove(_kljucImena);
  }

  void nastaviOdrasli(bool vrednost) {
    state = AplikacijaNastavitve(imena: state.imena, odrasli: vrednost);
    _prefs.setBool(_kljucOdrasli, vrednost);
  }
}

/// Nastavi se v `main` z že naloženim primerkom.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider ni nastavljen'),
);

final aplikacijaProvider =
    StateNotifierProvider<AplikacijaController, AplikacijaNastavitve>((ref) {
  return AplikacijaController(ref.watch(sharedPreferencesProvider));
});
