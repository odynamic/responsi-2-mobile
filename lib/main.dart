import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/book_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

final MaterialColor brown = MaterialColor(0xFF6B4C3B, <int, Color>{
  50: Color(0xFFF3EEE9),
  100: Color(0xFFE8DDD6),
  200: Color(0xFFD0BCAA),
  300: Color(0xFFB79684),
  400: Color(0xFFA07661),
  500: Color(0xFF8F5F48),
  600: Color(0xFF7E523F),
  700: Color(0xFF6B4033),
  800: Color(0xFF543326),
  900: Color(0xFF3A2117),
});

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => BookProvider()),
    ],
    child: MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  final String appBarName = 'Inventaris Buku DyahMart';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Responsi 2 Mobile Paket 3 (H1D023022)',
      theme: ThemeData(
        primarySwatch: brown,
        scaffoldBackgroundColor: brown.shade50,
        appBarTheme: AppBarTheme(backgroundColor: brown.shade700),
      ),
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return auth.isLoggedIn
              ? HomeScreen(appBarName: appBarName)
              : LoginScreen(appBarName: appBarName);
        },
      ),
    );
  }
}
