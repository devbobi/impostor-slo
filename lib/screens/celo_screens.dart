import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../data/vsebina.dart';
import '../models/celo_nastavitve.dart';
import '../state/celo_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/ozadje.dart';
import '../widgets/skupno.dart';

const Color _barvaIgre = Color(0xFF9CCC65);

/// Nagib, pri katerem se sproži dejanje, in meja za vrnitev v nevtralni položaj.
const double _pragSprozitve = 6.5;
const double _pragNevtralno = 3.5;

class CeloKoren extends ConsumerStatefulWidget {
  const CeloKoren({super.key});

  @override
  ConsumerState<CeloKoren> createState() => _CeloKorenState();
}

class _CeloKorenState extends ConsumerState<CeloKoren> {
  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  void _nastaviOrientacijo(CeloFaza faza) {
    final lezece = faza == CeloFaza.odstevanje || faza == CeloFaza.igra;
    SystemChrome.setPreferredOrientations(
      lezece
          ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
          : [DeviceOrientation.portraitUp],
    );
  }

  @override
  Widget build(BuildContext context) {
    final faza = ref.watch(celoControllerProvider.select((s) => s.faza));
    ref.listen(
      celoControllerProvider.select((s) => s.faza),
      (_, next) => _nastaviOrientacijo(next),
    );

    return IgraKoren(
      faza: faza,
      vIgri: faza == CeloFaza.odstevanje || faza == CeloFaza.igra,
      onKoncaj: ref.read(celoControllerProvider.notifier).ponastavi,
      zaslon: switch (faza) {
        CeloFaza.nastavitve => const _NastavitveZaslon(),
        CeloFaza.odstevanje => const _OdstevanjeZaslon(),
        CeloFaza.igra => const _IgraZaslon(),
        CeloFaza.konec => const _RezultatZaslon(),
      },
    );
  }
}

class _NastavitveZaslon extends ConsumerWidget {
  const _NastavitveZaslon();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(celoControllerProvider.select((s) => s.nastavitve));
    final controller = ref.read(celoControllerProvider.notifier);
    void spremeni(CeloNastavitve nove) => controller.posodobiNastavitve(nove);

    return NastavitveZaslon(
      naslov: '🙈 Beseda na čelu',
      podatki: ref.watch(kategorijeProvider),
      vsebina: (kategorije) => [
        const KakoSeIgra(
          emoji: '🙈',
          barva: _barvaIgre,
          besedilo: 'Telefon si daš na čelo: besede ne vidiš, vidijo pa jo '
              'vsi drugi. Oni opisujejo, ti ugibaš.\n\n'
              '⬇️ Ko uganeš, nagni telefon DOL.\n'
              '⬆️ Če ne veš, ga nagni GOR in preskoči.',
        ),
        const Razdelek('Čas'),
        IzbiraVrstica<int>(
          moznosti: CeloNastavitve.moznCas,
          izbrana: n.sekunde,
          oznaka: (s) => '$s s',
          barva: _barvaIgre,
          onIzberi: (s) => spremeni(n.kopija(sekunde: s)),
        ),
        const SizedBox(height: 12),
        Stikalo(
          naslov: 'Nagib telefona',
          pojasnilo: n.uporabiNagib
              ? 'Nagni dol = pravilno, gor = preskoči'
              : 'Tapni desno = pravilno, levo = preskoči',
          vrednost: n.uporabiNagib,
          barva: _barvaIgre,
          onSpremeni: (v) => spremeni(n.kopija(uporabiNagib: v)),
        ),
        const Razdelek('Kategorija'),
        IzbiraKategorije(
          moznosti: [for (final k in kategorije) (k.id, '${k.emoji} ${k.ime}')],
          izbrana: n.kategorijaId,
          barva: _barvaIgre,
          onIzberi: (id) => spremeni(id == null
              ? n.kopija(pocistiKategorijo: true)
              : n.kopija(kategorijaId: id)),
        ),
      ],
      gumb: (kategorije) => GlavniGumb(
        besedilo: 'ZAČNI',
        barva: _barvaIgre,
        onPressed: () => controller.zacni(kategorije),
      ),
    );
  }
}

/// "Daj telefon na čelo" + odštevanje (že v ležečem načinu).
class _OdstevanjeZaslon extends ConsumerStatefulWidget {
  const _OdstevanjeZaslon();

  @override
  ConsumerState<_OdstevanjeZaslon> createState() => _OdstevanjeZaslonState();
}

class _OdstevanjeZaslonState extends ConsumerState<_OdstevanjeZaslon> {
  Timer? _timer;
  int _stevec = 5;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_stevec <= 1) {
        t.cancel();
        HapticFeedback.mediumImpact();
        ref.read(celoControllerProvider.notifier).zacniIgro();
      } else {
        HapticFeedback.selectionClick();
        setState(() => _stevec--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kat = ref.watch(celoControllerProvider).kategorija;

    return Scaffold(
      body: Ozadje(
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '📱 Daj telefon na čelo!',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: _barvaIgre,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kategorija: ${kat?.emoji ?? ''} ${kat?.ime ?? ''}',
                  style: const TextStyle(color: AppTheme.besediloTiho),
                ),
                const SizedBox(height: 8),
                Text(
                  '$_stevec',
                  style: const TextStyle(
                    fontSize: 90,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.besedilo,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IgraZaslon extends ConsumerStatefulWidget {
  const _IgraZaslon();

  @override
  ConsumerState<_IgraZaslon> createState() => _IgraZaslonState();
}

class _IgraZaslonState extends ConsumerState<_IgraZaslon> {
  Timer? _cas;
  Timer? _odzivTimer;
  StreamSubscription<AccelerometerEvent>? _senzor;

  late int _preostalo;

  /// Ali senzor lahko sproži novo dejanje (telefon se je vrnil v nevtralno).
  bool _pripravljen = true;

  /// Kratek povratni prikaz: `true` = pravilno, `false` = preskok.
  bool? _odziv;

  @override
  void initState() {
    super.initState();
    final n = ref.read(celoControllerProvider).nastavitve;
    _preostalo = n.sekunde;

    _cas = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_preostalo <= 1) {
        t.cancel();
        HapticFeedback.heavyImpact();
        ref.read(celoControllerProvider.notifier).koncaj();
      } else {
        setState(() => _preostalo--);
      }
    });

    if (n.uporabiNagib) {
      _senzor = accelerometerEventStream(
        samplingPeriod: SensorInterval.uiInterval,
      ).listen(_obdelajNagib);
    }
  }

  void _obdelajNagib(AccelerometerEvent e) {
    // Telefon je na čelu (pokončno, ležeč zaslon): z ~ 0.
    // Nagib naprej/dol -> z močno negativen; nagib nazaj/gor -> z pozitiven.
    final z = e.z;
    if (!_pripravljen) {
      if (z.abs() < _pragNevtralno) _pripravljen = true;
      return;
    }
    if (z < -_pragSprozitve) {
      _pripravljen = false;
      _dejanje(true);
    } else if (z > _pragSprozitve) {
      _pripravljen = false;
      _dejanje(false);
    }
  }

  void _dejanje(bool uganjena) {
    final controller = ref.read(celoControllerProvider.notifier);
    if (uganjena) {
      HapticFeedback.mediumImpact();
      controller.uganil();
    } else {
      HapticFeedback.selectionClick();
      controller.preskoci();
    }
    setState(() => _odziv = uganjena);
    _odzivTimer?.cancel();
    _odzivTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _odziv = null);
    });
  }

  @override
  void dispose() {
    _cas?.cancel();
    _odzivTimer?.cancel();
    _senzor?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stanje = ref.watch(celoControllerProvider);
    final naNagib = stanje.nastavitve.uporabiNagib;

    // Med povratnim prikazom se cel zaslon obarva.
    if (_odziv != null) {
      final pravilno = _odziv!;
      return Scaffold(
        backgroundColor: pravilno ? AppTheme.uspeh : AppTheme.povrsinaSvetla,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                pravilno ? '✅' : '⏭',
                style: const TextStyle(fontSize: 70),
              ),
              const SizedBox(height: 8),
              Text(
                pravilno ? 'PRAVILNO!' : 'PRESKOK',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: pravilno ? const Color(0xFF00281B) : AppTheme.besedilo,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: GestureDetector(
        // Rezerva, če nagib ne deluje: desna polovica = pravilno, leva = preskok.
        onTapUp: (d) {
          final sredina = MediaQuery.of(context).size.width / 2;
          _dejanje(d.globalPosition.dx > sredina);
        },
        child: Ozadje(
          child: SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: 8,
                  left: 20,
                  child: Text(
                    '✅ ${stanje.uganjene}',
                    style: const TextStyle(
                      color: AppTheme.uspeh,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 20,
                  child: Text(
                    '$_preostalo s',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 24,
                      color: _preostalo <= 10
                          ? AppTheme.nevarnost
                          : AppTheme.besedilo,
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: FittedBox(
                      child: Text(
                        stanje.trenutnaBeseda ?? '',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 76,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.besedilo,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  left: 0,
                  right: 0,
                  child: Text(
                    naNagib
                        ? '⬇️ dol = pravilno     ⬆️ gor = preskoči'
                        : '👈 tapni levo = preskoči     tapni desno = pravilno 👉',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppTheme.besediloTiho,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RezultatZaslon extends ConsumerWidget {
  const _RezultatZaslon();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stanje = ref.watch(celoControllerProvider);
    final controller = ref.read(celoControllerProvider.notifier);
    final kategorije = ref.watch(kategorijeProvider).valueOrNull ?? const [];

    return Scaffold(
      body: Ozadje(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 20),
                const Text('🙈', style: TextStyle(fontSize: 56)),
                const SizedBox(height: 8),
                Text(
                  '${stanje.uganjene} ${stanje.uganjene == 1 ? 'uganjena' : 'uganjenih'}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: AppTheme.uspeh,
                      ),
                ),
                if (stanje.preskocene > 0)
                  Text(
                    '${stanje.preskocene} preskočenih',
                    style: const TextStyle(color: AppTheme.besediloTiho),
                  ),
                const SizedBox(height: 16),
                Expanded(
                  child: stanje.rezultati.isEmpty
                      ? const Center(
                          child: Text(
                            'Nobene besede.',
                            style: TextStyle(color: AppTheme.besediloTiho),
                          ),
                        )
                      : ListView.separated(
                          itemCount: stanje.rezultati.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, i) {
                            final r = stanje.rezultati[i];
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.povrsina,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: r.uganjena
                                      ? AppTheme.uspeh
                                      : AppTheme.povrsinaSvetla,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Text(r.uganjena ? '✅' : '⏭'),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      r.beseda,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: r.uganjena
                                            ? AppTheme.besedilo
                                            : AppTheme.besediloTiho,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 12),
                GlavniGumb(
                  besedilo: 'ŠE ENKRAT',
                  barva: _barvaIgre,
                  onPressed: kategorije.isEmpty
                      ? null
                      : () => controller.ponovi(kategorije),
                ),
                const SizedBox(height: 10),
                DrugotniGumb(
                  besedilo: 'NASTAVITVE',
                  onPressed: controller.ponastavi,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
