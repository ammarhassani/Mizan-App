import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n_ext.dart';
import '../../design/look.dart';
import '../onboarding/location_picker.dart';
import '../wall.dart';
import 'settings_screen.dart' show saveAndReplan;

const locationSaveKey = ValueKey('location-save');

/// Where prayer times are worked out, changed after onboarding (spec §6.4,
/// §6.17): onboarding's own place picker, then Save, which re-plans the
/// notifications. The calculation method stays as chosen; Prayer settings
/// change it.
class LocationScreen extends ConsumerStatefulWidget {
  const LocationScreen({super.key});

  @override
  ConsumerState<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends ConsumerState<LocationScreen> {
  PickedPlace? _place;
  var _needPlace = false;

  Future<void> _save() async {
    final p = _place;
    if (p == null) return setState(() => _needPlace = true);
    await saveAndReplan(
      ref,
      (s) => s.saveLocation(p.where, cityLabel: p.label),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), t = look.t, l = context.l10n;
    return WallScreen(
      children: [
        look.text(l.onboardingLocationTitle, t.title, weight: FontWeight.w600),
        look.gap(4),
        LocationPicker(
          onPicked: (p) => setState(() {
            _place = p;
            _needPlace = false;
          }),
        ),
        if (_needPlace) ...[look.gap(3), look.text(l.chooseLocation, t.body)],
        look.gap(6),
        look.slab(l.save, _save, key: locationSaveKey, accent: true),
      ],
    );
  }
}
