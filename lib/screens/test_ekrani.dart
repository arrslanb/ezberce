import 'package:material_ui/material_ui.dart';

import '../services/test_olusturucu.dart';
import '../services/veritabani.dart';

class TestEkrani extends StatefulWidget {
  const TestEkrani({super.key});

  @override
  State<TestEkrani> createState() => _TestEkraniState();
}

class _TestEkraniState extends State<TestEkrani> {
  List<Soru> _sorular = [];
  int _sira = 0;
  int _dogruSayisi = 0;
  String? _secilen; // null ise soru henuz cevaplanmadi.

  void _basla() {
    final sorular = sorulariOlustur(Veritabani.kelimelerim());
    if (sorular.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Test için anlamı farklı en az 4 kelime ekle.'),
      ));
      return;
    }
    setState(() {
      _sorular = sorular;
      _sira = 0;
      _dogruSayisi = 0;
      _secilen = null;
    });
  }

  Future<void> _sec(String secenek) async {
    final kelime = _sorular[_sira].kelime;
    final bildi = secenek == kelime.turkce;
    kelime.cevapla(bildi);
    setState(() {
      _secilen = secenek;
      if (bildi) _dogruSayisi++;
    });
    await Veritabani.kelimeGuncelle(kelime);
  }

  void _sonraki() {
    setState(() {
      _sira++;
      _secilen = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Widget icerik;
    if (_sorular.isEmpty) {
      icerik = _ortada('10 soruluk çoktan seçmeli test', 'Teste başla');
    } else if (_sira >= _sorular.length) {
      icerik = _ortada(
        'Sonuç: $_dogruSayisi / ${_sorular.length} doğru',
        'Tekrar çöz',
      );
    } else {
      icerik = _soru(_sorular[_sira]);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Test')),
      body: Padding(padding: const EdgeInsets.all(24), child: icerik),
    );
  }

  Widget _ortada(String metin, String dugme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            metin,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _basla, child: Text(dugme)),
        ],
      ),
    );
  }

  Widget _soru(Soru soru) {
    return ListView(
      children: [
        LinearProgressIndicator(value: (_sira + 1) / _sorular.length),
        const SizedBox(height: 32),
        Text(
          soru.kelime.ingilizce,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 32),
        for (final secenek in soru.secenekler) _secenek(soru, secenek),
        const SizedBox(height: 16),
        if (_secilen != null)
          FilledButton(onPressed: _sonraki, child: const Text('Devam')),
      ],
    );
  }

  // Cevap verildikten sonra dogru yesil, yanlis secim kirmizi olur.
  Widget _secenek(Soru soru, String secenek) {
    final cevaplandi = _secilen != null;
    Color? renk;
    IconData? simge;
    if (cevaplandi && secenek == soru.kelime.turkce) {
      renk = Colors.green.shade100;
      simge = Icons.check;
    } else if (secenek == _secilen) {
      renk = Colors.red.shade100;
      simge = Icons.close;
    }
    return Card(
      color: renk,
      child: ListTile(
        title: Text(secenek),
        trailing: simge == null ? null : Icon(simge),
        onTap: cevaplandi ? null : () => _sec(secenek),
      ),
    );
  }
}
