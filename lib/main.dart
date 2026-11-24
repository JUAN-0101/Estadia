import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase/firebase_options.dart';
import 'providers/reporte_provider.dart';
import 'screens/ciudadano/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AquaAlertaApp());
}

class AquaAlertaApp extends StatelessWidget {
  const AquaAlertaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ReporteProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'AquaAlerta',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF156B85)),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
