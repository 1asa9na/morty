import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class AppImageCacheManager extends CacheManager with ImageCacheManager {
  AppImageCacheManager()
    : super(
        Config(
          _cacheKey,
          stalePeriod: const Duration(days: 7),
          maxNrOfCacheObjects: 300,
        ),
      );

  static const _cacheKey = 'rickandmorty_images';
}
