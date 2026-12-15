import 'package:material_ui/material_ui.dart';

import '../services/veritabani.dart';
import 'giris_ekrani.dart';

class ProfilEkrani extends StatelessWidget {
  const ProfilEkrani({super.key});

  Future<void> _cikis(BuildContext context) async {
    await Veritabani.cikisYap();
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const GirisEkrani()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kelimeler = Veritabani.kelimelerim();
    final ogrenilen = kelimeler.where((k) => k.ogrenildi).length;
    final dogru = kelimeler.fold<int>(0, (t, k) => t + k.dogru);
    final yanlis = kelimeler.fold<int>(0, (t, k) => t + k.yanlis);
    final toplam = dogru + yanlis;
    final basari = toplam == 0 ? 0 : (dogru * 100 / toplam).round();

    // En cok yanlis yapilan 3 kelime.
    final zorlar = kelimeler.where((k) => k.yanlis > 0).toList()
      ..sort((a, b) => b.yanlis.compareTo(a.yanlis));

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.account_circle, size: 48),
            title: Text(Veritabani.aktifAd),
            subtitle: Text(Veritabani.aktifEposta ?? ''),
          ),
          const Divider(),
          _satir('Toplam kelime', '${kelimeler.length}'),
          _satir('Öğrenilen kelime', '$ogrenilen'),
          _satir('Başarı oranı', '%$basari'),
          if (zorlar.isNotEmpty) ...[
            const Divider(),
            const ListTile(title: Text('En çok zorlandıkların')),
            for (final k in zorlar.take(3))
              _satir('${k.ingilizce} (${k.turkce})', '${k.yanlis} yanlış'),
          ],
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _cikis(context),
            icon: const Icon(Icons.logout),
            label: const Text('Çıkış yap'),
          ),
        ],
      ),
    );
  }

  Widget _satir(String baslik, String deger) {
    return ListTile(
      title: Text(baslik),
      trailing: Text(deger, style: const TextStyle(fontSize: 18)),
    );
  }
}
