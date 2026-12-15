import 'dart:convert';

import 'package:http/http.dart' as http;

class SozlukSonucu {
  SozlukSonucu({
    this.turkce = '',
    this.okunus = '',
    this.tanim = '',
    this.ornek = '',
  });

  String turkce;
  String okunus;
  String tanim;
  String ornek;

  bool get bos => turkce.isEmpty && tanim.isEmpty;
}

// Iki ucretsiz REST API kullanilir (ikisi de anahtar istemez):
//  1) dictionaryapi.dev      -> okunus, Ingilizce tanim, ornek cumle
//  2) mymemory.translated.net -> Turkce karsilik
class SozlukApi {
  static Future<SozlukSonucu> getir(String kelime) async {
    final sonuc = SozlukSonucu();
    // Ikisi ayni anda calisir; biri hata verse de digeri gelir.
    await Future.wait([_tanimGetir(kelime, sonuc), _ceviriGetir(kelime, sonuc)]);
    return sonuc;
  }

  static Future<void> _tanimGetir(String kelime, SozlukSonucu sonuc) async {
    try {
      final adres =
          Uri.https('api.dictionaryapi.dev', '/api/v2/entries/en/$kelime');
      final cevap = await http.get(adres).timeout(const Duration(seconds: 8));
      if (cevap.statusCode != 200) return;
      tanimCoz(utf8.decode(cevap.bodyBytes), sonuc);
    } catch (_) {
      // Internet yoksa alanlar bos kalir, kullanici elle doldurur.
    }
  }

  static Future<void> _ceviriGetir(String kelime, SozlukSonucu sonuc) async {
    try {
      final adres = Uri.https('api.mymemory.translated.net', '/get', {
        'q': kelime,
        'langpair': 'en|tr',
      });
      final cevap = await http.get(adres).timeout(const Duration(seconds: 8));
      if (cevap.statusCode != 200) return;
      ceviriCoz(utf8.decode(cevap.bodyBytes), sonuc);
    } catch (_) {
      // Yukaridaki ile ayni: hata olursa alan bos kalir.
    }
  }

  // JSON cozumleme ayri fonksiyonda, boylece internetsiz test edilebilir.
  static void tanimCoz(String json, SozlukSonucu sonuc) {
    final kayit = (jsonDecode(json) as List).first as Map<String, dynamic>;

    for (final p in (kayit['phonetics'] as List? ?? [])) {
      final metin = (p as Map)['text'] as String? ?? '';
      if (sonuc.okunus.isEmpty) sonuc.okunus = metin;
    }
    for (final anlam in (kayit['meanings'] as List? ?? [])) {
      for (final t in ((anlam as Map)['definitions'] as List? ?? [])) {
        final tanim = (t as Map)['definition'] as String? ?? '';
        final ornek = t['example'] as String? ?? '';
        if (sonuc.tanim.isEmpty) sonuc.tanim = tanim;
        if (sonuc.ornek.isEmpty) sonuc.ornek = ornek;
      }
    }
  }

  static void ceviriCoz(String json, SozlukSonucu sonuc) {
    final veri = jsonDecode(json) as Map<String, dynamic>;
    if (veri['responseStatus'].toString() != '200') return;
    final metin = (veri['responseData'] as Map)['translatedText'] as String?;
    // Turkce buyuk I/İ harfleri toLowerCase ile yanlis cevrilir, once duzeltilir.
    sonuc.turkce = (metin ?? '')
        .replaceAll('İ', 'i')
        .replaceAll('I', 'ı')
        .toLowerCase();
  }
}
