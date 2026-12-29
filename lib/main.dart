import 'package:flutter/material.dart';

import 'app.dart';
import 'data/services/local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await LocalStore.open();
  runApp(TalabatApp(store: store));
}
