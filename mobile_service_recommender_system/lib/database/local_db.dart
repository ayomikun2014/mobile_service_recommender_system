import 'package:hive_flutter/hive_flutter.dart';



/// Hive box names and initialization for local persistence.

class LocalDb {

  LocalDb._();



  static const String settingsBox = 'settings_box';

  static const String cacheBox = 'cache_box';

  static const String recentSearchesBox = 'recent_searches_box';



  static bool _initialized = false;



  static bool get isInitialized => _initialized;



  static Future<void> init() async {

    if (_initialized) return;

    await Hive.initFlutter();

    await Hive.openBox<dynamic>(settingsBox);

    await Hive.openBox<dynamic>(cacheBox);

    await Hive.openBox<dynamic>(recentSearchesBox);

    _initialized = true;

  }



  static Box<dynamic> get settings => Hive.box<dynamic>(settingsBox);

  static Box<dynamic> get cache => Hive.box<dynamic>(cacheBox);

  static Box<dynamic> get recentSearches =>

      Hive.box<dynamic>(recentSearchesBox);

}

