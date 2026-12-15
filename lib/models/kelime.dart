// Veritabaninda saklanan tek bir kelime.
class Kelime {
  Kelime({
    this.id,
    required this.sahip,
    required this.ingilizce,
    required this.turkce,
    this.okunus = '',
    this.tanim = '',
    this.ornek = '',
    this.dogru = 0,
    this.yanlis = 0,
    this.seri = 0,
  });

  int? id; // Veritabani anahtari, kaydedilince atanir.
  final String sahip; // Kelimeyi ekleyen kullanicinin e-postasi.
  final String ingilizce;
  final String turkce;
  final String okunus;
  final String tanim;
  final String ornek;
  int dogru;
  int yanlis;
  int seri; // Ust uste dogru bilinme sayisi.

  // Ust uste 3 kez bilinen kelime "ogrenildi" sayilir.
  bool get ogrenildi => seri >= 3;

  void cevapla(bool bildi) {
    if (bildi) {
      dogru++;
      seri++;
    } else {
      yanlis++;
      seri = 0;
    }
  }

  Map<String, dynamic> toMap() => {
        'sahip': sahip,
        'ingilizce': ingilizce,
        'turkce': turkce,
        'okunus': okunus,
        'tanim': tanim,
        'ornek': ornek,
        'dogru': dogru,
        'yanlis': yanlis,
        'seri': seri,
      };

  factory Kelime.fromMap(int id, Map<dynamic, dynamic> m) => Kelime(
        id: id,
        sahip: m['sahip'] as String,
        ingilizce: m['ingilizce'] as String,
        turkce: m['turkce'] as String,
        okunus: m['okunus'] as String,
        tanim: m['tanim'] as String,
        ornek: m['ornek'] as String,
        dogru: m['dogru'] as int,
        yanlis: m['yanlis'] as int,
        seri: m['seri'] as int,
      );
}
