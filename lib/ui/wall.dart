import 'dart:io';

import 'package:flutter/widgets.dart';

import '../app/l10n_ext.dart';
import '../design/clay/slab.dart';
import '../design/look.dart';
import '../design/tokens.dart';

/// A screen: the plaster wall inside the safe area, scrolling when the words
/// outgrow it, with the back mark on any screen pushed over another.
class WallScreen extends StatelessWidget {
  const WallScreen({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final t = look.t;
    return ColoredBox(
      color: look.wall,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.fromSTEB(
            t.space(5),
            t.space(2),
            t.space(5),
            t.space(6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (ModalRoute.of(context)?.canPop ?? false)
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: BackMark(),
                )
              else
                look.gap(7),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// The clay back mark: pops this screen.
class BackMark extends StatelessWidget {
  const BackMark({super.key});

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Semantics(
      label: context.l10n.back,
      child: Tap(
        onTap: () => Navigator.maybePop(context),
        focus: look.focus,
        radius: look.t.radius,
        builder: (context, down) => SizedBox.square(
          dimension: 48,
          child: Center(
            child: look.glyph(
              Glyph.back,
              size: 24,
              color: down ? look.muted : look.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// Stands in for a screen a later task builds.
// ponytail: each later task replaces its use of this; delete it after the last.
class ComingSoon extends StatelessWidget {
  const ComingSoon({super.key});

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return WallScreen(
      children: [
        look.text(context.l10n.comingSoon, look.t.body, color: look.muted),
      ],
    );
  }
}

/// Shown when the app cannot start or its data cannot be read. Nothing is
/// deleted here: it offers a raw export of every row, then another try.
class RecoveryScreen extends StatefulWidget {
  const RecoveryScreen({
    super.key,
    required this.exportRaw,
    required this.retry,
    this.asFile = false,
  });

  /// Writes the raw data to a file. Null when there is nothing on disk to
  /// export.
  final Future<File> Function()? exportRaw;

  /// The database never opened: [exportRaw] copies its file as it is.
  final bool asFile;
  final VoidCallback retry;

  @override
  State<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends State<RecoveryScreen> {
  String? _path;
  var _failed = false;

  Future<void> _export() async {
    try {
      final f = await widget.exportRaw!();
      if (!mounted) return;
      setState(() {
        _path = f.path;
        _failed = false;
      });
    } catch (e) {
      debugPrint('Mizan raw export failed: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final t = look.t;
    final l = context.l10n;
    final canExport = widget.exportRaw != null;
    return WallScreen(
      children: [
        look.text(l.recoveryTitle, t.title, weight: FontWeight.w600),
        look.gap(3),
        look.text(l.recoveryBody, t.body),
        if (canExport) ...[
          look.gap(1),
          look.text(l.recoveryExportFirst, t.body, color: look.muted),
          look.gap(6),
          look.slab(
            widget.asFile ? l.exportRawFile : l.exportRawData,
            _export,
            accent: true,
          ),
          if (_path case final path?) ...[
            look.gap(3),
            look.text(l.exportedTo, t.secondary, color: look.muted),
            // A path reads left to right in either language.
            Text(
              path,
              textDirection: TextDirection.ltr,
              style: look.style(t.secondary, path),
            ),
          ],
          if (_failed) ...[look.gap(3), look.text(l.exportFailed, t.secondary)],
        ],
        look.gap(canExport ? 4 : 6),
        look.slab(l.tryAgain, widget.retry, accent: !canExport),
      ],
    );
  }
}
