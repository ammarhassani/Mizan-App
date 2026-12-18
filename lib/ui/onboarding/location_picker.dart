import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../design/look.dart';
import '../../services/location_service.dart';

const useLocationKey = ValueKey('useLocation');
const openSettingsKey = ValueKey('openSettings');
const citySearchKey = ValueKey('citySearch');

/// A place picked: where, its city label (null: it follows the phone), and
/// its country code, for the suggested calculation method.
typedef PickedPlace = ({GeoLocation where, String? label, String? country});

/// Where prayer times are worked out (spec §6.4): the phone's location,
/// asked for only on that choice, or a city typed in Arabic or Latin from
/// the bundled list. Onboarding's location page and Settings' Location
/// both show it; [onPicked] tells each choice. [initial], a place already
/// chosen (onboarding's Back), shows chosen.
class LocationPicker extends ConsumerStatefulWidget {
  const LocationPicker({super.key, required this.onPicked, this.initial});
  final ValueChanged<PickedPlace> onPicked;
  final PickedPlace? initial;

  @override
  ConsumerState<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends ConsumerState<LocationPicker> {
  LocationResult? _gps;
  City? _city;
  var _locating = false;
  var _query = '';
  List<City> _found = const [];

  @override
  void initState() {
    super.initState();
    if (widget.initial case final p?) {
      if (p.label case final label?) {
        // The city as picked, its name as shown then.
        _city = City(
          label,
          p.country ?? '',
          p.where.lat,
          p.where.lng,
          p.where.tzName,
          label,
        );
        _found = [_city!];
        _query = label;
      } else {
        _gps = Located(p.where);
      }
    }
  }

  bool get _arabic => Localizations.localeOf(context).languageCode == 'ar';
  String _name(City c) => _arabic ? c.arabicName ?? c.name : c.name;

  Future<void> _useLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    final svc = ref.read(locationServiceProvider);
    final r = await svc.fromDevice();
    final near = r is Located ? await svc.nearest(r.location) : null;
    if (!mounted) return;
    setState(() {
      _locating = false;
      _gps = r;
      if (r is Located) _city = null;
    });
    // Follows the phone: no city label.
    if (r is Located) {
      widget.onPicked((
        where: r.location,
        label: null,
        country: near?.countryCode,
      ));
    }
  }

  Future<void> _search(String q) async {
    _query = q;
    final found = await ref.read(locationServiceProvider).search(q, limit: 8);
    if (mounted && q == _query) setState(() => _found = found);
  }

  void _pick(City c) {
    setState(() {
      _city = c;
      _gps = null;
    });
    widget.onPicked((
      where: GeoLocation(c.lat, c.lng, c.tzName),
      label: _name(c),
      country: c.countryCode,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), t = look.t, l = context.l10n;
    Widget hint(String v) => look.text(v, t.body, color: look.muted);
    final gpsLine = _locating
        ? l.locating
        : switch (_gps) {
            Located() => l.locationFound,
            Denied() || DeniedForever() => l.locationDenied,
            Unavailable() => l.locationUnavailable,
            null => null,
          };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
      ],
    );
  }
}
