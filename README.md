# 🍓 Podaj naprej

Družabne igre **v slovenščini** za en telefon in skupino prijateljev, brez interneta.

## 🎮 Igre

**Ugibanje in blefiranje**

- 🕵️ **Vsiljivec**: vsi poznajo skrivno besedo, razen enega. Kdo blefira? Na voljo je tudi tihi način, v katerem vsiljivec dobi podobno besedo in ne ve, da je vsiljivec.
- 💣 **Bomba**: naštevaj besede na temo in podaj naprej. Kdor drži bombo, ko poči, izgubi.
- 🚫 **Prepovedane besede**: opisuj besedo brez prepovedanih. Ekipe ugibajo, čas teče.
- 🎭 **Pantomima**: pokaži besedo brez govorjenja. Igrata dve ekipi.
- 🙈 **Beseda na čelu**: telefon na čelo, drugi opisujejo, ti ugibaš. Nagib telefona pomeni »zadel« ali »preskoči«.

**Za pogovor in smeh**

- 🤔 **Kdo bi najverjetneje?**: preberi trditev, vsi pokažejo na enega. Kdor dobi največ prstov, dobi točko.
- 🙊 **Nikoli še nisem**: kdor je to že naredil, prizna.
- ⚖️ **Raje bi**: dve možnosti, vsak izbere eno.
- 🎯 **Resnica ali izziv**: vsak igralec izbere med vprašanjem in nalogo.

V nastavitvah aplikacije lahko vklopiš **18+ paket** z drznejšimi vprašanji in pravili pitja (privzeto izklopljen). Imena igralcev si aplikacija zapomni med igrami.

## 🛠️ Tehnologija

- **Flutter** (Dart) in **Riverpod** za upravljanje stanja.
- Vsebina iger je shranjena lokalno v `assets/data/` (JSON, ločeno `vsi` / `odrasli`).

## 🚀 Zagon (razvoj)

Potrebuješ nameščen [Flutter SDK](https://docs.flutter.dev/get-started/install) (>= 3.19).

```bash
# 1. Kloniraj repozitorij
git clone https://github.com/devbobi/impostor-slo.git
cd impostor-slo

# 2. Namesti odvisnosti
flutter pub get

# 3. Zaženi na priključeni napravi ali emulatorju
flutter run
```

## 📦 Izgradnja APK za Android

```bash
flutter build apk --release --split-per-abi
```

Za večino telefonov je prava datoteka `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`. Prenesi jo na telefon in namesti (dovoli namestitev iz neznanih virov).

## 🧪 Testi in analiza

```bash
flutter analyze
flutter test
```

## 📄 Licenca

MIT — glej [LICENSE](LICENSE).
