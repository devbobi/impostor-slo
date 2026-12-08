import '../state/aplikacija.dart';

/// Uporabniške nastavitve Vsiljivca pred začetkom igre.
class NastavitveIgre {
  const NastavitveIgre({
    this.steviloIgralcev = 5,
    this.steviloImpostorjev = 1,
    this.kategorijaId,
    this.casNamigovanjaSekunde = 120,
    this.uporabiTimer = true,
    this.impostorViDiNamig = false,
    this.tihiVsiljivec = false,
    this.imena = const [],
  });

  final int steviloIgralcev;
  final int steviloImpostorjev;

  /// `null` pomeni "naključna kategorija".
  final String? kategorijaId;

  final int casNamigovanjaSekunde;
  final bool uporabiTimer;

  /// Če je `true`, vsiljivec poleg vloge dobi tudi ime kategorije.
  final bool impostorViDiNamig;

  /// Vsiljivec ne ve, da je vsiljivec: namesto prazne karte dobi drugo
  /// besedo iz iste kategorije.
  final bool tihiVsiljivec;

  /// Imena igralcev za to igro (po indeksu); prazno pomeni "Igralec N".
  final List<String> imena;

  String imeZa(int i) => imeIgralca(imena, i);

  NastavitveIgre kopija({
    int? steviloIgralcev,
    int? steviloImpostorjev,
    String? kategorijaId,
    bool pocistiKategorijo = false,
    int? casNamigovanjaSekunde,
    bool? uporabiTimer,
    bool? impostorViDiNamig,
    bool? tihiVsiljivec,
    List<String>? imena,
  }) {
    return NastavitveIgre(
      steviloIgralcev: steviloIgralcev ?? this.steviloIgralcev,
      steviloImpostorjev: steviloImpostorjev ?? this.steviloImpostorjev,
      kategorijaId:
          pocistiKategorijo ? null : (kategorijaId ?? this.kategorijaId),
      casNamigovanjaSekunde:
          casNamigovanjaSekunde ?? this.casNamigovanjaSekunde,
      uporabiTimer: uporabiTimer ?? this.uporabiTimer,
      impostorViDiNamig: impostorViDiNamig ?? this.impostorViDiNamig,
      tihiVsiljivec: tihiVsiljivec ?? this.tihiVsiljivec,
      imena: imena ?? this.imena,
    );
  }

  /// Najvišje dovoljeno število vsiljivcev glede na število igralcev.
  static int najvecImpostorjev(int steviloIgralcev) {
    if (steviloIgralcev <= 4) return 1;
    return (steviloIgralcev / 3).floor().clamp(1, 3);
  }
}
