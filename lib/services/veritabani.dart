import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:path_provider/path_provider.dart';

import '../models/kelime.dart';

// Hive: cihazda calisan NoSQL (anahtar-deger) veritabani.
// Uc kutu (box) var: kullanicilar, kelimeler, oturum.
class Veritabani {
  static late Box<dynamic> _kullanicilar;
  static late Box<dynamic> _kelimeler;
  static late Box<dynamic> _oturum;

  static Future<void> baslat() async {
    // Tarayicida klasor gerekmez, telefonda uygulama klasoru kullanilir.
    if (!kIsWeb) {
      final klasor = await getApplicationDocumentsDirectory();
      Hive.init(klasor.path);
    }
    _kullanicilar = await Hive.openBox<dynamic>('kullanicilar');
    _kelimeler = await Hive.openBox<dynamic>('kelimeler');
    _oturum = await Hive.openBox<dynamic>('oturum');
  }

  // ---------- KULLANICI ----------

  static String? get aktifEposta => _oturum.get('eposta') as String?;

  static String get aktifAd {
    final kayit = _kullanicilar.get(aktifEposta ?? '');
    return kayit is Map ? kayit['ad'] as String : '';
  }

  // Sifre acik yazilmaz: rastgele tuz + SHA-256 ozeti saklanir.
  static String _ozet(String sifre, String tuz) =>
      sha256.convert(utf8.encode('$tuz$sifre')).toString();

  // Basariliysa null, degilse hata mesaji doner.
  static Future<String?> kayitOl(String ad, String eposta, String sifre) async {
    if (_kullanicilar.containsKey(eposta)) {
      return 'Bu e-posta zaten kayıtlı.';
    }
    final rastgele = Random.secure();
    final tuz = List.generate(16, (_) => rastgele.nextInt(10)).join();
    await _kullanicilar.put(eposta, {
      'ad': ad,
      'tuz': tuz,
      'sifre': _ozet(sifre, tuz),
    });
    await _oturum.put('eposta', eposta);
    return null;
  }

  static Future<String?> girisYap(String eposta, String sifre) async {
    final kayit = _kullanicilar.get(eposta);
    if (kayit is! Map ||
        kayit['sifre'] != _ozet(sifre, kayit['tuz'] as String)) {
      return 'E-posta veya şifre hatalı.';
    }
    await _oturum.put('eposta', eposta);
    return null;
  }

  static Future<void> cikisYap() => _oturum.delete('eposta');

  // ---------- KELIME ----------

  // Kelimelerde degisiklik oldugunda haber verir, liste kendini yeniler.
  static Stream<BoxEvent> degisiklikler() => _kelimeler.watch();

  static List<Kelime> kelimelerim() {
    final liste = <Kelime>[];
    for (final anahtar in _kelimeler.keys) {
      final kayit = _kelimeler.get(anahtar);
      if (kayit is Map && kayit['sahip'] == aktifEposta) {
        liste.add(Kelime.fromMap(anahtar as int, kayit));
      }
    }
    liste.sort((a, b) => a.ingilizce.compareTo(b.ingilizce));
    return liste;
  }

  static bool kelimeVarMi(String ingilizce) =>
      kelimelerim().any((k) => k.ingilizce == ingilizce);

  static Future<void> kelimeEkle(Kelime kelime) async {
    kelime.id = await _kelimeler.add(kelime.toMap());
  }

  static Future<void> kelimeGuncelle(Kelime kelime) =>
      _kelimeler.put(kelime.id, kelime.toMap());

  static Future<void> kelimeSil(Kelime kelime) => _kelimeler.delete(kelime.id);

  // Sunumda hizli baslamak icin hazir kelimeler.
  static Future<void> ornekleriEkle() async {
    const ornekler = {
      'achieve': 'başarmak',
      'borrow': 'ödünç almak',
      'curious': 'meraklı',
      'decision': 'karar',
      'environment': 'çevre',
      'foreign': 'yabancı',
      'improve': 'geliştirmek',
      'knowledge': 'bilgi',
      'patient': 'sabırlı',
      'reliable': 'güvenilir',
    };
    for (final ornek in ornekler.entries) {
      if (kelimeVarMi(ornek.key)) continue;
      await kelimeEkle(Kelime(
        sahip: aktifEposta!,
        ingilizce: ornek.key,
        turkce: ornek.value,
      ));
    }
  }
}
