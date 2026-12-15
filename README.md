flutter run -d chrome --web-port 5000# Ezberce

İngilizce kelime ezberleme uygulaması (Flutter).
Hazırlayanlar: Batuhan Arslan, Volkan Özdemir

## Kurulum

    flutter create --platforms=web,android --project-name ezberce .
    flutter pub add material_ui hive_ce path_provider http crypto
    flutter run -d chrome --web-port 5000

## Yapı

- `lib/models`: kelime modeli
- `lib/services`: veritabanı (Hive), sözlük API'si, test sorusu üretimi
- `lib/screens`: ekranlar
- `test`: birim testleri (`flutter test`)
