import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'theme_controller.dart';
import 'services/db_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeController().loadTheme();
  bool isLogged = await DBService().isLoggedIn();
  runApp(NewsApp(initialRoute: isLogged));
}

class NewsApp extends StatelessWidget {
  final bool initialRoute;

  const NewsApp({super.key, required this.initialRoute});

  // --- PALETA DE CORES ---
  static const Color primaryBlue = Color(0xFF1565C0); // Azul Clássico
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color textDark = Color(0xFF1A1A1A);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ThemeController().isDarkNotifier,
      builder: (context, isDark, child) {
        return MaterialApp(
          title: 'News App',
          debugShowCheckedModeBanner: false,
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          
          // --- TEMA CLARO (MODERNO) ---
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor: primaryBlue,
            scaffoldBackgroundColor: backgroundLight,
            useMaterial3: true,
            
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              foregroundColor: textDark,
              elevation: 0,
              centerTitle: false,
              titleTextStyle: TextStyle(
                color: textDark, 
                fontSize: 22, 
                fontWeight: FontWeight.bold
              ),
            ),
            
            colorScheme: ColorScheme.light(
              primary: primaryBlue,
              secondary: primaryBlue,
              surface: Colors.white,
              background: backgroundLight,
            ),

            // REMOVI O 'cardTheme' AQUI QUE DAVA ERRO
            
            // Chips (Categorias)
            chipTheme: ChipThemeData(
              backgroundColor: Colors.white,
              selectedColor: primaryBlue,
              labelStyle: const TextStyle(color: textDark),
              secondaryLabelStyle: const TextStyle(color: Colors.white),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: Colors.grey.shade200),
              ),
            ),
          ),
          
          // --- TEMA ESCURO ---
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: primaryBlue,
            scaffoldBackgroundColor: const Color(0xFF121212),
            useMaterial3: true,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            colorScheme: ColorScheme.dark(
              primary: primaryBlue,
              surface: const Color(0xFF1E1E1E),
            ),
            // REMOVI O 'cardTheme' AQUI TAMBÉM
          ),

          home: initialRoute ? const HomeScreen() : const LoginScreen(),
        );
      },
    );
  }
}