import 'package:flutter/widgets.dart';

import '../app/l10n_ext.dart';
import '../design/look.dart';
import '../design/route.dart';
import '../design/tokens.dart';
import 'axioms/axiom_list.dart';
import 'day/day_screen.dart';
import 'habits/habit_library.dart';
import 'state/state_screen.dart';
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
    // ponytail: R2 stubs; Tasks 15 and 13 swap in their screens.
    Widget soon(BuildContext _) => const ComingSoon();
    final groups = [
      [
        (Glyph.opening, l.menuWholeDay, (_) => const DayScreen()),
        (Glyph.pennant, l.menuTasks, (_) => const TaskListScreen()),
        (Glyph.frond, l.menuHabits, (_) => const HabitLibrary()),
        (Glyph.tent, l.menuMyState, (_) => const StateScreen()),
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
            look.row(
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
}
