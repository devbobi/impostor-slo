import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:impostor_slo/models/bomba_nastavitve.dart';
import 'package:impostor_slo/models/tema.dart';
import 'package:impostor_slo/state/bomba_controller.dart';

void main() {
  group('nakljucnoTrajanjeMs', () {
    test('je vedno znotraj razpona izbrane dolžine', () {
      for (final d in BombaDolzina.values) {
        for (var seed = 0; seed < 50; seed++) {
          final ms = nakljucnoTrajanjeMs(d, Random(seed));
          expect(ms, greaterThanOrEqualTo(d.minSek * 1000));
          expect(ms, lessThan((d.maxSek + 1) * 1000));
        }
      }
    });

    test('ni vedno enako dolgo', () {
      final vrednosti = <int>{
        for (var seed = 0; seed < 30; seed++)
          nakljucnoTrajanjeMs(BombaDolzina.normalno, Random(seed)),
      };
      expect(vrednosti.length, greaterThan(5));
    });
  });

  group('BombaController', () {
    const teme = [
      Tema(id: 'a', ime: 'A', emoji: '🅰️'),
      Tema(id: 'b', ime: 'B', emoji: '🅱️'),
    ];

    test('poraz se šteje pri tistem, ki drži bombo, čez več rund', () {
      final c = BombaController(random: Random(1))
        ..posodobiNastavitve(const BombaNastavitve(steviloIgralcev: 3))
        ..zacni(teme, const ['Ana', '', 'Bojan']);
      final prvi = c.state.trenutniIndex;
      c.eksplodiraj();
      expect(c.state.porazenecIndex, prvi);
      c
        ..ponovi(teme)
        ..podaj();
      final drugi = c.state.trenutniIndex;
      c.eksplodiraj();
      expect(c.state.porazi.reduce((a, b) => a + b), 2);
      expect(c.state.porazi[drugi], greaterThanOrEqualTo(1));
    });

    test('imena: vneseno ime ali privzeto', () {
      final c = BombaController(random: Random(1))
        ..posodobiNastavitve(const BombaNastavitve(steviloIgralcev: 3))
        ..zacni(teme, const ['Ana', '', 'Bojan']);
      expect(c.state.nastavitve.imeZa(0), 'Ana');
      expect(c.state.nastavitve.imeZa(1), 'Igralec 2');
    });

    test('naključne teme se ne ponovijo zapored', () {
      final c = BombaController(random: Random(7))
        ..posodobiNastavitve(const BombaNastavitve(steviloIgralcev: 2));
      String? prejsnja;
      for (var i = 0; i < 20; i++) {
        c.zacni(teme, const []);
        expect(c.state.tema!.id, isNot(prejsnja));
        prejsnja = c.state.tema!.id;
      }
    });
  });
}
