class CoffeeStick {
  const CoffeeStick({
    required this.id,
    required this.zhTw,
    required this.zh,
    required this.en,
    required this.idName,
    required this.grams,
    this.packSize,
    this.studyYear,
    required this.mg,
    required this.source,
    required this.sourceUrl,
    this.tolerancePercent,
  }) : assert((packSize == null) != (studyYear == null)),
       assert(grams > 0 && mg > 0);
  final String id, zhTw, zh, en, idName, source, sourceUrl;
  final double grams, mg;
  final int? packSize, studyYear;
  final int? tolerancePercent;
  String name(String locale) {
    if (locale.startsWith('id')) return idName;
    if (locale == 'zh') return zh;
    if (locale.startsWith('zh')) return zhTw;
    return en;
  }

  bool matches(String query) => [
    zhTw,
    zh,
    en,
    idName,
  ].any((name) => name.toLowerCase().contains(query.trim().toLowerCase()));

  double? sticksFor(double targetMg) =>
      targetMg.isFinite && targetMg > 0 && targetMg <= 500
          ? targetMg / mg
          : null;

  static double? parseActual(String text) {
    final value = text.trim().replaceAll(',', '.');
    if (!RegExp(
      r'^(?:[0-9]{1,3}(?:\.[0-9]{1,2})?|\.[0-9]{1,2})$',
    ).hasMatch(value))
      return null;
    final quantity = double.tryParse(value);
    return quantity != null && quantity.isFinite && quantity > 0
        ? quantity
        : null;
  }
}

// Values refer to these retail packages, not to all products of a brand.
const coffeeSticks = <CoffeeStick>[
  CoffeeStick(
    id: 'nescafe-original-15',
    zhTw: '雀巢 原味三合一',
    zh: '雀巢 原味三合一',
    en: 'NESCAFÉ Original 3-in-1',
    idName: 'NESCAFÉ Original 3-in-1',
    grams: 15,
    packSize: 100,
    mg: 36.8,
    source: 'Tsai Fong',
    sourceUrl: 'https://tsaifongfood.cyberbiz.co/products/m21619120',
  ),
  CoffeeStick(
    id: 'g7-3in1-16',
    zhTw: 'G7 三合一（鴻億進口）',
    zh: 'G7 三合一（鸿亿进口）',
    en: 'G7 3-in-1 (Hong Yi import)',
    idName: 'G7 3-in-1 (impor Hong Yi)',
    grams: 16,
    packSize: 50,
    mg: 40,
    source: 'Kingstone',
    sourceUrl: 'https://www.kingstone.com.tw/basic/3040000018319/',
  ),
  CoffeeStick(
    id: 'barista-2in1-21',
    zhTw: '西雅圖 二合一',
    zh: '西雅图 二合一',
    en: 'Barista 2-in-1 Latte',
    idName: 'Barista Latte 2-in-1',
    grams: 21,
    packSize: 100,
    mg: 120,
    source: 'Costco Taiwan #109399',
    sourceUrl:
        'https://www.costco.com.tw/Food-Dining/Drinks/Coffee/Barista-2-In-1-Instant-Coffee-Latte-21-g-X-100-Count/p/109399',
  ),
  CoffeeStick(
    id: 'brown-mandheling-23',
    zhTw: '伯朗 極厚系奢濃曼特寧三合一',
    zh: '伯朗 极厚系奢浓曼特宁三合一',
    en: 'Mr. Brown Mandheling Reserve 3-in-1',
    idName: 'Mr. Brown Mandheling Reserve 3-in-1',
    grams: 23,
    packSize: 15,
    mg: 140,
    source: 'King Car',
    sourceUrl: 'https://www.kingcar.tw/products/mandeling-reserve-blend-3in1',
  ),
  CoffeeStick(
    id: 'mocca-white-36',
    zhTw: '摩卡 白咖啡三合一',
    zh: '摩卡 白咖啡三合一',
    en: 'Mocca White Coffee 3-in-1',
    idName: 'Mocca Kopi Putih 3-in-1',
    grams: 36,
    packSize: 15,
    mg: 147.6,
    source: 'Mocca Coffee',
    sourceUrl:
        'https://www.moccacoffee.com.tw/portal_c1_cnt_page.php?button_num=c1&cnt_id=30197&folder_id=6159&owner_num=c1_30560',
  ),
  CoffeeStick(
    id: 'brown-mandheling-10-5',
    zhTw: '伯朗 重焙曼特寧二合一（無糖）',
    zh: '伯朗 重焙曼特宁二合一（无糖）',
    en: 'Mr. Brown Toasty Mandheling 2-in-1',
    idName: 'Mr. Brown Toasty Mandheling 2-in-1',
    grams: 10.5,
    packSize: 30,
    mg: 75,
    source: 'King Car',
    sourceUrl: 'https://www.kingcar.tw/products/toasty-mandheling-blend-2in1',
  ),
  CoffeeStick(
    id: 'brown-latte-23',
    zhTw: '伯朗 極厚系奢馥拿鐵二合一',
    zh: '伯朗 极厚系奢馥拿铁二合一',
    en: 'Mr. Brown Latte Reserve 2-in-1',
    idName: 'Mr. Brown Latte Reserve 2-in-1',
    grams: 23,
    packSize: 15,
    mg: 154,
    source: 'King Car',
    sourceUrl: 'https://www.kingcar.tw/products/latte-reserve-blend-3in1',
  ),
  CoffeeStick(
    id: 'brown-blue-mountain-23',
    zhTw: '伯朗 極厚系奢醇藍山三合一',
    zh: '伯朗 极厚系奢醇蓝山三合一',
    en: 'Mr. Brown Blue Mountain Reserve 3-in-1',
    idName: 'Mr. Brown Blue Mountain Reserve 3-in-1',
    grams: 23,
    packSize: 15,
    mg: 140,
    source: 'King Car',
    sourceUrl:
        'https://www.kingcar.tw/products/blue-bountain-reserve-blend-3in1',
  ),
  CoffeeStick(
    id: 'mocca-french-16',
    zhTw: '摩卡 法式拿鐵二合一（無糖）',
    zh: '摩卡 法式拿铁二合一（无糖）',
    en: 'Mocca French Latte 2-in-1 (unsweetened)',
    idName: 'Mocca French Latte 2-in-1 (tanpa gula)',
    grams: 16,
    packSize: 100,
    mg: 83.2,
    source: 'Mocca Coffee',
    sourceUrl:
        'https://www.moccacoffee.com.tw/portal_c1_cnt_page.php?button_num=c1&cnt_id=139417&folder_id=6157&owner_num=c1_30560',
  ),
  CoffeeStick(
    id: 'mocca-blend-16',
    zhTw: '摩卡 特調咖啡',
    zh: '摩卡 特调咖啡',
    en: 'Mocca Special Blend',
    idName: 'Mocca Kopi Racikan Spesial',
    grams: 16,
    packSize: 30,
    mg: 57.8,
    source: 'Mocca Coffee',
    sourceUrl:
        'https://www.moccacoffee.com.tw/portal_c1_cnt_page.php?button_num=c1&cnt_id=30205&folder_id=6159&owner_num=c1_30560',
  ),
  CoffeeStick(
    id: 'maxim-mochagold-light',
    zhTw: 'MAXIM 麥心 摩卡減糖三合一',
    zh: 'MAXIM 麦心 摩卡减糖三合一',
    en: 'MAXIM Mochagold Light 3-in-1',
    idName: 'MAXIM Mochagold Light 3-in-1',
    grams: 11.8,
    packSize: 100,
    mg: 59,
    source: 'K Style',
    sourceUrl: 'https://www.k-style.com.tw/products/mx73',
  ),
  CoffeeStick(
    id: 'maxim-whitegold',
    zhTw: 'MAXIM 麥心 白金經典三合一',
    zh: 'MAXIM 麦心 白金经典三合一',
    en: 'MAXIM Whitegold Mild 3-in-1',
    idName: 'MAXIM Whitegold Mild 3-in-1',
    grams: 11.7,
    packSize: 20,
    mg: 36.4,
    source: 'K Style',
    sourceUrl: 'https://www.k-style.com.tw/products/mx106',
  ),
  CoffeeStick(
    id: 'kanu-original-latte',
    zhTw: 'MAXIM KANU 無糖拿鐵',
    zh: 'MAXIM KANU 无糖拿铁',
    en: 'MAXIM KANU Original Latte',
    idName: 'MAXIM KANU Original Latte',
    grams: 13.5,
    packSize: 50,
    mg: 46,
    source: 'K Style',
    sourceUrl: 'https://www.k-style.com.tw/products/mx14',
  ),
  CoffeeStick(
    id: 'kanu-matcha',
    zhTw: 'MAXIM KANU 抹茶拿鐵咖啡',
    zh: 'MAXIM KANU 抹茶拿铁咖啡',
    en: 'MAXIM KANU Matcha Latte Coffee',
    idName: 'MAXIM KANU Kopi Matcha Latte',
    grams: 17.3,
    packSize: 24,
    mg: 38,
    source: 'K Style',
    sourceUrl: 'https://www.k-style.com.tw/products/mx151',
  ),
  CoffeeStick(
    id: 'oldtown-classic-40',
    zhTw: '舊街場 經典白咖啡三合一',
    zh: '旧街场 经典白咖啡三合一',
    en: 'OLDTOWN Classic White Coffee 3-in-1',
    idName: 'OLDTOWN Kopi Putih Klasik 3-in-1',
    grams: 40,
    packSize: 15,
    mg: 40,
    source: 'Faruda',
    sourceUrl: 'https://faruda.com/shopping/pro_shopping.php?productID=17010',
    tolerancePercent: 20,
  ),
];

// Historical samples are for comparison only. Keep them out of the intake
// picker until the current retail package and caffeine label are verified.
const recommendationSticks = <CoffeeStick>[
  CoffeeStick(
    id: 'luwak-white-original-20',
    zhTw: 'Luwak White Koffie 原味白咖啡（印尼）',
    zh: 'Luwak White Koffie 原味白咖啡（印尼）',
    en: 'Luwak White Coffee Original',
    idName: 'Luwak White Koffie Original',
    grams: 20,
    mg: 40.13,
    studyYear: 2018,
    source: 'Journal of Food and Nutrition Research 6(8), Table 5',
    sourceUrl: 'https://pubs.sciepub.com/jfnr/6/8/5/jfnr-6-8-5.pdf#page=4',
  ),
  CoffeeStick(
    id: 'indocafe-cappuccino-25',
    zhTw: 'Indocafe 卡布奇諾（印尼）',
    zh: 'Indocafe 卡布奇诺（印尼）',
    en: 'Indocafe Cappuccino',
    idName: 'Indocafe Cappuccino',
    grams: 25,
    mg: 108,
    studyYear: 2010,
    source: 'Gizi Indon 33(2), Daftar 1',
    sourceUrl:
        'https://download.garuda.kemdikbud.go.id/article.php?article=887902'
        '&title=PENGARUH+KONSUMSI+KOPI+TERHADAP+KEJADIAN+DIABETES+MELITUS+TIPE+2'
        '+Studi+Follow+up+Gangguan+Toleransi+Glukosa+di+Depok+Jawa+Barat+Tahun+2001-2008'
        '&val=10794#page=5',
  ),
  ...coffeeSticks,
];
