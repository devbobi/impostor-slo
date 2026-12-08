import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/igralec.dart';
import '../state/igra_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/skupno.dart';

class GlasovanjeScreen extends ConsumerStatefulWidget {
  const GlasovanjeScreen({super.key});

  @override
  ConsumerState<GlasovanjeScreen> createState() => _GlasovanjeScreenState();
}

class _GlasovanjeScreenState extends ConsumerState<GlasovanjeScreen> {
  Igralec? _izbran;

  @override
  Widget build(BuildContext context) {
    final stanje = ref.watch(igraControllerProvider);
    final controller = ref.read(igraControllerProvider.notifier);
    final izbran = _izbran;

    return IgraZaslon(
      otroci: [
        const SizedBox(height: 20),
        Text(
          'KDO JE VSILJIVEC?',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          stanje.nastavitve.steviloImpostorjev > 1
              ? 'Vsiljivcev je ${stanje.nastavitve.steviloImpostorjev}. '
                  'Izberite enega, ki ga izločite.'
              : 'Izberite igralca, ki ga izločite.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppTheme.besediloTiho),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.2,
            ),
            itemCount: stanje.igralci.length,
            itemBuilder: (context, i) {
              final igralec = stanje.igralci[i];
              final barva = AppTheme.barvaIgralca(i);
              final jeIzbran = izbran?.stevilka == igralec.stevilka;
              return Semantics(
                button: true,
                selected: jeIzbran,
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _izbran = igralec);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: jeIzbran ? barva : AppTheme.povrsina,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: barva, width: 2),
                    ),
                    child: Text(
                      igralec.prikazniIme,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                        color: jeIzbran ? AppTheme.naBarvi(barva) : barva,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        GlavniGumb(
          besedilo: izbran == null
              ? 'IZBERITE IGRALCA'
              : 'IZLOČI: ${izbran.prikazniIme.toUpperCase()}',
          barva: AppTheme.nevarnost,
          onPressed: izbran == null
              ? null
              : () {
                  HapticFeedback.heavyImpact();
                  controller.izlociIgralca(izbran);
                },
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
