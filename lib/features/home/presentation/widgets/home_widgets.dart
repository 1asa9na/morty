import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:rickandmorty/core/cache/app_image_cache_manager.dart';
import 'package:rickandmorty/core/di/injection.dart';
import 'package:rickandmorty/features/home/domain/entities/character.dart';

class HomeCharacterCard extends StatelessWidget {
  const HomeCharacterCard({
    required this.character,
    required this.isFavorite,
    required this.onFavoritePressed,
    super.key,
  });

  final Character character;
  final bool isFavorite;
  final VoidCallback onFavoritePressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: _CharacterAvatar(imageUrl: character.image),
        title: Text(character.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SizedBox(height: 4),
            Text('${character.species} - ${character.status}'),
            Text('${'home.location_label'.tr()}: ${character.location}'),
            Text('${'home.episodes_label'.tr()}: ${character.episodes}'),
          ],
        ),
        trailing: IconButton(
          onPressed: onFavoritePressed,
          tooltip: isFavorite
              ? 'home.remove_favorite'.tr()
              : 'home.add_favorite'.tr(),
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.red : null,
          ),
        ),
      ),
    );
  }
}

class HomeLoadingState extends StatelessWidget {
  const HomeLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text('common.loading'.tr()),
        ],
      ),
    );
  }
}

class HomeErrorState extends StatelessWidget {
  const HomeErrorState({
    required this.title,
    required this.details,
    required this.onRetry,
    super.key,
  });

  final String title;
  final String? details;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (details != null && details!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(details!, textAlign: TextAlign.center),
            ],
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: Text('common.retry'.tr())),
          ],
        ),
      ),
    );
  }
}

class HomeEmptyState extends StatelessWidget {
  const HomeEmptyState({required this.icon, required this.message, super.key});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 40),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class HomePaginationFooter extends StatelessWidget {
  const HomePaginationFooter({
    required this.hasMore,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
    super.key,
  });

  final bool hasMore;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 16),
        child: Column(
          children: <Widget>[
            Text('home.pagination_error'.tr(), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: onRetry,
              child: Text('common.retry'.tr()),
            ),
          ],
        ),
      );
    }

    if (!hasMore) {
      return Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 16),
        child: Center(
          child: Text('home.pagination_end'.tr(), textAlign: TextAlign.center),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _CharacterAvatar extends StatelessWidget {
  const _CharacterAvatar({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return const SizedBox.square(
        dimension: 56,
        child: ClipOval(child: _AvatarFallback()),
      );
    }

    return SizedBox.square(
      dimension: 56,
      child: ClipOval(
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          cacheManager: getIt<AppImageCacheManager>(),
          memCacheWidth: 112,
          memCacheHeight: 112,
          maxWidthDiskCache: 224,
          maxHeightDiskCache: 224,
          imageBuilder: (context, imageProvider) {
            return DecoratedBox(
              decoration: BoxDecoration(
                image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
              ),
            );
          },
          placeholder: (context, url) => const _AvatarLoading(),
          errorWidget: (context, url, error) {
            debugPrint(error.toString());
            return const _AvatarFallback();
          },
        ),
      ),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFE7ECEC),
      child: Center(child: Icon(Icons.person, size: 24)),
    );
  }
}

class _AvatarLoading extends StatelessWidget {
  const _AvatarLoading();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFE7ECEC),
      child: Center(
        child: SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}
