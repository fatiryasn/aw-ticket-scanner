// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'pages/home.dart';
import 'pages/verify_ticket.dart';
import 'pages/settings.dart';
import 'services/api.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load env from assets
  await dotenv.load(fileName: "assets/.env");

  // Init API key
  final apiService = ApiService();
  await apiService.initializeDefaultKey();

  runApp(const TicketScannerApp());
}

class TicketScannerApp extends StatelessWidget {
  const TicketScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-Ticket Scanner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'PlusJakartaSans',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFE7B00)),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const Home(),
        '/verify': (context) => const VerifyTicket(),
        // '/ticket-detail' is removed – we navigate to it directly with arguments
        '/settings': (context) => const Settings(),
      },
    );
  }
}
