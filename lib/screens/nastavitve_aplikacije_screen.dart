import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/aplikacija.dart';
import '../theme/app_theme.dart';
import '../widgets/ozadje.dart';
import '../widgets/skupno.dart';

class NastavitveAplikacijeScreen extends ConsumerWidget {
  const NastavitveAplikacijeScreen({super.key});

  Future<void> _vklopiOdrasle(BuildContext context, WidgetRef ref) async {
    final potrjeno = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.povrsina,
        title: const Text('🔞 Vsebine za odrasle'),
        content: const Text(
          'Doda bolj drzna vprašanja in izzive ter pravila s požirki. '
          'Vklopi samo, če so vsi igralci stari vsaj 18 let.\n\n'
          'Pijte odgovorno. Nihče ni dolžan piti, sok šteje enako.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Prekliči'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Vsi smo polnoletni'),
          ),
        ],
      ),
    );
    if (potrjeno == true) {
      ref.read(aplikacijaProvider.notifier).nastaviOdrasli(true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nastavitve = ref.watch(aplikacijaProvider);
    final controller = ref.read(aplikacijaProvider.notifier);
    final shranjena = nastavitve.imena.where((i) => i.trim().isNotEmpty);

    return Scaffold(
      appBar: AppBar(title: const Text('Nastavitve')),
      body: Ozadje(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Stikalo(
                naslov: '🔞 Vsebine za odrasle',
                pojasnilo: 'Bolj drzna vprašanja in izzivi v igrah Kdo bi '
                    'najverjetneje, Raje bi, Nikoli še nisem in Resnica ali '
                    'izziv.',
                vrednost: nastavitve.odrasli,
                barva: AppTheme.nevarnost,
                onSpremeni: (v) => v
                    ? _vklopiOdrasle(context, ref)
                    : controller.nastaviOdrasli(false),
              ),
              const Razdelek(
                'Shranjena imena',
                pojasnilo: 'Imena vpišeš v nastavitvah katere koli igre in '
                    'veljajo za vse.',
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    shranjena.isEmpty
                        ? 'Ni shranjenih imen.'
                        : shranjena.join(', '),
                    style: const TextStyle(color: AppTheme.besediloTiho),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              DrugotniGumb(
                besedilo: 'POBRIŠI IMENA',
                onPressed: shranjena.isEmpty ? null : controller.pobrisiImena,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
