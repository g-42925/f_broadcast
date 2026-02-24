
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hydrated_riverpod/hydrated_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

import './home.dart';
import './login.dart';
import './providers/global_state.dart';

const int CURRENT_VERSION = 1; // naikkan setiap release

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageDirectory = await getApplicationDocumentsDirectory();

  final storage = await HydratedStorage.build(storageDirectory: storageDirectory);

	final prefs = await SharedPreferences.getInstance();
  final lastVersion = prefs.getInt('app_version') ?? 0;

  await Supabase.initialize(
    url: "https://vgbkdwivxidacojvcnbr.supabase.co", 
    anonKey: "sb_publishable_25TewwFEWm3n3W-L0Mzm-g_CQLq68Dm"
  );

	if (lastVersion < CURRENT_VERSION) {
    await storage.clear();     
		prefs.setInt('app_version', CURRENT_VERSION);
  }

  HydratedRiverpod.initialize(storage: storage);

	try {
    runApp(
      ProviderScope(
        child: MyApp()
      )
    );
  } 
	catch(e) {
    runApp(
      MaterialApp(
        home: Center(
          child: Text(
            'Terjadi kesalahan, silakan keluar dari aplikasi'
          )
        )
      )
    );
  }
}

class MyApp extends ConsumerStatefulWidget {
	const MyApp({super.key});
  @override ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp>{
	@override
  void initState() {
    super.initState();
  }

	Map<String, WidgetBuilder> createRoute(BuildContext context) {
    return {
      '/': (_) => MyHomePage(),
      '/login': (_) => LoginPage(),
    };	
  }

	@override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      routes: createRoute(context),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
    );
  }
}