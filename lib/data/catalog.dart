import 'models/store.dart';

/// A store that matched a search, with the dish that matched when the hit
/// came from the menu rather than the store's name.
class StoreSearchResult {
  const StoreSearchResult(this.store, {this.matchedDish});

  final Store store;
  final String? matchedDish;
}

/// Sample stores and menus until the backend exposes a catalog endpoint.
/// Prices are in new Syrian pounds.
abstract final class Catalog {
  static const stores = <Store>[
    Store(
      id: 'al-shami',
      name: 'الشامي للمأكولات',
      category: StoreCategory.restaurants,
      cuisine: 'مشاوي · شاورما · مقبلات',
      coverPhotoId: '1600891964599-f61ba0e24092',
      rating: 4.8,
      ratingCount: 1240,
      deliveryMinutesMin: 30,
      deliveryMinutesMax: 45,
      deliveryFee: 50,
      minimumOrder: 300,
      sections: [
        MenuSection(
          title: 'المشاوي والشاورما',
          items: [
            MenuItem(
              id: 'shami-shawarma',
              name: 'شاورما دجاج عربي',
              description: 'شاورما دجاج مقطّعة مع بطاطا مقلية وثومية ومخلل.',
              price: 350,
              photoId: '1529006557810-274b9b2fc783',
            ),
            MenuItem(
              id: 'shami-mixed-grill',
              name: 'مشاوي مشكّلة',
              description: 'كباب وشيش طاووق ولحم على الفحم مع خبز وخضار مشوية.',
              price: 1300,
              photoId: '1555939594-58d7cb561ad1',
            ),
            MenuItem(
              id: 'shami-kebab',
              name: 'كباب حلبي',
              description:
                  'سيخان من الكباب الحلبي مع بندورة مشوية وبصل بالسماق.',
              price: 900,
              photoId: '1599487488170-d11ec9c172f0',
            ),
            MenuItem(
              id: 'shami-shish',
              name: 'شيش لحم مع بطاطا',
              description: 'قطع لحم متبّلة مشوية على الفحم مع بطاطا مقلية.',
              price: 1000,
              photoId: '1603360946369-dc9bb6258143',
            ),
          ],
        ),
        MenuSection(
          title: 'المقبلات والأطباق',
          items: [
            MenuItem(
              id: 'shami-sambousek',
              name: 'سمبوسك باللحمة',
              description: 'ست قطع مقرمشة محشوة باللحم والصنوبر.',
              price: 250,
              photoId: '1601050690597-df0568f70950',
            ),
            MenuItem(
              id: 'shami-fattoush',
              name: 'فتوش',
              description: 'خضار طازجة مع خبز محمّص ودبس الرمان.',
              price: 200,
              photoId: '1625944230945-1b7dd3b949ab',
            ),
            MenuItem(
              id: 'shami-chicken-rice',
              name: 'رز بالدجاج',
              description: 'أرز بالبهارات مع دجاج مشوي ولوز محمّص.',
              price: 650,
              photoId: '1631515243349-e0cb75fb8d3a',
            ),
          ],
        ),
      ],
    ),
    Store(
      id: 'burger-house',
      name: 'برجر هاوس',
      category: StoreCategory.restaurants,
      cuisine: 'برجر · وجبات سريعة',
      coverPhotoId: '1572802419224-296b0aeee0d9',
      rating: 4.7,
      ratingCount: 980,
      deliveryMinutesMin: 25,
      deliveryMinutesMax: 35,
      deliveryFee: 50,
      minimumOrder: 400,
      sections: [
        MenuSection(
          title: 'البرجر',
          items: [
            MenuItem(
              id: 'bh-classic',
              name: 'كلاسيك برجر',
              description: 'لحم بقري مشوي مع خس وبندورة وصوص البيت.',
              price: 550,
              photoId: '1568901346375-23c9450c58cd',
            ),
            MenuItem(
              id: 'bh-double',
              name: 'دبل تشيز برجر',
              description: 'قطعتا لحم مع جبنة شيدر مذابة ومخلل.',
              price: 750,
              photoId: '1572802419224-296b0aeee0d9',
            ),
            MenuItem(
              id: 'bh-smoky',
              name: 'سموكي برجر',
              description: 'لحم مدخّن مع جبنة وبصل مكرمل.',
              price: 700,
              photoId: '1571091718767-18b5b1457add',
            ),
            MenuItem(
              id: 'bh-chicken',
              name: 'تشيكن برجر',
              description: 'صدر دجاج مقرمش مع كول سلو وصوص حار.',
              price: 500,
              photoId: '1606755962773-d324e0a13086',
            ),
          ],
        ),
        MenuSection(
          title: 'الوجبات والإضافات',
          items: [
            MenuItem(
              id: 'bh-combo',
              name: 'كومبو البرجر',
              description: 'كلاسيك برجر مع بطاطا مقلية ومشروب غازي.',
              price: 800,
              photoId: '1561758033-d89a9ad46330',
            ),
            MenuItem(
              id: 'bh-wings',
              name: 'أجنحة دجاج',
              description: 'ثماني قطع بصوص الباربكيو.',
              price: 450,
              photoId: '1619221882220-947b3d3c8861',
            ),
            MenuItem(
              id: 'bh-ribs',
              name: 'ريش مشوية',
              description: 'ريش لحم مشوية بصوص الباربكيو مع بطاطا.',
              price: 1200,
              photoId: '1544025162-d76694265947',
            ),
          ],
        ),
      ],
    ),
    Store(
      id: 'napoli',
      name: 'بيتزا نابولي',
      category: StoreCategory.restaurants,
      cuisine: 'بيتزا · باستا · سلطات',
      coverPhotoId: '1574071318508-1cdbab80d002',
      rating: 4.6,
      ratingCount: 760,
      deliveryMinutesMin: 35,
      deliveryMinutesMax: 50,
      deliveryFee: 60,
      minimumOrder: 400,
      sections: [
        MenuSection(
          title: 'البيتزا',
          items: [
            MenuItem(
              id: 'np-margherita',
              name: 'بيتزا مارغريتا',
              description: 'صلصة بندورة وجبنة موزاريلا وريحان طازج.',
              price: 600,
              photoId: '1574071318508-1cdbab80d002',
            ),
            MenuItem(
              id: 'np-veggie',
              name: 'بيتزا الخضار',
              description: 'فطر وفليفلة وزيتون مع جبنة موزاريلا.',
              price: 650,
              photoId: '1593560708920-61dd98c46a4e',
            ),
            MenuItem(
              id: 'np-chicken',
              name: 'بيتزا الدجاج',
              description: 'دجاج متبّل مع بصل وفليفلة وصوص الباربكيو.',
              price: 750,
              photoId: '1565299624946-b28f40a0ae38',
            ),
            MenuItem(
              id: 'np-pepperoni',
              name: 'بيتزا بيبروني',
              description: 'شرائح بيبروني بقري مع جبنة موزاريلا.',
              price: 800,
              photoId: '1513104890138-7c749659a591',
            ),
          ],
        ),
        MenuSection(
          title: 'الباستا والسلطات',
          items: [
            MenuItem(
              id: 'np-penne',
              name: 'بيني أرابياتا',
              description: 'معكرونة بيني بصلصة بندورة حارة.',
              price: 550,
              photoId: '1621996346565-e3dbc646d9a9',
            ),
            MenuItem(
              id: 'np-caesar',
              name: 'سلطة سيزر',
              description: 'خس وصدر دجاج وجبنة بارميزان وصوص سيزر.',
              price: 450,
              photoId: '1540189549336-e6e99c3679fe',
            ),
          ],
        ),
      ],
    ),
    Store(
      id: 'mazaj',
      name: 'قهوة مزاج',
      category: StoreCategory.cafes,
      cuisine: 'قهوة مختصة · مشروبات باردة',
      coverPhotoId: '1554118811-1e0d58224f24',
      rating: 4.9,
      ratingCount: 2100,
      deliveryMinutesMin: 15,
      deliveryMinutesMax: 25,
      deliveryFee: 40,
      minimumOrder: 150,
      sections: [
        MenuSection(
          title: 'القهوة',
          items: [
            MenuItem(
              id: 'mz-cappuccino',
              name: 'كابتشينو',
              description: 'إسبريسو مع حليب مبخّر ورغوة كثيفة.',
              price: 180,
              photoId: '1509042239860-f550ce710b93',
            ),
            MenuItem(
              id: 'mz-latte',
              name: 'لاتيه',
              description: 'إسبريسو مزدوج مع حليب ناعم.',
              price: 200,
              photoId: '1511920170033-f8396924c348',
            ),
            MenuItem(
              id: 'mz-americano',
              name: 'أمريكانو',
              description: 'إسبريسو مع ماء ساخن.',
              price: 150,
              photoId: '1514432324607-a09d9b4aefdd',
            ),
            MenuItem(
              id: 'mz-iced-latte',
              name: 'آيس لاتيه',
              description: 'إسبريسو مع حليب بارد وثلج.',
              price: 220,
              photoId: '1461023058943-07fcbe16d735',
            ),
          ],
        ),
        MenuSection(
          title: 'مشروبات ومخبوزات',
          items: [
            MenuItem(
              id: 'mz-strawberry-shake',
              name: 'ميلك شيك فريز',
              description: 'فريز طازج مع حليب وآيس كريم الفانيلا.',
              price: 250,
              photoId: '1579954115545-a95591f28bfc',
            ),
            MenuItem(
              id: 'mz-cookies',
              name: 'كوكيز بالشوكولا',
              description: 'ثلاث قطع مخبوزة يوميًا.',
              price: 150,
              photoId: '1558961363-fa8fdf82db35',
            ),
          ],
        ),
      ],
    ),
    Store(
      id: 'yasmine',
      name: 'حلويات الياسمين',
      category: StoreCategory.sweets,
      cuisine: 'كيك · دونات · حلويات',
      coverPhotoId: '1565958011703-44f9829ba187',
      rating: 4.8,
      ratingCount: 640,
      deliveryMinutesMin: 25,
      deliveryMinutesMax: 40,
      deliveryFee: 50,
      minimumOrder: 200,
      sections: [
        MenuSection(
          title: 'الكيك',
          items: [
            MenuItem(
              id: 'ys-berry-cake',
              name: 'كيك التوت',
              description: 'طبقات إسفنجية مع كريمة وتوت طازج.',
              price: 300,
              photoId: '1565958011703-44f9829ba187',
            ),
            MenuItem(
              id: 'ys-orange-cake',
              name: 'كيك البرتقال',
              description: 'كيك البرتقال مع صوص الكراميل.',
              price: 280,
              photoId: '1542826438-bd32f43d626f',
            ),
            MenuItem(
              id: 'ys-cupcake',
              name: 'كب كيك الفانيلا',
              description: 'كب كيك طري مع كريمة الزبدة.',
              price: 120,
              photoId: '1576618148400-f54bed99fcfd',
            ),
          ],
        ),
        MenuSection(
          title: 'حلويات أخرى',
          items: [
            MenuItem(
              id: 'ys-donuts',
              name: 'دونات مشكّلة',
              description: 'علبة من أربع قطع بنكهات مختلفة.',
              price: 350,
              photoId: '1551024601-bec78aea704b',
            ),
            MenuItem(
              id: 'ys-sundae',
              name: 'صنداي الشوكولا',
              description: 'آيس كريم مع صوص الشوكولا والبسكويت.',
              price: 280,
              photoId: '1563805042-7684c019e1cb',
            ),
            MenuItem(
              id: 'ys-crepe',
              name: 'كريب بالعسل',
              description: 'كريب رقيق مع عسل وموز.',
              price: 250,
              photoId: '1519676867240-f03562e64548',
            ),
          ],
        ),
      ],
    ),
    Store(
      id: 'sahtein',
      name: 'صحتين',
      category: StoreCategory.healthy,
      cuisine: 'سلطات · أطباق صحية',
      coverPhotoId: '1512621776951-a57141f2eefd',
      rating: 4.7,
      ratingCount: 410,
      deliveryMinutesMin: 20,
      deliveryMinutesMax: 35,
      deliveryFee: 0,
      minimumOrder: 300,
      sections: [
        MenuSection(
          title: 'الأطباق الصحية',
          items: [
            MenuItem(
              id: 'st-veggie-bowl',
              name: 'طبق الخضار',
              description: 'أفوكادو وحمص وخضار مشوية مع صوص الطحينة.',
              price: 550,
              photoId: '1512621776951-a57141f2eefd',
            ),
            MenuItem(
              id: 'st-chicken-bowl',
              name: 'طبق الدجاج والكينوا',
              description: 'دجاج مشوي مع كينوا وخضار طازجة.',
              price: 650,
              photoId: '1546069901-ba9599a7e63c',
            ),
            MenuItem(
              id: 'st-steak',
              name: 'ستيك مع سلطة',
              description: 'شرائح ستيك مشوية مع خضار ورقية.',
              price: 1100,
              photoId: '1504674900247-0877df9cc836',
            ),
            MenuItem(
              id: 'st-stew',
              name: 'طاجن الخضار',
              description: 'خضار مطهوة ببطء مع بهارات شرقية.',
              price: 500,
              photoId: '1541518763669-27fef04b14ea',
            ),
          ],
        ),
      ],
    ),
  ];

  static const offers = <Offer>[
    Offer(
      title: 'بيتزا طازجة من الفرن',
      storeId: 'napoli',
      photoId: '1513104890138-7c749659a591',
    ),
    Offer(
      title: 'قهوتك المفضلة خلال 20 دقيقة',
      storeId: 'mazaj',
      photoId: '1495474472287-4d71bcdd2085',
    ),
    Offer(
      title: 'كومبو البرجر مع البطاطا والمشروب',
      storeId: 'burger-house',
      photoId: '1561758033-d89a9ad46330',
    ),
    Offer(
      title: 'توصيل مجاني لكل الطلبات',
      storeId: 'sahtein',
      photoId: '1546069901-ba9599a7e63c',
    ),
  ];

  /// A representative photo for each category tile.
  static const categoryPhotos = <StoreCategory, String>{
    StoreCategory.restaurants: '1550547660-d9450f859349',
    StoreCategory.cafes: '1509042239860-f550ce710b93',
    StoreCategory.sweets: '1551024601-bec78aea704b',
    StoreCategory.healthy: '1512621776951-a57141f2eefd',
  };

  static Store storeById(String id) => stores.firstWhere((s) => s.id == id);

  /// Stores with the most ratings first.
  static List<Store> get popular =>
      [...stores]..sort((a, b) => b.ratingCount.compareTo(a.ratingCount));

  /// Matches the query against store names, cuisines and dish names,
  /// ignoring Arabic diacritics and letter-form variants.
  static List<StoreSearchResult> search(
    String query, {
    StoreCategory? category,
  }) {
    final needle = normalize(query);
    final results = <StoreSearchResult>[];
    for (final store in stores) {
      if (category != null && store.category != category) continue;
      if (needle.isEmpty ||
          normalize(store.name).contains(needle) ||
          normalize(store.cuisine).contains(needle)) {
        results.add(StoreSearchResult(store));
        continue;
      }
      for (final item in store.items) {
        if (normalize(item.name).contains(needle)) {
          results.add(StoreSearchResult(store, matchedDish: item.name));
          break;
        }
      }
    }
    return results;
  }

  static final _diacritics = RegExp('[ؐ-ًؚ-ٰٟـ]');

  /// Folds text for matching: removes tashkeel and tatweel, unifies alef,
  /// yeh and teh marbuta forms, and lowercases Latin letters.
  static String normalize(String text) => text
      .trim()
      .toLowerCase()
      .replaceAll(_diacritics, '')
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي');
}
