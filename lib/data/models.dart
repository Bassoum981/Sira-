/// Modèle du barème des amendes forfaitaires (voir assets/data/infractions.json).
library;

class BaremeFormatException implements Exception {
  BaremeFormatException(this.message);
  final String message;

  @override
  String toString() => 'BaremeFormatException: $message';
}

T _req<T>(Map<String, dynamic> json, String key, String context) {
  final value = json[key];
  if (value is! T) {
    throw BaremeFormatException('$context : champ "$key" manquant ou invalide');
  }
  return value;
}

List<String> _stringList(Map<String, dynamic> json, String key, String ctx) =>
    _req<List<dynamic>>(json, key, ctx).cast<String>();

class Sanction {
  const Sanction({
    required this.classe,
    required this.article,
    required this.categories,
    required this.montant,
  });

  factory Sanction.fromJson(Map<String, dynamic> json, String ctx) => Sanction(
    classe: _req<int>(json, 'classe', ctx),
    article: _req<String>(json, 'article', ctx),
    categories: _stringList(json, 'categories', ctx),
    montant: _req<int>(json, 'montant', ctx),
  );

  final int classe;

  /// Forme brute du JSON, par ex. « art. 28 ».
  final String article;
  final List<String> categories;

  /// Montant en francs CFA (XOF).
  final int montant;

  /// « 28 » pour « art. 28 ».
  String get numeroArticle =>
      article.replaceFirst(RegExp(r'^art\.?\s*', caseSensitive: false), '');

  /// « 1re classe », « 2e classe »…
  String get classeLabel => classe == 1 ? '1re classe' : '${classe}e classe';
}

class Infraction {
  const Infraction({
    required this.id,
    required this.libelle,
    required this.theme,
    required this.illustration,
    required this.sanctions,
    this.aVerifier,
  });

  factory Infraction.fromJson(Map<String, dynamic> json) {
    final id = _req<String>(json, 'id', 'infraction');
    final ctx = 'infraction "$id"';
    final sanctions = _req<List<dynamic>>(json, 'sanctions', ctx)
        .map((s) => Sanction.fromJson(s as Map<String, dynamic>, ctx))
        .toList(growable: false);
    if (sanctions.isEmpty) {
      throw BaremeFormatException('$ctx : aucune sanction');
    }
    return Infraction(
      id: id,
      libelle: _req<String>(json, 'libelle', ctx),
      theme: _req<String>(json, 'theme', ctx),
      illustration: _req<String>(json, 'illustration', ctx),
      sanctions: sanctions,
      aVerifier: json['a_verifier'] as String?,
    );
  }

  final String id;
  final String libelle;
  final String theme;
  final String illustration;
  final List<Sanction> sanctions;

  /// Note de transcription incertaine, à afficher avec prudence.
  final String? aVerifier;

  /// Sanction applicable au véhicule, ou `null` si l'infraction ne le concerne pas.
  Sanction? sanctionPour(Vehicule vehicule) {
    for (final s in sanctions) {
      if (s.categories.any(vehicule.categories.contains)) return s;
    }
    return null;
  }

  bool concerne(Vehicule vehicule) => sanctionPour(vehicule) != null;

  /// Les montants diffèrent-ils selon la catégorie ?
  bool get montantVariable =>
      sanctions.map((s) => s.montant).toSet().length > 1;
}

class Vehicule {
  const Vehicule({
    required this.id,
    required this.label,
    required this.categories,
    required this.illustration,
    this.aVerifier,
  });

  factory Vehicule.fromJson(Map<String, dynamic> json) {
    final id = _req<String>(json, 'id', 'véhicule');
    final ctx = 'véhicule "$id"';
    return Vehicule(
      id: id,
      label: _req<String>(json, 'label', ctx),
      categories: _stringList(json, 'categories', ctx),
      illustration: _req<String>(json, 'illustration', ctx),
      aVerifier: json['a_verifier'] as String?,
    );
  }

  final String id;
  final String label;
  final List<String> categories;
  final String illustration;
  final String? aVerifier;

  /// Libellé court affiché : « Sotrama » pour « Sotrama / minibus ».
  String get labelCourt => label.split(' / ').first;
}

class BaremeMeta {
  const BaremeMeta({
    required this.source,
    required this.decret,
    required this.arreteReference,
    required this.transcritLe,
  });

  factory BaremeMeta.fromJson(Map<String, dynamic> json) => BaremeMeta(
    source: _req<String>(json, 'source', 'meta'),
    decret: _req<String>(json, 'decret', 'meta'),
    arreteReference: _req<String>(json, 'arrete_reference', 'meta'),
    transcritLe: DateTime.parse(_req<String>(json, 'transcrit_le', 'meta')),
  );

  final String source;
  final String decret;
  final String arreteReference;
  final DateTime transcritLe;
}

class Bareme {
  Bareme({
    required this.meta,
    required this.categories,
    required this.vehicules,
    required this.themes,
    required this.infractions,
    required this.frequentes,
  }) : _parId = {for (final i in infractions) i.id: i};

  factory Bareme.fromJson(Map<String, dynamic> json) {
    final infractions = _req<List<dynamic>>(json, 'infractions', 'barème')
        .map((e) => Infraction.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    final ids = infractions.map((i) => i.id).toSet();
    final frequentes = (json['frequentes'] as List<dynamic>? ?? const [])
        .cast<String>()
        .where(ids.contains)
        .toList(growable: false);
    return Bareme(
      meta: BaremeMeta.fromJson(
        _req<Map<String, dynamic>>(json, 'meta', 'barème'),
      ),
      categories: _req<Map<String, dynamic>>(
        json,
        'categories_vehicule',
        'barème',
      ).cast<String, String>(),
      vehicules: _req<List<dynamic>>(json, 'vehicules_app', 'barème')
          .map((e) => Vehicule.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      themes: _req<Map<String, dynamic>>(
        json,
        'themes',
        'barème',
      ).cast<String, String>(),
      infractions: infractions,
      frequentes: frequentes,
    );
  }

  final BaremeMeta meta;

  /// Code de catégorie → libellé réglementaire (« M » → « Motocyclette »).
  final Map<String, String> categories;
  final List<Vehicule> vehicules;

  /// Code de thème → libellé (« securite » → « Sécurité »), dans l'ordre d'affichage.
  final Map<String, String> themes;
  final List<Infraction> infractions;

  /// Ids des infractions mises en avant, dans l'ordre d'affichage.
  final List<String> frequentes;

  final Map<String, Infraction> _parId;

  Infraction? infraction(String id) => _parId[id];

  Vehicule? vehicule(String id) {
    for (final v in vehicules) {
      if (v.id == id) return v;
    }
    return null;
  }

  List<Infraction> infractionsPour(Vehicule vehicule) =>
      infractions.where((i) => i.concerne(vehicule)).toList(growable: false);

  String themeLabel(String theme) => themes[theme] ?? theme;

  /// Libellé court d'une catégorie, tel qu'affiché dans les tableaux de montants.
  String categorieLabel(String code) =>
      _categoriesCourtes[code] ?? categories[code] ?? code;

  static const _categoriesCourtes = {
    'CYC': 'Vélo',
    'CYM': 'Cyclomoteur',
    'V': 'Vélomoteur',
    'M': 'Moto',
    'T': 'Tricycle',
    'Q': 'Quadricycle',
    'VL': 'Véhicule léger',
    'VPL': 'Véhicule poids lourd',
    'ANIMAUX': "Conducteur d'animaux",
  };
}
