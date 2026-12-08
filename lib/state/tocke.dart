import 'dart:math';

/// Indeksi z največ točkami; prazno, če nihče nima nobene.
List<int> najboljsi(List<int> tocke) {
  if (tocke.isEmpty) return const [];
  final najvec = tocke.reduce(max);
  if (najvec == 0) return const [];
  return [
    for (var i = 0; i < tocke.length; i++)
      if (tocke[i] == najvec) i,
  ];
}
