import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rick_and_morty_app/data/datasources/character_remote_data_source.dart';
import 'package:rick_and_morty_app/data/datasources/favorites_local_data_source.dart';
import 'package:rick_and_morty_app/data/repositories/character_repository_impl.dart';
import 'package:rick_and_morty_app/data/repositories/favorites_repository_impl.dart';
import 'package:rick_and_morty_app/domain/repositories/character_repository.dart';
import 'package:rick_and_morty_app/domain/repositories/favorites_repository.dart';
import 'package:rick_and_morty_app/domain/usecases/add_favorite.dart';
import 'package:rick_and_morty_app/domain/usecases/get_character_detail.dart';
import 'package:rick_and_morty_app/domain/usecases/get_characters.dart';
import 'package:rick_and_morty_app/domain/usecases/get_favorites.dart';
import 'package:rick_and_morty_app/domain/usecases/remove_favorite.dart';
import 'package:rick_and_morty_app/presentation/blocs/characters/characters_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/characters/characters_event.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_event.dart';
import 'package:rick_and_morty_app/presentation/pages/main_shell_page.dart';
import 'package:rick_and_morty_app/presentation/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class RickAndMortyApp extends StatelessWidget {
  const RickAndMortyApp({
    required this.dio,
    required this.prefs,
    super.key,
  });

  final Dio dio;
  final SharedPreferencesAsync prefs;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: <RepositoryProvider<dynamic>>[
        RepositoryProvider<CharacterRepository>(
          create: (BuildContext context) => CharacterRepositoryImpl(
            CharacterRemoteDataSourceImpl(dio),
          ),
        ),
        RepositoryProvider<FavoritesRepository>(
          create: (BuildContext context) => FavoritesRepositoryImpl(
            FavoritesLocalDataSourceImpl(prefs),
          ),
        ),
        RepositoryProvider<GetCharacters>(
          create: (BuildContext context) => GetCharacters(
            context.read<CharacterRepository>(),
          ),
        ),
        RepositoryProvider<GetCharacterDetail>(
          create: (BuildContext context) => GetCharacterDetail(
            context.read<CharacterRepository>(),
          ),
        ),
        RepositoryProvider<GetFavorites>(
          create: (BuildContext context) => GetFavorites(
            context.read<FavoritesRepository>(),
          ),
        ),
        RepositoryProvider<AddFavorite>(
          create: (BuildContext context) => AddFavorite(
            context.read<FavoritesRepository>(),
          ),
        ),
        RepositoryProvider<RemoveFavorite>(
          create: (BuildContext context) => RemoveFavorite(
            context.read<FavoritesRepository>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<FavoritesBloc>(
            create: (BuildContext context) => FavoritesBloc(
              getFavorites: context.read<GetFavorites>(),
              addFavorite: context.read<AddFavorite>(),
              removeFavorite: context.read<RemoveFavorite>(),
            )..add(const FavoritesStarted()),
          ),
          BlocProvider<CharactersBloc>(
            create: (BuildContext context) => CharactersBloc(
              getCharacters: context.read<GetCharacters>(),
            )..add(const CharactersStarted()),
          ),
        ],
        child: MaterialApp(
          title: 'Rick & Morty Characters',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          home: const MainShellPage(),
        ),
      ),
    );
  }
}
