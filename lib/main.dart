import 'package:material_ui/material_ui.dart';

import 'screens/ana_ekran.dart';
import 'screens/giris_ekrani.dart';
import 'services/veritabani.dart';

// Uygulama buradan baslar: once veritabani acilir, sonra arayuz cizilir.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Veritabani.baslat();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ezberce',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      // Tarayicida acildiginda da telefon genisliginde gorunsun.
      builder: (context, child) => ColoredBox(
        color: Colors.black12,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: child,
          ),
        ),
      ),
      // Oturum aciksa ana ekran, degilse giris ekrani.
      home: Veritabani.aktifEposta == null
          ? const GirisEkrani()
          : const AnaEkran(),
    );
  }
}
