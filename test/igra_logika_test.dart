import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:impostor_slo/models/igralec.dart';
import 'package:impostor_slo/models/kategorija.dart';
import 'package:impostor_slo/models/nastavitve_igre.dart';
import 'package:impostor_slo/state/igra_controller.dart';
import 'package:impostor_slo/state/igra_logika.dart';

void main() {
  group('IgraLogika.ustvariIgralce', () {
    test('ustvari pravilno število igralcev', () {
      final igralci = IgraLogika.ustvariIgralce(
        steviloIgralcev: 6,
        steviloImpostorjev: 2,
        random: Random(1),
      );
      expect(igralci.length, 6);
    });

    test('dodeli točno določeno število impostorjev', () {
      final igralci = IgraLogika.ustvariIgralce(
        steviloIgralcev: 8,
        steviloImpostorjev: 2,
        random: Random(42),
      );
      final impostorji = igralci.where((i) => i.jeImpostor).length;
      expect(impostorji, 2);
    });

    test('igralci so oštevilčeni od 1 naprej', () {
      final igralci = IgraLogika.ustvariIgralce(
        steviloIgralcev: 4,
        steviloImpostorjev: 1,
        random: Random(7),
      );
      expect(igralci.map((i) => i.stevilka).toList(), [1, 2, 3, 4]);
    });

    test('vnesena imena se dodelijo, prazna pa uporabijo privzeto', () {
      final igralci = IgraLogika.ustvariIgralce(
        steviloIgralcev: 3,
        steviloImpostorjev: 1,
        imena: const ['Ana', '', 'Bojan'],
        random: Random(7),
      );
      expect(igralci[0].prikazniIme, 'Ana');
      expect(igralci[1].prikazniIme, 'Igralec 2');
      expect(igralci[2].prikazniIme, 'Bojan');
    });

    test('z istim seedom je razporeditev deterministična', () {
      List<Vloga> vloge(int seed) => IgraLogika.ustvariIgralce(
            steviloIgralcev: 6,
            steviloImpostorjev: 2,
            random: Random(seed),
          ).map((i) => i.vloga).toList();

      expect(vloge(123), vloge(123));
    });
  });

  group('IgraLogika.izberiBesedo', () {
    test('vrne besedo iz seznama', () {
      const besede = ['Pica', 'Burek', 'Potica'];
      final beseda = IgraLogika.izberiBesedo(besede, random: Random(3));
      expect(besede.contains(beseda), isTrue);
    });
  });

  group('NastavitveIgre.najvecImpostorjev', () {
    test('pri malo igralcih dovoli le enega', () {
      expect(NastavitveIgre.najvecImpostorjev(3), 1);
      expect(NastavitveIgre.najvecImpostorjev(4), 1);
    });

    test('narašča z več igralci, a ostane omejen', () {
      expect(NastavitveIgre.najvecImpostorjev(6), 2);
      expect(NastavitveIgre.najvecImpostorjev(9), 3);
      expect(NastavitveIgre.najvecImpostorjev(10), 3);
    });
  });

  group('IgraController', () {
    const kategorije = [
      Kategorija(
        id: 'hrana',
        ime: 'Hrana',
        emoji: '🍽️',
        besede: ['Pica', 'Burek', 'Potica', 'Krof'],
      ),
    ];

    IgraController nova({bool tihi = false}) => IgraController(
          random: Random(9),
        )
          ..posodobiNastavitve(
            NastavitveIgre(steviloIgralcev: 4, tihiVsiljivec: tihi),
          )
          ..zacniIgro(kategorije, const []);

    void doGlasovanja(IgraController c) {
      for (var i = 0; i < 4; i++) {
        c.naslednjeRazkritje();
      }
      c.pojdiNaGlasovanje();
    }

    test('ujet vsiljivec lahko še ugiba; če ugane, dobi točke on', () {
      final c = nova();
      doGlasovanja(c);
      final vsiljivec = c.state.igralci.firstWhere((i) => i.jeImpostor);
      c.izlociIgralca(vsiljivec);
      expect(c.state.cakaUgibanje, isTrue);
      expect(c.state.tocke.every((t) => t == 0), isTrue);
      c.vsiljivecUgiba(uganil: true);
      expect(c.state.izid, Izid.impostorUganil);
      expect(c.state.tocke[vsiljivec.stevilka - 1], tockeVsiljivcu);
    });

    test('izločen nedolžni da točke vsiljivcu, točke ostanejo za nov krog', () {
      final c = nova();
      doGlasovanja(c);
      c.izlociIgralca(c.state.igralci.firstWhere((i) => !i.jeImpostor));
      expect(c.state.izid, Izid.impostorPrezivel);
      final tocke = c.state.tocke;
      c.ponoviIgro(kategorije);
      expect(c.state.tocke, tocke);
    });

    test('tihi vsiljivec dobi drugo besedo iz iste kategorije', () {
      final c = nova(tihi: true);
      expect(c.state.besedaVsiljivca, isNotNull);
      expect(c.state.besedaVsiljivca, isNot(c.state.skrivnaBeseda));
      expect(kategorije.first.besede, contains(c.state.besedaVsiljivca));
    });

    test('besede se v kategoriji ne ponovijo, dokler ne pridejo vse', () {
      final c = nova();
      final besede = {c.state.skrivnaBeseda};
      for (var i = 0; i < 3; i++) {
        c.ponoviIgro(kategorije);
        besede.add(c.state.skrivnaBeseda);
      }
      expect(besede.length, 4);
    });
  });
}
