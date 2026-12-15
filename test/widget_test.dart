import 'package:ezberce/models/kelime.dart';
import 'package:ezberce/services/sozluk_api.dart';
import 'package:ezberce/services/test_olusturucu.dart';
import 'package:flutter_test/flutter_test.dart';

Kelime kelime(String en, String tr) =>
    Kelime(sahip: 'a@b.com', ingilizce: en, turkce: tr);

void main() {
  test('Ust uste 3 dogru kelimeyi ogrenildi yapar, yanlis sifirlar', () {
    final k = kelime('apple', 'elma');
    k.cevapla(true);
    k.cevapla(true);
    expect(k.ogrenildi, false);
    k.cevapla(true);
    expect(k.ogrenildi, true);
    k.cevapla(false);
    expect(k.ogrenildi, false);
  });

  test('Kelime haritaya cevrilip geri okunabilir', () {
    final k = kelime('apple', 'elma')..cevapla(true);
    final kopya = Kelime.fromMap(1, k.toMap());
    expect(kopya.turkce, 'elma');
    expect(kopya.dogru, 1);
  });

  test('Her soruda dogru cevap ve 4 farkli secenek vardir', () {
    final liste = [
      kelime('a', '1'),
      kelime('b', '2'),
      kelime('c', '3'),
      kelime('d', '4'),
      kelime('e', '5'),
    ];
    final sorular = sorulariOlustur(liste);
    expect(sorular.length, 5);
    for (final s in sorular) {
      expect(s.secenekler.toSet().length, 4);
      expect(s.secenekler, contains(s.kelime.turkce));
    }
    expect(sorulariOlustur(liste.take(3).toList()), isEmpty);
  });

  test('API cevaplari dogru cozulur', () {
    final s = SozlukSonucu();
    SozlukApi.tanimCoz(
      '[{"phonetics":[{"audio":""},{"text":"/x/"}],'
      '"meanings":[{"definitions":[{"definition":"t1"},'
      '{"definition":"t2","example":"o2"}]}]}]',
      s,
    );
    SozlukApi.ceviriCoz(
      '{"responseData":{"translatedText":"Elma"},"responseStatus":200}',
      s,
    );
    expect(s.okunus, '/x/');
    expect(s.tanim, 't1');
    expect(s.ornek, 'o2');
    expect(s.turkce, 'elma');
  });
}
