import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/igralec.dart';
import '../models/kategorija.dart';
import '../models/nastavitve_igre.dart';
import 'igra_logika.dart';
import 'kupcek.dart';

/// Faze poteka igre Vsiljivec.
enum FazaIgre { nastavitve, razkritje, namigovanje, glasovanje, rezultat }

enum Izid {
  nedolocen,

  /// Izločili ste vsiljivca (in ni uganil besede).
  impostorUlovljen,

  /// Izločili ste nedolžnega.
  impostorPrezivel,

  /// Vsiljivec je bil ujet, a je nato uganil skrivno besedo.
  impostorUganil,
}

/// Točke: ujet vsiljivec da vsakemu navadnemu igralcu 1 točko,
/// zmaga vsiljivca pa vsakemu vsiljivcu 2.
const int tockeNavadnim = 1;
const int tockeVsiljivcu = 2;

class IgraStanje {
  const IgraStanje({
    required this.faza,
    required this.nastavitve,
    this.kategorija,
    this.skrivnaBeseda,
    this.besedaVsiljivca,
    this.igralci = const [],
    this.trenutniRazkritIndex = 0,
    this.zacetnikIndex = 0,
    this.izlocenIgralec,
    this.izid = Izid.nedolocen,
    this.cakaUgibanje = false,
    this.tocke = const [],
  });

  final FazaIgre faza;
  final NastavitveIgre nastavitve;
  final Kategorija? kategorija;
  final String? skrivnaBeseda;

  /// Beseda, ki jo vidi vsiljivec v načinu "tihi vsiljivec".
  final String? besedaVsiljivca;
  final List<Igralec> igralci;
  final int trenutniRazkritIndex;
  final int zacetnikIndex;
  final Igralec? izlocenIgralec;
  final Izid izid;

  /// Vsiljivec je ujet in lahko še ugiba besedo.
  final bool cakaUgibanje;

  /// Točke po igralcih čez več krogov z istimi igralci.
  final List<int> tocke;

  Igralec? get zacetnik =>
      zacetnikIndex < igralci.length ? igralci[zacetnikIndex] : null;

  bool get zmagaVsiljivca =>
      izid == Izid.impostorPrezivel || izid == Izid.impostorUganil;

  IgraStanje kopija({
    FazaIgre? faza,
    NastavitveIgre? nastavitve,
    int? trenutniRazkritIndex,
    Igralec? izlocenIgralec,
    Izid? izid,
    bool? cakaUgibanje,
    List<int>? tocke,
  }) {
    return IgraStanje(
      faza: faza ?? this.faza,
      nastavitve: nastavitve ?? this.nastavitve,
      kategorija: kategorija,
      skrivnaBeseda: skrivnaBeseda,
      besedaVsiljivca: besedaVsiljivca,
      igralci: igralci,
      trenutniRazkritIndex: trenutniRazkritIndex ?? this.trenutniRazkritIndex,
      zacetnikIndex: zacetnikIndex,
      izlocenIgralec: izlocenIgralec ?? this.izlocenIgralec,
      izid: izid ?? this.izid,
      cakaUgibanje: cakaUgibanje ?? this.cakaUgibanje,
      tocke: tocke ?? this.tocke,
    );
  }
}

class IgraController extends StateNotifier<IgraStanje> {
  IgraController({Random? random})
      : _random = random ?? Random(),
        super(const IgraStanje(
          faza: FazaIgre.nastavitve,
          nastavitve: NastavitveIgre(),
        ));

  final Random _random;
  late final Kupcki<String, String> _besede = Kupcki(_random);

  void posodobiNastavitve(NastavitveIgre nastavitve) {
    state = state.kopija(nastavitve: nastavitve);
  }

  /// Začne nov krog: izbere kategorijo in besedo ter dodeli vloge.
  /// Besede se ne ponavljajo, dokler ne pridejo na vrsto vse iz kategorije.
  void zacniIgro(List<Kategorija> vseKategorije, List<String> imena) {
    final n = state.nastavitve.kopija(imena: imena);
    final kategorija = izberiAliNakljucno(
      vseKategorije,
      n.kategorijaId,
      (k) => k.id,
      _random,
    );
    final beseda = _besede.za(kategorija.id, kategorija.besede).vleci();

    String? besedaVsiljivca;
    if (n.tihiVsiljivec) {
      final druge = kategorija.besede.where((b) => b != beseda).toList();
      besedaVsiljivca = druge[_random.nextInt(druge.length)];
    }

    final igralci = IgraLogika.ustvariIgralce(
      steviloIgralcev: n.steviloIgralcev,
      steviloImpostorjev: n.steviloImpostorjev,
      imena: n.imena,
      random: _random,
    );

    state = IgraStanje(
      faza: FazaIgre.razkritje,
      nastavitve: n,
      kategorija: kategorija,
      skrivnaBeseda: beseda,
      besedaVsiljivca: besedaVsiljivca,
      igralci: igralci,
      zacetnikIndex: _random.nextInt(igralci.length),
      tocke: state.tocke.length == n.steviloIgralcev
          ? state.tocke
          : List.filled(n.steviloIgralcev, 0),
    );
  }

  /// Naslednji igralec pri razkrivanju vlog.
  void naslednjeRazkritje() {
    final naslednji = state.trenutniRazkritIndex + 1;
    state = state.kopija(
      trenutniRazkritIndex: naslednji,
      faza: naslednji >= state.igralci.length ? FazaIgre.namigovanje : null,
    );
  }

  void pojdiNaGlasovanje() {
    state = state.kopija(faza: FazaIgre.glasovanje);
  }

  /// Izloči izbranega igralca in določi izid.
  void izlociIgralca(Igralec igralec) {
    if (state.faza != FazaIgre.glasovanje) return;
    if (!igralec.jeImpostor) {
      state = state.kopija(
        faza: FazaIgre.rezultat,
        izlocenIgralec: igralec,
        izid: Izid.impostorPrezivel,
        tocke: _tockeZa(vsiljivci: true),
      );
    } else if (state.nastavitve.tihiVsiljivec) {
      state = state.kopija(
        faza: FazaIgre.rezultat,
        izlocenIgralec: igralec,
        izid: Izid.impostorUlovljen,
        tocke: _tockeZa(vsiljivci: false),
      );
    } else {
      state = state.kopija(
        faza: FazaIgre.rezultat,
        izlocenIgralec: igralec,
        izid: Izid.impostorUlovljen,
        cakaUgibanje: true,
      );
    }
  }

  /// Ujeti vsiljivec je ugibal skrivno besedo.
  void vsiljivecUgiba({required bool uganil}) {
    if (!state.cakaUgibanje) return;
    state = state.kopija(
      cakaUgibanje: false,
      izid: uganil ? Izid.impostorUganil : Izid.impostorUlovljen,
      tocke: _tockeZa(vsiljivci: uganil),
    );
  }

  List<int> _tockeZa({required bool vsiljivci}) {
    final tocke = [...state.tocke];
    for (final ig in state.igralci) {
      if (ig.jeImpostor == vsiljivci) {
        tocke[ig.stevilka - 1] += vsiljivci ? tockeVsiljivcu : tockeNavadnim;
      }
    }
    return tocke;
  }

  /// Nov krog z istimi nastavitvami in igralci (točke ostanejo).
  void ponoviIgro(List<Kategorija> vseKategorije) {
    zacniIgro(vseKategorije, state.nastavitve.imena);
  }

  /// Nazaj na nastavitve; točke ostanejo, dokler se ne spremeni
  /// število igralcev ali jih ne ponastavite.
  void ponastavi() {
    state = IgraStanje(
      faza: FazaIgre.nastavitve,
      nastavitve: state.nastavitve,
      tocke: state.tocke,
    );
  }

  void ponastaviTocke() {
    state = state.kopija(tocke: List.filled(state.tocke.length, 0));
  }
}

final igraControllerProvider =
    StateNotifierProvider<IgraController, IgraStanje>((ref) {
  return IgraController();
});
