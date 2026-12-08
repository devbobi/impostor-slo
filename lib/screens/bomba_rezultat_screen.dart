import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/vsebina.dart';
import '../state/bomba_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/skupno.dart';
import 'bomba_nastavitve_screen.dart';

class BombaRezultatScreen extends ConsumerWidget {
  const BombaRezultatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stanje = ref.watch(bombaControllerProvider);
    final controller = ref.read(bombaControllerProvider.notifier);
    final teme = ref.watch(temeProvider).valueOrNull ?? const [];
    final barva = AppTheme.barvaIgralca(stanje.porazenecIndex ?? 0);
    final n = stanje.nastavitve;
    final vecRund = stanje.porazi.fold(0, (a, b) => a + b) > 1;

    return IgraZaslon(
      otroci: [
        const SizedBox(height: 24),
        const Text('💥', style: TextStyle(fontSize: 90)),
        Text(
          'BUM!',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w900,
                color: AppTheme.nevarnost,
                letterSpacing: 3,
              ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.lerp(AppTheme.povrsina, barva, 0.35)!,
                AppTheme.povrsina,
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: barva, width: 2.5),
          ),
          child: Column(
            children: [
              const Text(
                'Bomba je počila pri',
                style: TextStyle(color: AppTheme.besediloTiho),
              ),
              const SizedBox(height: 6),
              Text(
                stanje.porazenecIme ?? '-',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: barva,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tema: ${stanje.tema?.emoji ?? ''} ${stanje.tema?.ime ?? '-'}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.besediloTiho,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (vecRund) ...[
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Kolikokrat je počilo',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Lestvica(
              imena: [
                for (var i = 0; i < n.steviloIgralcev; i++) n.imeZa(i),
              ],
              tocke: stanje.porazi,
              znakVodilnega: '💥',
            ),
          ),
        ] else
          const Spacer(),
        const SizedBox(height: 12),
        GlavniGumb(
          besedilo: 'ŠE ENKRAT 💣',
          barva: barvaBombe,
          onPressed: teme.isEmpty ? null : () => controller.ponovi(teme),
        ),
        const SizedBox(height: 10),
        DrugotniGumb(besedilo: 'NASTAVITVE', onPressed: controller.ponastavi),
        const SizedBox(height: 24),
      ],
    );
  }
}
