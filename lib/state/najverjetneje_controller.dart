import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/najverjetneje_nastavitve.dart';
import 'kupcek.dart';
import 'tocke.dart';

enum NajFaza { nastavitve, igra, konec }

class NajStanje {
  const NajStanje({
    required this.faza,
    required this.nastavitve,
    this.trditve = const [],
    this.krogIndex = 0,
    this.tocke = const [],
  });

  final NajFaza faza;
  final NajverjetnejeNastavitve nastavitve;

  /// Trditve za to igro (dolžina = število krogov).
  final List<String> trditve;
  final int krogIndex;

  /// Točke po igralcih (indeks = igralec).
  final List<int> tocke;

  String? get trenutnaTrditev =>
      krogIndex < trditve.length ? trditve[krogIndex] : null;

  /// Indeksi igralcev z največ točkami (lahko je izenačenje).
  List<int> get zmagovalci => najboljsi(tocke);

  NajStanje kopija({
    NajFaza? faza,
    NajverjetnejeNastavitve? nastavitve,
    List<String>? trditve,
    int? krogIndex,
    List<int>? tocke,
  }) {
    return NajStanje(
      faza: faza ?? this.faza,
      nastavitve: nastavitve ?? this.nastavitve,
      trditve: trditve ?? this.trditve,
      krogIndex: krogIndex ?? this.krogIndex,
      tocke: tocke ?? this.tocke,
    );
  }
}

class NajController extends StateNotifier<NajStanje> {
  NajController({Random? random})
      : _random = random ?? Random(),
        super(const NajStanje(
          faza: NajFaza.nastavitve,
          nastavitve: NajverjetnejeNastavitve(),
        ));

  final Random _random;
  late final Kupcki<int, String> _trditve = Kupcki(_random);

  void posodobiNastavitve(NajverjetnejeNastavitve n) {
    state = state.kopija(nastavitve: n);
  }

  /// Trditve se ne ponavljajo med igrami, dokler ne pridejo na vrsto vse.
  void zacni(List<String> vseTrditve, List<String> imena) {
    final n = state.nastavitve.kopija(imena: imena);
    final koliko = min(n.steviloKrogov, vseTrditve.length);
    state = NajStanje(
      faza: NajFaza.igra,
      nastavitve: n,
      trditve: _trditve.za(0, vseTrditve).vleciVec(koliko),
      tocke: List<int>.filled(n.steviloIgralcev, 0),
    );
  }

  /// Igralec [i] je dobil največ glasov v tem krogu.
  void glasujZa(int i) {
    final nove = [...state.tocke];
    if (i >= 0 && i < nove.length) nove[i]++;
    _naprej(nove);
  }

  /// Krog se preskoči brez točke.
  void preskoci() => _naprej(state.tocke);

  void _naprej(List<int> tocke) {
    if (state.faza != NajFaza.igra) return;
    final naslednji = state.krogIndex + 1;
    state = state.kopija(
      faza: naslednji >= state.trditve.length ? NajFaza.konec : null,
      krogIndex: naslednji,
      tocke: tocke,
    );
  }

  void ponovi(List<String> vseTrditve) =>
      zacni(vseTrditve, state.nastavitve.imena);

  void ponastavi() {
    state = NajStanje(faza: NajFaza.nastavitve, nastavitve: state.nastavitve);
  }
}

final najControllerProvider =
    StateNotifierProvider<NajController, NajStanje>((ref) {
  return NajController();
});
