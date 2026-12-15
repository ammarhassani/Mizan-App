import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../design/look.dart';
import '../../design/route.dart';
import '../../l10n/app_localizations.dart';
import '../../services/backup_service.dart';
import '../wall.dart';

const exportJsonKey = ValueKey('data-export-json');
const exportCsvKey = ValueKey('data-export-csv');
const importKey = ValueKey('data-import');
const replaceKey = ValueKey('data-replace');
const deleteAllKey = ValueKey('data-delete-all');
const continueKey = ValueKey('data-delete-continue');
const deleteEverythingKey = ValueKey('data-delete-everything');
const noteKey = ValueKey('data-note');

/// The phone's share sheet and file picker: the only ways a file leaves or
/// enters Mizan, each on the user's own tap.
abstract class FilePorts {
  Future<void> share(File f);

  /// The file the user chose; null if they closed the picker.
  Future<File?> pick();
}

class PluginFilePorts implements FilePorts {
  const PluginFilePorts();

  @override
  Future<void> share(File f) async {
    // An iPad anchors the sheet here; it must be set and inside the view.
    final v = WidgetsBinding.instance.platformDispatcher.views.first;
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(f.path)],
        sharePositionOrigin: Offset.zero & v.physicalSize / v.devicePixelRatio,
      ),
    );
  }

  @override
  Future<File?> pick() async {
    // Any type: some phones list a .json as a plain file; a wrong one is
    // refused by the import with its own sentence.
    final path = (await FilePicker.pickFile())?.path;
    return path == null ? null : File(path);
  }
}

final filePortsProvider = Provider<FilePorts>((ref) => const PluginFilePorts());

/// [e] in a sentence of its own. invalidData also stands for any I/O
/// failure on the way.
String importErrorText(AppLocalizations l, ImportError e) => switch (e) {
  ImportError.unreadable => l.importUnreadable,
  ImportError.wrongFormat => l.importWrongFormat,
  ImportError.unsupportedVersion => l.importUnsupportedVersion,
  ImportError.invalidItem => l.importInvalidItem,
  ImportError.invalidEvent => l.importInvalidEvent,
  ImportError.invalidData => l.importInvalidData,
  ImportError.swapFailed => l.importSwapFailed,
  ImportError.swapFailedRecoverable => l.importSwapFailedRecoverable,
};

/// What the last action came to, written in the language of the moment.
typedef _Note = String Function(AppLocalizations l);

/// A page asking [question], [yes] on a plain slab; the back mark is no.
Future<bool> _ask(
  BuildContext context,
  String question,
  String yes,
  Key key,
) async =>
    await Navigator.push<bool>(
      context,
      ClayRoute(
        context,
        builder: (context) {
          final look = Look.of(context);
          return WallScreen(
            children: [
              look.text(question, look.t.title),
              look.gap(6),
              look.slab(yes, () {
                // Once: a second tap as it leaves must not pop the screen below.
                if (ModalRoute.of(context)!.isCurrent) {
                  Navigator.pop(context, true);
                }
              }, key: key),
            ],
          );
        },
      ),
    ) ??
    false;

/// Your data (spec 6.13, 7.9): export through the share sheet, a full
/// restore from a backup, and delete all. Nothing leaves the phone but by
/// the user's own share.
class DataScreen extends ConsumerStatefulWidget {
  const DataScreen({super.key});

  @override
  ConsumerState<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends ConsumerState<DataScreen> {
  var _busy = false;
  _Note? _note;

  /// Runs [job] unless one is running, [meanwhile] the note until it ends;
  /// then what it returns, or [failed] if it throws, is the note.
  Future<void> _run(
    Future<_Note?> Function() job,
    _Note failed, {
    _Note? meanwhile,
  }) async {
    if (_busy || !mounted) return;
    setState(() {
      _busy = true;
      _note = meanwhile;
    });
    _Note? note;
    try {
      note = await job();
    } catch (e, st) {
      debugPrint('Mizan: a data action failed: $e\n$st');
      note = failed;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _note = note;
    });
  }

  /// Written to `<temp>/exports` (and only there), then shared.
  Future<void> _export(Future<File> Function(BackupService) make) =>
      _run(() async {
        final f = await make(ref.read(backupServiceProvider));
        await ref.read(filePortsProvider).share(f);
        return null;
      }, (l) => l.dataExportFailed);

  /// The import closes the database before the swap. Drift's `close()`
  /// waits on every query stream, and Riverpod pauses a provider whose only
  /// listeners are offstage (this screen covers Now, Menu and Settings): a
  /// paused drift stream would make `close()`, and so the import, hang.
  /// Guarded by holding every drift-backed provider for the app's life:
  /// `launch` (lib/ui/app.dart) holds items, events and enrollments, and
  /// boot holds the scheduler, whose listener keeps the day loader live. A
  /// new drift-backed provider must be held there too, or this hangs. The
  /// test "import: it first says it replaces everything ..." in
  /// test/ui/settings/data_screen_test.dart runs the real graph and fails at
  /// its timeout if it does.
  Future<void> _import() async {
    final l = context.l10n;
    if (_busy ||
        !await _ask(context, l.dataImportExplain, l.dataReplace, replaceKey)) {
      return;
    }
    await _run(
      () async {
        final f = await ref.read(filePortsProvider).pick();
        if (f == null) return null;
        final r = await ref.read(backupServiceProvider).importJson(f);
        final e = r.error;
        if (e != null) debugPrint('Mizan: import failed: $e ${r.detail}');
        return (AppLocalizations l) =>
            e == null ? l.dataRestored : importErrorText(l, e);
      },
      (l) => l.importInvalidData,
      meanwhile: (l) => l.dataRestoring,
    );
  }

  Future<void> _deleteAll() async {
    final l = context.l10n;
    if (_busy ||
        !await _ask(
          context,
          l.dataDeleteExplain,
          l.dataContinue,
          continueKey,
        ) ||
        !mounted ||
        !await _ask(
          context,
          l.dataDeleteFinal,
          l.dataDeleteEverything,
          deleteEverythingKey,
        )) {
      return;
    }
    await _run(() async {
      // The scheduler sees the day go (no location now) and cancels every
      // alarm on its own; a run from here would read the day before it.
      await ref.read(backupServiceProvider).deleteAll();
      // Back to the first screen, which is onboarding again.
      if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
      return null;
    }, (l) => l.dataDeleteFailed);
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), t = look.t, l = context.l10n;
    return WallScreen(
      children: [
        look.text(l.settingsData, t.title, weight: FontWeight.w600),
        if (_note case final note?) ...[
          look.gap(2),
          Semantics(
            key: noteKey,
            liveRegion: true,
            // Quiet while the action runs; the result in ink.
            child: look.text(note(l), t.body, color: _busy ? look.muted : null),
          ),
        ],
        look.gap(2),
        look.text(l.dataPrivacy, t.body, color: look.muted),
        look.gap(6),
        look.slab(
          l.dataExportJson,
          () => _export((b) => b.exportJson()),
          key: exportJsonKey,
        ),
        look.gap(3),
        look.slab(
          l.dataExportCsv,
          () => _export((b) => b.exportEventsCsv()),
          key: exportCsvKey,
        ),
        look.gap(6),
        look.slab(l.dataImport, _import, key: importKey),
        look.gap(6),
        look.slab(l.dataDeleteAll, _deleteAll, key: deleteAllKey),
      ],
    );
  }
}
