import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/shell.dart';
import '../../core/theme.dart';
import '../../data/bareme_provider.dart';
import '../../data/models.dart';
import '../../data/recherche.dart';
import '../../widgets/common.dart';
import '../../widgets/infraction_tile.dart';

/// Écran 2 · Infractions applicables à un véhicule, filtrables par thème.
class ListePage extends ConsumerStatefulWidget {
  const ListePage({super.key, required this.vehiculeId});
  final String vehiculeId;

  @override
  ConsumerState<ListePage> createState() => _ListePageState();
}

class _ListePageState extends ConsumerState<ListePage> {
  final _controller = TextEditingController();
  String _requete = '';
  String? _theme; // null = « Toutes »

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bareme = ref.watch(baremeProvider);
    final vehicule = bareme.vehicule(widget.vehiculeId);
    if (vehicule == null) return const IntrouvablePage();

    final toutes = bareme.infractionsPour(vehicule);
    final themesPresents = bareme.themes.keys
        .where((t) => toutes.any((i) => i.theme == t))
        .toList(growable: false);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _EnTete(vehicule: vehicule, nombre: toutes.length),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 12),
              child: SiraSearchField(
                hint: 'Rechercher dans ${vehicule.labelCourt}',
                controller: _controller,
                onChanged: (v) => setState(() => _requete = v),
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                itemCount: themesPresents.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final theme = i == 0 ? null : themesPresents[i - 1];
                  return SiraChip(
                    label: theme == null ? 'Toutes' : bareme.themeLabel(theme),
                    selected: _theme == theme,
                    onTap: () => setState(() => _theme = theme),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: SiraColors.bordure),
            Expanded(
              child: _Corps(
                bareme: bareme,
                vehicule: vehicule,
                infractions: toutes,
                theme: _theme,
                requete: _requete,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EnTete extends StatelessWidget {
  const _EnTete({required this.vehicule, required this.nombre});
  final Vehicule vehicule;
  final int nombre;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 8, 18, 10),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Retour au choix du véhicule',
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.accueil),
        ),
        SizedBox(
          width: 92,
          height: 60,
          child: Illustration(vehicule.illustration),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                vehicule.labelCourt,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '$nombre infractions · catégorie ${vehicule.categories.join(', ')}',
                style: const TextStyle(fontSize: 13, color: SiraColors.gris),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Élément de liste : titre de section ou infraction.
sealed class _Item {}

class _Titre extends _Item {
  _Titre(this.texte);
  final String texte;
}

class _Ligne extends _Item {
  _Ligne(this.infraction, this.sanction);
  final Infraction infraction;
  final Sanction sanction;
}

class _Corps extends StatelessWidget {
  const _Corps({
    required this.bareme,
    required this.vehicule,
    required this.infractions,
    required this.theme,
    required this.requete,
  });

  final Bareme bareme;
  final Vehicule vehicule;
  final List<Infraction> infractions;
  final String? theme;
  final String requete;

  List<_Item> _items() {
    _Ligne ligne(Infraction i) => _Ligne(i, i.sanctionPour(vehicule)!);

    var source = theme == null
        ? infractions
        : infractions.where((i) => i.theme == theme).toList();

    if (requete.trim().isNotEmpty) {
      source = rechercher(bareme, requete, parmi: source);
      return [
        _Titre(
          source.length <= 1
              ? '${source.length} résultat'
              : '${source.length} résultats',
        ),
        ...source.map(ligne),
      ];
    }
    if (theme != null) {
      return [_Titre(bareme.themeLabel(theme!)), ...source.map(ligne)];
    }

    // « Toutes » : fréquentes d'abord, puis le reste groupé par thème.
    final frequentes = bareme.frequentes
        .map(bareme.infraction)
        .whereType<Infraction>()
        .where(source.contains)
        .toList();
    final items = <_Item>[];
    if (frequentes.isNotEmpty) {
      items
        ..add(_Titre('Les plus fréquentes'))
        ..addAll(frequentes.map(ligne));
    }
    for (final t in bareme.themes.keys) {
      final duTheme = source.where(
        (i) => i.theme == t && !frequentes.contains(i),
      );
      if (duTheme.isEmpty) continue;
      items
        ..add(_Titre(bareme.themeLabel(t)))
        ..addAll(duTheme.map(ligne));
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final items = _items();
    if (items.length <= 1) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Aucune infraction ne correspond.',
            style: TextStyle(color: SiraColors.gris),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: items.length,
      itemBuilder: (context, i) => switch (items[i]) {
        _Titre(:final texte) => Padding(
          padding: EdgeInsets.only(top: i == 0 ? 14 : 22, bottom: 10),
          child: SectionLabel(texte),
        ),
        _Ligne(:final infraction, :final sanction) => Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: InfractionTile(
            infraction: infraction,
            sanction: sanction,
            onTap: () => context.push(
              Routes.fiche(infraction.id, vehiculeId: vehicule.id),
            ),
          ),
        ),
      },
    );
  }
}
