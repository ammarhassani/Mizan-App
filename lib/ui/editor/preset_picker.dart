import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../design/look.dart';
import 'item_editor.dart';

/// The name, typed; or, for a new item, one of the kind's presets, which
/// fills in the rest and goes on ([onPreset]). Nothing is limited to them.
List<Widget> nameStep(
  BuildContext context,
  EditorDraft d,
  EditorScope s, {
  required bool editing,
  required ValueChanged<String> onPreset,
}) {
  final look = Look.of(context), t = look.t, l = context.l10n;
  final p = s.presets;
  final presets = switch (d.kind) {
    ItemKind.intake => [for (final x in p.intake) (x.id, x.title)],
    ItemKind.habit => [for (final x in p.habits) (x.id, x.title)],
    ItemKind.task => [for (final x in p.tasks) (x.id, x.title)],
    ItemKind.axiom => <(String, Map<String, String>)>[],
  };
  return [
    look.field(l.nameLabel, d.name, (v) => d.name = v, key: nameFieldKey),
    if (!editing && presets.isNotEmpty) ...[
      look.gap(5),
      look.text(l.orPickOne, t.secondary, color: look.muted),
      look.gap(2),
      look.choices(
        [for (final (id, title) in presets) (id, context.pick(title))],
        (id) => id == d.presetId,
        onPreset,
      ),
    ],
  ];
}
