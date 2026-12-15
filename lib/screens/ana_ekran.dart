import 'package:material_ui/material_ui.dart';

import 'kart_ekrani.dart';
import 'kelimeler_ekrani.dart';
import 'profil_ekrani.dart';
import 'test_ekrani.dart';

// Alt menuyu tutar ve secilen sekmeyi gosterir.
class AnaEkran extends StatefulWidget {
  const AnaEkran({super.key});

  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  int _sekme = 0;

  static const _ekranlar = [
    KelimelerEkrani(),
    KartEkrani(),
    TestEkrani(),
    ProfilEkrani(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _ekranlar[_sekme],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _sekme,
        onDestinationSelected: (i) => setState(() => _sekme = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.list), label: 'Kelimeler'),
          NavigationDestination(icon: Icon(Icons.style), label: 'Kartlar'),
          NavigationDestination(icon: Icon(Icons.quiz), label: 'Test'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
