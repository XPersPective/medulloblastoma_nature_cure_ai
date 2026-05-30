import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'core/theme/theme_provider.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/ai_settings_screen.dart';
import 'presentation/screens/compound_library_screen.dart';
import 'presentation/screens/simulation_panel_screen.dart';
import 'presentation/screens/discovery_screen.dart';
import 'data/repositories/local_data_repository.dart';
import 'domain/repositories/data_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dataRepository = LocalDataRepository();
  await dataRepository.init();

  runApp(MedulloblastomaAiLabApp(dataRepository: dataRepository));
}

class MedulloblastomaAiLabApp extends StatelessWidget {
  final DataRepository dataRepository;
  const MedulloblastomaAiLabApp({Key? key, required this.dataRepository}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<DataRepository>.value(value: dataRepository),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Medulloblastoma AI Lab',
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', ''), 
              Locale('tr', ''),
            ],
            theme: ThemeProvider.lightTheme,
            darkTheme: ThemeProvider.darkTheme,
            themeMode: themeProvider.themeMode,
            initialRoute: '/',
            routes: {
              '/': (context) => const AppShell(),
              '/compound_library': (context) => const CompoundLibraryScreen(),
              '/simulation_panel': (context) => const SimulationPanelScreen(),
              '/settings': (context) => const AiSettingsScreen(),
              '/discovery': (context) => const DiscoveryScreen(),
            },
          );
        },
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({Key? key}) : super(key: key);

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;
  final List<Widget> _screens = const [
    DashboardScreen(),
    CompoundLibraryScreen(),
    SimulationPanelScreen(),
    AiSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    // Dynamic Title based on tab
    String currentTitle;
    switch (_currentIndex) {
      case 0:
        currentTitle = l10n?.dashboardTitle ?? 'Dashboard';
        break;
      case 1:
        currentTitle = l10n?.compoundLibrary ?? 'Compound Library';
        break;
      case 2:
        currentTitle = l10n?.simulationPanel ?? 'Simulation Panel';
        break;
      case 3:
        currentTitle = l10n?.aiSettings ?? 'Settings';
        break;
      default:
        currentTitle = l10n?.appTitle ?? 'Medulloblastoma AI Lab';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(currentTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: () {
              Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
            },
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard),
            label: l10n?.dashboardTitle ?? 'Dashboard',
          ),
          NavigationDestination(
            icon: const Icon(Icons.science),
            label: l10n?.compoundLibrary ?? 'Library',
          ),
          NavigationDestination(
            icon: const Icon(Icons.biotech),
            label: l10n?.simulationPanel ?? 'Simulation',
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings),
            label: l10n?.aiSettings ?? 'Settings',
          ),
        ],
      ),
    );
  }
}
