import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rick_and_morty_app/app.dart';
import 'package:rick_and_morty_app/data/network/dio_client.dart';
import 'package:rick_and_morty_app/presentation/blocs/app_bloc_observer.dart';
import 'package:rick_and_morty_app/presentation/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(AppTheme.systemUiOverlayStyle);

  if (kDebugMode) {
    Bloc.observer = const AppBlocObserver();
  }

  final prefs = SharedPreferencesAsync();
  final dio = DioClient.create(enableLogging: kDebugMode);

  runApp(
    RickAndMortyApp(
      dio: dio,
      prefs: prefs,
    ),
  );
}
