import 'package:flutter/widgets.dart';

import 'ui/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await launch(runApp);
}
