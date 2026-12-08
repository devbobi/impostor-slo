import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/kategorija.dart';
import '../models/taboo_kartica.dart';
import '../models/tema.dart';

/// Vsebina z delom, ki je primeren za vse, in delom samo za odrasle.
class Paket<T> {
  Paket({required this.vsi, this.odrasli = const []})
      : _skupaj = List.unmodifiable([...vsi, ...odrasli]);

  final List<T> vsi;
  final List<T> odrasli;
  final List<T> _skupaj;

  /// Vedno isti seznam za isto izbiro, da kupček ne začne znova.
  List<T> za(bool zOdraslimi) => zOdraslimi ? _skupaj : vsi;

  static Paket<T> izJson<T>(
    Map<String, dynamic> json,
    T Function(dynamic) pretvori,
  ) {
    List<T> seznam(String kljuc) => [
          for (final e in (json[kljuc] as List<dynamic>?) ?? const [])
            pretvori(e),
        ];
    return Paket(vsi: seznam('vsi'), odrasli: seznam('odrasli'));
  }
}

Future<Map<String, dynamic>> _nalozi(String ime) async {
  final surovo = await rootBundle.loadString('assets/data/$ime.json');
  return jsonDecode(surovo) as Map<String, dynamic>;
}

String _niz(dynamic e) => e as String;

(String, String) _par(dynamic e) {
  final l = e as List<dynamic>;
  return (l[0] as String, l[1] as String);
}

final kategorijeProvider = FutureProvider<List<Kategorija>>((ref) async {
  final json = await _nalozi('besede');
  return [
    for (final e in json['kategorije'] as List<dynamic>)
      Kategorija.fromJson(e as Map<String, dynamic>),
  ];
});

final temeProvider = FutureProvider<List<Tema>>((ref) async {
  final json = await _nalozi('teme');
  return [
    for (final e in json['teme'] as List<dynamic>)
      Tema.fromJson(e as Map<String, dynamic>),
  ];
});

final tabooKarticeProvider = FutureProvider<List<TabooKartica>>((ref) async {
  final json = await _nalozi('taboo');
  return [
    for (final e in json['kartice'] as List<dynamic>)
      TabooKartica.fromJson(e as Map<String, dynamic>),
  ];
});

final pantomimaProvider = FutureProvider<List<TabooKartica>>((ref) async {
  final json = await _nalozi('pantomima');
  return [
    for (final e in json['besede'] as List<dynamic>)
      TabooKartica(beseda: e as String, prepovedane: const []),
  ];
});

final trditveProvider = FutureProvider<Paket<String>>((ref) async {
  return Paket.izJson(await _nalozi('trditve'), _niz);
});

final nikoliProvider = FutureProvider<Paket<String>>((ref) async {
  return Paket.izJson(await _nalozi('nikoli'), _niz);
});

final rajeBiProvider = FutureProvider<Paket<(String, String)>>((ref) async {
  return Paket.izJson(await _nalozi('raje_bi'), _par);
});

final resniceProvider = FutureProvider<Paket<String>>((ref) async {
  final json = await _nalozi('resnica_izziv');
  return Paket.izJson(json['resnice'] as Map<String, dynamic>, _niz);
});

final izziviProvider = FutureProvider<Paket<String>>((ref) async {
  final json = await _nalozi('resnica_izziv');
  return Paket.izJson(json['izzivi'] as Map<String, dynamic>, _niz);
});
