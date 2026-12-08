import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:impostor_slo/state/kupcek.dart';

void main() {
  group('Kupcek', () {
    test('vsaka karta pride enkrat, preden se kupček premeša', () {
      final k = Kupcek(List.generate(10, (i) => i), random: Random(1));
      expect(k.vleciVec(10).toSet().length, 10);
    });

    test('ista karta ne pride dvakrat zapored, tudi ob mešanju', () {
      for (var seed = 0; seed < 40; seed++) {
        final k = Kupcek([1, 2, 3], random: Random(seed));
        var prejsnja = k.vleci();
        for (var i = 0; i < 30; i++) {
          final x = k.vleci();
          expect(x, isNot(prejsnja));
          prejsnja = x;
        }
      }
    });

    test('kupček z eno karto vedno vrne to karto', () {
      final k = Kupcek(['edina']);
      expect(k.vleciVec(3), ['edina', 'edina', 'edina']);
    });
  });

  group('Kupcki', () {
    test('za isti vir vrne isti kupček, za nov vir nov', () {
      final kupcki = Kupcki<String, int>(Random(1));
      final vir = [1, 2, 3];
      expect(identical(kupcki.za('a', vir), kupcki.za('a', vir)), isTrue);
      expect(
          identical(kupcki.za('a', vir), kupcki.za('a', [1, 2, 3])), isFalse);
    });
  });

  group('izberiAliNakljucno', () {
    final vse = ['a', 'b', 'c'];

    test('vrne izbranega', () {
      expect(izberiAliNakljucno(vse, 'b', (x) => x, Random(1)), 'b');
    });

    test('brez izbire ali z neznanim id vrne enega izmed vseh', () {
      expect(vse,
          contains(izberiAliNakljucno<String>(vse, null, (x) => x, Random(1))));
      expect(vse,
          contains(izberiAliNakljucno<String>(vse, 'z', (x) => x, Random(1))));
    });
  });
}
