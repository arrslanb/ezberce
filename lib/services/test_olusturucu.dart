import 'dart:math';

import '../models/kelime.dart';

class Soru {
  Soru(this.kelime, this.secenekler);

  final Kelime kelime;
  final List<String> secenekler; // 1 dogru + 3 yanlis, karisik sirada.
}

// En fazla [adet] soru uretir. 4 farkli anlam yoksa bos liste doner.
List<Soru> sorulariOlustur(List<Kelime> kelimeler, {int adet = 10}) {
  final rastgele = Random();
  final anlamlar = kelimeler.map((k) => k.turkce).toSet();
  if (anlamlar.length < 4) return [];

  final secilenler = [...kelimeler]..shuffle(rastgele);
  return secilenler.take(adet).map((kelime) {
    final yanlislar = anlamlar.where((a) => a != kelime.turkce).toList()
      ..shuffle(rastgele);
    final secenekler = [kelime.turkce, ...yanlislar.take(3)]
      ..shuffle(rastgele);
    return Soru(kelime, secenekler);
  }).toList();
}
