import 'package:flutter/material.dart';

import 'data/services/local_server_service.dart';
import 'data/services/settings_service.dart';
import 'ui/core/theme/portline_theme.dart';
import 'ui/features/home/view_models/portline_view_model.dart';
import 'ui/features/home/views/home_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PortlineApp());
}

class PortlineApp extends StatefulWidget {
  const PortlineApp({super.key});

  @override
  State<PortlineApp> createState() => _PortlineAppState();
}

class _PortlineAppState extends State<PortlineApp> {
  late final PortlineViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PortlineViewModel(
      settingsService: SettingsService(),
      serverService: LocalServerService(),
    )..init();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return MaterialApp(
          title: 'Portline',
          debugShowCheckedModeBanner: false,
          theme: PortlineTheme.build(Brightness.light),
          darkTheme: PortlineTheme.build(Brightness.dark),
          themeMode: _viewModel.themeMode,
          home: HomeShell(viewModel: _viewModel),
        );
      },
    );
  }
}
