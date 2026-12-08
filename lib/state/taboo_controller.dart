import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/taboo_kartica.dart';
import '../models/taboo_nastavitve.dart';
import 'kupcek.dart';
import 'tocke.dart';

enum TabooFaza {
  nastavitve,
  pripravljen, // "Na vrsti je X — tapni START"
  igra, // teče čas
  krogKonec, // rezultat kroga
  konec, // končna lestvica
}

class TabooStanje {
  const TabooStanje({
    required this.faza,
    required this.nastavitve,
    this.kartica,
    this.trenutniIgralec = 0,
    this.krog = 0,
    this.tocke = const [],
    this.uganjeneVKrogu = 0,
    this.preskoceneVKrogu = 0,
  });

  final TabooFaza faza;
  final TabooNastavitve nastavitve;
  final TabooKartica? kartica;

  /// Kdo (ali katera ekipa) je na vrsti.
  final int trenutniIgralec;

  /// Kateri krog (0-osnovan) teče.
  final int krog;
  final List<int> tocke;
  final int uganjeneVKrogu;
  final int preskoceneVKrogu;

  String get trenutnoIme => nastavitve.imeZa(trenutniIgralec);

  bool get jeZadnji =>
      trenutniIgralec + 1 >= nastavitve.steviloIgralcev &&
      krog + 1 >= nastavitve.steviloKrogov;

  List<int> get zmagovalci => najboljsi(tocke);

  TabooStanje kopija({
    TabooFaza? faza,
    TabooKartica? kartica,
    int? trenutniIgralec,
    int? krog,
    List<int>? tocke,
    int? uganjeneVKrogu,
    int? preskoceneVKrogu,
  }) {
    return TabooStanje(
      faza: faza ?? this.faza,
      nastavitve: nastavitve,
      kartica: kartica ?? this.kartica,
      trenutniIgralec: trenutniIgralec ?? this.trenutniIgralec,
      krog: krog ?? this.krog,
      tocke: tocke ?? this.tocke,
      uganjeneVKrogu: uganjeneVKrogu ?? this.uganjeneVKrogu,
      preskoceneVKrogu: preskoceneVKrogu ?? this.preskoceneVKrogu,
    );
  }
}

class TabooController extends StateNotifier<TabooStanje> {
  TabooController({
    TabooNastavitve zacetne = const TabooNastavitve(),
    Random? random,
  })  : _random = random ?? Random(),
        super(TabooStanje(faza: TabooFaza.nastavitve, nastavitve: zacetne));

  final Random _random;
  late final Kupcki<int, TabooKartica> _kupcki = Kupcki(_random);
  Kupcek<TabooKartica>? _kupcek;

  void posodobiNastavitve(TabooNastavitve n) {
    state = TabooStanje(faza: state.faza, nastavitve: n);
  }

  /// Pripravi igro: ponastavi točke, prvi na vrsti. Kartice se med igrami
  /// ne ponavljajo, dokler ne pridejo na vrsto vse.
  void zacni(List<TabooKartica> vseKartice, List<String> imena) {
    _kupcek = _kupcki.za(0, vseKartice);
    final n = state.nastavitve.kopija(imena: imena);
    state = TabooStanje(
      faza: TabooFaza.pripravljen,
      nastavitve: n,
      tocke: List<int>.filled(n.steviloIgralcev, 0),
    );
  }

  /// Igralec je pripravljen — prva kartica, čas začne teči.
  void zacniKrog() {
    state = state.kopija(
      faza: TabooFaza.igra,
      kartica: _kupcek!.vleci(),
      uganjeneVKrogu: 0,
      preskoceneVKrogu: 0,
    );
  }

  /// Beseda je uganjena (+1 točka tistemu, ki je na vrsti).
  void uganili() {
    if (state.faza != TabooFaza.igra) return;
    final nove = [...state.tocke];
    nove[state.trenutniIgralec]++;
    state = state.kopija(
      tocke: nove,
      uganjeneVKrogu: state.uganjeneVKrogu + 1,
      kartica: _kupcek!.vleci(),
    );
  }

  /// Kartica se preskoči (brez točke).
  void preskoci() {
    if (state.faza != TabooFaza.igra) return;
    state = state.kopija(
      preskoceneVKrogu: state.preskoceneVKrogu + 1,
      kartica: _kupcek!.vleci(),
    );
  }

  /// Čas je potekel.
  void koncajKrog() {
    if (state.faza != TabooFaza.igra) return;
    state = state.kopija(faza: TabooFaza.krogKonec);
  }

  /// Naprej na naslednjega igralca ali na končno lestvico.
  void naslednjiIgralec() {
    if (state.jeZadnji) {
      state = state.kopija(faza: TabooFaza.konec);
      return;
    }
    final naslednji =
        (state.trenutniIgralec + 1) % state.nastavitve.steviloIgralcev;
    state = state.kopija(
      faza: TabooFaza.pripravljen,
      trenutniIgralec: naslednji,
      krog: naslednji == 0 ? state.krog + 1 : state.krog,
    );
  }

  void ponovi(List<TabooKartica> vseKartice) =>
      zacni(vseKartice, state.nastavitve.imena);

  void ponastavi() {
    state = TabooStanje(
      faza: TabooFaza.nastavitve,
      nastavitve: state.nastavitve,
    );
  }
}

final tabooControllerProvider =
    StateNotifierProvider<TabooController, TabooStanje>((ref) {
  return TabooController();
});

final pantomimaControllerProvider =
    StateNotifierProvider<TabooController, TabooStanje>((ref) {
  return TabooController(
    zacetne: const TabooNastavitve(
      steviloIgralcev: 2,
      sekundeNaKrog: 60,
      steviloKrogov: 3,
    ),
  );
});
