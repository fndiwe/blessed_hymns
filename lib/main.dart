import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/db.dart';
import 'providers/settings_provider.dart';
import 'screens/home_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/hymn_view_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DBProvider.importFromAssetIfNeeded();
  final settingsProvider = SettingsProvider();
  await settingsProvider.load();
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider.value(value: settingsProvider)],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();

    return MaterialApp(
      title: 'Blessed Hymns',
      debugShowCheckedModeBanner: false,
      themeMode: settingsProvider.effectiveThemeMode,
      theme: ThemeData.from(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0xFF1C274C),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData.from(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0xFF1C274C),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const MainScreen(),
      onGenerateRoute: (settings) {
        if (settings.name?.startsWith('/hymn/') == true) {
          final number = int.parse(settings.name!.split('/').last);
          return MaterialPageRoute(
            builder: (context) => HymnViewScreen(hymnNumber: number),
          );
        }
        return null;
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedTab = 0;

  final List<String> _tabLabels = ['Home', 'Favorites', 'Search'];
  final List<IconData> _tabIcons = [Icons.home, Icons.favorite, Icons.search];

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeScreen(),
      const FavoritesScreen(),
      const SearchScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              pinned: true,
              expandedHeight: 130,
              elevation: 0,
              centerTitle: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.settings),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                  },
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                title: Text(
                  'Welcome, Beloved',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                background: Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(0),
                      bottomRight: Radius.circular(70),
                    ),
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primaryContainer,
                        Theme.of(
                          context,
                        ).colorScheme.primaryContainer.withValues(alpha: 0.5),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
            ),
          ];
        },
        body: screens[_selectedTab],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 12, 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.surface.withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.12),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).shadowColor.withValues(alpha: 0.4),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: BottomNavigationBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                type: BottomNavigationBarType.fixed,
                selectedItemColor: Theme.of(context).colorScheme.primary,
                unselectedItemColor: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.65),
                currentIndex: _selectedTab,
                showSelectedLabels: true,
                selectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                ),
                onTap: (index) {
                  setState(() => _selectedTab = index);
                },
                items: List.generate(
                  _tabLabels.length,
                  (index) => BottomNavigationBarItem(
                    icon: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        color: _selectedTab == index
                            ? Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.16)
                            : Colors.transparent,
                      ),
                      child: Icon(_tabIcons[index]),
                    ),
                    label: _tabLabels[index],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
