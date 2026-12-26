import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'app/profile_controller.dart';
import 'core/theme/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The sky scene and the compass are both made for an upright phone.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await initializeDateFormatting();
  final settings = await AppController.create();
  final profile = await ProfileController.load();
  runApp(PraylyApp(settings: settings, profile: profile));
}
