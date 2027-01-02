import 'dart:convert';
import 'package:http/http.dart' as http;

// Darva products — same list as the website.
// Prices are still placeholders (000 ر.س) until the real prices are set.
// To set a real price later, just change `price: 0` to the real number.

class Product {
  final int id;
  final String name;
  final String desc;
  final int price;
  final String? badge;
  final String category;
  final String img;

  const Product({
    required this.id,
    required this.name,
    required this.desc,
    required this.price,
    this.badge,
    required this.category,
    required this.img,
  });

  String get priceLabel => price == 0 ? '000 ر.س' : '$price ر.س';
}

String _img(String id) =>
    'https://images.unsplash.com/photo-$id?auto=format&fit=crop&w=800&q=80';

var categories = <String, String>{
  'all': 'الكل',
  'classic': 'كيك كلاسيك',
  'occasion': 'كيك مناسبات',
  'boxes': 'بوكسات كيك',
  'slise': 'قطع كيك',
};

var products = <Product>[
  Product(id: 1, name: 'كيك الشوكولاتة البلجيكية', desc: 'طبقات شوكولاتة داكنة مع غاناش حريري.', price: 0, badge: 'الأكثر مبيعاً', category: 'classic', img: _img('1578985545062-69928b1d9587')),
  Product(id: 2, name: 'كيك الفراولة الطازجة', desc: 'كريمة فانيليا وفراولة طازجة كل صباح.', price: 0, badge: 'جديد', category: 'classic', img: _img('1565958011703-44f9829ba187')),
  Product(id: 3, name: 'كيك الاحتفال', desc: 'مثالي لأعياد الميلاد — مع شموع وتغليف هدية.', price: 0, category: 'occasion', img: _img('1464349095431-e9a21285b5f3')),
  Product(id: 4, name: 'كوكيز', desc: 'فستق حلبي وكريمة خفيفة بطعم فاخر.', price: 0, badge: 'مميز', category: 'slise', img: _img('1558961363-fa8fdf82db35')),
  Product(id: 5, name: 'كيك العسل', desc: 'طبقات عسل ذهبي مع كريمة لينة.', price: 0, category: 'classic', img: _img('1488477181946-6428a0291777')),
  Product(id: 6, name: 'كيك الليمون', desc: 'منعش وخفيف مع طبقة ليمون لامعة.', price: 0, category: 'classic', img: _img('1606890737304-57a1ca8a5b62')),
  Product(id: 7, name: 'بوكس كيك مصغر مشكل', desc: 'قطع كيك مصغر مشكلة.', price: 0, badge: 'جديد', category: 'boxes', img: _img('1535141192574-5d4897c12636')),
  Product(id: 8, name: 'كيك التمر', desc: 'تمر فاخر مع قرفة وكريمة الكراميل.', price: 0, badge: 'جديد', category: 'classic', img: _img('1542826438-bd32f43d626f')),
  Product(id: 9, name: 'كيك الجالاكسي', desc: 'تغليف لامع بألوان المجرة — للمناسبات.', price: 0, badge: 'جديد', category: 'occasion', img: _img('1621303837174-89787a7d4729')),
  Product(id: 11, name: 'كيك الفانيليا الكلاسيك', desc: 'كيك فانيليا خفيف مع كريمة.', price: 0, category: 'classic', img: _img('1558961363-fa8fdf82db35')),
  Product(id: 12, name: 'كيك الشوكولاتة الداكنة', desc: 'طبقات شوكولاتة داكنة وغنية.', price: 0, category: 'classic', img: _img('1602351447937-745cb720612f')),
  Product(id: 13, name: 'كيك البندق للمناسبات', desc: 'كيك مناسبات مع بندق محمص.', price: 0, category: 'occasion', img: _img('1588195538326-c5b1e9f80a1b')),
  Product(id: 14, name: 'كيك الكراميل للمناسبات', desc: 'كراميل مملح مع كريمة.', price: 0, category: 'occasion', img: _img('1563729784474-d77dbb933a9e')),
  Product(id: 15, name: 'بوكس كيك فاخر', desc: 'كيك مشكل في علبة هدية.', price: 0, category: 'boxes', img: _img('1571115177098-24ec42ed204d')),
  Product(id: 16, name: 'بوكس كيك المناسبات الكبير', desc: 'كيك مشكل — مثالي للجمعات.', price: 0, category: 'boxes', img: _img('1587241321921-91a834d6d191')),
];

const sizes = <String, String>{
  'صغير': 'يكفي ٤–٦ أشخاص',
  'وسط': 'يكفي ٨–١٠ أشخاص',
  'كبير': 'يكفي ١٢–١٦ شخص',
};


/// Loads live product data edited from the Darva admin panel.
/// Falls back silently to the bundled list if offline.
Future<void> loadRemoteProducts() async {
  try {
    final uri = Uri.parse(
        'https://osnukyeghckczebwyvmq.supabase.co/rest/v1/app_data?id=eq.products&select=data');
    final res = await http.get(uri, headers: {
      'apikey': 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9zbnVreWVnaGNrY3plYnd5dm1xIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTg4ODYxMjAsImV4cCI6MjExNDQ2MjEyMH0.dPgPFzOTgk36NC19yCirToynE4RE9XII_RAJJKsAEYg',
      'Authorization': 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9zbnVreWVnaGNrY3plYnd5dm1xIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTg4ODYxMjAsImV4cCI6MjExNDQ2MjEyMH0.dPgPFzOTgk36NC19yCirToynE4RE9XII_RAJJKsAEYg',
    }).timeout(const Duration(seconds: 6));
    if (res.statusCode != 200) return;
    final rows = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
    if (rows.isEmpty) return;
    final data =
        (rows.first as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    final cats = data['categories'] as Map<String, dynamic>?;
    final items = data['products'] as List<dynamic>?;
    if (cats == null || items == null || items.isEmpty) return;
    categories = cats.map((k, v) => MapEntry(k, v.toString()));
    products = items.map((e) {
      final m = e as Map<String, dynamic>;
      return Product(
        id: (m['id'] as num).toInt(),
        name: m['name'].toString(),
        desc: m['desc'].toString(),
        price: (m['price'] as num?)?.toInt() ?? 0,
        badge: (m['badge'] as String?)?.isEmpty ?? true ? null : m['badge'].toString(),
        category: m['category'].toString(),
        img: m['img'].toString(),
      );
    }).toList();
  } catch (_) {
    // Keep bundled data.
  }
}
