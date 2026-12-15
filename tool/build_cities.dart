// Dev tool, run once on the build machine, then tool/cities_arabic.dart (it
// adds the Arabic names); the output CSV is committed:
//   dart run tool/build_cities.dart
// City data © GeoNames, CC BY 4.0 (https://www.geonames.org).
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';

const _url = 'https://download.geonames.org/export/dump/cities15000.zip';

String _clean(String s) => s.replaceAll(',', ' ').replaceAll('"', '').trim();

Future<void> main() async {
  final client = HttpClient();
  final res = await (await client.getUrl(Uri.parse(_url))).close();
  final bytes = <int>[];
  await for (final c in res) {
    bytes.addAll(c);
  }
  client.close();
  final zip = ZipDecoder().decodeBytes(bytes);
  final file = zip.files.firstWhere((f) => f.name == 'cities15000.txt');
  final text = utf8.decode(file.content as List<int>);
  final rows = <List<String>>[];
  for (final line in text.split('\n')) {
    final f = line.split('\t');
    if (f.length < 18) continue;
    final name = _clean(f[1]);
    final ascii = _clean(f[2]);
    if (name.isEmpty || f[8].isEmpty || f[17].isEmpty) continue;
    rows.add([
      name,
      f[8],
      f[4],
      f[5],
      f[17],
      f[14],
      ascii == name ? '' : ascii,
    ]);
  }
  rows.sort((a, b) => a[0].compareTo(b[0]));
  final out = StringBuffer('name,country,lat,lng,tz,population,ascii\n');
  for (final r in rows) {
    out.writeln(r.join(','));
  }
  File('assets/cities/cities.csv').writeAsStringSync(out.toString());
  stdout.writeln('wrote ${rows.length} cities');
}
