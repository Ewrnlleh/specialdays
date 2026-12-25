# Özel Günler

Türkiye’nin resmî tatillerini, dinî günlerini ve anma günlerini gösteren takvim sitesi. Flutter Web ile yazıldı.

**Site:** https://ewrnlleh.github.io/specialdays/

## Sitede ne var?

- **Takvim:** Bugünün yaprağı ve içinde bulunulan ay. Resmî tatiller kırmızı, yarım gün tatiller yarı kırmızıdır; geniş ekranda günlerin adı hücrelerin içinde yazar. Seçilen günün yaprağında açıklama, hicrî tarih ve namaz vakitleri bulunur.
- **Tatiller:** Seçilen güne canlı geri sayım, yıllık izni tatillerle birleştirme önerileri ve 2025–2028 arasındaki bütün özel günler.
- **Namaz vakitleri:** 81 il için altı vakit ve Ramazan imsakiyesi. Vakitler cihazda hesaplanır. Diyanet’in yayımladığı vakitlerle 20 ilde 373 gün karşılaştırıldı; fark en çok 1 dakika.
- **Kaydetme ve paylaşma:** Google Takvim’e ekleme, `.ics` dosyası, `.png` kart, kişisel günler, `Ctrl+K` ile arama ve koyu görünüm.

## Geliştirme

```bash
flutter pub get
dart analyze
flutter test
flutter run -d chrome
```

`main` dalına gönderilen her değişiklik denetimden ve testlerden geçtikten sonra GitHub Pages’te yayımlanır.

### Günleri değiştirmek

1. `assets/data/tr_special_days.json` dosyasını düzenle ve `version` değerini büyüt.
2. `dart run tool/update_index.dart` komutunu çalıştır. Komut, arama motorlarının okuduğu günler listesini `web/index.html` içinde yeniler; unutulursa testler hata verir.

### Yazı tipleri

`assets/fonts` içindeki dosyalar, Sofia Sans ve Sofia Sans Extra Condensed yazı tiplerinin yalnızca Latin ve Türkçe harfleri içeren hâlidir. Lisans: `assets/fonts/OFL.txt`.
