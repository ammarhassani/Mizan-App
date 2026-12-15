// Dev tool, run once on the build machine after build_cities.dart; the
// output CSV is committed (the app itself never goes online):
//   dart run tool/cities_arabic.dart
// Adds an `arabic` column to assets/cities/cities.csv: each city's Arabic
// name from GeoNames alternateNamesV2 (isolanguage=ar), matched to the CSV
// through cities15000's ids by country and coordinates.
// City data © GeoNames, CC BY 4.0 (https://www.geonames.org).
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';

const _dump = 'https://download.geonames.org/export/dump';
const _csv = 'assets/cities/cities.csv';

String _clean(String s) => s.replaceAll(',', ' ').replaceAll('"', '').trim();

Future<File> _download(String url, File to) async {
  final client = HttpClient();
  try {
    final res = await (await client.getUrl(Uri.parse(url))).close();
    if (res.statusCode != 200) throw HttpException('${res.statusCode}: $url');
    await res.pipe(to.openWrite());
    return to;
  } finally {
    client.close();
  }
}

Future<void> main() async {
  final tmp = Directory.systemTemp.createTempSync('mizan_cities');
  try {
    // Country and coordinates, as build_cities.dart wrote them, to id.
    stdout.writeln('cities15000…');
    final zip = ZipDecoder().decodeBytes(
      (await _download(
        '$_dump/cities15000.zip',
        File('${tmp.path}/c.zip'),
      )).readAsBytesSync(),
    );
    final ids = <String, String>{};
    final cities = utf8.decode(
      zip.files.firstWhere((f) => f.name == 'cities15000.txt').content,
    );
    for (final line in cities.split('\n')) {
      final f = line.split('\t');
      if (f.length < 18) continue;
      ids['${f[8]},${f[4]},${f[5]}'] = f[0];
    }

    final lines = File(_csv).readAsLinesSync();
    final rows = [
      for (final line in lines.skip(1))
        if (line.trim().isNotEmpty) line.split(','),
    ];
    final want = {for (final f in rows) ?ids['${f[1]},${f[2]},${f[3]}']};

    // ~200 MB: streamed to disk, unzipped to disk, read line by line.
    stdout.writeln('alternateNamesV2 (about 200 MB)…');
    final alt = await _download(
      '$_dump/alternateNamesV2.zip',
      File('${tmp.path}/alt.zip'),
    );
    await extractFileToDisk(alt.path, tmp.path);
    // Preferred over not, full over short; never colloquial or historic.
    final best = <String, (int, String)>{};
    await for (final line in File(
      '${tmp.path}/alternateNamesV2.txt',
    ).openRead().transform(utf8.decoder).transform(const LineSplitter())) {
      final f = line.split('\t');
      if (f.length < 8 || f[2] != 'ar' || !want.contains(f[1])) continue;
      if (f[6] == '1' || f[7] == '1') continue;
      final name = _clean(f[3]);
      if (name.isEmpty) continue;
      final rank = (f[4] == '1' ? 0 : 2) + (f[5] == '1' ? 1 : 0);
      if (best[f[1]] case (final r, _) when r <= rank) continue;
      best[f[1]] = (rank, name);
    }

    final out = StringBuffer(
      'name,country,lat,lng,tz,population,ascii,arabic\n',
    );
    var named = 0;
    for (final f in rows) {
      final ar = best[ids['${f[1]},${f[2]},${f[3]}']]?.$2 ?? '';
      if (ar.isNotEmpty) named++;
      out.writeln([...f.take(6), f.length > 6 ? f[6] : '', ar].join(','));
    }
    File(_csv).writeAsStringSync(out.toString());
    stdout.writeln('${rows.length} cities, $named with an Arabic name');
  } finally {
    tmp.deleteSync(recursive: true);
  }
}
