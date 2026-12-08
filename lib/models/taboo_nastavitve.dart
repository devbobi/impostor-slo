import '../state/aplikacija.dart';

/// Nastavitve iger z ugibanjem na čas (Prepovedane besede, Pantomima).
/// Pri Pantomimi so "igralci" ekipe.
class TabooNastavitve {
  const TabooNastavitve({
    this.steviloIgralcev = 4,
    this.sekundeNaKrog = 60,
    this.steviloKrogov = 1,
    this.imena = const [],
  });

  final int steviloIgralcev;
  final int sekundeNaKrog;

  /// Kolikokrat pride na vrsto vsak igralec oz. ekipa.
  final int steviloKrogov;
  final List<String> imena;

  String imeZa(int i) => imeIgralca(imena, i);

  static const List<int> moznCas = [30, 60, 90, 120];
  static const List<int> moznaStevilaKrogov = [1, 2, 3, 5];

  TabooNastavitve kopija({
    int? steviloIgralcev,
    int? sekundeNaKrog,
    int? steviloKrogov,
    List<String>? imena,
  }) {
    return TabooNastavitve(
      steviloIgralcev: steviloIgralcev ?? this.steviloIgralcev,
      sekundeNaKrog: sekundeNaKrog ?? this.sekundeNaKrog,
      steviloKrogov: steviloKrogov ?? this.steviloKrogov,
      imena: imena ?? this.imena,
    );
  }
}
