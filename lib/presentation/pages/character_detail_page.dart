import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rick_and_morty_app/domain/entities/character.dart';
import 'package:rick_and_morty_app/domain/usecases/get_character_detail.dart';
import 'package:rick_and_morty_app/presentation/blocs/character_detail/character_detail_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/character_detail/character_detail_event.dart';
import 'package:rick_and_morty_app/presentation/blocs/character_detail/character_detail_state.dart';
import 'package:rick_and_morty_app/presentation/utils/app_exception_message.dart';
import 'package:rick_and_morty_app/presentation/utils/character_formatters.dart';
import 'package:rick_and_morty_app/presentation/widgets/character_avatar.dart';
import 'package:rick_and_morty_app/presentation/widgets/error_state_view.dart';
import 'package:rick_and_morty_app/presentation/widgets/favorite_button.dart';
import 'package:rick_and_morty_app/presentation/widgets/info_row_tile.dart';
import 'package:rick_and_morty_app/presentation/widgets/offline_banner.dart';
import 'package:rick_and_morty_app/presentation/widgets/status_badge.dart';

final class CharacterDetailPage extends StatelessWidget {
  const CharacterDetailPage({
    required this.characterId,
    required this.heroTag,
    this.previewCharacter,
    super.key,
  });

  final int characterId;
  final String heroTag;
  final Character? previewCharacter;

  static Future<void> open(
    BuildContext context, {
    required int characterId,
    required String heroTag,
    Character? previewCharacter,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => CharacterDetailPage(
          characterId: characterId,
          heroTag: heroTag,
          previewCharacter: previewCharacter,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CharacterDetailBloc>(
      create: (BuildContext context) => CharacterDetailBloc(
        getCharacterDetail: context.read<GetCharacterDetail>(),
        previewCharacter: previewCharacter,
      )..add(CharacterDetailRequested(characterId)),
      child: _CharacterDetailView(
        characterId: characterId,
        heroTag: heroTag,
      ),
    );
  }
}

final class _CharacterDetailView extends StatelessWidget {
  const _CharacterDetailView({
    required this.characterId,
    required this.heroTag,
  });

  final int characterId;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: BlocBuilder<CharacterDetailBloc, CharacterDetailState>(
        builder: (BuildContext context, CharacterDetailState state) {
          final character = state.character;

          if (state.status == CharacterDetailStatus.failure ||
              (state.status == CharacterDetailStatus.loading &&
                  character == null)) {
            return SafeArea(
              child: Column(
                children: <Widget>[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: IconButton.filledTonal(
                        onPressed: () =>
                            unawaited(Navigator.of(context).maybePop()),
                        tooltip: 'Назад',
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                    ),
                  ),
                  Expanded(
                    child: state.status == CharacterDetailStatus.loading
                        ? const Center(child: CircularProgressIndicator())
                        : ErrorStateView(
                            message: state.error?.toUiMessage() ??
                                'Не удалось загрузить персонажа.',
                            onRetry: () => context
                                .read<CharacterDetailBloc>()
                                .add(CharacterDetailRequested(characterId)),
                          ),
                  ),
                ],
              ),
            );
          }

          if (character == null) {
            return const SizedBox.shrink();
          }

          final showTopProgress =
              state.isRefreshing && !state.isOfflineFallback;

          return CustomScrollView(
            slivers: <Widget>[
              SliverAppBar(
                expandedHeight: 340,
                pinned: true,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: IconButton.filledTonal(
                    onPressed: () =>
                        unawaited(Navigator.of(context).maybePop()),
                    tooltip: 'Назад',
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
                actions: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FavoriteButton(
                      character: character,
                      useFilledTonal: true,
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      CharacterAvatar(
                        imageUrl: character.imageUrl,
                        heroTag: heroTag,
                        size: null,
                        borderRadius: 0,
                        useMemoryCacheSize: false,
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              colorScheme.surface.withValues(alpha: 0.65),
                              Colors.transparent,
                              Colors.transparent,
                              colorScheme.surface.withValues(alpha: 0.92),
                            ],
                            stops: const <double>[0.0, 0.25, 0.62, 1.0],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (showTopProgress)
                const SliverToBoxAdapter(
                  child: LinearProgressIndicator(minHeight: 2),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                sliver: SliverList.list(
                  children: <Widget>[
                    if (state.isOfflineFallback &&
                        state.error != null) ...<Widget>[
                      OfflineBanner(
                        message: state.error!.toOfflineFallbackMessage(),
                        isRefreshing: state.isRefreshing,
                        onRefresh: () => context
                            .read<CharacterDetailBloc>()
                            .add(CharacterDetailRequested(characterId)),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Text(
                      character.name,
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        StatusBadge(
                          status: character.status,
                          compact: false,
                        ),
                        if (character.species.isNotEmpty)
                          Chip(
                            label: Text(character.species),
                            visualDensity: VisualDensity.compact,
                            side: BorderSide(
                              color: colorScheme.outlineVariant
                                  .withValues(alpha: 0.45),
                            ),
                            backgroundColor: colorScheme.surfaceContainerHigh,
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Card(
                      child: Column(
                        children: <Widget>[
                          if (character.type.trim().isNotEmpty) ...<Widget>[
                            InfoRowTile(
                              icon: Icons.category_outlined,
                              label: 'Подтип',
                              value: character.type,
                            ),
                            const Divider(),
                          ],
                          InfoRowTile(
                            icon: Icons.wc_rounded,
                            label: 'Пол',
                            value: CharacterFormatters.genderLabel(
                              character.gender,
                            ),
                          ),
                          const Divider(),
                          InfoRowTile(
                            icon: Icons.public_rounded,
                            label: 'Происхождение',
                            value: CharacterFormatters.locationLabel(
                              character.originName,
                            ),
                          ),
                          const Divider(),
                          InfoRowTile(
                            icon: Icons.location_on_outlined,
                            label: 'Последнее местоположение',
                            value: CharacterFormatters.locationLabel(
                              character.locationName,
                            ),
                          ),
                          const Divider(),
                          InfoRowTile(
                            icon: Icons.movie_outlined,
                            label: 'Эпизодов',
                            value: '${character.episodeCount}',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
