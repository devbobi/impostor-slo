import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:impostor_slo/data/vsebina.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer c;
  setUp(() => c = ProviderContainer());
  tearDown(() => c.dispose());

  test('vse datoteke z vsebino se naložijo', () async {
    final kategorije = await c.read(kategorijeProvider.future);
    expect(kategorije, isNotEmpty);
    for (final k in kategorije) {
      expect(k.besede.length, greaterThanOrEqualTo(30), reason: k.ime);
    }
    expect((await c.read(temeProvider.future)).length, greaterThan(70));
    expect(
        (await c.read(tabooKarticeProvider.future)).length, greaterThan(140));
    expect((await c.read(pantomimaProvider.future)).length, greaterThan(180));

    for (final paket in [
      await c.read(trditveProvider.future),
      await c.read(nikoliProvider.future),
      await c.read(resniceProvider.future),
      await c.read(izziviProvider.future),
    ]) {
      expect(paket.vsi.length, greaterThan(50));
      expect(paket.odrasli, isNotEmpty);
      expect(paket.za(true).length, paket.vsi.length + paket.odrasli.length);
    }

    final rajeBi = await c.read(rajeBiProvider.future);
    expect(rajeBi.vsi.length, greaterThan(80));
    for (final (a, b) in rajeBi.za(true)) {
      expect(a, isNot(b));
      expect(a.trim(), isNotEmpty);
      expect(b.trim(), isNotEmpty);
    }
  });
}
