import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/igra_controller.dart';
import '../widgets/skupno.dart';
import 'glasovanje_screen.dart';
import 'namigovanje_screen.dart';
import 'nastavitve_screen.dart';
import 'razkritje_screen.dart';
import 'rezultat_screen.dart';

/// Korenski zaslon Vsiljivca — preklaplja med fazami igre.
class VsiljivecKoren extends ConsumerWidget {
  const VsiljivecKoren({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final faza = ref.watch(igraControllerProvider.select((s) => s.faza));
    return IgraKoren(
      faza: faza,
      vIgri: faza != FazaIgre.nastavitve,
      onKoncaj: ref.read(igraControllerProvider.notifier).ponastavi,
      zaslon: switch (faza) {
        FazaIgre.nastavitve => const NastavitveScreen(),
        FazaIgre.razkritje => const RazkritjeScreen(),
        FazaIgre.namigovanje => const NamigovanjeScreen(),
        FazaIgre.glasovanje => const GlasovanjeScreen(),
        FazaIgre.rezultat => const RezultatScreen(),
      },
    );
  }
}
