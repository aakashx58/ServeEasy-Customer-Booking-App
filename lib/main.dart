import 'package:flutter/material.dart';
import 'app.dart';
import 'core/cache/local_cache.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cache = LocalCache();
  await cache.init();
  runApp(ServeEasyApp(cache: cache));
}
