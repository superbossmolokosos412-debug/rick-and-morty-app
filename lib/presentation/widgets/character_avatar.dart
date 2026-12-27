import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

final class CharacterAvatar extends StatelessWidget {
  const CharacterAvatar({
    required this.imageUrl,
    required this.heroTag,
    this.size = 76,
    this.borderRadius = 14,
    this.fit = BoxFit.cover,
    this.useMemoryCacheSize = true,
    super.key,
  });

  final String imageUrl;
  final String heroTag;
  final double? size;
  final double borderRadius;
  final BoxFit fit;
  final bool useMemoryCacheSize;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cachePx = (useMemoryCacheSize && size != null)
        ? (size! * dpr).round().clamp(1, 300)
        : null;

    final image = imageUrl.isEmpty
        ? _PlaceholderBox(colorScheme: colorScheme)
        : CachedNetworkImage(
            imageUrl: imageUrl,
            fit: fit,
            width: size,
            height: size,
            memCacheWidth: cachePx,
            memCacheHeight: cachePx,
            fadeInDuration: const Duration(milliseconds: 140),
            fadeOutDuration: const Duration(milliseconds: 100),
            placeholder: (BuildContext context, String url) =>
                _PlaceholderBox(colorScheme: colorScheme),
            errorWidget: (BuildContext context, String url, Object error) =>
                _PlaceholderBox(
              colorScheme: colorScheme,
              icon: Icons.broken_image_outlined,
            ),
          );

    return Hero(
      tag: heroTag,
      flightShuttleBuilder: (
        BuildContext flightContext,
        Animation<double> animation,
        HeroFlightDirection flightDirection,
        BuildContext fromHeroContext,
        BuildContext toHeroContext,
      ) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: flightDirection == HeroFlightDirection.push
              ? toHeroContext.widget
              : fromHeroContext.widget,
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(
          width: size,
          height: size,
          child: image,
        ),
      ),
    );
  }
}

final class _PlaceholderBox extends StatelessWidget {
  const _PlaceholderBox({
    required this.colorScheme,
    this.icon = Icons.person_outline_rounded,
  });

  final ColorScheme colorScheme;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          icon,
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.65),
          size: 28,
        ),
      ),
    );
  }
}
