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
    // The morning's takbir is folded in: one Eid card on the morning.
    expect(cards['eid_taper']!.references, [
      'Ibn Baz, fatwa 11941',
      'Bukhari 6464',
    ]);
    expect(cards['eid_taper']!.body, {
      'en':
          'Say the takbir until the Eid khutbah ends, then keep one Ramadan '
          'habit going, even if small.',
      'ar':
          'كبِّر حتى تنتهي خطبة العيد، ثم حافظ على عمل واحد من أعمال رمضان '
          'ولو كان قليلًا.',
    });
    // The takbir starts at sunset on the eve (Ibn Baz, fatwa 11941).
    final takbir = cards['eid_fitr']!;
    expect(takbir.night, isTrue);
    expect(takbir.references, ['Ibn Baz, fatwa 11941', 'Ibn Baz, fatwa 15812']);
    final jumuah = cards['jumuah']!;
    expect(jumuah.title, {'en': "Friday du'a", 'ar': 'الدعاء يوم الجمعة'});
    expect(
      jumuah.body!['ar'],
      startsWith('أكثِر من الدعاء يوم الجمعة، ولا سيما بعد العصر'),
    );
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

  group('content validator', () {
    const root = '../../assets/content';
    final shame = RegExp(
      r"\b(late|overdue|missed out|don't break|at risk)\b|متأخر|فاتك|لا تقطع|تأخرت|خسرت",
      caseSensitive: false,
    );
    final arabic = RegExp('[\u0621-\u064A]');
    final allowedUrl = RegExp(
      r'https://(old\.)?(binbaz\.org\.sa|binothaimeen\.net|alifta\.gov\.sa)/',
    );
    final ledger = [
      for (final l in File(
        '../../Docs/fiqh/content-sources.md',
      ).readAsLinesSync())
        if (l.startsWith('|'))
          (ref: l.split('|')[1].trim(), ok: allowedUrl.hasMatch(l)),
    ];

    Object? read(File f) => jsonDecode(f.readAsStringSync());
    List<File> files(String dir) => Directory('$root/$dir')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList();

    void checkText(Map t, String where) {
      for (final k in ['en', 'ar']) {
        expect(t[k], isA<String>(), reason: '$where: $t');
        expect((t[k] as String).trim(), isNotEmpty, reason: '$where: $t');
      }
      expect(arabic.hasMatch(t['ar'] as String), isTrue, reason: '$where: $t');
      // U+066C, the Arabic thousands separator, is not mapped by the app's
      // digit setting: spell the number out.
      expect(t['ar'], isNot(contains('\u066C')), reason: '$where: $t');
      for (final v in t.values) {
        expect(shame.hasMatch(v as String), isFalse, reason: '$where: $v');
      }
    }

    /// Every `title`/`body` and every `{en, ar}` map, anywhere in [n].
    void walk(Object? n, String where) {
      if (n is Map) {
        for (final k in ['title', 'body']) {
          if (n.containsKey(k)) expect(n[k], isMap, reason: '$where $k');
        }
        if (n.containsKey('en') || n.containsKey('ar')) checkText(n, where);
        for (final v in n.values) {
          walk(v, where);
        }
      } else if (n is List) {
        for (final v in n) {
          walk(v, where);
        }
      }
    }

    void checkReview(Map m, bool worship, String where) {
      final r = m['x-review'];
      expect(r, isA<List>(), reason: '$where needs an x-review list');
      expect(r, contains('native-arabic'), reason: where);
      if (worship) expect(r, contains('scholar'), reason: where);
    }

    /// Every reference in [refs] without an allowed-scholar ledger row.
    List<String> refErrors(Iterable refs, String where) => [
      for (final r in refs)
        if (!ledger.any((l) => l.ref == r && l.ok))
          '$where: "$r" has no allowed-scholar row in content-sources.md',
    ];

    void checkRefs(Map m, String where) =>
        expect(refErrors(m['references'] as List? ?? const [], where), isEmpty);

    final paths = {
      for (final f in files('paths')) (read(f) as Map)['id']: read(f) as Map,
    };

    /// A preset's `pathId` must name a path. A worship preset (tagged
    /// prayer, fast or quran, or worshipVoluntary) inherits its path's
    /// references; without a path it needs its own; every one is in the
    /// ledger.
    List<String> presetErrors(Map p, String where) {
      final tags = ((p['tags'] as List?) ?? const []).cast<String>();
      final worship =
          p['habitClass'] == 'worshipVoluntary' ||
          tags.any(const {'prayer', 'fast', 'quran'}.contains);
      final path = paths[p['pathId']];
      if (p['pathId'] != null && path == null) {
        return ['$where: unknown pathId ${p['pathId']}'];
      }
      if (!worship) return const [];
      final refs = [
        ...?path?['references'] as List?,
        ...?p['references'] as List?,
      ];
      return [
        if (refs.isEmpty) '$where: a worship preset needs a path or references',
        ...refErrors(refs, where),
      ];
    }

    test('paths', () {
      for (final f in files('paths')) {
        final m = read(f) as Map;
        walk(m, f.path);
        final worship = m['habitClass'] == 'worshipVoluntary';
        checkReview(m, worship, f.path);
        if (worship) checkRefs(m, f.path);
      }
    });

    test('seasons: every card is worship content', () {
      for (final f in files('seasons')) {
        for (final c in (read(f) as List).cast<Map>()) {
          walk(c, '${f.path} ${c['id']}');
          checkReview(c, true, '${f.path} ${c['id']}');
          checkRefs(c, '${f.path} ${c['id']}');
        }
      }
    });

    test('presets', () {
      for (final f in files('presets')) {
        final m = read(f) as Map;
        walk(m, f.path);
        for (final p in (m['presets'] as List).cast<Map>()) {
          final where = '${f.path} ${p['id']}';
          final tags = ((p['tags'] as List?) ?? const []).cast<String>();
          final worship =
              p['habitClass'] == 'worshipVoluntary' ||
              tags.any(const {'prayer', 'fast', 'quran'}.contains);
          checkReview(p, worship, where);
          expect(presetErrors(p, where), isEmpty);
        }
      }
    });

    test('the preset check bites (Task 1 carry)', () {
      const base = {
        'id': 'x',
        'habitClass': 'worshipVoluntary',
        'tags': ['prayer'],
      };
      expect(
        presetErrors({
          ...base,
          'references': ['Bukhari 99999'],
        }, 'x'),
        isNotEmpty,
      );
      expect(presetErrors(base, 'x'), isNotEmpty);
      expect(presetErrors({...base, 'pathId': 'nope'}, 'x'), isNotEmpty);
      expect(
        presetErrors({
          ...base,
          'references': ['Muslim 728'],
        }, 'x'),
        isEmpty,
      );
      expect(presetErrors({...base, 'pathId': 'rawatib'}, 'x'), isEmpty);
    });

    test('copy', () {
      for (final f in files('copy')) {
        final m = read(f) as Map;
        walk(m, f.path);
        checkReview(m, false, f.path);
      }
    });

    test('preset and copy files parse and validate', () {
      Map<String, Object?> j(String p) =>
          (read(File('$root/$p.json')) as Map).cast();
      final presets = PresetPack.fromJson(
        j('presets/intake'),
        j('presets/habits'),
        j('presets/tasks'),
      );
      expect(presets.validate(), isEmpty);
      final copy = CopyPack.fromJson({
        for (final n in ['notifications', 'facts', 'paths', 'seasons'])
          n: j('copy/$n'),
      });
      expect(copy.validate(), isEmpty);
    });

    test('each ledger reference has one row', () {
      final refs = [for (final l in ledger.skip(2)) l.ref];
      expect([
        for (final r in refs.toSet())
          if (refs.where((x) => x == r).length > 1) r,
      ], isEmpty);
    });

    test('the Arabic check wants a letter, not a digit or mark', () {
      for (final s in ['٣', '١٬٠٠٠', '؟', 'ﷺ']) {
        expect(arabic.hasMatch(s), isFalse, reason: s);
      }
      expect(arabic.hasMatch('٣ آيات'), isTrue);
    });

    test('the shame list catches its words', () {
      for (final s in ['You are late', 'Overdue', "Don't break it", 'متأخر']) {
        expect(shame.hasMatch(s), isTrue, reason: s);
      }
    });
  });
}
