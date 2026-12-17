import 'package:flutter/material.dart';
import 'package:hoowlib/providers/appsettings_provider.dart';
import 'package:hoowlib/pages/dev_page.dart';
import 'models/book.dart';
import 'pages/library_page.dart';
import 'pages/calendar_page.dart';
import 'pages/setting_page.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'db/database_helper.dart';
import 'package:provider/provider.dart';
import 'providers/books_provider.dart';
import 'dart:ui' as ui;
import 'theme/app_theme.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    // Set initial locale to system default
    final systemLocale = ui.PlatformDispatcher.instance.locale;
    if (["en", "de"].contains(systemLocale.languageCode)) {
      _locale = Locale(systemLocale.languageCode);
    } else {
      _locale = const Locale('en');
    }
  }

  void _changeLocale(Locale newLocale) {
    setState(() {
      _locale = newLocale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AppsettingsProvider()),
        ChangeNotifierProvider(create: (context) => BooksProvider()),
      ],
      child: Builder(
        builder: (context) {
          final isDarkMode = context.watch<AppsettingsProvider>().isDarkMode;
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: _locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en', ''), Locale('de', '')],
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: MainNavigation(onLocaleChanged: _changeLocale),
          );
        },
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  final void Function(Locale)? onLocaleChanged;
  const MainNavigation({super.key, this.onLocaleChanged});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  String _selectedPage = 'library';
  List<Book> _books = [];

  final GlobalKey<LibraryPageState> _libraryPageKey =
      GlobalKey<LibraryPageState>();

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    final books = await DatabaseHelper().getBooks();
    setState(() {
      _books = books;
    });
  }

  void _onItemTapped(String id) {
    setState(() {
      _selectedPage = id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appSettings = context.watch<AppsettingsProvider>();
    final devMode = appSettings.devMode;
    final showCalendar = appSettings.showCalendar;
    final loc = AppLocalizations.of(context)!;

    final destinations =
        <({String id, Widget page, BottomNavigationBarItem item})>[
          (
            id: 'library',
            page: LibraryPage(key: _libraryPageKey, books: _books),
            item: BottomNavigationBarItem(
              icon: Icon(Icons.home, size: 24),
              label: loc.myLibrary,
            ),
          ),
          if (showCalendar)
            (
              id: 'calendar',
              page: const CalendarPage(),
              item: BottomNavigationBarItem(
                icon: Icon(Icons.calendar_month, size: 24),
                label: loc.calendar,
              ),
            ),
          (
            id: 'settings',
            page: SettingPage(onLocaleChanged: widget.onLocaleChanged),
            item: BottomNavigationBarItem(
              icon: Icon(Icons.settings, size: 24),
              label: loc.settings,
            ),
          ),
          if (devMode)
            (
              id: 'dev',
              page: DevPage(),
              item: BottomNavigationBarItem(
                icon: Icon(Icons.developer_mode, size: 24),
                label: "dev",
              ),
            ),
        ];

    final found = destinations.indexWhere((d) => d.id == _selectedPage);
    final selectedIndex = found < 0 ? 0 : found;

    return Scaffold(
      body: destinations[selectedIndex].page,
      bottomNavigationBar: Container(
        constraints: BoxConstraints(minHeight: 70, maxHeight: 90),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: [for (final d in destinations) d.item],
          currentIndex: selectedIndex,
          onTap: (i) => _onItemTapped(destinations[i].id),
        ),
      ),
    );
  }
}
