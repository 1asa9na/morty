import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rickandmorty/app.dart';
import 'package:rickandmorty/core/di/injection.dart';
import 'package:rickandmorty/core/storage/hive_service.dart';
import 'package:rickandmorty/core/theme/theme_cubit.dart';
import 'package:rickandmorty/features/home/presentation/bloc/home_bloc.dart';
import 'package:rickandmorty/features/home/presentation/layout/characters_tab.dart';
import 'package:rickandmorty/features/home/presentation/layout/favorites_tab.dart';
import 'package:rickandmorty/features/home/presentation/models/home_sort.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _searchDebounce = Duration(milliseconds: 350);

  int _currentIndex = 0;
  HomeSortField _sortField = HomeSortField.id;
  HomeSortDirection _sortDirection = HomeSortDirection.ascending;
  Timer? _searchDebounceTimer;
  late final TextEditingController _searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  Future<void> _changeLocale(Locale locale) async {
    await getIt<HiveService>().saveLocale(locale);
    if (!mounted) {
      return;
    }

    await context.setLocale(locale);
  }

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('home.title'.tr()),
        bottom: _buildBottomControls(context),
        actions: <Widget>[
          BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              final isDarkMode = themeMode == ThemeMode.dark;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      isDarkMode
                          ? CupertinoIcons.moon_fill
                          : CupertinoIcons.sun_max_fill,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    CupertinoSwitch(
                      value: isDarkMode,
                      onChanged: (value) {
                        context.read<ThemeCubit>().setDarkMode(value);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language),
            onSelected: _changeLocale,
            itemBuilder: (context) {
              return RickAndMortyApp.supportedLocales
                  .map((locale) {
                    final title = locale.languageCode == 'ru'
                        ? 'settings.russian'.tr()
                        : 'settings.english'.tr();

                    return PopupMenuItem<Locale>(
                      value: locale,
                      child: Text(title),
                    );
                  })
                  .toList(growable: false);
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: <Widget>[
          CharactersTab(
            sortField: _sortField,
            sortDirection: _sortDirection,
          ),
          FavoritesTab(
            sortField: _sortField,
            sortDirection: _sortDirection,
          ),
        ],
      ),
      bottomNavigationBar: CupertinoTabBar(
        currentIndex: _currentIndex,
        onTap: _onDestinationSelected,
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: const Icon(CupertinoIcons.person_2),
            activeIcon: const Icon(CupertinoIcons.person_2_fill),
            label: 'home.characters_tab'.tr(),
          ),
          BottomNavigationBarItem(
            icon: const Icon(CupertinoIcons.heart),
            activeIcon: const Icon(CupertinoIcons.heart_fill),
            label: 'home.favorites_tab'.tr(),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildBottomControls(BuildContext context) {
    final showSearch = _currentIndex == 0;

    return PreferredSize(
      preferredSize: Size.fromHeight(showSearch ? 122 : 54),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Column(
          children: <Widget>[
            if (showSearch) ...<Widget>[
              CupertinoTextField(
                controller: _searchController,
                clearButtonMode: OverlayVisibilityMode.editing,
                onChanged: _onSearchChanged,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                placeholder: 'home.search_placeholder'.tr(),
                prefix: const Padding(
                  padding: EdgeInsets.only(left: 12),
                  child: Icon(CupertinoIcons.search),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: <Widget>[
                Expanded(
                  child: CupertinoSlidingSegmentedControl<HomeSortField>(
                    groupValue: _sortField,
                    onValueChanged: _onSortFieldChanged,
                    children: <HomeSortField, Widget>{
                      HomeSortField.id: _SortSegmentLabel(
                        label: 'home.sort_id'.tr(),
                      ),
                      HomeSortField.name: _SortSegmentLabel(
                        label: 'home.sort_name'.tr(),
                      ),
                      HomeSortField.episodes: _SortSegmentLabel(
                        label: 'home.sort_episodes'.tr(),
                      ),
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Semantics(
                  button: true,
                  label: _sortDirection == HomeSortDirection.ascending
                      ? 'home.sort_ascending'.tr()
                      : 'home.sort_descending'.tr(),
                  child: Tooltip(
                    message: _sortDirection == HomeSortDirection.ascending
                        ? 'home.sort_ascending'.tr()
                        : 'home.sort_descending'.tr(),
                    child: CupertinoButton(
                      minSize: 0,
                      padding: EdgeInsets.zero,
                      onPressed: _toggleSortDirection,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Icon(
                            _sortDirection == HomeSortDirection.ascending
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _onSearchChanged(String value) {
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(_searchDebounce, () {
      if (!mounted) {
        return;
      }

      context.read<HomeBloc>().add(HomeEvent.searchQueryChanged(value));
    });
  }

  void _onSortFieldChanged(HomeSortField? value) {
    if (value == null || _sortField == value) {
      return;
    }

    setState(() {
      _sortField = value;
    });
  }

  void _toggleSortDirection() {
    setState(() {
      _sortDirection = _sortDirection == HomeSortDirection.ascending
          ? HomeSortDirection.descending
          : HomeSortDirection.ascending;
    });
  }

  void _onDestinationSelected(int index) {
    if (_currentIndex == index) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _currentIndex = index;
    });
  }
}

class _SortSegmentLabel extends StatelessWidget {
  const _SortSegmentLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
