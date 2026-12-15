import 'package:material_ui/material_ui.dart';

import '../models/kelime.dart';
import '../services/veritabani.dart';
import 'kelime_ekle_ekrani.dart';

class KelimelerEkrani extends StatefulWidget {
  const KelimelerEkrani({super.key});

  @override
  State<KelimelerEkrani> createState() => _KelimelerEkraniState();
}

class _KelimelerEkraniState extends State<KelimelerEkrani> {
  final _degisiklikler = Veritabani.degisiklikler();
  String _arama = '';

  void _detayGoster(Kelime k) {
    showDialog<void>(
      context: context,
      builder: (pencere) => AlertDialog(
        title: Text(k.ingilizce),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (k.okunus.isNotEmpty) Text(k.okunus),
              Text(k.turkce, style: Theme.of(context).textTheme.titleMedium),
              if (k.tanim.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(k.tanim),
              ],
              if (k.ornek.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('"${k.ornek}"'),
              ],
              const SizedBox(height: 12),
              Text('Doğru: ${k.dogru}   Yanlış: ${k.yanlis}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Veritabani.kelimeSil(k);
              Navigator.pop(pencere);
            },
            child: const Text('Sil'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(pencere),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelimelerim')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Kelime ekle',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const KelimeEkleEkrani()),
        ),
        child: const Icon(Icons.add),
      ),
      // Veritabani degistikce liste yeniden cizilir.
      body: StreamBuilder(
        stream: _degisiklikler,
        builder: (context, _) {
          final hepsi = Veritabani.kelimelerim();
          if (hepsi.isEmpty) return const _BosListe();
          final liste = hepsi
              .where(
                (k) =>
                    k.ingilizce.contains(_arama) || k.turkce.contains(_arama),
              )
              .toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Kelime ara',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (d) =>
                      setState(() => _arama = d.trim().toLowerCase()),
                ),
              ),
              Expanded(
                // Kaydirirken satir rengi arama kutusunun altina tasmasin.
                child: Material(
                  type: MaterialType.transparency,
                  clipBehavior: Clip.hardEdge,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: liste.length,
                    itemBuilder: (context, i) {
                      final k = liste[i];
                      return ListTile(
                        title: Text(k.ingilizce),
                        subtitle: Text(k.turkce),
                        trailing: k.ogrenildi
                            ? const Icon(Icons.check_circle, color: Colors.teal)
                            : Text('${k.seri}/3'),
                        onTap: () => _detayGoster(k),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BosListe extends StatelessWidget {
  const _BosListe();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Henüz kelime eklemedin.'),
          SizedBox(height: 12),
          OutlinedButton(
            onPressed: Veritabani.ornekleriEkle,
            child: Text('10 örnek kelime ekle'),
          ),
        ],
      ),
    );
  }
}
