import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/aplikacija.dart';
import '../theme/app_theme.dart';
import '../widgets/ozadje.dart';
import 'bomba_koren.dart';
import 'celo_screens.dart';
import 'kartice_igre.dart';
import 'najverjetneje_screens.dart';
import 'nastavitve_aplikacije_screen.dart';
import 'ugibanje_screens.dart';
import 'vsiljivec_koren.dart';

class _Igra {
  const _Igra({
    required this.emoji,
    required this.naslov,
    required this.opis,
    required this.igralci,
    required this.barva,
    required this.zaslon,
  });

  final String emoji;
  final String naslov;
  final String opis;
  final String igralci;
  final Color barva;
  final Widget Function() zaslon;
}

final List<(String, List<_Igra>)> _razdelki = [
  (
    'Ugibanje in blefiranje',
    [
      _Igra(
        emoji: '🕵️',
        naslov: 'Vsiljivec',
        opis: 'Vsi poznajo skrivno besedo, razen enega. Kdo blefira?',
        igralci: '3–12',
        barva: AppTheme.akcent,
        zaslon: () => const VsiljivecKoren(),
      ),
      _Igra(
        emoji: '🚫',
        naslov: 'Prepovedane besede',
        opis: 'Opisuj besedo, a brez prepovedanih. Čas teče.',
        igralci: '2–12',
        barva: prepovedaneBesede.barva,
        zaslon: () => UgibanjeKoren(prepovedaneBesede),
      ),
      _Igra(
        emoji: '🎭',
        naslov: 'Pantomima',
        opis: 'Kaži brez besed, tvoja ekipa ugiba. Ekipe tekmujejo.',
        igralci: '4+',
        barva: pantomima.barva,
        zaslon: () => UgibanjeKoren(pantomima),
      ),
      _Igra(
        emoji: '🙈',
        naslov: 'Beseda na čelu',
        opis: 'Telefon na čelo, drugi opisujejo, ti ugibaš.',
        igralci: '2+',
        barva: const Color(0xFF9CCC65),
        zaslon: () => const CeloKoren(),
      ),
      _Igra(
        emoji: '💣',
        naslov: 'Bomba',
        opis: 'Povej besedo na temo in podaj naprej, preden poči.',
        igralci: '2–12',
        barva: AppTheme.opozorilo,
        zaslon: () => const BombaKoren(),
      ),
    ],
  ),
  (
    'Za pogovor in smeh',
    [
      _Igra(
        emoji: '🤔',
        naslov: 'Kdo bi najverjetneje?',
        opis: 'Na tri vsi pokažete na nekoga. Kdo dobi največ prstov?',
        igralci: '3–12',
        barva: const Color(0xFF4DA3FF),
        zaslon: () => const NajverjetnejeKoren(),
      ),
      _Igra(
        emoji: '⚖️',
        naslov: 'Raje bi',
        opis: 'Dve možnosti, izbrati moraš eno. Kaj bi izbrali ostali?',
        igralci: '2+',
        barva: barvaRajeBi,
        zaslon: () => const RajeBiKoren(),
      ),
      _Igra(
        emoji: '🙊',
        naslov: 'Nikoli še nisem',
        opis: 'Kdor je to že naredil, spusti prst. In pove zgodbo.',
        igralci: '3+',
        barva: barvaNikoli,
        zaslon: () => const NikoliKoren(),
      ),
      _Igra(
        emoji: '🎯',
        naslov: 'Resnica ali izziv',
        opis: 'Iskren odgovor ali drzen izziv. Izberi pametno.',
        igralci: '2–12',
        barva: barvaIzziva,
        zaslon: () => const ResnicaIzzivKoren(),
      ),
    ],
  ),
];

class DomovScreen extends ConsumerWidget {
  const DomovScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final odrasli = ref.watch(aplikacijaProvider.select((a) => a.odrasli));

    return Scaffold(
      body: Ozadje(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 8, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Podaj naprej',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            Text(
                              odrasli
                                  ? 'Družabne igre za en telefon · 🔞 vklopljeno'
                                  : 'Družabne igre za en telefon',
                              style: const TextStyle(
                                color: AppTheme.akcent2,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Nastavitve',
                        icon: const Icon(Icons.settings_outlined),
                        color: AppTheme.besediloTiho,
                        iconSize: 28,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const NastavitveAplikacijeScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              for (final (naslov, igre) in _razdelki) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 10),
                    child: Text(
                      naslov.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                        color: AppTheme.besediloTiho,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList.separated(
                    itemCount: igre.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) => _IgraKartica(igre[i]),
                  ),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 28)),
            ],
          ),
        ),
      ),
    );
  }
}

class _IgraKartica extends StatelessWidget {
  const _IgraKartica(this.igra);

  final _Igra igra;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => igra.zaslon()),
        ),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.lerp(AppTheme.povrsina, igra.barva, 0.22)!,
                AppTheme.povrsina,
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: igra.barva.withValues(alpha: 0.8), width: 1.5),
          ),
          child: Row(
            children: [
              Text(igra.emoji, style: const TextStyle(fontSize: 36)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            igra.naslov,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: igra.barva,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '👥 ${igra.igralci}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.besediloTiho,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      igra.opis,
                      style: const TextStyle(
                        color: AppTheme.besediloTiho,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppTheme.besediloTiho),
            ],
          ),
        ),
      ),
    );
  }
}
