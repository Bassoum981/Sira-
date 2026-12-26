import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models.dart';

const baremeAsset = 'assets/data/infractions.json';

/// Charge et valide le barème embarqué (fonctionne sans internet).
Future<Bareme> chargerBareme([AssetBundle? bundle]) async {
  final raw = await (bundle ?? rootBundle).loadString(baremeAsset);
  final json = jsonDecode(raw);
  if (json is! Map<String, dynamic>) {
    throw BaremeFormatException('racine JSON invalide');
  }
  return Bareme.fromJson(json);
}

/// Barème chargé au démarrage dans `main()` et injecté par override.
final baremeProvider = Provider<Bareme>(
  (ref) => throw UnimplementedError('baremeProvider doit être surchargé'),
);
