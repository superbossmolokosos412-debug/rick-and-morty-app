import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_state.dart';
import 'package:rick_and_morty_app/presentation/pages/characters_list_page.dart';
import 'package:rick_and_morty_app/presentation/pages/favorites_page.dart';
import 'package:rick_and_morty_app/presentation/theme/app_theme.dart';
import 'package:rick_and_morty_app/presentation/widgets/favorites_error_snackbars.dart';

final class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _selectedIndex = 0;
  final ValueNotifier<int> _visibleTab = ValueNotifier<int>(0);

  @override
  void dispose() {
    _visibleTab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemUiOverlayStyle,
      child: FavoritesErrorSnackbars(
        child: Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: <Widget>[
              const CharactersListPage(),
              FavoritesPage(visibleTab: _visibleTab),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              setState(() => _selectedIndex = index);
              _visibleTab.value = index;
            },
            destinations: const <Widget>[
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore_rounded),
                label: 'Персонажи',
              ),
              NavigationDestination(
                icon: _FavoritesBadgeIcon(
                  icon: Icon(Icons.favorite_border_rounded),
                ),
                selectedIcon: _FavoritesBadgeIcon(
                  icon: Icon(Icons.favorite_rounded),
                ),
                label: 'Избранное',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _FavoritesBadgeIcon extends StatelessWidget {
  const _FavoritesBadgeIcon({required this.icon});

  final Icon icon;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<FavoritesBloc, FavoritesState, int>(
      selector: (FavoritesState state) => state.items.length,
      builder: (BuildContext context, int count) {
        return Badge.count(
          count: count,
          isLabelVisible: count > 0,
          child: icon,
        );
      },
    );
  }
}
