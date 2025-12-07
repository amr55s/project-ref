import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'screens/idea_input_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/result_screen.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

void main() {
  runApp(const IdealizedApp());
}

class IdealizedApp extends StatelessWidget {
  const IdealizedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: Consumer<AppState>(
        builder: (context, appState, _) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: MaterialApp(
              title: 'Idea2App',
              debugShowCheckedModeBanner: false,
              locale: const Locale('ar'),
              supportedLocales: const [Locale('ar'), Locale('en')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              theme: IdealizedTheme.light(),
              darkTheme: IdealizedTheme.dark(),
              themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
              initialRoute: SplashScreen.routeName,
              routes: {
                SplashScreen.routeName: (_) => const SplashScreen(),
                LoginScreen.routeName: (_) => const LoginScreen(),
                HomeScreen.routeName: (_) => const HomeScreen(),
                IdeaInputScreen.routeName: (_) => const IdeaInputScreen(),
                ResultScreen.routeName: (_) => const ResultScreen(),
                ProfileScreen.routeName: (_) => const ProfileScreen(),
              },
            ),
          );
        },
      ),
    );
  }
}
