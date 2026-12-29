import 'package:flutter/services.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'src/app_state.dart';
import 'src/shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final state = AppState();
  // On the web a link can open a given look: ?lang=en&theme=dark.
  final link = Uri.base.queryParameters;
  if (link['lang'] case 'ar' || 'en') state.language = link['lang']!;
  state.themeMode = switch (link['theme']) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => state.themeMode,
  };
  runApp(PrototypeApp(state: state));
}

/// Lookta's redesign, running on sample data.
class PrototypeApp extends StatelessWidget {
  /// Creates the prototype around [state].
  const PrototypeApp({required this.state, super.key});

  /// Everything the reader can change.
  final AppState state;

  @override
  Widget build(BuildContext context) => AppScope(
    state: state,
    child: ListenableBuilder(
      listenable: state,
      builder: (context, _) => MaterialApp(
        title: 'Lookta prototype',
        debugShowCheckedModeBanner: false,
        locale: Locale(state.language),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: LooktaUiTheme.of(Brightness.light, state.language),
        darkTheme: LooktaUiTheme.of(Brightness.dark, state.language),
        themeMode: state.themeMode,
        builder: (context, child) => AnnotatedRegion(
          value:
              (Theme.of(context).brightness == Brightness.dark
                      ? SystemUiOverlayStyle.light
                      : SystemUiOverlayStyle.dark)
                  .copyWith(
                    statusBarColor: const Color(0x00000000),
                    systemNavigationBarColor: context.palette.paper,
                  ),
          child: DefaultTextStyle(
            style: context.type.body,
            child: child ?? const SizedBox.shrink(),
          ),
        ),
        home: const Shell(),
      ),
    ),
  );
}
