import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:impostor_slo/models/najverjetneje_nastavitve.dart';
import 'package:impostor_slo/models/taboo_kartica.dart';
import 'package:impostor_slo/models/taboo_nastavitve.dart';
import 'package:impostor_slo/state/kartice_controller.dart';
import 'package:impostor_slo/state/najverjetneje_controller.dart';
import 'package:impostor_slo/state/taboo_controller.dart';
import 'package:impostor_slo/state/tocke.dart';

void main() {
  group('najboljsi', () {
    test('vrne enega zmagovalca', () => expect(najboljsi([1, 5, 2]), [1]));
    test('vrne vse ob izenačenju', () => expect(najboljsi([3, 3, 1]), [0, 1]));
    test('brez točk ni zmagovalca', () => expect(najboljsi([0, 0]), isEmpty));
  });

  group('Kdo bi najverjetneje', () {
    final vse = List<String>.generate(30, (i) => 'trditev $i');

    test('vzame toliko trditev, kot je krogov, brez ponavljanja', () {
      final c = NajController(random: Random(1))
        ..posodobiNastavitve(const NajverjetnejeNastavitve(steviloKrogov: 10))
        ..zacni(vse, const []);
      expect(c.state.trditve.length, 10);
      expect(c.state.trditve.toSet().length, 10);
    });

    test('druga igra ne ponovi trditev iz prve', () {
      final c = NajController(random: Random(2))
        ..posodobiNastavitve(const NajverjetnejeNastavitve(steviloKrogov: 15))
        ..zacni(vse, const []);
      final prva = c.state.trditve.toSet();
      c.ponovi(vse);
      expect(prva.intersection(c.state.trditve.toSet()), isEmpty);
    });

    test('po zadnjem krogu je konec in točke so prištete', () {
      final c = NajController(random: Random(3))
        ..posodobiNastavitve(
          const NajverjetnejeNastavitve(steviloIgralcev: 3, steviloKrogov: 5),
        )
        ..zacni(vse, const ['Ana', 'Bor', 'Cvetka']);
      for (var i = 0; i < 4; i++) {
        c.glasujZa(1);
      }
      c.preskoci();
      expect(c.state.faza, NajFaza.konec);
      expect(c.state.tocke, [0, 4, 0]);
      expect(c.state.nastavitve.imeZa(1), 'Bor');
    });
  });

  group('Prepovedane besede in Pantomima', () {
    final kartice = [
      for (var i = 0; i < 20; i++)
        TabooKartica(beseda: 'beseda $i', prepovedane: const []),
    ];

    TabooController igra({int igralci = 2, int krogi = 1}) =>
        TabooController(random: Random(5))
          ..posodobiNastavitve(
            TabooNastavitve(steviloIgralcev: igralci, steviloKrogov: krogi),
          )
          ..zacni(kartice, const []);

    test('uganjena beseda da točko tistemu, ki je na vrsti', () {
      final c = igra()..zacniKrog();
      c
        ..uganili()
        ..uganili()
        ..preskoci()
        ..koncajKrog()
        ..naslednjiIgralec()
        ..zacniKrog()
        ..uganili();
      expect(c.state.tocke, [2, 1]);
    });

    test('vsak pride na vrsto tolikokrat, kot je krogov', () {
      final c = igra(igralci: 2, krogi: 3);
      var obratov = 0;
      while (c.state.faza != TabooFaza.konec) {
        c
          ..zacniKrog()
          ..koncajKrog()
          ..naslednjiIgralec();
        obratov++;
      }
      expect(obratov, 6);
    });

    test('kartice se v igri ne ponovijo, dokler jih ne zmanjka', () {
      final c = igra()..zacniKrog();
      final videne = {c.state.kartica!.beseda};
      for (var i = 0; i < 19; i++) {
        c.uganili();
        videne.add(c.state.kartica!.beseda);
      }
      expect(videne.length, 20);
    });

    test('ekipe dobijo privzeta imena', () {
      const n = TabooNastavitve(imena: ['Ekipa 1', 'Ekipa 2']);
      expect(n.imeZa(1), 'Ekipa 2');
      expect(n.imeZa(2), 'Igralec 3');
    });
  });

  group('Resnica ali izziv', () {
    test('igralci si sledijo po vrsti in krožijo', () {
      final c = ResnicaIzzivController(random: Random(1))
        ..nastaviSteviloIgralcev(3)
        ..zacni(const []);
      final prvi = c.state.trenutni;
      c
        ..izberi(RiVrsta.izziv, const ['a', 'b'])
        ..naslednji();
      expect(c.state.trenutni, (prvi + 1) % 3);
      expect(c.state.faza, RiFaza.izbira);
    });

    test('nikoli ne da iste karte dvakrat zapored', () {
      final c = ResnicaIzzivController(random: Random(4))..zacni(const []);
      String? prejsnja;
      for (var i = 0; i < 50; i++) {
        c.izberi(RiVrsta.resnica, const ['a', 'b', 'c']);
        expect(c.state.naloga, isNot(prejsnja));
        prejsnja = c.state.naloga;
      }
    });
  });
}
