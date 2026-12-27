import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_state.dart';
import 'package:rick_and_morty_app/presentation/utils/app_exception_message.dart';

final class FavoritesErrorSnackbars extends StatelessWidget {
  const FavoritesErrorSnackbars({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<FavoritesBloc, FavoritesState>(
      listenWhen: (FavoritesState previous, FavoritesState current) =>
          previous.actionErrorNonce != current.actionErrorNonce &&
          current.actionError != null,
      listener: (BuildContext context, FavoritesState state) {
        final error = state.actionError;
        if (error != null && context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(error.toUiMessage())),
            );
        }
      },
      child: child,
    );
  }
}
