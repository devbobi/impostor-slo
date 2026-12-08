import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/vsebina.dart';
import '../models/taboo_kartica.dart';
import '../models/taboo_nastavitve.dart';
import '../state/aplikacija.dart';
import '../state/taboo_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/imena_urejevalnik.dart';
import '../widgets/skupno.dart';

/// Igra z ugibanjem na čas: nekdo opisuje ali kaže, drugi ugibajo.
class UgibanjeIgra {
  const UgibanjeIgra({
    required this.naslov,
    required this.emoji,
    required this.barva,
    required this.pravila,
    required this.ekipe,
    required this.naVrsti,
    required this.navodilo,
    required this.provider,
    required this.kartice,
  });

  final String naslov;
  final String emoji;
  final Color barva;
  final String pravila;

  /// Na vrsto prihajajo ekipe namesto posameznih igralcev.
  final bool ekipe;

  /// Npr. "Opisuje" ali "Kaže".
  final String naVrsti;

  /// Navodilo pred začetkom kroga.
  final String navodilo;
  final StateNotifierProvider<TabooController, TabooStanje> provider;
  final FutureProvider<List<TabooKartica>> kartice;

  List<String> imena(WidgetRef ref, int stevilo) => ekipe
      ? [for (var i = 0; i < stevilo; i++) 'Ekipa ${i + 1}']
      : ref.read(aplikacijaProvider).imenaZa(stevilo);
}

final prepovedaneBesede = UgibanjeIgra(
  naslov: 'Prepovedane besede',
  emoji: '🚫',
  barva: const Color(0xFF00D0E0),
  pravila: 'Eden drži telefon in opisuje besedo, ostali ugibajo. Besed pod '
      'njo NE smeš izgovoriti, niti njihovih sorodnih oblik. Vsaka uganjena '
      'beseda je točka za tistega, ki opisuje. Ko čas poteče, je na vrsti '
      'naslednji.',
  ekipe: false,
  naVrsti: 'Opisuje',
  navodilo: 'Vzemi telefon, da ga vidiš samo ti. Ostali ugibajo.',
  provider: tabooControllerProvider,
  kartice: tabooKarticeProvider,
);

final pantomima = UgibanjeIgra(
  naslov: 'Pantomima',
  emoji: '🎭',
  barva: const Color(0xFFFF8A3D),
  pravila: 'Razdelite se v ekipe. Ko je ekipa na vrsti, en igralec vzame '
      'telefon in brez besed ter zvokov kaže pojme, njegova ekipa ugiba. '
      'Vsak uganjen pojem je točka za ekipo. Kazalec se v ekipi vsak krog '
      'zamenja.',
  ekipe: true,
  naVrsti: 'Na vrsti je',
  navodilo: 'En igralec iz ekipe vzame telefon in kaže. Brez besed, '
      'brez zvokov, brez kazanja na predmete!',
  provider: pantomimaControllerProvider,
  kartice: pantomimaProvider,
);

class UgibanjeKoren extends ConsumerWidget {
  const UgibanjeKoren(this.igra, {super.key});

  final UgibanjeIgra igra;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final faza = ref.watch(igra.provider.select((s) => s.faza));
    return IgraKoren(
      faza: faza,
      vIgri: faza != TabooFaza.nastavitve && faza != TabooFaza.konec,
      onKoncaj: ref.read(igra.provider.notifier).ponastavi,
      zaslon: switch (faza) {
        TabooFaza.nastavitve => _NastavitveZaslon(igra),
        TabooFaza.pripravljen => _PripravljenZaslon(igra),
        TabooFaza.igra => _IgraZaslon(igra),
        TabooFaza.krogKonec => _KrogKonecZaslon(igra),
        TabooFaza.konec => _RezultatZaslon(igra),
      },
    );
  }
}

class _NastavitveZaslon extends ConsumerWidget {
  const _NastavitveZaslon(this.igra);

  final UgibanjeIgra igra;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(igra.provider.select((s) => s.nastavitve));
    final controller = ref.read(igra.provider.notifier);
    void spremeni(TabooNastavitve nove) => controller.posodobiNastavitve(nove);

    return NastavitveZaslon(
      naslov: '${igra.emoji} ${igra.naslov}',
      podatki: ref.watch(igra.kartice),
      vsebina: (_) => [
        KakoSeIgra(
            emoji: igra.emoji, barva: igra.barva, besedilo: igra.pravila),
        const SizedBox(height: 20),
        Stevec(
          naslov: igra.ekipe ? 'Število ekip' : 'Število igralcev',
          vrednost: n.steviloIgralcev,
          najmanj: 2,
          najvec: igra.ekipe ? 4 : 12,
          barva: igra.barva,
          onSpremeni: (v) => spremeni(n.kopija(steviloIgralcev: v)),
        ),
        Razdelek(igra.ekipe ? 'Čas za ekipo' : 'Čas na igralca'),
        IzbiraVrstica<int>(
          moznosti: TabooNastavitve.moznCas,
          izbrana: n.sekundeNaKrog,
          oznaka: (s) => '$s s',
          barva: igra.barva,
          onIzberi: (s) => spremeni(n.kopija(sekundeNaKrog: s)),
        ),
        Razdelek(
          'Število krogov',
          pojasnilo: igra.ekipe
              ? 'Kolikokrat pride na vrsto vsaka ekipa.'
              : 'Kolikokrat pride na vrsto vsak igralec.',
        ),
        IzbiraVrstica<int>(
          moznosti: TabooNastavitve.moznaStevilaKrogov,
          izbrana: n.steviloKrogov,
          oznaka: (k) => '$k',
          barva: igra.barva,
          onIzberi: (k) => spremeni(n.kopija(steviloKrogov: k)),
        ),
        if (!igra.ekipe) ImenaUrejevalnik(steviloIgralcev: n.steviloIgralcev),
      ],
      gumb: (kartice) => GlavniGumb(
        besedilo: 'ZAČNI',
        barva: igra.barva,
        onPressed: () =>
            controller.zacni(kartice, igra.imena(ref, n.steviloIgralcev)),
      ),
    );
  }
}

class _PripravljenZaslon extends ConsumerWidget {
  const _PripravljenZaslon(this.igra);

  final UgibanjeIgra igra;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stanje = ref.watch(igra.provider);
    final controller = ref.read(igra.provider.notifier);
    final barva = AppTheme.barvaIgralca(stanje.trenutniIgralec);
    final n = stanje.nastavitve;

    return IgraZaslon(
      barva: barva,
      otroci: [
        const SizedBox(height: 16),
        if (n.steviloKrogov > 1)
          Text(
            'Krog ${stanje.krog + 1} / ${n.steviloKrogov}',
            style: const TextStyle(
              color: AppTheme.besediloTiho,
              fontWeight: FontWeight.w600,
            ),
          ),
        const Spacer(),
        Text(igra.emoji, style: const TextStyle(fontSize: 72)),
        const SizedBox(height: 16),
        Text(igra.naVrsti,
            style: const TextStyle(color: AppTheme.besediloTiho)),
        const SizedBox(height: 6),
        Text(
          stanje.trenutnoIme,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: barva,
              ),
        ),
        const SizedBox(height: 16),
        Text(
          '${igra.navodilo}\nImaš ${n.sekundeNaKrog} s.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppTheme.besediloTiho, height: 1.4),
        ),
        const Spacer(),
        GlavniGumb(
          besedilo: 'START',
          barva: barva,
          visina: 72,
          onPressed: () {
            HapticFeedback.mediumImpact();
            controller.zacniKrog();
          },
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}

class _IgraZaslon extends ConsumerStatefulWidget {
  const _IgraZaslon(this.igra);

  final UgibanjeIgra igra;

  @override
  ConsumerState<_IgraZaslon> createState() => _IgraZaslonState();
}

class _IgraZaslonState extends ConsumerState<_IgraZaslon>
    with Odstevanje<_IgraZaslon> {
  @override
  void initState() {
    super.initState();
    zacniOdstevanje(
      ref.read(widget.igra.provider).nastavitve.sekundeNaKrog,
      ref.read(widget.igra.provider.notifier).koncajKrog,
    );
  }

  @override
  Widget build(BuildContext context) {
    final igra = widget.igra;
    final stanje = ref.watch(igra.provider);
    final controller = ref.read(igra.provider.notifier);
    final kartica = stanje.kartica;

    return IgraZaslon(
      otroci: [
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '✅ ${stanje.uganjeneVKrogu}',
              style: const TextStyle(
                color: AppTheme.uspeh,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            CasPrikaz(preostalo),
            Text(
              '⏭ ${stanje.preskoceneVKrogu}',
              style: const TextStyle(
                color: AppTheme.besediloTiho,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ],
        ),
        const Spacer(),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween(begin: 0.95, end: 1.0).animate(anim),
              child: child,
            ),
          ),
          child: Container(
            key: ValueKey(stanje.uganjeneVKrogu + stanje.preskoceneVKrogu),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            decoration: BoxDecoration(
              color: AppTheme.povrsina,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: igra.barva, width: 2.5),
            ),
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    kartica?.beseda ?? '',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.besedilo,
                    ),
                  ),
                ),
                if (kartica != null && kartica.prepovedane.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Divider(color: AppTheme.povrsinaSvetla),
                  const SizedBox(height: 8),
                  const Text(
                    'NE SMEŠ REČI',
                    style: TextStyle(
                      color: AppTheme.nevarnost,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final p in kartica.prepovedane)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        p,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.besediloTiho,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
        const Spacer(),
        Row(
          children: [
            Expanded(
              child: DrugotniGumb(
                besedilo: 'PRESKOČI',
                visina: 68,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  controller.preskoci();
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: GlavniGumb(
                besedilo: 'UGANJENO ✅',
                barva: AppTheme.uspeh,
                visina: 68,
                onPressed: () {
                  HapticFeedback.lightImpact();
                  controller.uganili();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _KrogKonecZaslon extends ConsumerWidget {
  const _KrogKonecZaslon(this.igra);

  final UgibanjeIgra igra;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stanje = ref.watch(igra.provider);
    final controller = ref.read(igra.provider.notifier);
    final barva = AppTheme.barvaIgralca(stanje.trenutniIgralec);
    final n = stanje.nastavitve;

    return IgraZaslon(
      otroci: [
        const SizedBox(height: 24),
        const Text('⏰', style: TextStyle(fontSize: 64)),
        const SizedBox(height: 8),
        Text(
          'Čas je potekel!',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                color: AppTheme.opozorilo,
              ),
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.povrsina,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: barva, width: 2.5),
          ),
          child: Column(
            children: [
              Text(
                stanje.trenutnoIme,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: barva,
                ),
              ),
              Text(
                '+${stanje.uganjeneVKrogu}',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.uspeh,
                ),
              ),
              if (stanje.preskoceneVKrogu > 0)
                Text(
                  'preskočenih: ${stanje.preskoceneVKrogu}',
                  style: const TextStyle(
                    color: AppTheme.besediloTiho,
                    fontSize: 13,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Lestvica(
            imena: [for (var i = 0; i < n.steviloIgralcev; i++) n.imeZa(i)],
            tocke: stanje.tocke,
          ),
        ),
        const SizedBox(height: 12),
        GlavniGumb(
          besedilo: stanje.jeZadnji
              ? 'KONČNA LESTVICA 🏆'
              : 'NAPREJ: ${n.imeZa((stanje.trenutniIgralec + 1) % n.steviloIgralcev).toUpperCase()}',
          barva: igra.barva,
          onPressed: controller.naslednjiIgralec,
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _RezultatZaslon extends ConsumerWidget {
  const _RezultatZaslon(this.igra);

  final UgibanjeIgra igra;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stanje = ref.watch(igra.provider);
    final controller = ref.read(igra.provider.notifier);
    final kartice = ref.watch(igra.kartice).valueOrNull;
    final n = stanje.nastavitve;
    final zmagovalci = stanje.zmagovalci;

    return IgraZaslon(
      otroci: [
        const SizedBox(height: 20),
        const Text('🏆', style: TextStyle(fontSize: 64)),
        const SizedBox(height: 8),
        Text(
          switch (zmagovalci.length) {
            0 => 'Konec igre',
            1 => '${n.imeZa(zmagovalci.first)} zmaga!',
            _ => 'Izenačeno!',
          },
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                color: AppTheme.opozorilo,
              ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: Lestvica(
            imena: [for (var i = 0; i < n.steviloIgralcev; i++) n.imeZa(i)],
            tocke: stanje.tocke,
          ),
        ),
        const SizedBox(height: 12),
        GlavniGumb(
          besedilo: 'ŠE ENKRAT',
          barva: igra.barva,
          onPressed: kartice == null ? null : () => controller.ponovi(kartice),
        ),
        const SizedBox(height: 10),
        DrugotniGumb(besedilo: 'NASTAVITVE', onPressed: controller.ponastavi),
        const SizedBox(height: 20),
      ],
    );
  }
}
