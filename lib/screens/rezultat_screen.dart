import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/vsebina.dart';
import '../state/igra_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/ozadje.dart';
import '../widgets/skupno.dart';

class RezultatScreen extends ConsumerWidget {
  const RezultatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stanje = ref.watch(igraControllerProvider);
    final controller = ref.read(igraControllerProvider.notifier);
    final kategorije = ref.watch(kategorijeProvider).valueOrNull ?? const [];
    final izlocen = stanje.izlocenIgralec;
    final impostorji = stanje.igralci.where((i) => i.jeImpostor).toList();
    final vec = impostorji.length > 1;

    final (String naslov, String emoji, Color barva) = switch (stanje) {
      IgraStanje(cakaUgibanje: true) => ('UJELI STE GA!', '🎯', AppTheme.uspeh),
      IgraStanje(izid: Izid.impostorUganil) => (
          'VSILJIVEC JE UGANIL!',
          '😈',
          AppTheme.nevarnost
        ),
      IgraStanje(izid: Izid.impostorPrezivel) => (
          vec ? 'VSILJIVCI ZMAGAJO!' : 'VSILJIVEC ZMAGA!',
          '🕵️',
          AppTheme.nevarnost
        ),
      _ => ('NAVADNI ZMAGAJO!', '🎉', AppTheme.uspeh),
    };

    return Scaffold(
      body: Ozadje(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 12),
                  children: [
                    Text(
                      emoji,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 72),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      naslov,
                      textAlign: TextAlign.center,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: barva,
                                letterSpacing: 1,
                              ),
                    ),
                    const SizedBox(height: 20),
                    if (stanje.cakaUgibanje)
                      _Ugibanje(
                        ime: izlocen?.prikazniIme ?? '',
                        onOdgovor: (uganil) {
                          HapticFeedback.mediumImpact();
                          controller.vsiljivecUgiba(uganil: uganil);
                        },
                      )
                    else
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              if (izlocen != null)
                                _Vrstica(
                                  oznaka: 'Izločen',
                                  vrednost: '${izlocen.prikazniIme} '
                                      '(${izlocen.jeImpostor ? 'vsiljivec' : 'nedolžen'})',
                                  barva: izlocen.jeImpostor
                                      ? AppTheme.uspeh
                                      : AppTheme.nevarnost,
                                ),
                              const Divider(height: 24),
                              _Vrstica(
                                oznaka: vec ? 'Vsiljivci' : 'Vsiljivec',
                                vrednost: impostorji
                                    .map((i) => i.prikazniIme)
                                    .join(', '),
                                barva: AppTheme.nevarnost,
                              ),
                              const SizedBox(height: 12),
                              _Vrstica(
                                oznaka: 'Skrivna beseda',
                                vrednost: stanje.skrivnaBeseda ?? '-',
                                barva: AppTheme.akcent2,
                              ),
                              if (stanje.besedaVsiljivca != null) ...[
                                const SizedBox(height: 12),
                                _Vrstica(
                                  oznaka: 'Beseda vsiljivca',
                                  vrednost: stanje.besedaVsiljivca!,
                                  barva: AppTheme.opozorilo,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    if (!stanje.cakaUgibanje &&
                        stanje.tocke.any((t) => t > 0)) ...[
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Točke',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: controller.ponastaviTocke,
                            child: const Text(
                              'Ponastavi',
                              style: TextStyle(color: AppTheme.besediloTiho),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Lestvica(
                        imena: [for (final i in stanje.igralci) i.prikazniIme],
                        tocke: stanje.tocke,
                        drsna: false,
                      ),
                    ],
                  ],
                ),
              ),
              if (!stanje.cakaUgibanje)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Column(
                    children: [
                      GlavniGumb(
                        besedilo: 'NOV KROG',
                        barva: AppTheme.akcent,
                        onPressed: kategorije.isEmpty
                            ? null
                            : () => controller.ponoviIgro(kategorije),
                      ),
                      const SizedBox(height: 10),
                      DrugotniGumb(
                        besedilo: 'NASTAVITVE',
                        onPressed: controller.ponastavi,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ujeti vsiljivec ima še eno priložnost: če ugane besedo, zmaga on.
class _Ugibanje extends StatelessWidget {
  const _Ugibanje({required this.ime, required this.onOdgovor});

  final String ime;
  final ValueChanged<bool> onOdgovor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              '$ime je vsiljivec!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Zadnja priložnost: naj na glas ugane skrivno besedo. '
              'Če jo ugane, zmaga vsiljivec. Ostali preverite, ali je uganil.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.besediloTiho, height: 1.4),
            ),
            const SizedBox(height: 20),
            GlavniGumb(
              besedilo: 'NI UGANIL 🎉',
              barva: AppTheme.uspeh,
              onPressed: () => onOdgovor(false),
            ),
            const SizedBox(height: 10),
            DrugotniGumb(
              besedilo: 'UGANIL JE 😈',
              onPressed: () => onOdgovor(true),
            ),
          ],
        ),
      ),
    );
  }
}

class _Vrstica extends StatelessWidget {
  const _Vrstica({
    required this.oznaka,
    required this.vrednost,
    required this.barva,
  });

  final String oznaka;
  final String vrednost;
  final Color barva;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          oznaka,
          style: const TextStyle(color: AppTheme.besediloTiho, fontSize: 15),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            vrednost,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: barva,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }
}
