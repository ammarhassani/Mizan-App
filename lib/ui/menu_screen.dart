import 'package:flutter/widgets.dart';

import '../app/l10n_ext.dart';
import '../design/clay/slab.dart';
import '../design/look.dart';
import '../design/route.dart';
import '../design/tokens.dart';
import 'axioms/axiom_list.dart';
import 'day/day_screen.dart';
import 'tasks/task_list_screen.dart';
import 'wall.dart';

/// Every other place in the app, each a row on the wall with its carved
/// mark, grouped by what it is for: the day, looking back, the app.
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final l = context.l10n;
    // ponytail: R2 stubs; Tasks 10, 11, 15 and 13 swap in their screens.
    Widget soon(BuildContext _) => const ComingSoon();
    final groups = [
      [
        (Glyph.opening, l.menuWholeDay, (_) => const DayScreen()),
        (Glyph.pennant, l.menuTasks, (_) => const TaskListScreen()),
        (Glyph.frond, l.menuHabits, soon),
        (Glyph.tent, l.menuMyState, soon),
      ],
      [
        (Glyph.balance, l.menuMuhasabah, soon),
        (Glyph.steps, l.menuStats, soon),
      ],
      [
        // ponytail: Task 13 moves this under Settings.
        (Glyph.beam, l.menuCommitments, (_) => const AxiomList()),
        (Glyph.sliders, l.menuSettings, soon),
      ],
    ];
    return WallScreen(
      children: [
        for (final (i, group) in groups.indexed) ...[
          if (i > 0) look.gap(6),
          for (final (glyph, label, screen) in group)
            _row(
              look,
              glyph,
              label,
              () => Navigator.push(
                context,
                ClayRoute<void>(context, builder: screen),
              ),
            ),
        ],
      ],
    );
  }

  Widget _row(Look look, Glyph glyph, String label, VoidCallback onTap) {
    final t = look.t;
    return Tap(
      onTap: onTap,
      focus: look.focus,
      radius: t.radius,
      // Pressed, the row sinks into the wall's shade.
      builder: (context, down) => DecoratedBox(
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
              look.glyph(glyph),
              look.gap(4),
              Expanded(child: look.text(label, t.title)),
            ],
          ),
        ),
      ),
    );
  }
}
