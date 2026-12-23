# Özel Günler — Türkiye Takvimi (Web)

**Canlı Demo:** https://ewrnlleh.github.io/specialdays/

Türkiye'deki **dinî günleri**, **ulusal bayramları**, **resmî tatilleri**, **yıllık izin birleştirme fırsatlarını** ve **namaz vakitleri / Ramazan imsakiyesini** yüksek okunabilirlikli İsviçre/Editoryal (Swiss-Editorial) bir web arayüzünde sunan Flutter Web uygulaması.

## Öne Çıkan Özellikler

- **Hücre İçi Okunaklı Tam Ekran Web Takvimi:** Özel günleri küçük noktalar yerine doğrudan takvim hücrelerinin içinde okunaklı etiketlerle gösterir; sağ panelde sayfa değiştirmeden gün detayını sunar.
- **Afiş Geri Sayım & Tatil Birleştirme Rehberi:** Seçilen hedefe saniye bazlı canlı geri sayım saati, gün-gün renk kodlu (`TATİL`, `İZİN`, `H.SONU`) yıllık izin birleştirme kartları ve kronolojik tarih çizelgesi.
- **6 Sütunlu İmsakiye & Ramazan Tablosu:** Diyanet açılarına uyumlu çevrimdışı güneş/astronomi hesaplayıcısı ile 24 şehir için günlük 6 vakit ve 2025–2028 Ramazan İmsakiyesi.
- **Gerçek Web Aksiyonları:** Tek tıkla yeni sekmede **Google Takvim'e Ekle**, doğrudan tarayıcıya **`.ics` takvim dosyası indirme**, 4 farklı afiş temasında **`.png` tebrik kartı indirme** ve `Ctrl+K` hızlı arama.

## Geliştirme ve Derleme

```bash
flutter pub get
dart analyze --fatal-infos
flutter test
flutter run -d chrome
flutter build web --release --base-href "/specialdays/"
```
