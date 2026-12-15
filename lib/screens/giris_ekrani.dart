import 'package:material_ui/material_ui.dart';

import '../services/veritabani.dart';
import 'ana_ekran.dart';

// Giris ve kayit ayni ekranda; _kayitModu hangisinin gorunecegini belirler.
class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final _form = GlobalKey<FormState>();
  final _ad = TextEditingController();
  final _eposta = TextEditingController();
  final _sifre = TextEditingController();
  bool _kayitModu = false;

  @override
  void dispose() {
    _ad.dispose();
    _eposta.dispose();
    _sifre.dispose();
    super.dispose();
  }

  Future<void> _gonder() async {
    if (!_form.currentState!.validate()) return;
    final eposta = _eposta.text.trim().toLowerCase();
    final hata = _kayitModu
        ? await Veritabani.kayitOl(_ad.text.trim(), eposta, _sifre.text)
        : await Veritabani.girisYap(eposta, _sifre.text);
    if (!mounted) return;
    if (hata != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(hata)));
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const AnaEkran()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.style, size: 72, color: renkler.primary),
                  const SizedBox(height: 8),
                  Text(
                    'Ezberce',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 32),
                  if (_kayitModu) ...[
                    TextFormField(
                      controller: _ad,
                      decoration: const InputDecoration(
                        labelText: 'Ad',
                        border: OutlineInputBorder(),
                      ),
                      validator: (d) =>
                          (d ?? '').trim().isEmpty ? 'Adını yaz.' : null,
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: _eposta,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'E-posta',
                      border: OutlineInputBorder(),
                    ),
                    validator: (d) =>
                        RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$')
                                .hasMatch((d ?? '').trim())
                            ? null
                            : 'Geçerli bir e-posta yaz.',
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _sifre,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Şifre',
                      border: OutlineInputBorder(),
                    ),
                    validator: (d) => (d ?? '').length < 6
                        ? 'Şifre en az 6 karakter olmalı.'
                        : null,
                    onFieldSubmitted: (_) => _gonder(),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _gonder,
                    child: Text(_kayitModu ? 'Kayıt ol' : 'Giriş yap'),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _kayitModu = !_kayitModu),
                    child: Text(_kayitModu
                        ? 'Hesabın var mı? Giriş yap'
                        : 'Hesabın yok mu? Kayıt ol'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
