import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/feed_service.dart';
import 'core/storage.dart';
import 'state/app_state.dart';
import 'ui/shell.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await LocalStore.open();
  final state = AppState(service: FeedService(), store: store);
  await state.init();
  runApp(TrendHubApp(state: state));
}

class TrendHubApp extends StatelessWidget {
  final AppState state;
  const TrendHubApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    // 主题色或状态变化时，整棵树（含 MaterialApp 主题）一起重建
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        AppColors.usePalette(state.settings.theme);
        return MaterialApp(
          title: 'TrendHub',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          locale: const Locale('zh', 'CN'),
          supportedLocales: const [Locale('zh', 'CN'), Locale('en', 'US')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: AppShell(state: state),
        );
      },
    );
  }
}
