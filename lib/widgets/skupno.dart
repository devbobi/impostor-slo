import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../theme/app_theme.dart';
import 'ozadje.dart';

/// Ovoj vsake igre: med igro ohranja zaslon prižgan, gumb nazaj pa
/// sredi igre najprej vpraša, ali res končamo (in vrne na nastavitve).
class IgraKoren extends StatefulWidget {
  const IgraKoren({
    super.key,
    required this.faza,
    required this.vIgri,
    required this.onKoncaj,
    required this.zaslon,
  });

  final Object faza;
  final bool vIgri;
  final VoidCallback onKoncaj;
  final Widget zaslon;

  @override
  State<IgraKoren> createState() => _IgraKorenState();
}

class _IgraKorenState extends State<IgraKoren> {
  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }

  Future<void> _vprasaj() async {
    final koncaj = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.povrsina,
        title: const Text('Končam igro?'),
        content: const Text('Trenutna igra se konča, nastavitve ostanejo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Igraj naprej'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Končaj',
              style: TextStyle(color: AppTheme.nevarnost),
            ),
          ),
        ],
      ),
    );
    if (koncaj == true) widget.onKoncaj();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.vIgri,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _vprasaj();
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: KeyedSubtree(key: ValueKey(widget.faza), child: widget.zaslon),
      ),
    );
  }
}

/// Zaslon med igro: ozadje (po želji obarvano), varni rob in odmik.
class IgraZaslon extends StatelessWidget {
  const IgraZaslon({super.key, required this.otroci, this.barva});

  final List<Widget> otroci;
  final Color? barva;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Ozadje(
        barva: barva,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(children: otroci),
          ),
        ),
      ),
    );
  }
}

/// Zaslon z nastavitvami igre: naslov, vsebina za drsenje in glavni gumb
/// spodaj. Med nalaganjem vsebine pokaže kolešček, ob napaki sporočilo.
class NastavitveZaslon<T> extends StatelessWidget {
  const NastavitveZaslon({
    super.key,
    required this.naslov,
    required this.podatki,
    required this.vsebina,
    required this.gumb,
  });

  final String naslov;
  final AsyncValue<T> podatki;
  final List<Widget> Function(T podatki) vsebina;
  final Widget Function(T podatki) gumb;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(naslov)),
      body: Ozadje(
        child: SafeArea(
          child: podatki.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Vsebine ni bilo mogoče naložiti.\n$e',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.nevarnost),
                ),
              ),
            ),
            data: (d) => Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: vsebina(d),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: gumb(d),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartica s kratkimi pravili na vrhu nastavitev.
class KakoSeIgra extends StatelessWidget {
  const KakoSeIgra({
    super.key,
    required this.emoji,
    required this.barva,
    required this.besedilo,
  });

  final String emoji;
  final Color barva;
  final String besedilo;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$emoji Kako se igra',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: barva,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              besedilo,
              style: const TextStyle(color: AppTheme.besediloTiho, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

/// Naslov razdelka v nastavitvah, z neobveznim pojasnilom.
class Razdelek extends StatelessWidget {
  const Razdelek(this.naslov, {super.key, this.pojasnilo});

  final String naslov;
  final String? pojasnilo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            naslov,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.besedilo,
            ),
          ),
          if (pojasnilo != null) ...[
            const SizedBox(height: 4),
            Text(
              pojasnilo!,
              style: const TextStyle(
                color: AppTheme.besediloTiho,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Števec z gumboma − in +.
class Stevec extends StatelessWidget {
  const Stevec({
    super.key,
    required this.naslov,
    required this.vrednost,
    required this.najmanj,
    required this.najvec,
    required this.barva,
    required this.onSpremeni,
  });

  final String naslov;
  final int vrednost;
  final int najmanj;
  final int najvec;
  final Color barva;
  final ValueChanged<int> onSpremeni;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                naslov,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            _KrozniGumb(
              ikona: Icons.remove,
              opis: 'Manj',
              barva: barva,
              onTap: vrednost > najmanj ? () => onSpremeni(vrednost - 1) : null,
            ),
            SizedBox(
              width: 48,
              child: Text(
                '$vrednost',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: barva,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            _KrozniGumb(
              ikona: Icons.add,
              opis: 'Več',
              barva: barva,
              onTap: vrednost < najvec ? () => onSpremeni(vrednost + 1) : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _KrozniGumb extends StatelessWidget {
  const _KrozniGumb({
    required this.ikona,
    required this.opis,
    required this.barva,
    required this.onTap,
  });

  final IconData ikona;
  final String opis;
  final Color barva;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final omogocen = onTap != null;
    return Semantics(
      button: true,
      label: opis,
      child: Material(
        color: omogocen ? barva : AppTheme.povrsinaSvetla,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap!();
                },
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(
              ikona,
              color: omogocen ? AppTheme.naBarvi(barva) : AppTheme.besediloTiho,
            ),
          ),
        ),
      ),
    );
  }
}

/// Ena izmed več enakovrednih možnosti v vrstici (npr. čas: 30/60/90 s).
class IzbiraVrstica<T> extends StatelessWidget {
  const IzbiraVrstica({
    super.key,
    required this.moznosti,
    required this.izbrana,
    required this.oznaka,
    required this.barva,
    required this.onIzberi,
    this.podoznaka,
  });

  final List<T> moznosti;
  final T izbrana;
  final String Function(T) oznaka;
  final String Function(T)? podoznaka;
  final Color barva;
  final ValueChanged<T> onIzberi;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final m in moznosti) ...[
          Expanded(
            child: _Cip(
              izbran: m == izbrana,
              barva: barva,
              onTap: () => onIzberi(m),
              poravnava: true,
              oznaka: oznaka(m),
              podoznaka: podoznaka?.call(m),
            ),
          ),
          if (m != moznosti.last) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

/// Izbira kategorije oz. teme; `null` pomeni »Naključno«.
class IzbiraKategorije extends StatelessWidget {
  const IzbiraKategorije({
    super.key,
    required this.moznosti,
    required this.izbrana,
    required this.barva,
    required this.onIzberi,
  });

  /// Pari (id, prikaz).
  final List<(String, String)> moznosti;
  final String? izbrana;
  final Color barva;
  final ValueChanged<String?> onIzberi;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _Cip(
          oznaka: '🎲 Naključno',
          izbran: izbrana == null,
          barva: barva,
          onTap: () => onIzberi(null),
        ),
        for (final (id, prikaz) in moznosti)
          _Cip(
            oznaka: prikaz,
            izbran: izbrana == id,
            barva: barva,
            onTap: () => onIzberi(id),
          ),
      ],
    );
  }
}

class _Cip extends StatelessWidget {
  const _Cip({
    required this.oznaka,
    required this.izbran,
    required this.barva,
    required this.onTap,
    this.podoznaka,
    this.poravnava = false,
  });

  final String oznaka;
  final String? podoznaka;
  final bool izbran;
  final Color barva;
  final VoidCallback onTap;
  final bool poravnava;

  @override
  Widget build(BuildContext context) {
    final besedilo = izbran ? AppTheme.naBarvi(barva) : AppTheme.besedilo;
    return Semantics(
      button: true,
      selected: izbran,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: podoznaka == null ? 12 : 10,
            ),
            decoration: BoxDecoration(
              color: izbran ? barva : AppTheme.povrsina,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: izbran ? barva : AppTheme.povrsinaSvetla,
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  oznaka,
                  textAlign: poravnava ? TextAlign.center : TextAlign.start,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: besedilo,
                  ),
                ),
                if (podoznaka != null)
                  Text(
                    podoznaka!,
                    style: TextStyle(
                      fontSize: 12,
                      color: izbran ? besedilo : AppTheme.besediloTiho,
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

/// Stikalo v kartici z naslovom in pojasnilom.
class Stikalo extends StatelessWidget {
  const Stikalo({
    super.key,
    required this.naslov,
    required this.pojasnilo,
    required this.vrednost,
    required this.barva,
    required this.onSpremeni,
  });

  final String naslov;
  final String pojasnilo;
  final bool vrednost;
  final Color barva;
  final ValueChanged<bool> onSpremeni;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SwitchListTile(
        value: vrednost,
        activeThumbColor: barva,
        title: Text(naslov),
        subtitle: Text(
          pojasnilo,
          style: const TextStyle(color: AppTheme.besediloTiho),
        ),
        onChanged: onSpremeni,
      ),
    );
  }
}

/// Glavni (poln) gumb v barvi igre.
class GlavniGumb extends StatelessWidget {
  const GlavniGumb({
    super.key,
    required this.besedilo,
    required this.barva,
    required this.onPressed,
    this.visina = 60,
  });

  final String besedilo;
  final Color barva;
  final VoidCallback? onPressed;
  final double visina;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: barva,
        foregroundColor: AppTheme.naBarvi(barva),
        disabledBackgroundColor: AppTheme.povrsinaSvetla,
        minimumSize: Size.fromHeight(visina),
      ),
      child: Text(besedilo),
    );
  }
}

/// Drugotni (obrobljen) gumb.
class DrugotniGumb extends StatelessWidget {
  const DrugotniGumb({
    super.key,
    required this.besedilo,
    required this.onPressed,
    this.visina = 52,
  });

  final String besedilo;
  final VoidCallback? onPressed;
  final double visina;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: Size.fromHeight(visina),
        foregroundColor: AppTheme.besedilo,
        side: const BorderSide(color: AppTheme.povrsinaSvetla),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child:
          Text(besedilo, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

/// Lestvica igralcev, urejena po točkah (največ zgoraj).
class Lestvica extends StatelessWidget {
  const Lestvica({
    super.key,
    required this.imena,
    required this.tocke,
    this.drsna = true,
    this.znakVodilnega = '👑',
  });

  final List<String> imena;
  final List<int> tocke;

  /// Znak ob igralcu z največ točkami (pri Bombi to ni nagrada).
  final String znakVodilnega;

  /// `false`, ko je lestvica del drugega seznama, ki že drsi.
  final bool drsna;

  @override
  Widget build(BuildContext context) {
    final vrstniRed = [for (var i = 0; i < tocke.length; i++) i]
      ..sort((a, b) => tocke[b].compareTo(tocke[a]));
    final najvec = tocke.isEmpty ? 0 : tocke[vrstniRed.first];

    Widget vrstica(int mesto) {
      final i = vrstniRed[mesto];
      final barva = AppTheme.barvaIgralca(i);
      final vodi = najvec > 0 && tocke[i] == najvec;
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.povrsina,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: vodi ? AppTheme.opozorilo : barva,
            width: vodi ? 2.5 : 1.5,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 30,
              child: Text(
                vodi ? znakVodilnega : '${mesto + 1}.',
                style: const TextStyle(
                  color: AppTheme.besediloTiho,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Expanded(
              child: Text(
                imena[i],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: barva,
                  fontSize: 17,
                ),
              ),
            ),
            Text(
              '${tocke[i]}',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 20,
                color: AppTheme.besedilo,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      );
    }

    if (!drsna) {
      return Column(
        children: [for (var m = 0; m < vrstniRed.length; m++) vrstica(m)],
      );
    }
    return ListView.builder(
      itemCount: vrstniRed.length,
      itemBuilder: (_, m) => vrstica(m),
    );
  }
}

/// Velik napis z odštevanjem; zadnjih 10 sekund je rdeč.
class CasPrikaz extends StatelessWidget {
  const CasPrikaz(this.sekunde, {super.key, this.velikost = 32});

  final int sekunde;
  final double velikost;

  @override
  Widget build(BuildContext context) {
    final m = sekunde ~/ 60;
    final s = sekunde % 60;
    return Text(
      m > 0 ? '$m:${s.toString().padLeft(2, '0')}' : '$s s',
      style: TextStyle(
        fontSize: velikost,
        fontWeight: FontWeight.w900,
        color: sekunde <= 10 ? AppTheme.nevarnost : AppTheme.besedilo,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

/// Odštevanje v sekundah za zaslone s časovno omejitvijo. Zadnjih pet
/// sekund rahlo vibrira, ob koncu močno.
mixin Odstevanje<T extends StatefulWidget> on State<T> {
  Timer? _odstevanje;
  int preostalo = 0;

  bool get odstevanjeTece => _odstevanje?.isActive ?? false;

  void zacniOdstevanje(int sekunde, VoidCallback onKonec) {
    preostalo = sekunde;
    nadaljujOdstevanje(onKonec);
  }

  void nadaljujOdstevanje(VoidCallback onKonec) {
    _odstevanje?.cancel();
    _odstevanje = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      if (preostalo <= 1) {
        t.cancel();
        setState(() => preostalo = 0);
        HapticFeedback.heavyImpact();
        onKonec();
        return;
      }
      setState(() => preostalo--);
      if (preostalo <= 5) HapticFeedback.selectionClick();
    });
  }

  void ustaviOdstevanje() {
    _odstevanje?.cancel();
    setState(() {});
  }

  @override
  void dispose() {
    _odstevanje?.cancel();
    super.dispose();
  }
}
