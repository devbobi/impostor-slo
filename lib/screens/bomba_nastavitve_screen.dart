import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/vsebina.dart';
import '../models/bomba_nastavitve.dart';
import '../state/aplikacija.dart';
import '../state/bomba_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/imena_urejevalnik.dart';
import '../widgets/skupno.dart';

const Color barvaBombe = AppTheme.opozorilo;

class BombaNastavitveScreen extends ConsumerWidget {
  const BombaNastavitveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(bombaControllerProvider.select((s) => s.nastavitve));
    final controller = ref.read(bombaControllerProvider.notifier);

    return NastavitveZaslon(
      naslov: '💣 Bomba',
      podatki: ref.watch(temeProvider),
      vsebina: (teme) => [
        const KakoSeIgra(
          emoji: '💣',
          barva: barvaBombe,
          besedilo: 'Dobite temo. Kdor drži telefon, mora hitro povedati '
              'besedo na to temo in podati naprej. Besede se ne smejo '
              'ponavljati. Bomba poči ob naključnem času: kdor jo takrat '
              'drži, izgubi.',
        ),
        const SizedBox(height: 20),
        Stevec(
          naslov: 'Število igralcev',
          vrednost: n.steviloIgralcev,
          najmanj: 2,
          najvec: 12,
          barva: barvaBombe,
          onSpremeni: (v) =>
              controller.posodobiNastavitve(n.kopija(steviloIgralcev: v)),
        ),
        const Razdelek(
          'Dolžina bombe',
          pojasnilo: 'Točen čas je vedno naključen znotraj razpona.',
        ),
        IzbiraVrstica<BombaDolzina>(
          moznosti: BombaDolzina.values,
          izbrana: n.dolzina,
          oznaka: (d) => d.ime,
          podoznaka: (d) => d.opis,
          barva: barvaBombe,
          onIzberi: (d) => controller.posodobiNastavitve(n.kopija(dolzina: d)),
        ),
        const Razdelek('Tema'),
        IzbiraKategorije(
          moznosti: [for (final t in teme) (t.id, '${t.emoji} ${t.ime}')],
          izbrana: n.temaId,
          barva: barvaBombe,
          onIzberi: (id) => controller.posodobiNastavitve(
            id == null ? n.kopija(pocistiTemo: true) : n.kopija(temaId: id),
          ),
        ),
        ImenaUrejevalnik(steviloIgralcev: n.steviloIgralcev),
      ],
      gumb: (teme) => GlavniGumb(
        besedilo: 'PRIŽGI BOMBO 💣',
        barva: barvaBombe,
        onPressed: () => controller.zacni(
          teme,
          ref.read(aplikacijaProvider).imenaZa(n.steviloIgralcev),
        ),
      ),
    );
  }
}
