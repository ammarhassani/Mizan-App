import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/ui_providers.dart';
import '../../data/repos/settings_repository.dart';
import '../../design/look.dart';
import '../../design/route.dart';
import '../../design/tokens.dart';
import '../../services/location_service.dart';
import '../axioms/axiom_list.dart' show addCommitmentKey, showAxiomEditor;
import '../editor/item_editor.dart' show needsAlerts, showItemEditor;
import '../habits/enroll_screen.dart';
import '../habits/habit_library.dart' show addOwnHabit, ownHabitKey, pathKey;
import '../habits/habit_screen.dart' show pathOf, planWords;
import '../wall.dart';

const onboardingNextKey = ValueKey('onboardingNext');
const useLocationKey = ValueKey('useLocation');
const openSettingsKey = ValueKey('openSettings');
const citySearchKey = ValueKey('citySearch');
ValueKey<String> planKey(String id) => ValueKey('plan-$id');

enum _Page {
  language,
  location,
  method,
  prayers,
  commitments,
  habits,
  extras,
  honest,
}

/// The first run (spec §6.16), a page at a time, each saved as it is left:
/// the language; the place (the phone's location, asked for only on that
/// choice, or a city typed in Arabic or Latin); the calculation method,
/// suggested for the place; the prayers already kept, the only prayers
/// habits are then suggested after; commitments, one to three habits, and
/// intake and tasks, each skippable; then the honest page, whose button
/// finishes onto Now. Notifications are never asked here: no permission
/// wall.
class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  var _page = _Page.language;
  var _busy = false, _failed = false;

  // The place: the phone's or a city, saved on Next.
  (GeoLocation, String?)? _where;
  String? _country; // the place's, for the suggested method
  LocationResult? _gps;
  City? _city;
  var _locating = false, _needPlace = false;
  var _query = '';
  List<City> _found = const [];

  CalcMethod? _method;
  Set<PrayerId> _kept = const {};

  CalcMethod get _suggested =>
      ref.read(locationServiceProvider).suggestedMethodFor(_country ?? '');

  bool get _arabic => Localizations.localeOf(context).languageCode == 'ar';

  void _go(_Page p) => setState(() {
    _page = p;
    _needPlace = false;
    _failed = false;
  });

  Future<void> _next() async {
    if (_busy) return;
    if (_page == _Page.location && _where == null) {
      return setState(() => _needPlace = true);
    }
    _busy = true;
    try {
      await _save(ref.read(settingsRepositoryProvider));
    } catch (e) {
      debugPrint('Mizan: onboarding could not save: $e');
      if (mounted) setState(() => _failed = true);
      return;
    } finally {
      _busy = false;
    }
    if (mounted && _page != _Page.honest) _go(_Page.values[_page.index + 1]);
  }

  /// The page's own answer. Commitments, habits and the rest are saved by
  /// their own screens.
  Future<void> _save(SettingsRepository s) async {
    switch (_page) {
      case _Page.language:
        await s.saveLanguageCode(Localizations.localeOf(context).languageCode);
      case _Page.location:
        final (geo, label) = _where!;
        await s.saveLocation(geo, cityLabel: label);
      case _Page.method:
        final m = _method ?? _suggested;
        await s.savePrayerSettings(
          (await s.prayerSettings())?.copyWith(method: m) ??
              PrayerSettings.defaults(method: m),
        );
      case _Page.prayers:
        await s.saveKeptPrayers(_kept);
      case _Page.honest:
        final items = await ref.read(itemRepositoryProvider).loadAll();
        final scheduler = items.values.any((h) => needsAlerts(h.latest))
            ? ref.read(notificationSchedulerProvider)
            : null;
        await s.setOnboardingDone();
        // A critical dose or a reminded task added here: notifications are
        // asked for now, on Now, its first need outside onboarding.
        if (scheduler != null) unawaited(scheduler.ensurePermission());
      case _Page.commitments || _Page.habits || _Page.extras:
    }
  }

  Future<void> _useLocation() async {
    if (_locating) return;
    setState(() {
      _locating = true;
      _needPlace = false;
    });
    final svc = ref.read(locationServiceProvider);
    final r = await svc.fromDevice();
    final near = r is Located ? await svc.nearest(r.location) : null;
    if (!mounted) return;
    setState(() {
      _locating = false;
      _gps = r;
      if (r is Located) {
        // Follows the phone: no city label.
        _where = (r.location, null);
        _city = null;
        _country = near?.countryCode;
        _method = null;
      }
    });
  }

  Future<void> _search(String q) async {
    _query = q;
    final found = await ref.read(locationServiceProvider).search(q, limit: 8);
    if (mounted && q == _query) setState(() => _found = found);
  }

  String _name(City c) => _arabic ? c.arabicName ?? c.name : c.name;

  void _pick(City c) => setState(() {
    _where = (GeoLocation(c.lat, c.lng, c.tzName), _name(c));
    _city = c;
    _gps = null;
    _country = c.countryCode;
    _method = null;
    _needPlace = false;
  });

  /// The items of [kinds] added so far, by name.
  List<Item> _added(Set<ItemKind> kinds) => [
    for (final h in ref.watch(itemsProvider).value?.values ?? <ItemHistory>[])
      if (kinds.contains(h.latest.kind) && !h.latest.archived) h.latest,
  ]..sort((a, b) => a.name.compareTo(b.name));

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), t = look.t, l = context.l10n;
    Widget hint(String v) => look.text(v, t.body, color: look.muted);
    Widget section(String v) => Padding(
      padding: EdgeInsetsDirectional.only(top: t.space(5), bottom: t.space(1)),
      child: look.text(v, t.secondary, weight: FontWeight.w600),
    );

    final suggested = _suggested;
    final gpsLine = _locating
        ? l.locating
        : switch (_gps) {
            Located() => l.locationFound,
            Denied() || DeniedForever() => l.locationDenied,
            Unavailable() => l.locationUnavailable,
            null => null,
          };

    final (String title, List<Widget> body, String go) = switch (_page) {
      _Page.language => (
        l.onboardingLanguageTitle,
        [
          look.choices(
            [('ar', l.languageArabic), ('en', l.languageEnglish)],
            (c) => c == Localizations.localeOf(context).languageCode,
            (c) => ref.read(settingsRepositoryProvider).saveLanguageCode(c),
          ),
        ],
        l.next,
      ),
      _Page.location => (
        l.onboardingLocationTitle,
        [
          hint(l.onboardingLocationHint),
          look.gap(5),
          look.slab(
            l.useMyLocation,
            _useLocation,
            key: useLocationKey,
            sunk: _gps is Located,
          ),
          if (gpsLine != null) ...[look.gap(2), hint(gpsLine)],
          if (_gps is DeniedForever && !_locating)
            look.link(
              l.openSettings,
              () => ref.read(locationServiceProvider).openSettings(),
              key: openSettingsKey,
            ),
          look.gap(5),
          look.field(l.searchCity, _query, _search, key: citySearchKey),
          look.gap(3),
          if (_query.trim().isNotEmpty && _found.isEmpty) hint(l.noCityFound),
          look.choices(
            [
              for (final c in _found)
                (c, context.joinList([_name(c), c.countryCode])),
            ],
            (c) => c == _city,
            _pick,
          ),
          if (_needPlace) ...[look.gap(3), look.text(l.chooseLocation, t.body)],
        ],
        l.next,
      ),
      _Page.method => (
        l.onboardingMethodTitle,
        [
          hint(l.methodSuggested),
          look.gap(5),
          look.choices(
            [
              for (final m in [
                suggested,
                ...CalcMethod.values.where((m) => m != suggested),
              ])
                (m, l.calcMethod(m.name)),
            ],
            (m) => m == (_method ?? suggested),
            (m) => setState(() => _method = m),
          ),
        ],
        l.next,
      ),
      _Page.prayers => (
        l.keptPrayersTitle,
        [
          hint(l.keptPrayersHint),
          look.gap(5),
          look.choices(
            [for (final p in PrayerId.values) (p, context.prayerName(p))],
            _kept.contains,
            (p) => setState(
              () => _kept = _kept.contains(p)
                  ? (_kept.toSet()..remove(p))
                  : {..._kept, p},
            ),
          ),
        ],
        l.next,
      ),
      _Page.commitments => () {
        final axioms = _added({ItemKind.axiom});
        return (
          l.commitmentsTitle,
          [
            hint(l.commitmentsHint),
            for (final a in axioms) ...[
              look.gap(3),
              look.text(a.name, t.title),
            ],
            look.gap(5),
            look.slab(
              l.addCommitment,
              () => showAxiomEditor(context),
              key: addCommitmentKey,
            ),
          ],
          axioms.isEmpty ? l.skip : l.next,
        );
      }(),
      _Page.habits => () {
        final content = ref.watch(contentProvider).value;
        final enrolled = ref.watch(enrollmentsProvider).value ?? const {};
        final habits = _added({ItemKind.habit});
        final onPath = {for (final e in enrolled.values) e.pathId};
        return (
          l.habitsTitle,
          [
            hint(l.habitsHint),
            for (final h in habits) ...[
              look.gap(4),
              look.text(h.name, t.title),
              if (content != null)
                if ((enrolled[h.id], pathOf(content, enrolled[h.id], h)) case (
                  final e?,
                  final def?,
                ))
                  KeyedSubtree(
                    key: planKey(h.id),
                    child: hint(
                      planWords(
                        context,
                        def,
                        h,
                        e.floor,
                        ref.watch(itemsProvider).value ?? const {},
                      ),
                    ),
                  ),
            ],
            // One to three: past three, no more are offered here.
            if (content != null && habits.length < 3) ...[
              for (final (c, name) in [
                (HabitClass.worshipVoluntary, l.classWorship),
                (HabitClass.life, l.classLife),
              ]) ...[
                section(name),
                for (final p in content.paths.values)
                  if (p.habitClass == c && !onPath.contains(p.id))
                    look.row(
                      Glyph.frond,
                      context.pick(p.title),
                      () => Navigator.push(
                        context,
                        ClayRoute<void>(
                          context,
                          builder: (_) => EnrollScreen(p),
                        ),
                      ),
                      key: pathKey(p.id),
                    ),
              ],
              look.gap(5),
              look.row(
                Glyph.plus,
                l.ownHabit,
                () => addOwnHabit(context, ref),
                key: ownHabitKey,
              ),
            ],
          ],
          habits.isEmpty ? l.skip : l.next,
        );
      }(),
      _Page.extras => () {
        final added = _added({ItemKind.intake, ItemKind.task});
        Widget add(String label, ItemKind kind) => look.slab(
          label,
          () => showItemEditor(context, kind: kind, askAlerts: false),
        );
        return (
          l.extrasTitle,
          [
            hint(l.extrasHint),
            for (final i in added) ...[look.gap(3), look.text(i.name, t.title)],
            look.gap(5),
            add(l.kindIntake, ItemKind.intake),
            look.gap(2),
            add(l.kindTask, ItemKind.task),
          ],
          added.isEmpty ? l.skip : l.next,
        );
      }(),
      _Page.honest => (
        l.honestTitle,
        [
          look.text(l.honestHabits, t.title),
          look.gap(4),
          look.text(l.privacyLine, t.body),
        ],
        l.begin,
      ),
    };

    return PopScope(
      canPop: _page == _Page.language,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(_Page.values[_page.index - 1]);
      },
      child: WallScreen(
        children: [
          if (_page != _Page.language)
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: BackMark(),
            ),
          look.text(title, t.title, weight: FontWeight.w600),
          look.gap(4),
          ...body,
          if (_failed) ...[look.gap(3), look.text(l.errCannotSave, t.body)],
          look.gap(6),
          look.slab(go, _next, key: onboardingNextKey, accent: true),
        ],
      ),
    );
  }
}
