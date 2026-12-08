import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'kupcek.dart';

/// Stanje preproste igre s kartami (Raje bi, Nikoli še nisem).
class KarticeStanje<T> {
  const KarticeStanje({this.kartica, this.stevilo = 0});

  /// `null`, dokler igra ni začeta.
  final T? kartica;

  /// Koliko kart je bilo že prikazanih.
  final int stevilo;
}

class KarticeController<T> extends StateNotifier<KarticeStanje<T>> {
  KarticeController({Random? random})
      : _random = random ?? Random(),
        super(KarticeStanje<T>());

  final Random _random;
  late final Kupcki<int, T> _kupcki = Kupcki(_random);

  void naslednja(List<T> vse) {
    state = KarticeStanje(
      kartica: _kupcki.za(0, vse).vleci(),
      stevilo: state.stevilo + 1,
    );
  }

  void koncaj() => state = KarticeStanje<T>();
}

final nikoliControllerProvider =
    StateNotifierProvider<KarticeController<String>, KarticeStanje<String>>(
  (ref) => KarticeController<String>(),
);

final rajeBiControllerProvider = StateNotifierProvider<
    KarticeController<(String, String)>, KarticeStanje<(String, String)>>(
  (ref) => KarticeController<(String, String)>(),
);

enum RiFaza { nastavitve, izbira, naloga }

enum RiVrsta { resnica, izziv }

class ResnicaIzzivStanje {
  const ResnicaIzzivStanje({
    this.faza = RiFaza.nastavitve,
    this.steviloIgralcev = 4,
    this.imena = const [],
    this.trenutni = 0,
    this.vrsta = RiVrsta.resnica,
    this.naloga = '',
  });

  final RiFaza faza;
  final int steviloIgralcev;
  final List<String> imena;
  final int trenutni;
  final RiVrsta vrsta;
  final String naloga;

  ResnicaIzzivStanje kopija({
    RiFaza? faza,
    int? steviloIgralcev,
    List<String>? imena,
    int? trenutni,
    RiVrsta? vrsta,
    String? naloga,
  }) {
    return ResnicaIzzivStanje(
      faza: faza ?? this.faza,
      steviloIgralcev: steviloIgralcev ?? this.steviloIgralcev,
      imena: imena ?? this.imena,
      trenutni: trenutni ?? this.trenutni,
      vrsta: vrsta ?? this.vrsta,
      naloga: naloga ?? this.naloga,
    );
  }
}

class ResnicaIzzivController extends StateNotifier<ResnicaIzzivStanje> {
  ResnicaIzzivController({Random? random})
      : _random = random ?? Random(),
        super(const ResnicaIzzivStanje());

  final Random _random;
  late final Kupcki<RiVrsta, String> _kupcki = Kupcki(_random);

  void nastaviSteviloIgralcev(int n) {
    state = state.kopija(steviloIgralcev: n);
  }

  /// Začne z naključnim igralcem.
  void zacni(List<String> imena) {
    state = state.kopija(
      faza: RiFaza.izbira,
      imena: imena,
      trenutni: _random.nextInt(state.steviloIgralcev),
    );
  }

  /// Igralec na vrsti je izbral resnico ali izziv.
  void izberi(RiVrsta vrsta, List<String> nabor) {
    state = state.kopija(
      faza: RiFaza.naloga,
      vrsta: vrsta,
      naloga: _kupcki.za(vrsta, nabor).vleci(),
    );
  }

  void naslednji() {
    state = state.kopija(
      faza: RiFaza.izbira,
      trenutni: (state.trenutni + 1) % state.steviloIgralcev,
    );
  }

  void ponastavi() => state = state.kopija(faza: RiFaza.nastavitve);
}

final resnicaIzzivControllerProvider =
    StateNotifierProvider<ResnicaIzzivController, ResnicaIzzivStanje>(
  (ref) => ResnicaIzzivController(),
);
