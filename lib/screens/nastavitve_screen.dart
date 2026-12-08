import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/vsebina.dart';
import '../models/nastavitve_igre.dart';
import '../state/aplikacija.dart';
import '../state/igra_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/imena_urejevalnik.dart';
import '../widgets/skupno.dart';

const Color barvaVsiljivca = AppTheme.akcent;

class NastavitveScreen extends ConsumerWidget {
  const NastavitveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(igraControllerProvider.select((s) => s.nastavitve));
    final controller = ref.read(igraControllerProvider.notifier);
    void spremeni(NastavitveIgre nove) => controller.posodobiNastavitve(nove);

    return NastavitveZaslon(
      naslov: '🕵️ Vsiljivec',
      podatki: ref.watch(kategorijeProvider),
      vsebina: (kategorije) => [
        const KakoSeIgra(
          emoji: '🕵️',
          barva: barvaVsiljivca,
          besedilo: 'Telefon kroži, vsak na skrivaj pogleda svojo karto. '
              'Vsi vidijo isto skrivno besedo, razen vsiljivca. Po vrsti '
              'vsak pove en namig, ki dokaže, da besedo pozna, a je ne izda. '
              'Nato glasujete, kdo blefira. Če ujamete vsiljivca, lahko še '
              'ugiba besedo in z njo ukrade zmago.',
        ),
        const SizedBox(height: 20),
        Stevec(
          naslov: 'Število igralcev',
          vrednost: n.steviloIgralcev,
          najmanj: 3,
          najvec: 12,
          barva: barvaVsiljivca,
          onSpremeni: (v) => spremeni(n.kopija(
            steviloIgralcev: v,
            steviloImpostorjev: n.steviloImpostorjev
                .clamp(1, NastavitveIgre.najvecImpostorjev(v)),
          )),
        ),
        const SizedBox(height: 10),
        Stevec(
          naslov: 'Število vsiljivcev',
          vrednost: n.steviloImpostorjev,
          najmanj: 1,
          najvec: NastavitveIgre.najvecImpostorjev(n.steviloIgralcev),
          barva: barvaVsiljivca,
          onSpremeni: (v) => spremeni(n.kopija(steviloImpostorjev: v)),
        ),
        const Razdelek('Kategorija'),
        IzbiraKategorije(
          moznosti: [for (final k in kategorije) (k.id, '${k.emoji} ${k.ime}')],
          izbrana: n.kategorijaId,
          barva: barvaVsiljivca,
          onIzberi: (id) => spremeni(id == null
              ? n.kopija(pocistiKategorijo: true)
              : n.kopija(kategorijaId: id)),
        ),
        const Razdelek('Možnosti'),
        Stikalo(
          naslov: 'Časovnik za namige',
          pojasnilo: n.uporabiTimer
              ? 'Pogovor traja ${_minute(n.casNamigovanjaSekunde)}'
              : 'Izklopljen, pogovarjate se, kolikor želite',
          vrednost: n.uporabiTimer,
          barva: barvaVsiljivca,
          onSpremeni: (v) => spremeni(n.kopija(uporabiTimer: v)),
        ),
        if (n.uporabiTimer) ...[
          const SizedBox(height: 8),
          IzbiraVrstica<int>(
            moznosti: const [60, 120, 180, 300],
            izbrana: n.casNamigovanjaSekunde,
            oznaka: _minute,
            barva: barvaVsiljivca,
            onIzberi: (v) => spremeni(n.kopija(casNamigovanjaSekunde: v)),
          ),
          const SizedBox(height: 8),
        ],
        Stikalo(
          naslov: 'Vsiljivec vidi kategorijo',
          pojasnilo: 'Lažje blefira, priporočeno za začetnike',
          vrednost: n.impostorViDiNamig,
          barva: barvaVsiljivca,
          onSpremeni: (v) => spremeni(n.kopija(impostorViDiNamig: v)),
        ),
        Stikalo(
          naslov: 'Tihi vsiljivec',
          pojasnilo: 'Vsiljivec ne ve, da je vsiljivec: dobi drugo besedo '
              'iz iste kategorije. Težje in bolj zabavno.',
          vrednost: n.tihiVsiljivec,
          barva: barvaVsiljivca,
          onSpremeni: (v) => spremeni(n.kopija(tihiVsiljivec: v)),
        ),
        ImenaUrejevalnik(steviloIgralcev: n.steviloIgralcev),
      ],
      gumb: (kategorije) => GlavniGumb(
        besedilo: 'ZAČNI',
        barva: barvaVsiljivca,
        onPressed: () => controller.zacniIgro(
          kategorije,
          ref.read(aplikacijaProvider).imenaZa(n.steviloIgralcev),
        ),
      ),
    );
  }
}

String _minute(int sekunde) {
  final m = sekunde ~/ 60;
  final s = sekunde % 60;
  return s == 0 ? '$m min' : '$m min $s s';
}
