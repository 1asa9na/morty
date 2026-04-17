import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rickandmorty/features/home/presentation/bloc/home_bloc.dart';
import 'package:rickandmorty/features/home/presentation/models/home_sort.dart';
import 'package:rickandmorty/features/home/presentation/widgets/home_widgets.dart';

class CharactersTab extends StatefulWidget {
  const CharactersTab({
    required this.sortField,
    required this.sortDirection,
    super.key,
  });

  final HomeSortField sortField;
  final HomeSortDirection sortDirection;

  @override
  State<CharactersTab> createState() => _CharactersTabState();
}

class _CharactersTabState extends State<CharactersTab>
    with AutomaticKeepAliveClientMixin<CharactersTab> {
  final ScrollController _scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    final state = context.read<HomeBloc>().state;
    if (state.isInitialLoading ||
        state.isRefreshing ||
        state.isLoadingMore ||
        state.paginationErrorMessage != null ||
        !state.hasMore) {
      return;
    }

    final threshold = _scrollController.position.maxScrollExtent - 200;
    if (_scrollController.position.pixels >= threshold) {
      context.read<HomeBloc>().add(const HomeEvent.loadMoreRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final sortedCharacters = sortCharacters(
          state.characters,
          field: widget.sortField,
          direction: widget.sortDirection,
        );

        if (state.characters.isEmpty && state.isInitialLoading) {
          return const HomeLoadingState();
        }

        if (state.characters.isEmpty && state.errorMessage != null) {
          return HomeErrorState(
            title: 'home.characters_error'.tr(),
            details: state.errorMessage,
            onRetry: () {
              context.read<HomeBloc>().add(
                const HomeEvent.started(forceReload: true),
              );
            },
          );
        }

        if (state.characters.isEmpty) {
          return HomeEmptyState(
            icon: Icons.people_outline,
            message: 'home.characters_empty'.tr(),
          );
        }

        return RefreshIndicator(
          onRefresh: _handleRefresh,
          child: ListView.builder(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount:
                sortedCharacters.length + (_shouldShowFooter(state) ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == sortedCharacters.length) {
                return HomePaginationFooter(
                  hasMore: state.hasMore,
                  isLoading: state.isLoadingMore,
                  errorMessage: state.paginationErrorMessage,
                  onRetry: () {
                    context.read<HomeBloc>().add(
                      const HomeEvent.loadMoreRequested(),
                    );
                  },
                );
              }

              final character = sortedCharacters[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: HomeCharacterCard(
                  character: character,
                  isFavorite: state.favoriteIds.contains(character.id),
                  onFavoritePressed: () {
                    context.read<HomeBloc>().add(
                      HomeEvent.favoriteToggled(character),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  bool _shouldShowFooter(HomeState state) {
    return state.isLoadingMore ||
        state.paginationErrorMessage != null ||
        !state.hasMore;
  }

  Future<void> _handleRefresh() async {
    final bloc = context.read<HomeBloc>();
    bloc.add(const HomeEvent.refreshed());

    await bloc.stream.firstWhere((state) => !state.isRefreshing);
  }
}
