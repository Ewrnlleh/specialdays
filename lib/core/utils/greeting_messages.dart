import '../../models/special_day.dart';
import 'turkish_text.dart';

class GreetingHelper {
  /// Whether [day] remembers the dead, so that nobody is congratulated on it.
  /// 19 Mayıs, "Atatürk'ü Anma, Gençlik ve Spor Bayramı", is a celebration.
  static bool isMemorial(SpecialDay day) {
    final title = foldTurkish(day.title);
    return title.contains('anma gunu') || title.contains('15 temmuz');
  }

  static String? spiritualOrCivicPractice(SpecialDay day) {
    final lower = day.title.toLowerCase();
    if (lower.contains('kadir')) {
      return 'Kadir Gecesi’nde Hz. Peygamber’in tavsiye ettiği dua: "Allah’ım! Sen affedicisin, affetmeyi seversin; beni de affet." (Tirmizî, Daavât, 84).';
    }
    if (lower.contains('kandil')) {
      return 'Kandil geceleri akşam ezanıyla birlikte idrak edilir; Kur’an tilaveti, salavat, tefekkür, kırgınlıkların giderilmesi ve büyüklerin aranması tavsiye edilir.';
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
    final title = foldTurkish(day.title);

    if (isMemorial(day)) return _memorialMessages(title);

    if (title.contains('ramazan bayrami')) {
      return [
        'Sevdiklerinizle bir arada, sağlık, huzur ve bereket dolu bir Ramazan Bayramı geçirmenizi dilerim. Bayramınız mübarek olsun!',
        'Gönüllerin birleştiği, küslüklerin unutulduğu, sevgi ve kardeşlik dolu nice bayramlara. Ramazan Bayramınız kutlu olsun.',
        'Sofranızdan bereket, hanenizden huzur eksik olmasın. Hayırlı ve mutlu bayramlar dilerim.',
      ];
    }

    if (title.contains('kurban bayrami')) {
      return [
        'Paylaşmanın ve dayanışmanın bereketini yaşadığımız Kurban Bayramınız mübarek olsun. Sevdiklerinizle huzurlu bayramlar!',
        'Dualarınızın kabul, gönlünüzün ferah olduğu sağlık ve mutluluk dolu bir Kurban Bayramı dilerim.',
        'Birlik, beraberlik ve kardeşlik duygularının çoğaldığı nice güzel bayramlara. Hayırlı bayramlar!',
      ];
    }

    if (title.contains('kadir gecesi')) {
      return [
        'Bin aydan daha hayırlı olan mübarek Kadir Geceniz hayırlara, sağlık ve huzura vesile olsun.',
        'Duaların semaya yükseldiği bu müstesna gecede gönlünüzden geçen tüm güzellikler kabul olsun. Kadir Geceniz mübarek olsun.',
      ];
    }

    for (final kandil in const ['Regaib', 'Miraç', 'Berat', 'Mevlid']) {
      if (title.contains('${foldTurkish(kandil)} kandili')) {
        return [
          '$kandil Kandiliniz mübarek olsun. Bu gecenin hanenize huzur, gönlünüze ferahlık ve tüm insanlığa hayırlar getirmesini dilerim.',
          'Dualarda buluşmak dileğiyle; sağlık, bereket ve esenlik dolu bir $kandil Kandili dilerim.',
        ];
      }
    }

    if (title.contains('uc aylar')) {
      return [
        'Üç aylarınız mübarek olsun. Recep, Şaban ve Ramazan aylarını sağlık ve huzur içinde geçirmenizi dilerim.',
        'Rahmet ve bereket mevsimi üç ayların hanenize huzur, gönlünüze ferahlık getirmesini dilerim.',
      ];
    }

    if (title.contains('ramazan baslangici')) {
      return [
        'On bir ayın sultanı Ramazan-ı Şerif’in sofranıza bereket, kalbinize huzur ve sağlık getirmesini dilerim. Hayırlı Ramazanlar!',
        'Hoş geldin Ya Şehr-i Ramazan! Tutulan oruçların ve edilen duaların kabul olması dileğiyle.',
      ];
    }

    if (title.contains('asure')) {
      return [
        'Aşure gününüzün bereketli geçmesini dilerim. Paylaştıkça çoğalan sofranızdan huzur eksik olmasın.',
        'Bu anlamlı günde Kerbela şehitlerini rahmetle anıyor, hanenize bereket ve huzur diliyorum.',
      ];
    }

    if (title.contains('29 ekim') || title.contains('cumhuriyet')) {
      return [
        'Cumhuriyetimizin kuruluşunun yıl dönümünde Gazi Mustafa Kemal Atatürk ve silah arkadaşlarını saygı ve minnetle anıyorum. 29 Ekim Cumhuriyet Bayramımız kutlu olsun!',
        'Özgürlük ve bağımsızlığımızın en büyük eseri olan Cumhuriyetimiz ilelebet payidar kalacaktır. Cumhuriyet Bayramımız kutlu olsun!',
      ];
    }

    if (title.contains('23 nisan')) {
      return [
        'Geleceğimizin teminatı çocuklarımızın ve tüm ulusumuzun 23 Nisan Ulusal Egemenlik ve Çocuk Bayramı kutlu olsun!',
        'Egemenliğin millete verilişinin yıl dönümü ve dünya çocuklarının bayramı 23 Nisan kutlu olsun!',
      ];
    }

    if (title.contains('19 mayis')) {
      return [
        'Kurtuluş meşalesinin yakıldığı 19 Mayıs Atatürk’ü Anma, Gençlik ve Spor Bayramımız kutlu olsun!',
        'Gazi Mustafa Kemal Atatürk’ün gençliğe armağan ettiği 19 Mayıs Bayramımız coşku ve gururla kutlu olsun!',
      ];
    }

    if (title.contains('30 agustos')) {
      return [
        'Büyük Zafer’in yıl dönümünde başta Gazi Mustafa Kemal Atatürk olmak üzere tüm kahramanlarımızı minnetle anıyorum. 30 Ağustos Zafer Bayramımız kutlu olsun!',
        'Bağımsızlık ve zafer ruhunun simgesi 30 Ağustos Zafer Bayramımız kutlu olsun!',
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

  static List<String> _memorialMessages(String title) {
    if (title.contains('10 kasim')) {
      return const [
        'Cumhuriyetimizin kurucusu Gazi Mustafa Kemal Atatürk’ü saygı, özlem ve minnetle anıyoruz.',
      ];
    }
    if (title.contains('canakkale')) {
      return const [
        'Çanakkale Zaferi’nin yıl dönümünde aziz şehitlerimizi rahmet, saygı ve minnetle anıyoruz.',
        'Bu toprakları vatan kılan Çanakkale kahramanlarını saygıyla anıyoruz.',
      ];
    }
    if (title.contains('15 temmuz')) {
      return const [
        '15 Temmuz Demokrasi ve Millî Birlik Günü’nde şehitlerimizi rahmetle, gazilerimizi minnetle anıyoruz.',
      ];
    }
    return const ['Sevgi, saygı ve özlemle anıyoruz.'];
  }
}
