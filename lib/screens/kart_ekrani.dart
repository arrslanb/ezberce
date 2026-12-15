import 'package:material_ui/material_ui.dart';

import '../models/kelime.dart';
import '../services/veritabani.dart';

class KartEkrani extends StatefulWidget {
  const KartEkrani({super.key});

  @override
  State<KartEkrani> createState() => _KartEkraniState();
}

class _KartEkraniState extends State<KartEkrani> {
  List<Kelime> _deste = [];
  int _sira = 0;
  bool _arkaYuz = false;

  @override
  void initState() {
    super.initState();
    _desteyiHazirla();
  }

  // Sadece henuz ogrenilmemis kelimeler karisik sirayla gelir.
  void _desteyiHazirla() {
    _deste = Veritabani.kelimelerim().where((k) => !k.ogrenildi).toList()
      ..shuffle();
    _sira = 0;
    _arkaYuz = false;
  }

  Future<void> _cevapla(bool bildi) async {
    final kelime = _deste[_sira];
    kelime.cevapla(bildi);
    setState(() {
      _sira++;
      _arkaYuz = false;
    });
    await Veritabani.kelimeGuncelle(kelime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kartlar')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _sira < _deste.length ? _kart(_deste[_sira]) : _bitti(),
      ),
    );
  }

  Widget _bitti() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_deste.isEmpty
              ? 'Çalışılacak kelime yok.'
              : 'Bu turdaki ${_deste.length} kartı bitirdin.'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => setState(_desteyiHazirla),
            child: const Text('Yeniden başla'),
          ),
        ],
      ),
    );
  }

  Widget _kart(Kelime k) {
    final renkler = Theme.of(context).colorScheme;
    final yazilar = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${_sira + 1} / ${_deste.length}', textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _arkaYuz = !_arkaYuz),
            child: Card(
              color: _arkaYuz
                  ? renkler.secondaryContainer
                  : renkler.primaryContainer,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _arkaYuz ? k.turkce : k.ingilizce,
                        textAlign: TextAlign.center,
                        style: yazilar.headlineMedium,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _arkaYuz ? k.ornek : k.okunus,
                        textAlign: TextAlign.center,
                      ),
                      if (!_arkaYuz) ...[
                        const SizedBox(height: 24),
                        const Text('Çevirmek için dokun'),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _arkaYuz ? () => _cevapla(false) : null,
                child: const Text('Bilemedim'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: _arkaYuz ? () => _cevapla(true) : null,
                child: const Text('Bildim'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
