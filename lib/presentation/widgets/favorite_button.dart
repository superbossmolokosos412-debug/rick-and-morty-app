import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_event.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_state.dart';

final class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    required this.character,
    this.useFilledTonal = false,
    super.key,
  });

  final Character? character;
  final bool useFilledTonal;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final target = character;

    return BlocSelector<FavoritesBloc, FavoritesState, bool>(
      selector: (FavoritesState state) =>
          target != null && state.isFavorite(target.id),
      builder: (BuildContext context, bool isFavorite) {
        final icon = AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return ScaleTransition(
              scale: Tween<double>(begin: 0.65, end: 1).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
              ),
              child: child,
            );
          },
          child: Icon(
            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            key: ValueKey<bool>(isFavorite),
            color:
                isFavorite ? colorScheme.error : colorScheme.onSurfaceVariant,
          ),
        );

        final tooltip =
            isFavorite ? 'Удалить из избранного' : 'Добавить в избранное';

        final VoidCallback? onPressed = target == null
            ? null
            : () {
                unawaited(HapticFeedback.lightImpact());
                context.read<FavoritesBloc>().add(FavoriteToggled(target));
              };

        const constraints = BoxConstraints(minWidth: 48, minHeight: 48);

        return Semantics(
          label: tooltip,
          button: true,
          enabled: target != null,
          child: useFilledTonal
              ? IconButton.filledTonal(
                  onPressed: onPressed,
                  tooltip: tooltip,
                  constraints: constraints,
                  icon: icon,
                )
              : IconButton(
                  onPressed: onPressed,
                  tooltip: tooltip,
                  constraints: constraints,
                  icon: icon,
                ),
        );
      },
    );
  }
}
