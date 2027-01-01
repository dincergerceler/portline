import 'package:flutter/material.dart';

import 'data/services/local_server_service.dart';
import 'data/services/settings_service.dart';
import 'ui/core/l10n/app_strings.dart';
import 'ui/core/theme/portline_theme.dart';
import 'ui/features/home/view_models/portline_view_model.dart';
import 'ui/features/home/views/home_shell.dart';
import 'ui/features/onboarding/views/onboarding_view.dart';
import 'ui/features/splash/views/launch_intro_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PortlineApp());
}

class PortlineApp extends StatefulWidget {
  const PortlineApp({super.key});

  @override
  State<PortlineApp> createState() => _PortlineAppState();
}

class _PortlineAppState extends State<PortlineApp> with WidgetsBindingObserver {
  late final PortlineViewModel _viewModel;
  bool _introDone = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _viewModel = PortlineViewModel(
      settingsService: SettingsService(),
      serverService: LocalServerService(),
    )..init();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _viewModel.onAppResumed();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final strings = AppStrings(_viewModel.settings.languageCode);
        return MaterialApp(
          title: 'Portline',
          debugShowCheckedModeBanner: false,
          theme: PortlineTheme.build(Brightness.light),
          darkTheme: PortlineTheme.build(Brightness.dark),
          themeMode: _viewModel.themeMode,
          builder: (context, child) => Directionality(
            textDirection:
                strings.isRtl ? TextDirection.rtl : TextDirection.ltr,
            child: child ?? const SizedBox.shrink(),
          ),
          home: !_introDone
              ? LaunchIntroView(
                  onFinished: () => setState(() => _introDone = true),
                )
              : _viewModel.showOnboarding
                  ? OnboardingView(
                      strings: strings,
                      onComplete: _viewModel.completeOnboarding,
                    )
                  : HomeShell(viewModel: _viewModel),
        );
      },
    );
  }
}
