# Özel Günler & Tatil Takvimi (Special Days)

Türkiye ve farklı ülkelerdeki **dinî günleri**, **ulusal bayramları**, **resmî tatilleri**, **namaz vakitleri / Ramazan imsakiyesini** ve **kişisel özel günleri** tek bir modern takvimde birleştiren; tarih listesi, canlı geri sayım, yıllık izin planlayıcı ve yerel bildirim modüllerini sunan Flutter uygulaması.

## Özellikler (MVP + 2. Faz)

- **Çoklu Takvim Görünümleri:** Aylık Grid, Haftalık Zaman Çizelgesi ve Aylık Ajanda görünümleri; kategori renk işaretleri, resmî tatil vurguları ve Hicrî takvim karşılıkları.
- **Gelişmiş Tarih Listesi:** Yaklaşanlar veya yıl (2025–2028) seçimi, Hicrî/Miladî arama, kategori filtreleri, "Sadece Hafta İçi" filtresi ve çoklu sıralama (Yakın Tarih, Uzak Tarih, A-Z).
- **Canlı Geri Sayım & Yıllık İzin Planlayıcı:** Saniye bazında canlı geri sayım sayacı, kategori bazlı sıradaki gün kartları ve 0–2.5 gün izinle yapılabilecek blok tatilleri otomatik hesaplayan Yıllık İzin & Tatil Birleştirme Planlayıcısı.
- **Namaz Vakitleri & Ramazan İmsakiyesi:** Diyanet açılarına uyumlu çevrimdışı güneş/astronomi hesaplayıcısı ile 24 şehir için günlük 6 vakit, sıradaki vakte canlı geri sayım ve 2025–2028 Ramazan İmsakiyesi tablosu.
- **Görsel Tebrik Kartı, Hazır Mesajlar ve Takvime (.ics) Aktarma:** Özel günlere özgü hazır tebrik mesajları, dinî pratik/dua bilgileri, 4 farklı temada PNG görsel tebrik kartı üretip paylaşma ve Google/Apple/Outlook takvimlerine `.ics` dışa aktarma.
- **Çoklu Ülke, Kişiselleştirme ve Bildirimler:** Türkiye, Azerbaycan, Almanya, Hollanda, Birleşik Krallık ve ABD tatil takvimleri + çevrimiçi API senkronizasyonu; 5 renk paleti (Zümrüt, Anadolu, Okyanus, Mor, Kehribar), Açık/Koyu tema ve özelleştirilebilir yerel bildirim planlayıcı.

## Çalıştırma

```bash
flutter pub get
dart analyze --fatal-infos
flutter test
flutter run
```
