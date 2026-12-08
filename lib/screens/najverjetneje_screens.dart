import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/vsebina.dart';
import '../models/najverjetneje_nastavitve.dart';
import '../state/aplikacija.dart';
import '../state/najverjetneje_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/imena_urejevalnik.dart';
import '../widgets/skupno.dart';

const Color _barvaIgre = Color(0xFF4DA3FF);

class NajverjetnejeKoren extends ConsumerWidget {
  const NajverjetnejeKoren({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final faza = ref.watch(najControllerProvider.select((s) => s.faza));
    return IgraKoren(
      faza: faza,
      vIgri: faza == NajFaza.igra,
      onKoncaj: ref.read(najControllerProvider.notifier).ponastavi,
      zaslon: switch (faza) {
        NajFaza.nastavitve => const _NastavitveZaslon(),
        NajFaza.igra => const _IgraZaslon(),
        NajFaza.konec => const _RezultatZaslon(),
      },
    );
  }
}

/// Trditve za trenutno izbiro vsebin (z odraslimi ali brez).
List<String>? _trditve(WidgetRef ref) {
  final odrasli = ref.watch(aplikacijaProvider.select((a) => a.odrasli));
  return ref.watch(trditveProvider).valueOrNull?.za(odrasli);
}

class _NastavitveZaslon extends ConsumerWidget {
  const _NastavitveZaslon();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(najControllerProvider.select((s) => s.nastavitve));
    final controller = ref.read(najControllerProvider.notifier);
    final odrasli = ref.watch(aplikacijaProvider.select((a) => a.odrasli));

    return NastavitveZaslon(
      naslov: '🤔 Kdo bi najverjetneje?',
      podatki: ref.watch(trditveProvider),
      vsebina: (paket) => [
        KakoSeIgra(
          emoji: '🤔',
          barva: _barvaIgre,
          besedilo: 'Telefon pokaže vprašanje, npr. »Kdo bi najverjetneje '
              'zamudil na lastno poroko?« Na tri vsi hkrati pokažete na '
              'nekoga. Kdor dobi največ prstov, dobi točko.'
              '${odrasli ? '\n\n🔞 Vsebine za odrasle so vklopljene '
                  '(${paket.odrasli.length} dodatnih vprašanj).' : ''}',
        ),
        const SizedBox(height: 20),
        Stevec(
          naslov: 'Število igralcev',
          vrednost: n.steviloIgralcev,
          najmanj: 3,
          najvec: 12,
          barva: _barvaIgre,
          onSpremeni: (v) =>
              controller.posodobiNastavitve(n.kopija(steviloIgralcev: v)),
        ),
        const Razdelek('Število krogov'),
        IzbiraVrstica<int>(
          moznosti: NajverjetnejeNastavitve.moznaStevilaKrogov,
          izbrana: n.steviloKrogov,
          oznaka: (k) => '$k',
          barva: _barvaIgre,
          onIzberi: (k) =>
              controller.posodobiNastavitve(n.kopija(steviloKrogov: k)),
        ),
        ImenaUrejevalnik(steviloIgralcev: n.steviloIgralcev),
      ],
      gumb: (paket) => GlavniGumb(
        besedilo: 'ZAČNI',
        barva: _barvaIgre,
        onPressed: () => controller.zacni(
          paket.za(odrasli),
          ref.read(aplikacijaProvider).imenaZa(n.steviloIgralcev),
        ),
      ),
    );
  }
}

class _IgraZaslon extends ConsumerWidget {
  const _IgraZaslon();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stanje = ref.watch(najControllerProvider);
    final controller = ref.read(najControllerProvider.notifier);
    final n = stanje.nastavitve;

    return IgraZaslon(
      otroci: [
        const SizedBox(height: 12),
        Text(
          'Krog ${stanje.krogIndex + 1} / ${stanje.trditve.length}',
          style: const TextStyle(
            color: AppTheme.besediloTiho,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Container(
            key: ValueKey(stanje.krogIndex),
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.lerp(AppTheme.povrsina, _barvaIgre, 0.30)!,
                  AppTheme.povrsina,
                ],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: _barvaIgre, width: 2),
            ),
            child: Column(
              children: [
                const Text(
                  'KDO BI NAJVERJETNEJE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.besediloTiho,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${stanje.trenutnaTrditev ?? ''}?',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.besedilo,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          '👉 Na tri vsi pokažite na nekoga. Tapnite, kdo je dobil največ prstov.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.besediloTiho, fontSize: 13),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.4,
            ),
            itemCount: n.steviloIgralcev,
            itemBuilder: (context, i) {
              final barva = AppTheme.barvaIgralca(i);
              return Material(
                color: AppTheme.povrsina,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: barva, width: 2),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    controller.glasujZa(i);
                  },
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        '${n.imeZa(i)}  ${stanje.tocke[i]}',
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: barva,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        TextButton(
          onPressed: controller.preskoci,
          child: const Text(
            'Preskoči vprašanje',
            style: TextStyle(color: AppTheme.besediloTiho),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _RezultatZaslon extends ConsumerWidget {
  const _RezultatZaslon();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stanje = ref.watch(najControllerProvider);
    final controller = ref.read(najControllerProvider.notifier);
    final trditve = _trditve(ref);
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
          barva: _barvaIgre,
          onPressed: trditve == null ? null : () => controller.ponovi(trditve),
        ),
        const SizedBox(height: 10),
        DrugotniGumb(besedilo: 'NASTAVITVE', onPressed: controller.ponastavi),
        const SizedBox(height: 20),
      ],
    );
  }
}
