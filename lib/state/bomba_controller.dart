import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/bomba_nastavitve.dart';
import '../models/tema.dart';
import 'kupcek.dart';

enum BombaFaza { nastavitve, igra, konec }

class BombaStanje {
  const BombaStanje({
    required this.faza,
    required this.nastavitve,
    this.tema,
    this.trajanjeMs = 0,
    this.trenutniIndex = 0,
    this.porazenecIndex,
    this.porazi = const [],
  });

  final BombaFaza faza;
  final BombaNastavitve nastavitve;
  final Tema? tema;

  /// Naključno izbrano trajanje bombe — igralcem NI prikazano.
  final int trajanjeMs;

  /// Kdo je trenutno na vrsti (drži bombo).
  final int trenutniIndex;

  /// Kdo je držal bombo, ko je počila.
  final int? porazenecIndex;

  /// Kolikokrat je bomba počila pri posameznem igralcu (čez več rund).
  final List<int> porazi;

  String get trenutnoIme => nastavitve.imeZa(trenutniIndex);

  String? get porazenecIme =>
      porazenecIndex == null ? null : nastavitve.imeZa(porazenecIndex!);
}

class BombaController extends StateNotifier<BombaStanje> {
  BombaController({Random? random})
      : _random = random ?? Random(),
        super(const BombaStanje(
          faza: BombaFaza.nastavitve,
          nastavitve: BombaNastavitve(),
        ));

  final Random _random;
  late final Kupcki<int, Tema> _teme = Kupcki(_random);

  void posodobiNastavitve(BombaNastavitve n) {
    state = BombaStanje(
      faza: state.faza,
      nastavitve: n,
      porazi: state.porazi,
    );
  }

  /// Začne rundo: izbere temo (brez ponavljanja), naključno trajanje in
  /// naključnega začetnika.
  void zacni(List<Tema> vseTeme, List<String> imena) {
    final n = state.nastavitve.kopija(imena: imena);
    final tema = n.temaId == null
        ? _teme.za(0, vseTeme).vleci()
        : izberiAliNakljucno(vseTeme, n.temaId, (t) => t.id, _random);

    state = BombaStanje(
      faza: BombaFaza.igra,
      nastavitve: n,
      tema: tema,
      trajanjeMs: nakljucnoTrajanjeMs(n.dolzina, _random),
      trenutniIndex: _random.nextInt(n.steviloIgralcev),
      porazi: state.porazi.length == n.steviloIgralcev
          ? state.porazi
          : List.filled(n.steviloIgralcev, 0),
    );
  }

  /// Podaj bombo naslednjemu igralcu.
  void podaj() {
    if (state.faza != BombaFaza.igra) return;
    state = BombaStanje(
      faza: state.faza,
      nastavitve: state.nastavitve,
      tema: state.tema,
      trajanjeMs: state.trajanjeMs,
      trenutniIndex:
          (state.trenutniIndex + 1) % state.nastavitve.steviloIgralcev,
      porazi: state.porazi,
    );
  }

  /// Bomba je počila — izgubi tisti, ki je trenutno na vrsti.
  void eksplodiraj() {
    if (state.faza != BombaFaza.igra) return;
    final porazi = [...state.porazi];
    porazi[state.trenutniIndex]++;
    state = BombaStanje(
      faza: BombaFaza.konec,
      nastavitve: state.nastavitve,
      tema: state.tema,
      trenutniIndex: state.trenutniIndex,
      porazenecIndex: state.trenutniIndex,
      porazi: porazi,
    );
  }

  /// Nova runda z istimi nastavitvami.
  void ponovi(List<Tema> vseTeme) => zacni(vseTeme, state.nastavitve.imena);

  /// Nazaj na nastavitve.
  void ponastavi() {
    state = BombaStanje(
      faza: BombaFaza.nastavitve,
      nastavitve: state.nastavitve,
      porazi: state.porazi,
    );
  }
}

/// Naključno trajanje bombe znotraj razpona izbrane dolžine.
int nakljucnoTrajanjeMs(BombaDolzina dolzina, Random random) {
  final razpon = dolzina.maxSek - dolzina.minSek;
  final sekunde = dolzina.minSek + random.nextInt(razpon + 1);
  return sekunde * 1000 + random.nextInt(1000);
}

final bombaControllerProvider =
    StateNotifierProvider<BombaController, BombaStanje>((ref) {
  return BombaController();
});
