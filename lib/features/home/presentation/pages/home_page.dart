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

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _searchDebounce = Duration(milliseconds: 350);

  int _currentIndex = 0;
  Timer? _searchDebounceTimer;
  late final TextEditingController _searchController = TextEditingController();

  late final List<Widget> _pages = const <Widget>[
    CharactersTab(),
    FavoritesTab(),
  ];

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
        bottom: _currentIndex == 0
            ? PreferredSize(
                preferredSize: const Size.fromHeight(68),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: CupertinoTextField(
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
                ),
              )
            : null,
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
      body: IndexedStack(index: _currentIndex, children: _pages),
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

  void _onSearchChanged(String value) {
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(_searchDebounce, () {
      if (!mounted) {
        return;
      }

      context.read<HomeBloc>().add(HomeEvent.searchQueryChanged(value));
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
