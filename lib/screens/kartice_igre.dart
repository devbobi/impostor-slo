import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/vsebina.dart';
import '../state/aplikacija.dart';
import '../state/kartice_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/imena_urejevalnik.dart';
import '../widgets/skupno.dart';

const Color barvaNikoli = Color(0xFFF06292);
const Color barvaRajeBi = Color(0xFFB388FF);
const Color barvaResnice = Color(0xFF4DA3FF);
const Color barvaIzziva = AppTheme.akcent2;

bool _odrasli(WidgetRef ref) =>
    ref.watch(aplikacijaProvider.select((a) => a.odrasli));

String _opombaOdrasli(Paket<Object?> paket, bool odrasli) => odrasli
    ? '\n\n🔞 Vsebine za odrasle so vklopljene '
        '(${paket.odrasli.length} dodatnih kart).'
    : '';

/// Velika karta na sredini zaslona, ki se ob menjavi rahlo prelije.
class _Karta extends StatelessWidget {
  const _Karta({
    required this.kljuc,
    required this.barva,
    required this.nadnaslov,
    required this.besedilo,
  });

  final Object kljuc;
  final Color barva;
  final String nadnaslov;
  final String besedilo;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween(begin: 0.94, end: 1.0).animate(anim),
          child: child,
        ),
      ),
      child: Container(
        key: ValueKey(kljuc),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 32),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(AppTheme.povrsina, barva, 0.30)!,
              AppTheme.povrsina
            ],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: barva, width: 2.5),
        ),
        child: Column(
          children: [
            Text(
              nadnaslov,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: barva,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              besedilo,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                height: 1.3,
                color: AppTheme.besedilo,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Nikoli

class NikoliKoren extends ConsumerWidget {
  const NikoliKoren({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stanje = ref.watch(nikoliControllerProvider);
    final controller = ref.read(nikoliControllerProvider.notifier);
    final odrasli = _odrasli(ref);
    final paket = ref.watch(nikoliProvider);
    final kartica = stanje.kartica;

    return IgraKoren(
      faza: kartica == null,
      vIgri: kartica != null,
      onKoncaj: controller.koncaj,
      zaslon: kartica == null
          ? NastavitveZaslon(
              naslov: '🙊 Nikoli še nisem',
              podatki: paket,
              vsebina: (p) => [
                KakoSeIgra(
                  emoji: '🙊',
                  barva: barvaNikoli,
                  besedilo: 'Vsak dvigne deset prstov. Telefon pokaže '
                      '»Nikoli še nisem …«. Kdor je to že naredil, spusti en '
                      'prst${odrasli ? ' ali spije požirek' : ''} in, če '
                      'si upa, pove zgodbo. Kdor prvi ostane brez prstov, '
                      'izgubi.${_opombaOdrasli(p, odrasli)}',
                ),
              ],
              gumb: (p) => GlavniGumb(
                besedilo: 'ZAČNI',
                barva: barvaNikoli,
                onPressed: () => controller.naslednja(p.za(odrasli)),
              ),
            )
          : _PreprostaIgra(
              barva: barvaNikoli,
              stevilo: stanje.stevilo,
              karta: _Karta(
                kljuc: stanje.stevilo,
                barva: barvaNikoli,
                nadnaslov: 'NIKOLI ŠE NISEM …',
                besedilo: kartica,
              ),
              namig: odrasli
                  ? '✋ Kdor je to že naredil, spusti prst ali spije požirek.'
                  : '✋ Kdor je to že naredil, spusti prst.',
              onNaslednja: () =>
                  controller.naslednja(paket.requireValue.za(odrasli)),
            ),
    );
  }
}

// ---------------------------------------------------------------- Raje bi

class RajeBiKoren extends ConsumerWidget {
  const RajeBiKoren({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stanje = ref.watch(rajeBiControllerProvider);
    final controller = ref.read(rajeBiControllerProvider.notifier);
    final odrasli = _odrasli(ref);
    final paket = ref.watch(rajeBiProvider);
    final kartica = stanje.kartica;

    return IgraKoren(
      faza: kartica == null,
      vIgri: kartica != null,
      onKoncaj: controller.koncaj,
      zaslon: kartica == null
          ? NastavitveZaslon(
              naslov: '⚖️ Raje bi',
              podatki: paket,
              vsebina: (p) => [
                KakoSeIgra(
                  emoji: '⚖️',
                  barva: barvaRajeBi,
                  besedilo: 'Telefon ponudi dve možnosti. Na tri vsi hkrati '
                      'pokažete: levo roko za prvo, desno za drugo. Nato '
                      'manjšina razloži, zakaj se je tako odločila. Izbrati '
                      'moraš, »nobeno« ne velja!${_opombaOdrasli(p, odrasli)}',
                ),
              ],
              gumb: (p) => GlavniGumb(
                besedilo: 'ZAČNI',
                barva: barvaRajeBi,
                onPressed: () => controller.naslednja(p.za(odrasli)),
              ),
            )
          : _PreprostaIgra(
              barva: barvaRajeBi,
              stevilo: stanje.stevilo,
              karta: _RajeBiKarta(kljuc: stanje.stevilo, par: kartica),
              namig: '👈 leva roka = zgoraj     desna roka = spodaj 👉',
              onNaslednja: () =>
                  controller.naslednja(paket.requireValue.za(odrasli)),
            ),
    );
  }
}

class _RajeBiKarta extends StatelessWidget {
  const _RajeBiKarta({required this.kljuc, required this.par});

  final Object kljuc;
  final (String, String) par;

  @override
  Widget build(BuildContext context) {
    Widget moznost(String besedilo, Color barva, String roka) => Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          decoration: BoxDecoration(
            color: Color.lerp(AppTheme.povrsina, barva, 0.22),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: barva, width: 2.5),
          ),
          child: Column(
            children: [
              Text(roka, style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 6),
              Text(
                besedilo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  height: 1.3,
                ),
              ),
            ],
          ),
        );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: Column(
        key: ValueKey(kljuc),
        children: [
          const Text(
            'RAJE BI …',
            style: TextStyle(
              color: barvaRajeBi,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          moznost(par.$1, barvaRajeBi, '👈'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'ALI',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: AppTheme.besediloTiho,
                letterSpacing: 2,
              ),
            ),
          ),
          moznost(par.$2, AppTheme.opozorilo, '👉'),
        ],
      ),
    );
  }
}

/// Skupni zaslon za igre, kjer se samo vlečejo karte.
class _PreprostaIgra extends StatelessWidget {
  const _PreprostaIgra({
    required this.barva,
    required this.stevilo,
    required this.karta,
    required this.namig,
    required this.onNaslednja,
  });

  final Color barva;
  final int stevilo;
  final Widget karta;
  final String namig;
  final VoidCallback onNaslednja;

  @override
  Widget build(BuildContext context) {
    return IgraZaslon(
      otroci: [
        const SizedBox(height: 12),
        Text(
          'Karta $stevilo',
          style: const TextStyle(
            color: AppTheme.besediloTiho,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        karta,
        const SizedBox(height: 18),
        Text(
          namig,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppTheme.besediloTiho, height: 1.4),
        ),
        const Spacer(),
        GlavniGumb(
          besedilo: 'NASLEDNJA',
          barva: barva,
          visina: 68,
          onPressed: () {
            HapticFeedback.lightImpact();
            onNaslednja();
          },
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}

// ------------------------------------------------------- Resnica ali izziv

class ResnicaIzzivKoren extends ConsumerWidget {
  const ResnicaIzzivKoren({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final faza =
        ref.watch(resnicaIzzivControllerProvider.select((s) => s.faza));
    return IgraKoren(
      faza: faza,
      vIgri: faza != RiFaza.nastavitve,
      onKoncaj: ref.read(resnicaIzzivControllerProvider.notifier).ponastavi,
      zaslon: switch (faza) {
        RiFaza.nastavitve => const _RiNastavitve(),
        RiFaza.izbira => const _RiIzbira(),
        RiFaza.naloga => const _RiNaloga(),
      },
    );
  }
}

/// Obe zbirki naloženi naenkrat, da je izbira takoj odzivna.
final _riVsebinaProvider =
    FutureProvider<(Paket<String>, Paket<String>)>((ref) async {
  return (
    await ref.watch(resniceProvider.future),
    await ref.watch(izziviProvider.future),
  );
});

class _RiNastavitve extends ConsumerWidget {
  const _RiNastavitve();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stevilo = ref.watch(
      resnicaIzzivControllerProvider.select((s) => s.steviloIgralcev),
    );
    final controller = ref.read(resnicaIzzivControllerProvider.notifier);
    final odrasli = _odrasli(ref);

    return NastavitveZaslon(
      naslov: '🎯 Resnica ali izziv',
      podatki: ref.watch(_riVsebinaProvider),
      vsebina: (vsebina) => [
        KakoSeIgra(
          emoji: '🎯',
          barva: barvaIzziva,
          besedilo: 'Igralec na vrsti izbere resnico ali izziv. Resnico '
              'mora odgovoriti iskreno, izziv pa narediti takoj. Kdor '
              'noče, ${odrasli ? 'spije dva požirka' : 'dobi kazen, ki jo '
                  'izbere skupina'}. Nato telefon gre naprej.'
              '${odrasli ? '\n\n🔞 Vsebine za odrasle so vklopljene.' : ''}',
        ),
        const SizedBox(height: 20),
        Stevec(
          naslov: 'Število igralcev',
          vrednost: stevilo,
          najmanj: 2,
          najvec: 12,
          barva: barvaIzziva,
          onSpremeni: controller.nastaviSteviloIgralcev,
        ),
        ImenaUrejevalnik(steviloIgralcev: stevilo),
      ],
      gumb: (_) => GlavniGumb(
        besedilo: 'ZAČNI',
        barva: barvaIzziva,
        onPressed: () =>
            controller.zacni(ref.read(aplikacijaProvider).imenaZa(stevilo)),
      ),
    );
  }
}

class _RiIzbira extends ConsumerWidget {
  const _RiIzbira();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stanje = ref.watch(resnicaIzzivControllerProvider);
    final controller = ref.read(resnicaIzzivControllerProvider.notifier);
    final vsebina = ref.watch(_riVsebinaProvider).requireValue;
    final odrasli = _odrasli(ref);
    final barva = AppTheme.barvaIgralca(stanje.trenutni);

    return IgraZaslon(
      barva: barva,
      otroci: [
        const Spacer(),
        const Text('Na vrsti je',
            style: TextStyle(color: AppTheme.besediloTiho)),
        const SizedBox(height: 6),
        Text(
          imeIgralca(stanje.imena, stanje.trenutni),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w900,
                color: barva,
              ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Resnica ali izziv?',
          style: TextStyle(color: AppTheme.besediloTiho, fontSize: 17),
        ),
        const Spacer(),
        GlavniGumb(
          besedilo: '💬 RESNICA',
          barva: barvaResnice,
          visina: 84,
          onPressed: () {
            HapticFeedback.mediumImpact();
            controller.izberi(RiVrsta.resnica, vsebina.$1.za(odrasli));
          },
        ),
        const SizedBox(height: 14),
        GlavniGumb(
          besedilo: '🔥 IZZIV',
          barva: barvaIzziva,
          visina: 84,
          onPressed: () {
            HapticFeedback.mediumImpact();
            controller.izberi(RiVrsta.izziv, vsebina.$2.za(odrasli));
          },
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

class _RiNaloga extends ConsumerWidget {
  const _RiNaloga();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stanje = ref.watch(resnicaIzzivControllerProvider);
    final controller = ref.read(resnicaIzzivControllerProvider.notifier);
    final vsebina = ref.watch(_riVsebinaProvider).requireValue;
    final odrasli = _odrasli(ref);
    final resnica = stanje.vrsta == RiVrsta.resnica;
    final barva = resnica ? barvaResnice : barvaIzziva;
    final ime = imeIgralca(stanje.imena, stanje.trenutni);

    return IgraZaslon(
      barva: barva,
      otroci: [
        const SizedBox(height: 20),
        Text(
          ime,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: AppTheme.barvaIgralca(stanje.trenutni),
          ),
        ),
        const Spacer(),
        _Karta(
          kljuc: stanje.naloga,
          barva: barva,
          nadnaslov: resnica ? '💬 RESNICA' : '🔥 IZZIV',
          besedilo: stanje.naloga,
        ),
        const SizedBox(height: 14),
        TextButton.icon(
          onPressed: () => controller.izberi(
            stanje.vrsta,
            (resnica ? vsebina.$1 : vsebina.$2).za(odrasli),
          ),
          icon: const Icon(Icons.refresh, color: AppTheme.besediloTiho),
          label: const Text(
            'Druga karta',
            style: TextStyle(color: AppTheme.besediloTiho),
          ),
        ),
        const Spacer(),
        GlavniGumb(
          besedilo: 'OPRAVLJENO, NAPREJ',
          barva: barva,
          visina: 68,
          onPressed: () {
            HapticFeedback.lightImpact();
            controller.naslednji();
          },
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}
