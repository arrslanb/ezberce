import 'package:material_ui/material_ui.dart';

import '../models/kelime.dart';
import '../services/sozluk_api.dart';
import '../services/veritabani.dart';

class KelimeEkleEkrani extends StatefulWidget {
  const KelimeEkleEkrani({super.key});

  @override
  State<KelimeEkleEkrani> createState() => _KelimeEkleEkraniState();
}

class _KelimeEkleEkraniState extends State<KelimeEkleEkrani> {
  final _ingilizce = TextEditingController();
  final _turkce = TextEditingController();
  final _tanim = TextEditingController();
  final _ornek = TextEditingController();
  String _okunus = '';
  bool _yukleniyor = false;

  @override
  void dispose() {
    _ingilizce.dispose();
    _turkce.dispose();
    _tanim.dispose();
    _ornek.dispose();
    super.dispose();
  }

  String get _yazilanKelime => _ingilizce.text.trim().toLowerCase();

  void _mesaj(String metin) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(metin)));
  }

  // API'den bilgileri ceker ve alanlari doldurur.
  Future<void> _sozluktenGetir() async {
    if (_yazilanKelime.isEmpty) {
      _mesaj('Önce İngilizce kelimeyi yaz.');
      return;
    }
    setState(() => _yukleniyor = true);
    final sonuc = await SozlukApi.getir(_yazilanKelime);
    if (!mounted) return;
    setState(() {
      _yukleniyor = false;
      _okunus = sonuc.okunus;
      _turkce.text = sonuc.turkce;
      _tanim.text = sonuc.tanim;
      _ornek.text = sonuc.ornek;
    });
    if (sonuc.bos) _mesaj('Sonuç bulunamadı, elle doldurabilirsin.');
  }

  Future<void> _kaydet() async {
    final turkce = _turkce.text.trim();
    if (_yazilanKelime.isEmpty || turkce.isEmpty) {
      _mesaj('İngilizce ve Türkçe alanları zorunlu.');
      return;
    }
    if (Veritabani.kelimeVarMi(_yazilanKelime)) {
      _mesaj('Bu kelime zaten listende.');
      return;
    }
    await Veritabani.kelimeEkle(Kelime(
      sahip: Veritabani.aktifEposta!,
      ingilizce: _yazilanKelime,
      turkce: turkce,
      okunus: _okunus,
      tanim: _tanim.text.trim(),
      ornek: _ornek.text.trim(),
    ));
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Widget _alan(TextEditingController kontrol, String etiket, {int satir = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: kontrol,
        maxLines: satir,
        decoration: InputDecoration(
          labelText: etiket,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelime ekle')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _alan(_ingilizce, 'İngilizce'),
          OutlinedButton.icon(
            onPressed: _yukleniyor ? null : _sozluktenGetir,
            icon: const Icon(Icons.cloud_download),
            label: Text(_yukleniyor ? 'Getiriliyor...' : 'Sözlükten getir'),
          ),
          const SizedBox(height: 16),
          if (_okunus.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text('Okunuş: $_okunus'),
            ),
          _alan(_turkce, 'Türkçe'),
          _alan(_tanim, 'İngilizce tanım (isteğe bağlı)', satir: 3),
          _alan(_ornek, 'Örnek cümle (isteğe bağlı)', satir: 2),
          FilledButton(onPressed: _kaydet, child: const Text('Kaydet')),
        ],
      ),
    );
  }
}
