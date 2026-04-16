import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rickandmorty/features/home/presentation/bloc/home_bloc.dart';
import 'package:rickandmorty/features/home/presentation/widgets/home_widgets.dart';

class FavoritesTab extends StatelessWidget {
  const FavoritesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (previous, current) => previous.favorites != current.favorites,
      builder: (context, state) {
        if (state.favorites.isEmpty) {
          return HomeEmptyState(
            icon: Icons.favorite_border,
            message: 'home.favorites_empty'.tr(),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: state.favorites.length,
          separatorBuilder: (_, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final character = state.favorites[index];
            return HomeCharacterCard(
              character: character,
              isFavorite: true,
              onFavoritePressed: () {
                context.read<HomeBloc>().add(
                  HomeEvent.favoriteToggled(character),
                );
              },
            );
          },
        );
      },
    );
  }
}
