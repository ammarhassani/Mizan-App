import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../design/clay/slab.dart';
import '../../design/look.dart';
import '../../design/route.dart';
import '../../design/tokens.dart';
import '../wall.dart';
import 'axiom_editor.dart';
import 'axiom_exceptions.dart';

const addCommitmentKey = ValueKey('addCommitment');
ValueKey<String> commitmentKey(String id) => ValueKey('commitment-$id');
ValueKey<String> commitmentChangesKey(String id) =>
    ValueKey('commitmentChanges-$id');

/// A fixed commitment's screens, over the current one.
Future<void> showAxiomEditor(BuildContext context, {String? itemId}) =>
    Navigator.push<void>(
      context,
      ClayRoute<void>(context, builder: (_) => AxiomEditor(itemId: itemId)),
    );

Future<void> showAxiomExceptions(BuildContext context, String axiomId) =>
    Navigator.push<void>(
      context,
      ClayRoute<void>(context, builder: (_) => AxiomExceptions(axiomId)),
    );

/// My commitments: each fixed commitment, to change or to except, and a way
/// to add one.
class AxiomList extends ConsumerWidget {
  const AxiomList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(itemsProvider).value;
    final look = Look.of(context), t = look.t, l = context.l10n;
    final axioms = [
      for (final h in items?.values ?? const <ItemHistory>[])
        if (h.latest.kind == ItemKind.axiom && !h.latest.archived) h.latest,
    ]..sort((a, b) => a.name.compareTo(b.name));
    return WallScreen(
      children: [
        look.text(l.menuCommitments, t.title, weight: FontWeight.w600),
        look.gap(4),
        if (items != null && axioms.isEmpty)
          look.text(l.commitmentsNone, t.body, color: look.muted),
        for (final a in axioms) ...[
          Tap(
            key: commitmentKey(a.id),
            onTap: () => showAxiomEditor(context, itemId: a.id),
            focus: look.focus,
            radius: t.radius,
            builder: (_, down) => DecoratedBox(
              decoration: BoxDecoration(
                color: down ? look.shade : look.wall,
                borderRadius: BorderRadius.circular(t.radius),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: t.space(2),
                  vertical: t.space(3),
                ),
                child: Row(
                  children: [
                    look.mark(MizanKind.axiom),
                    look.gap(4),
                    Expanded(child: look.text(a.name, t.title)),
                  ],
                ),
              ),
            ),
          ),
          look.link(
            l.commitmentChanges,
            () => showAxiomExceptions(context, a.id),
            key: commitmentChangesKey(a.id),
          ),
        ],
        look.gap(6),
        look.slab(
          l.addCommitment,
          () => showAxiomEditor(context),
          key: addCommitmentKey,
          accent: true,
        ),
      ],
    );
  }
}
