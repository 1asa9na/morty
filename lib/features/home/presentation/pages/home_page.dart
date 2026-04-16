import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:rickandmorty/app.dart';
import 'package:rickandmorty/core/di/injection.dart';
import 'package:rickandmorty/core/storage/hive_service.dart';
import 'package:rickandmorty/features/home/presentation/layout/characters_tab.dart';
import 'package:rickandmorty/features/home/presentation/layout/favorites_tab.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('home.title'.tr()),
        actions: <Widget>[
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
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onDestinationSelected,
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: const Icon(Icons.people_outline),
            activeIcon: const Icon(Icons.people),
            label: 'home.characters_tab'.tr(),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.favorite_border),
            activeIcon: const Icon(Icons.favorite),
            label: 'home.favorites_tab'.tr(),
          ),
        ],
      ),
    );
  }

  void _onDestinationSelected(int index) {
    if (_currentIndex == index) {
      return;
    }

    setState(() {
      _currentIndex = index;
    });
  }
}
