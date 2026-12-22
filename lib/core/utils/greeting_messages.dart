import '../../models/special_day.dart';

class GreetingHelper {
  static String? spiritualOrCivicPractice(SpecialDay day) {
    final lower = day.title.toLowerCase();
    if (lower.contains('kadir')) {
      return 'Kadir Gecesi\'nde Hz. Peygamber\'in tavsiye ettiği dua: "Allah\'ım! Sen affedicisin, affetmeyi seversin; beni de affet." (Tirmizî, Daavât, 84).';
    }
    if (lower.contains('kandil')) {
      return 'Kandil geceleri akşam ezanıyla birlikte idrak edilir; Kur\'an tilaveti, salavat, tefekkür, kırgınlıkların giderilmesi ve büyüklerin aranması tavsiye edilir.';
    }
    if (lower.contains('ramazan başlangıcı')) {
      return 'Ramazan ayında oruç, teravih namazı, mukabele geleneği, sadaka ve fitre ile yardımlaşma bilinci öne çıkar.';
    }
    if (lower.contains('ramazan bayramı')) {
      return 'Bayram sabahı gusül almak, güzel kıyafetler giymek, bayram namazına gitmeden önce tatlı bir şey yemek ve sıla-i rahim (akraba ziyareti) yapmak sünnettir.';
    }
    if (lower.contains('kurban bayramı')) {
      return 'Arefe günü sabah namazından bayramın 4. günü ikindi namazına kadar toplam 23 vakit farz namazların ardından teşrik tekbiri getirilir.';
    }
    if (lower.contains('aşure')) {
      return 'Muharrem ayının 9-10 veya 10-11. günlerinde oruç tutmak ve komşularla aşure ikramlaşmak asırlık bir bereket geleneğidir.';
    }
    return null;
  }

  static List<String> messagesFor(SpecialDay day) {
    final lower = day.title.toLowerCase();

    if (lower.contains('ramazan bayramı')) {
      return [
        'Sevdiklerinizle bir arada, sağlık, huzur ve bereket dolu bir Ramazan Bayramı geçirmenizi dilerim. Bayramınız mübarek olsun!',
        'Gönüllerin birleştiği, küslüklerin unutulduğu, sevgi ve kardeşlik dolu nice bayramlara. Ramazan Bayramınız kutlu olsun.',
        'Sofranızdan bereket, hanenizden huzur eksik olmasın. Hayırlı ve mutlu bayramlar dilerim.',
      ];
    }

    if (lower.contains('kurban bayramı')) {
      return [
        'Paylaşmanın ve dayanışmanın bereketini yaşadığımız Kurban Bayramınız mübarek olsun. Sevdiklerinizle huzurlu bayramlar!',
        'Dualarınızın kabul, gönlünüzün ferah olduğu sağlık ve mutluluk dolu bir Kurban Bayramı dilerim.',
        'Birlik, beraberlik ve kardeşlik duygularının çoğaldığı nice güzel bayramlara. Hayırlı bayramlar!',
      ];
    }

    if (lower.contains('kadir')) {
      return [
        'Bin aydan daha hayırlı olan mübarek Kadir Geceniz hayırlara, sağlık ve huzura vesile olsun.',
        'Duaların semaya yükseldiği bu müstesna gecede gönlünüzden geçen tüm güzellikler kabul olsun. Kadir Geceniz mübarek olsun.',
      ];
    }

    if (lower.contains('kandil') || lower.contains('üç aylar')) {
      return [
        '${day.title} gecenizin hanenize huzur, gönlünüze ferahlık ve tüm insanlığa hayırlar getirmesini dilerim. Kandiliniz mübarek olsun.',
        'Dualarda buluşmak dileğiyle; sağlık, bereket ve esenlik dolu bir kandil gecesi dilerim.',
      ];
    }

    if (lower.contains('ramazan başlangıcı')) {
      return [
        'On bir ayın sultanı Ramazan-ı Şerif\'in sofranıza bereket, kalbinize huzur ve sağlık getirmesini dilerim. Hayırlı Ramazanlar!',
        'Hoş geldin Ya Şehr-i Ramazan! Tutulan oruçların ve edilen duaların kabul olması dileğiyle.',
      ];
    }

    if (lower.contains('29 ekim') || lower.contains('cumhuriyet')) {
      return [
        'Cumhuriyetimizin kuruluşunun yıl dönümünde Gazi Mustafa Kemal Atatürk ve silah arkadaşlarını saygı ve minnetle anıyorum. 29 Ekim Cumhuriyet Bayramımız kutlu olsun!',
        'Özgürlük ve bağımsızlığımızın en büyük eseri olan Cumhuriyetimiz ilelebet payidar kalacaktır. Cumhuriyet Bayramımız kutlu olsun!',
      ];
    }

    if (lower.contains('23 nisan')) {
      return [
        'Geleceğimizin teminatı çocuklarımızın ve tüm ulusumuzun 23 Nisan Ulusal Egemenlik ve Çocuk Bayramı kutlu olsun!',
        'Egemenliğin millete verilişinin yıl dönümü ve dünya çocuklarının bayramı 23 Nisan kutlu olsun!',
      ];
    }

    if (lower.contains('19 mayıs')) {
      return [
        'Kurtuluş meşalesinin yakıldığı 19 Mayıs Atatürk\'ü Anma, Gençlik ve Spor Bayramımız kutlu olsun!',
        'Gazi Mustafa Kemal Atatürk\'ün gençliğe armağan ettiği 19 Mayıs Bayramımız coşku ve gururla kutlu olsun!',
      ];
    }

    if (lower.contains('30 ağustos')) {
      return [
        'Büyük Zafer\'in yıl dönümünde başta Gazi Mustafa Kemal Atatürk olmak üzere tüm kahramanlarımızı minnetle anıyorum. 30 Ağustos Zafer Bayramımız kutlu olsun!',
        'Bağımsızlık ve zafer ruhunun simgesi 30 Ağustos Zafer Bayramımız kutlu olsun!',
      ];
    }

    if (lower.contains('10 kasım')) {
      return [
        'Cumhuriyetimizin kurucusu Gazi Mustafa Kemal Atatürk\'ü saygı, özlem ve minnetle anıyoruz.',
      ];
    }

    if (day.category == DayCategory.personal) {
      return [
        '${day.title} kutlu olsun! Sağlık, mutluluk ve huzur dolu nice güzel yıllara.',
        'Bu özel günde tüm dileklerinin gerçekleşmesini dilerim. İyi ki varsın!',
      ];
    }

    return [
      '${day.title} kutlu olsun! Sağlık, huzur ve mutluluk getirmesi dileğiyle.',
      'Sevdiklerinizle birlikte güzel anılar biriktireceğiniz anlamlı bir ${day.title} dilerim.',
    ];
  }
}
