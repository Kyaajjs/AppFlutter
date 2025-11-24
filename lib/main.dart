import 'package:flutter/material.dart';
import 'package:healthybrownies/screens/reportes_screen.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'provider/app_state.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/gestion_productos_screen.dart';
import 'screens/ventas_screen.dart';
import 'screens/add_venta_screen.dart';
import 'screens/gastos_screen.dart';
import 'screens/add_gasto_screen.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar el formato de fechas para evitar el error
  await initializeDateFormatting('es_ES', null);
  
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Healthy Brownies',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/home': (context) => const HomeScreen(),
        '/gestion_productos': (context) => const GestionProductosScreen(),
        '/ventas': (context) => const VentasScreen(),
        '/add_venta': (context) => const AddVentaScreen(),
        '/gastos': (context) => const GastosScreen(),
        '/add_gasto': (context) => const AddGastoScreen(),
        '/reportes': (context) => const ReportesScreen(),
      },
    );
  }
}