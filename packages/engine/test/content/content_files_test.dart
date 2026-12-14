import 'dart:convert';
import 'dart:io';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

void main() {
  test('every path content file parses, validates and has both languages', () {
    final files = Directory('../../assets/content/paths')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList();
    expect(files, isNotEmpty);
    for (final f in files) {
      final def = PathDef.fromJson(
        (jsonDecode(f.readAsStringSync()) as Map).cast(),
      );
      expect(def.validate(), isEmpty, reason: f.path);
      expect(f.uri.pathSegments.last, '${def.id}.json');
      for (final t in [
        def.title,
        for (final r in def.rungs) ...[
          r.title,
          for (final s in r.steps) s.title,
        ],
      ]) {
        expect(t['en'], isNotEmpty, reason: '${f.path}: $t');
        expect(t['ar'], isNotEmpty, reason: '${f.path}: $t');
      }
    }
  });

  test('season content files parse and validate', () {
    final files = Directory('../../assets/content/seasons')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList();
    expect(files, isNotEmpty);
    final pack = SeasonPack.fromJsonList([
      for (final f in files)
        for (final j in jsonDecode(f.readAsStringSync()) as List)
          (j as Map).cast<String, Object?>(),
    ]);
    expect(pack.cards, isNotEmpty);
    expect(pack.validate(), isEmpty);
  });

  test('the prototype\'s season content is byte-identical', () {
    for (final f in Directory('../../assets/content/seasons').listSync()) {
      final name = f.uri.pathSegments.last;
      expect(
        File('../../prototype/assets/content/seasons/$name').readAsBytesSync(),
        (f as File).readAsBytesSync(),
        reason: name,
      );
    }
  });

  test('scholar-check fixes are in the seed cards (D6, D7)', () {
    final cards = {
      for (final n in ['weekly', 'monthly', 'annual'])
        for (final j
            in jsonDecode(
                  File(
                    '../../assets/content/seasons/$n.json',
                  ).readAsStringSync(),
                )
                as List)
          (j as Map)['id']: SeasonCardDef.fromJson(j.cast()),
    };
    final kahf = cards['kahf_friday']!;
    expect(kahf.references, [
      'Mishkat al-Masabih 2175',
      "Ibn Baz, Majmu' al-Fatawa 12/415",
    ]);
    expect(kahf.body, {
      'en': 'Any time on Friday, until sunset.',
      'ar': 'في أي وقت من يوم الجمعة إلى غروب الشمس.',
    });
    expect(kahf.untilMaghrib, isTrue);
    expect(cards['new_moon']!.references, ['Quran 2:189']);
    expect(cards['new_moon']!.body, isNull);
    expect(cards['ramadan_fast']!.references, ['Quran 2:183', 'Quran 2:185']);
    expect(cards['eid_taper']!.references, ['Bukhari 6464']);
    expect(cards['eid_taper']!.body, {
      'en': 'Keep one Ramadan habit going, even if small.',
      'ar': 'حافظ على عمل واحد من أعمال رمضان ولو كان قليلًا.',
    });
    expect(cards['shawwal_six']!.body, {
      'en':
          'Make up any Ramadan days you owe first, then fast the six — in a '
          'row or apart, any days of Shawwal after Eid.',
      'ar':
          'ابدأ بقضاء ما عليك من أيام رمضان إن وُجد، ثم صم الستّ متتابعة أو '
          'متفرقة في أي أيام شوال بعد العيد.',
    });
    expect(cards['arafah']!.body, {
      'en': 'For those not on Hajj. Pilgrims at Arafah do not fast this day.',
      'ar': 'لغير الحاج؛ أما الحاج فلا يصوم يوم عرفة.',
    });
    final ashura = cards['ashura']!;
    expect(ashura.title, {
      'en': 'Fast Ashura with a day before or after',
      'ar': 'صيام عاشوراء ويومٍ قبله أو بعده',
    });
    expect((ashura.trigger as HijriDaysTrigger).days, [9, 10]);
    final dhulHijjah = cards['dhul_hijjah_ten']!;
    expect(dhulHijjah.scholarsDiffer, isFalse);
    expect(dhulHijjah.references, ['Bukhari 969', 'Abu Dawud 2437']);
    // No card states a reward as certain or counts deeds (red line 3).
    for (final c in cards.values) {
      for (final t in [...c.title.values, ...?c.body?.values]) {
        expect(
          t,
          isNot(
            matches(
              RegExp('hasanat|accepted|reward|points', caseSensitive: false),
            ),
          ),
        );
      }
    }
  });
}
