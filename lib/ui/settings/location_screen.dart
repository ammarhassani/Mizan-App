import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../design/look.dart';
import '../onboarding/location_picker.dart';
import '../wall.dart';
import 'settings_screen.dart' show editPrayer, saveAndReplan;

const locationSaveKey = ValueKey('location-save');
const suggestMethodKey = ValueKey('location-suggest-method');

/// Where prayer times are worked out, changed after onboarding (spec §6.4,
/// §6.17): the place saved now, onboarding's own place picker, then Save,
/// which re-plans the notifications; a failed save stays here with one
/// line. The calculation method stays as chosen: when the new place
/// suggests another, one quiet link offers it, and only its tap switches.
class LocationScreen extends ConsumerStatefulWidget {
  const LocationScreen({super.key});

  @override
  ConsumerState<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends ConsumerState<LocationScreen> {
  PickedPlace? _place;
  var _needPlace = false, _failed = false;

  /// The saved city, or null when the place follows the phone.
  late final _savedCity = ref.read(settingsRepositoryProvider).cityLabel();

  Future<void> _save() async {
    final p = _place;
    if (p == null) return setState(() => _needPlace = true);
    final saved = await saveAndReplan(
      ref,
      (s) => s.saveLocation(p.where, cityLabel: p.label),
    );
    if (!mounted) return;
    if (saved) return Navigator.pop(context);
    setState(() => _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), t = look.t, l = context.l10n;
    // The clock exists only once a place is saved.
    final inUse = ref.watch(dayClockProvider).value?.settings.method;
    final country = _place?.country;
    final suggested = country == null
        ? null
        : ref.read(locationServiceProvider).suggestedMethodFor(country);
    return WallScreen(
      children: [
        look.text(l.onboardingLocationTitle, t.title, weight: FontWeight.w600),
        if (inUse != null)
          FutureBuilder(
            future: _savedCity,
            builder: (context, s) =>
                s.connectionState == ConnectionState.done && !s.hasError
                ? Padding(
                    padding: EdgeInsetsDirectional.only(top: t.space(2)),
                    child: look.text(
                      l.labelled(l.savedPlace, s.data ?? l.phonePlace),
                      t.body,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        look.gap(4),
        LocationPicker(
          onPicked: (p) => setState(() {
            _place = p;
            _needPlace = false;
            _failed = false;
          }),
        ),
        if (_needPlace) ...[look.gap(3), look.text(l.chooseLocation, t.body)],
        if (suggested != null && inUse != null && suggested != inUse) ...[
          look.gap(3),
          look.link(
            l.useSuggestedMethod(l.calcMethod(suggested.name)),
            () => editPrayer(ref, (s) => s.copyWith(method: suggested)),
            key: suggestMethodKey,
          ),
        ],
        if (_failed) ...[look.gap(3), look.text(l.errCannotSave, t.body)],
        look.gap(6),
        look.slab(l.save, _save, key: locationSaveKey, accent: true),
      ],
    );
  }
}
