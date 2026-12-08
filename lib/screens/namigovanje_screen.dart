import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/igra_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/skupno.dart';

class NamigovanjeScreen extends ConsumerStatefulWidget {
  const NamigovanjeScreen({super.key});

  @override
  ConsumerState<NamigovanjeScreen> createState() => _NamigovanjeScreenState();
}

class _NamigovanjeScreenState extends ConsumerState<NamigovanjeScreen>
    with Odstevanje<NamigovanjeScreen> {
  @override
  void initState() {
    super.initState();
    final n = ref.read(igraControllerProvider).nastavitve;
    preostalo = n.casNamigovanjaSekunde;
    if (n.uporabiTimer) zacniOdstevanje(n.casNamigovanjaSekunde, () {});
  }

  void _preklopi() {
    if (odstevanjeTece) {
      ustaviOdstevanje();
    } else {
      setState(() => nadaljujOdstevanje(() {}));
    }
  }

  @override
  Widget build(BuildContext context) {
    final stanje = ref.watch(igraControllerProvider);
    final controller = ref.read(igraControllerProvider.notifier);
    final zacetnik = stanje.zacetnik;

    return IgraZaslon(
      otroci: [
        const SizedBox(height: 20),
        Text(
          'NAMIGI',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Vsak po vrsti pove en namig, povezan s skrivno besedo. '
          'Nato se pogovorite in ugotovite, kdo blefira.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.besediloTiho, height: 1.4),
        ),
        const SizedBox(height: 20),
        if (zacetnik != null)
          _ZacetnikKartica(
            ime: zacetnik.prikazniIme,
            barva: AppTheme.barvaIgralca(stanje.zacetnikIndex),
          ),
        const Spacer(),
        if (stanje.nastavitve.uporabiTimer) ...[
          if (preostalo == 0)
            const Text(
              'Čas je potekel!\nGlasujte.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: AppTheme.nevarnost,
              ),
            )
          else
            CasPrikaz(preostalo, velikost: 82),
          const SizedBox(height: 16),
          if (preostalo > 0)
            OutlinedButton.icon(
              onPressed: _preklopi,
              icon: Icon(odstevanjeTece ? Icons.pause : Icons.play_arrow),
              label: Text(odstevanjeTece ? 'Premor' : 'Nadaljuj'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.besedilo,
                side: const BorderSide(color: AppTheme.povrsinaSvetla),
                minimumSize: const Size(160, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
        ] else
          const Icon(Icons.forum, size: 90, color: AppTheme.akcent),
        const Spacer(),
        GlavniGumb(
          besedilo: 'NA GLASOVANJE',
          barva: AppTheme.akcent,
          onPressed: controller.pojdiNaGlasovanje,
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}

/// Poudarjena kartica z naključno izbranim igralcem, ki pove prvi namig.
class _ZacetnikKartica extends StatelessWidget {
  const _ZacetnikKartica({required this.ime, required this.barva});

  final String ime;
  final Color barva;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.lerp(AppTheme.povrsina, barva, 0.35)!,
            AppTheme.povrsina
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: barva, width: 2.5),
      ),
      child: Column(
        children: [
          const Text(
            '🎤 ZAČNE',
            style: TextStyle(
              color: AppTheme.besediloTiho,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            ime,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: barva,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'pove prvi namig, nato gre po vrsti naprej',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.besediloTiho, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
