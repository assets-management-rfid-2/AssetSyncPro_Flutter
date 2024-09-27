import 'package:assetsyncpro/providers/rfid_provider.dart';
import 'package:assetsyncpro/screens/_utils/export_data_screen.dart';
import 'package:assetsyncpro/screens/app/about_us_screen.dart';
import 'package:assetsyncpro/screens/app/clients_screen.dart';
import 'package:assetsyncpro/screens/app/contact_us_screen.dart';
import 'package:assetsyncpro/screens/app/events_screen.dart';
import 'package:assetsyncpro/screens/app/help_screen.dart';
import 'package:assetsyncpro/screens/app/login/login_screen.dart';
// Import the newly created screens
import 'package:assetsyncpro/screens/app/products_screen.dart';
import 'package:assetsyncpro/screens/app/services_screen.dart';
import 'package:assetsyncpro/screens/app/settings_screen.dart';
import 'package:assetsyncpro/screens/app/solutions_screen.dart';
import 'package:assetsyncpro/screens/barcode/barcode_scanner_screen.dart';
import 'package:assetsyncpro/screens/camera/camera_capture_screen.dart';
import 'package:assetsyncpro/screens/crud/crud_screen.dart';
import 'package:assetsyncpro/screens/home_screen.dart';
import 'package:assetsyncpro/screens/nfc/nfc_reader_screen.dart';
import 'package:assetsyncpro/screens/qr/qr_scanner_screen.dart';
import 'package:assetsyncpro/screens/rfid/rfid_reader_screen.dart';
import 'package:assetsyncpro/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Ensure binding is initialized
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RfidProvider()),
      ],
      child: AssetSyncProApp(),
    ),
  );
}

class AssetSyncProApp extends StatelessWidget {
  const AssetSyncProApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Asset Sync Pro',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/home',
      //home: const SplashScreen(), // Set the splash screen as the initial screen
      routes: {
        // Add the necessary routes
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(), // Navigate to login
        '/home': (context) => const HomeScreen(),
        '/crud': (context) => const CrudScreen(),
        '/rfid': (context) => const RFIDReaderScreen(),
        '/barcode': (context) => const BarcodeScannerScreen(),
        '/qrscanner': (context) => const QRScannerScreen(),
        '/nfcreader': (context) => const NFCReaderScreen(),
        '/capture': (context) => const AssetCaptureScreen(),
        '/export': (context) => const ExportDataScreen(),
        '/sync': (context) => const SettingsScreen(),
        '/contact': (context) => const ContactUsScreen(),
        '/about': (context) => const AboutUsScreen(),
        '/products': (context) => const ProductsScreen(),
        '/events': (context) => const EventsScreen(),
        '/services': (context) => const ServicesScreen(),
        '/clients': (context) => const ClientsScreen(),
        '/solutions': (context) => const SolutionsScreen(),
        '/help': (context) => const HelpScreen(),
      },
    );
  }
}
