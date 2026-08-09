import 'package:flutter/cupertino.dart';

import 'screens/avisos_screen.dart';
import 'screens/guardados_screen.dart';
import 'services/api_service.dart';
import 'services/guardados_controller.dart';
import 'services/storage_service.dart';

void main() {
  runApp(const AvisosCampusApp());
}

class AvisosCampusApp extends StatelessWidget {
  const AvisosCampusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      title: 'Avisos del Campus',
      theme: CupertinoThemeData(
        primaryColor: CupertinoColors.activeBlue,
      ),
      home: RootTabs(),
    );
  }
}

class RootTabs extends StatefulWidget {
  const RootTabs({super.key});

  @override
  State<RootTabs> createState() => _RootTabsState();
}

class _RootTabsState extends State<RootTabs> {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();
  late final GuardadosController _guardadosController =
      GuardadosController(_storageService);

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.news),
            label: 'Avisos',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.bookmark),
            label: 'Guardados',
          ),
        ],
      ),
      tabBuilder: (context, index) {
        if (index == 0) {
          return CupertinoTabView(
            builder: (context) => AvisosScreen(
              apiService: _apiService,
              controller: _guardadosController,
            ),
          );
        }
        return CupertinoTabView(
          builder: (context) => GuardadosScreen(
            controller: _guardadosController,
          ),
        );
      },
    );
  }
}