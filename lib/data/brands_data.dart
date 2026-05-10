// ignore_for_file: constant_identifier_names
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/brand.dart';

// ─────────────────────────────────────────────────────────────────────────────
// URL helpers
// ─────────────────────────────────────────────────────────────────────────────
const kBrandWebsite = <String, String>{
  'nike':         'https://www.nike.com/in',
  'zara':         'https://www.zara.com/in',
  'hm':           'https://www2.hm.com/en_in',
  'levis':        'https://www.levi.com/IN/en_IN',
  'adidas':       'https://www.adidas.co.in',
  'puma':         'https://in.puma.com',
  'myntra':       'https://www.myntra.com',
  'apple':        'https://www.apple.com/in',
  'samsung':      'https://www.samsung.com/in',
  'boat':         'https://www.boat-lifestyle.com',
  'oneplus':      'https://www.oneplus.com/in',
  'croma':        'https://www.croma.com',
  'swiggy':       'https://www.swiggy.com',
  'zomato':       'https://www.zomato.com',
  'dominos':      'https://www.dominos.co.in',
  "mcdonald's":   'https://www.mcdonalds.co.in',
  'mcdonalds':    'https://www.mcdonalds.co.in',
  'kfc':          'https://www.kfc.co.in',
  'starbucks':    'https://www.starbucks.in',
  'nykaa':        'https://www.nykaa.com',
  'mamaearth':    'https://mamaearth.in',
  'thebodyshop':  'https://www.thebodyshop.com/en-in',
  'lakme':        'https://www.lakmeindia.com',
  'sugar':        'https://in.sugarcosmetics.com',
  'bigbasket':    'https://www.bigbasket.com',
  'blinkit':      'https://blinkit.com',
  'zepto':        'https://www.zeptonow.com',
  'netflix':      'https://www.netflix.com',
  'spotify':      'https://www.spotify.com/in-en',
  'bookmyshow':   'https://in.bookmyshow.com',
  'nc1':          'https://neo-cartel.com',
};

const kOfflineBrands = {'bata', 'chaayos', 'fabindia', 'dmart', 'pvr'};

const kStoreHours = <String, String>{
  'nike':       '10:00 AM – 9:00 PM',
  'zara':       '10:00 AM – 9:30 PM',
  'hm':         '10:00 AM – 9:00 PM',
  'levis':      '10:00 AM – 8:30 PM',
  'uniqlo':     '10:00 AM – 9:00 PM',
  'nc1':        '11:00 AM – 8:00 PM',
  'adidas':     '10:00 AM – 9:00 PM',
  'puma':       '10:30 AM – 8:30 PM',
  'newbalance': '10:00 AM – 8:00 PM',
  'converse':   '10:00 AM – 8:00 PM',
  'apple':      '10:00 AM – 8:00 PM',
  'samsung':    '10:00 AM – 8:30 PM',
  'jbl':        '10:30 AM – 8:00 PM',
  'mcdonalds':  '6:00 AM – 11:00 PM',
  'starbucks':  '7:00 AM – 10:00 PM',
  'subway':     '8:00 AM – 10:00 PM',
  'kfc':        '10:00 AM – 11:00 PM',
  'sephora':    '10:00 AM – 9:00 PM',
  'mac':        '10:00 AM – 8:30 PM',
  'walmart':    '8:00 AM – 10:00 PM',
  'target':     '8:00 AM – 10:00 PM',
};

const kStoreAddress = <String, String>{
  'nike':       'Nike Store, Phoenix Marketcity, Viman Nagar, Pune 411014',
  'zara':       'Zara, Pavilion Mall, Nagar Road, Pune 411014',
  'hm':         'H&M, Westend Mall, Aundh, Pune 411007',
  'levis':      "Levi's, Inorbit Mall, Wakad, Pune 411057",
  'uniqlo':     'UNIQLO, Pavilion Mall, Nagar Road, Pune 411014',
  'nc1':        'Neo Cartel, Koregaon Park Annexe, Pune 411036',
  'adidas':     'Adidas, MG Road, Camp, Pune 411001',
  'puma':       'Puma, Inorbit Mall, Wakad, Pune 411057',
  'newbalance': 'New Balance, Phoenix Marketcity, Viman Nagar, Pune 411014',
  'converse':   'Converse, Westend Mall, Aundh, Pune 411007',
  'apple':      'Apple Premium Reseller, MG Road, Pune 411001',
  'samsung':    'Samsung Smart Café, FC Road, Shivajinagar, Pune 411005',
  'jbl':        'JBL Store, Phoenix Marketcity, Viman Nagar, Pune 411014',
  'mcdonalds':  "McDonald's, FC Road, Deccan Gymkhana, Pune 411004",
  'starbucks':  'Starbucks, Koregaon Park, Pune 411001',
  'subway':     'Subway, Baner-Aundh Road, Baner, Pune 411045',
  'kfc':        'KFC, SB Road, Shivajinagar, Pune 411016',
  'sephora':    'Sephora, Phoenix Marketcity, Viman Nagar, Pune 411014',
  'mac':        'MAC Cosmetics, Westend Mall, Aundh, Pune 411007',
  'walmart':    'Walmart Best Price, Hadapsar, Pune 411028',
  'target':     'Target, Magarpatta City, Hadapsar, Pune 411013',
};

List<(String title, String badge)> brandOffers(Brand b) {
  return switch (b.category) {
    'Fashion' || 'Footwear' => [
      ('15% off on all items', 'SPIN'),
      ('Buy 2 Get 1 Free on accessories', 'IN-STORE'),
      ('Extra 10% off on app orders', 'APP ONLY'),
    ],
    'Electronics' => [
      ('₹500 off on purchases above ₹5,000', 'SPIN'),
      ('Free accessories on select products', 'IN-STORE'),
      ('No-cost EMI on orders above ₹3,000', 'OFFER'),
    ],
    'Food' => [
      ('Buy 1 Get 1 on beverages', 'SPIN'),
      ('20% off on weekend orders', 'WEEKEND'),
      ('Free dessert on orders above ₹299', 'IN-STORE'),
    ],
    'Beauty' => [
      ('20% off on skincare range', 'SPIN'),
      ('Free sample with every purchase', 'IN-STORE'),
      ('Double loyalty points this week', 'MEMBERS'),
    ],
    'Grocery' => [
      ('10% off on first order', 'NEW USER'),
      ('Free delivery on orders above ₹499', 'OFFER'),
      ('5% cashback on wallet payments', 'CASHBACK'),
    ],
    'Entertainment' => [
      ('1 month free trial', 'SPIN'),
      ('30% off on annual plan', 'LIMITED'),
      ('Family plan at best price', 'OFFER'),
    ],
    _ => [
      ('Special discount available', 'OFFER'),
      ('Loyalty rewards on every purchase', 'MEMBERS'),
    ],
  };
}

Future<void> launchMaps(String brandId, String brandName) async {
  final q = Uri.encodeComponent('$brandName Store Pune');
  await launchUrl(Uri.parse('https://maps.google.com/?q=$q'), mode: LaunchMode.externalApplication);
}

Future<void> launchWebsite(String brandId, String brandName) async {
  final url = kBrandWebsite[brandId.toLowerCase()] ?? 'https://www.google.com/search?q=${Uri.encodeComponent(brandName)}';
  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

// ─────────────────────────────────────────────────────────────────────────────
// Logo URLs (Clearbit) — 30 brands
// ─────────────────────────────────────────────────────────────────────────────
const Map<String, String> kLogoUrls = {
  'nike':         'https://logo.clearbit.com/nike.com',
  'adidas':       'https://logo.clearbit.com/adidas.com',
  'puma':         'https://logo.clearbit.com/puma.com',
  'newbalance':   'https://logo.clearbit.com/newbalance.com',
  'converse':     'https://logo.clearbit.com/converse.com',
  'zara':         'https://logo.clearbit.com/zara.com',
  'hm':           'https://logo.clearbit.com/hm.com',
  'levis':        'https://logo.clearbit.com/levi.com',
  'ralphlauren':  'https://logo.clearbit.com/ralphlauren.com',
  'uniqlo':       'https://logo.clearbit.com/uniqlo.com',
  'apple':        'https://logo.clearbit.com/apple.com',
  'samsung':      'https://logo.clearbit.com/samsung.com',
  'sony':         'https://logo.clearbit.com/sony.com',
  'bose':         'https://logo.clearbit.com/bose.com',
  'jbl':          'https://logo.clearbit.com/jbl.com',
  'mcdonalds':    'https://logo.clearbit.com/mcdonalds.com',
  'starbucks':    'https://logo.clearbit.com/starbucks.com',
  'subway':       'https://logo.clearbit.com/subway.com',
  'dominos':      'https://logo.clearbit.com/dominos.com',
  'kfc':          'https://logo.clearbit.com/kfc.com',
  'sephora':      'https://logo.clearbit.com/sephora.com',
  'mac':          'https://logo.clearbit.com/maccosmetics.com',
  'loreal':       'https://logo.clearbit.com/loreal.com',
  'ulta':         'https://logo.clearbit.com/ulta.com',
  'walmart':      'https://logo.clearbit.com/walmart.com',
  'target':       'https://logo.clearbit.com/target.com',
  'wholefoods':   'https://logo.clearbit.com/wholefoodsmarket.com',
  'costco':       'https://logo.clearbit.com/costco.com',
  'netflix':      'https://logo.clearbit.com/netflix.com',
  'spotify':      'https://logo.clearbit.com/spotify.com',
  'myntra':       'https://logo.clearbit.com/myntra.com',
  'swiggy':       'https://logo.clearbit.com/swiggy.com',
  'zomato':       'https://logo.clearbit.com/zomato.com',
  'nykaa':        'https://logo.clearbit.com/nykaa.com',
  'bigbasket':    'https://logo.clearbit.com/bigbasket.com',
  'blinkit':      'https://logo.clearbit.com/blinkit.com',
  'nc1':          'https://i.postimg.cc/4mMVfBS8/Whats-App-Image-2024-07-19-at-15-55-30-(1).jpg',
};

const Map<String, Color> kBrandColors = {
  'nike':        Color(0xFF000000), 'zara':        Color(0xFF000000),
  'hm':          Color(0xFFE50914), 'levis':       Color(0xFF0057A8),
  'ralphlauren': Color(0xFF002366), 'uniqlo':      Color(0xFFFF0000),
  'myntra':      Color(0xFFFF3F6C), 'adidas':      Color(0xFF000000),
  'puma':        Color(0xFFE50914), 'newbalance':  Color(0xFFCF0A2C),
  'converse':    Color(0xFF000000), 'apple':       Color(0xFF444444),
  'samsung':     Color(0xFF1428A0), 'sony':        Color(0xFF000000),
  'bose':        Color(0xFF000000), 'jbl':         Color(0xFFEB6E1F),
  'mcdonalds':   Color(0xFFDA291C), 'starbucks':   Color(0xFF00704A),
  'subway':      Color(0xFF009543), 'dominos':     Color(0xFF006491),
  'kfc':         Color(0xFFE4022D), 'swiggy':      Color(0xFFFC8019),
  'zomato':      Color(0xFFE23744), 'sephora':     Color(0xFFE2003A),
  'mac':         Color(0xFF000000), 'loreal':      Color(0xFFBB1F24),
  'ulta':        Color(0xFF2C2260), 'nykaa':       Color(0xFFFC2779),
  'walmart':     Color(0xFF0071CE), 'target':      Color(0xFFCC0000),
  'wholefoods':  Color(0xFF00674B), 'costco':      Color(0xFF005DAA),
  'bigbasket':   Color(0xFF00897B), 'blinkit':     Color(0xFF1E88E5),
  'netflix':     Color(0xFFE50914), 'spotify':     Color(0xFF1DB954),
};

// ─────────────────────────────────────────────────────────────────────────────
// Brand label styles — styled text for coupon card top section
// ─────────────────────────────────────────────────────────────────────────────
class BLS {
  const BLS(this.bg, this.label, this.style);
  final Color bg;
  final String label;
  final TextStyle style;
}

const Map<String, BLS> kBLS = {
  'nike':       BLS(Color(0xFF111111), 'NIKE',        TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 3, fontStyle: FontStyle.italic)),
  'zara':       BLS(Color(0xFF1A1A1A), 'ZARA',        TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w300, letterSpacing: 6)),
  'hm':         BLS(Color(0xFFE50914), 'H&M',         TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700)),
  'starbucks':  BLS(Color(0xFF00704A), '★ STARBUCKS', TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 1)),
  'swiggy':     BLS(Color(0xFFFC8019), 'swiggy',      TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
  'zomato':     BLS(Color(0xFFE23744), 'zomato',      TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
  'mcdonalds':  BLS(Color(0xFFDA291C), "McDonald's",  TextStyle(color: Color(0xFFFFC72C), fontSize: 20, fontWeight: FontWeight.w700, fontStyle: FontStyle.italic)),
  'kfc':        BLS(Color(0xFFE53935), 'KFC',         TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 2)),
  'nykaa':      BLS(Color(0xFFFC2779), 'nykaa',       TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w300)),
  'netflix':    BLS(Color(0xFFE50914), 'NETFLIX',     TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 4)),
  'spotify':    BLS(Color(0xFF1DB954), 'Spotify',     TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
  'samsung':    BLS(Color(0xFF1428A0), 'SAMSUNG',     TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: 2)),
  'apple':      BLS(Color(0xFF444444), 'apple',       TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w200)),
  'adidas':     BLS(Color(0xFF000000), 'adidas',      TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
  'puma':       BLS(Color(0xFFD40000), 'PUMA',        TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
  'bigbasket':  BLS(Color(0xFF00897B), 'bb',          TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
  'blinkit':    BLS(Color(0xFF1E88E5), 'blinkit',     TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
  'zepto':      BLS(Color(0xFF7C3AED), 'zepto',       TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
  'dmart':      BLS(Color(0xFF1565C0), 'DMart',       TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
  'bookmyshow': BLS(Color(0xFFE53935), 'BMS',         TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
  'pvr':        BLS(Color(0xFF1A237E), 'PVR',         TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: 4)),
  'jackpot':    BLS(Color(0xFFB8860B), '⭐ LIFE COUPON', TextStyle(color: Color(0xFFFFD700), fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 2)),
  'levis':      BLS(Color(0xFF0057A8), "Levi's",      TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
  'ralphlauren':BLS(Color(0xFF002366), 'RALPH LAUREN',TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w300, letterSpacing: 3)),
  'uniqlo':     BLS(Color(0xFFFF0000), 'UNIQLO',      TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 2)),
  'myntra':     BLS(Color(0xFFFF3F6C), 'M',           TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
  'converse':   BLS(Color(0xFF000000), 'Converse',    TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
  'newbalance': BLS(Color(0xFFCF0A2C), 'New Balance', TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
  'sony':       BLS(Color(0xFF000000), 'SONY',        TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: 3)),
  'bose':       BLS(Color(0xFF000000), 'BOSE',        TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 4)),
  'jbl':        BLS(Color(0xFFEB6E1F), 'JBL',         TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 3)),
  'sephora':    BLS(Color(0xFFE2003A), 'SEPHORA',     TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 2)),
  'mac':        BLS(Color(0xFF000000), 'M·A·C',       TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 2)),
  'loreal':     BLS(Color(0xFFBB1F24), "L'Oréal",    TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w300, fontStyle: FontStyle.italic)),
  'ulta':       BLS(Color(0xFF2C2260), 'Ulta',        TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
  'walmart':    BLS(Color(0xFF0071CE), 'Walmart',     TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
  'target':     BLS(Color(0xFFCC0000), 'Target',      TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
  'wholefoods': BLS(Color(0xFF00674B), 'Whole Foods', TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w300, fontStyle: FontStyle.italic)),
  'costco':     BLS(Color(0xFF005DAA), 'Costco',      TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
  'nc1':        BLS(Color(0xFF1A3320), 'NEO CARTEL',  TextStyle(color: Color(0xFF1A3320), fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 3)),
};

// ─────────────────────────────────────────────────────────────────────────────
// Brand data (36 brands across 7 categories)
// ─────────────────────────────────────────────────────────────────────────────
const _fashion = [
  Brand(id: 'zara',        name: 'Zara',        category: 'Fashion', rating: 4.2, reviewCount: 18400, isNearby: true,  distanceKm: 0.8, tagline: 'Fast fashion for everyone'),
  Brand(id: 'hm',          name: 'H&M',          category: 'Fashion', rating: 4.0, reviewCount: 22100, isNearby: true,  distanceKm: 1.2, tagline: 'Fashion & quality at the best price'),
  Brand(id: 'levis',       name: "Levi's",        category: 'Fashion', rating: 4.5, reviewCount: 31000, isNearby: false, distanceKm: 4.5, tagline: 'Original jeans since 1853'),
  Brand(id: 'ralphlauren', name: 'Ralph Lauren', category: 'Fashion', rating: 4.6, reviewCount: 14200, isNearby: false, distanceKm: 6.1, tagline: 'Timeless American style'),
  Brand(id: 'uniqlo',      name: 'UNIQLO',       category: 'Fashion', rating: 4.4, reviewCount: 19800, isNearby: true,  distanceKm: 2.0, tagline: 'Lifewear made for all'),
  Brand(id: 'myntra',      name: 'Myntra',       category: 'Fashion', rating: 4.2, reviewCount: 88000, isNearby: false, distanceKm: 99.0, tagline: "India's fashion destination"),
  Brand(id: 'nc1',         name: 'Neo Cartel',   category: 'Fashion', rating: 4.8, reviewCount: 3200,  isNearby: true,  distanceKm: 2.0,  tagline: 'Premium fashion. Redefined.'),
];

const _footwear = [
  Brand(id: 'nike',       name: 'Nike',        category: 'Footwear', rating: 4.7, reviewCount: 86200, isNearby: true,  distanceKm: 0.5, tagline: 'Just Do It'),
  Brand(id: 'adidas',     name: 'Adidas',      category: 'Footwear', rating: 4.6, reviewCount: 72400, isNearby: true,  distanceKm: 0.9, tagline: 'Impossible is Nothing'),
  Brand(id: 'puma',       name: 'Puma',        category: 'Footwear', rating: 4.3, reviewCount: 29600, isNearby: false, distanceKm: 3.8, tagline: 'Forever Faster'),
  Brand(id: 'newbalance', name: 'New Balance', category: 'Footwear', rating: 4.5, reviewCount: 38100, isNearby: true,  distanceKm: 1.7, tagline: 'Fearlessly independent'),
  Brand(id: 'converse',   name: 'Converse',    category: 'Footwear', rating: 4.4, reviewCount: 44500, isNearby: false, distanceKm: 5.2, tagline: 'Create your world'),
];

const _electronics = [
  Brand(id: 'apple',   name: 'Apple',   category: 'Electronics', rating: 4.8, reviewCount: 124000, isNearby: true,  distanceKm: 0.6, tagline: 'Think different'),
  Brand(id: 'samsung', name: 'Samsung', category: 'Electronics', rating: 4.5, reviewCount: 98200,  isNearby: true,  distanceKm: 1.4, tagline: "Do what you can't"),
  Brand(id: 'sony',    name: 'Sony',    category: 'Electronics', rating: 4.6, reviewCount: 67800,  isNearby: false, distanceKm: 4.0, tagline: 'Be moved'),
  Brand(id: 'bose',    name: 'Bose',    category: 'Electronics', rating: 4.7, reviewCount: 41200,  isNearby: false, distanceKm: 7.3, tagline: 'Better sound through research'),
  Brand(id: 'jbl',     name: 'JBL',     category: 'Electronics', rating: 4.4, reviewCount: 33600,  isNearby: true,  distanceKm: 2.3, tagline: 'Hear the world'),
];

const _food = [
  Brand(id: 'mcdonalds', name: "McDonald's", category: 'Food', rating: 4.0, reviewCount: 156000, isNearby: true,  distanceKm: 0.3, tagline: "I'm Lovin' It"),
  Brand(id: 'starbucks', name: 'Starbucks',  category: 'Food', rating: 4.3, reviewCount: 112000, isNearby: true,  distanceKm: 0.4, tagline: 'Inspiring the human spirit'),
  Brand(id: 'subway',    name: 'Subway',     category: 'Food', rating: 3.9, reviewCount: 88400,  isNearby: true,  distanceKm: 0.7, tagline: 'Eat fresh'),
  Brand(id: 'dominos',   name: "Domino's",   category: 'Food', rating: 4.1, reviewCount: 74200,  isNearby: false, distanceKm: 2.8, tagline: 'Oh yes we did'),
  Brand(id: 'kfc',       name: 'KFC',        category: 'Food', rating: 4.0, reviewCount: 92100,  isNearby: true,  distanceKm: 1.1, tagline: "It's finger lickin' good"),
  Brand(id: 'swiggy',    name: 'Swiggy',     category: 'Food', rating: 4.4, reviewCount: 98000,  isNearby: false, distanceKm: 99.0, tagline: 'Order food online'),
  Brand(id: 'zomato',    name: 'Zomato',     category: 'Food', rating: 4.3, reviewCount: 112000, isNearby: false, distanceKm: 99.0, tagline: 'Delivering happiness'),
];

const _beauty = [
  Brand(id: 'sephora', name: 'Sephora', category: 'Beauty', rating: 4.6, reviewCount: 63400, isNearby: true,  distanceKm: 1.0, tagline: 'The beauty authority'),
  Brand(id: 'mac',     name: 'MAC',     category: 'Beauty', rating: 4.5, reviewCount: 47800, isNearby: true,  distanceKm: 1.6, tagline: 'All ages, all races, all sexes'),
  Brand(id: 'loreal',  name: "L'Oreal", category: 'Beauty', rating: 4.3, reviewCount: 38200, isNearby: false, distanceKm: 5.5, tagline: "Because you're worth it"),
  Brand(id: 'ulta',    name: 'Ulta',    category: 'Beauty', rating: 4.4, reviewCount: 52100, isNearby: false, distanceKm: 3.2, tagline: 'The possibilities are beautiful'),
  Brand(id: 'nykaa',   name: 'Nykaa',   category: 'Beauty', rating: 4.5, reviewCount: 76000, isNearby: false, distanceKm: 99.0, tagline: "India's beauty destination"),
];

const _grocery = [
  Brand(id: 'walmart',    name: 'Walmart',     category: 'Grocery', rating: 4.0, reviewCount: 182000, isNearby: true,  distanceKm: 1.5, tagline: 'Save money. Live better'),
  Brand(id: 'target',     name: 'Target',      category: 'Grocery', rating: 4.3, reviewCount: 134000, isNearby: true,  distanceKm: 2.1, tagline: 'Expect more. Pay less'),
  Brand(id: 'wholefoods', name: 'Whole Foods', category: 'Grocery', rating: 4.4, reviewCount: 48600,  isNearby: false, distanceKm: 3.7, tagline: "America's healthiest grocery store"),
  Brand(id: 'costco',     name: 'Costco',      category: 'Grocery', rating: 4.7, reviewCount: 92400,  isNearby: false, distanceKm: 6.4, tagline: 'Bulk savings done right'),
  Brand(id: 'bigbasket',  name: 'BigBasket',   category: 'Grocery', rating: 4.3, reviewCount: 64000,  isNearby: false, distanceKm: 99.0, tagline: "India's largest online supermarket"),
  Brand(id: 'blinkit',    name: 'Blinkit',     category: 'Grocery', rating: 4.1, reviewCount: 48000,  isNearby: false, distanceKm: 99.0, tagline: '10 minute delivery'),
];

const _entertainment = [
  Brand(id: 'netflix', name: 'Netflix', category: 'Entertainment', rating: 4.5, reviewCount: 216000, tagline: 'Watch anywhere. Cancel anytime'),
  Brand(id: 'spotify', name: 'Spotify', category: 'Entertainment', rating: 4.6, reviewCount: 198000, tagline: 'Music for everyone'),
];

const kBrands = [
  ..._fashion,
  ..._footwear,
  ..._electronics,
  ..._food,
  ..._beauty,
  ..._grocery,
  ..._entertainment,
];

const kCategories = [
  'All',
  'Fashion',
  'Footwear',
  'Electronics',
  'Food',
  'Beauty',
  'Grocery',
  'Entertainment',
];

const kFreeSegments = [
  WheelSegment(label: 'Nike',      sublabel: '15% OFF',     color: Color(0xFFCC2060), coins: 50),
  WheelSegment(label: 'Zara',      sublabel: '25% OFF',     color: Color(0xFFAA3AAA), coins: 0,   rewardKey: 'ten_pct'),
  WheelSegment(label: 'Samsung',   sublabel: '₹500 OFF',    color: Color(0xFF5A1FAA), coins: 100),
  WheelSegment(label: 'Starbucks', sublabel: 'Buy 1 Get 1', color: Color(0xFF3D1A6E), coins: 10),
  WheelSegment(label: 'Nykaa',     sublabel: '20% OFF',     color: Color(0xFF8B1A8B), coins: 200),
  WheelSegment(label: 'Swiggy',    sublabel: '40% OFF',     color: Color(0xFF9B2070), coins: 0,   rewardKey: 'twenty_pct'),
  WheelSegment(label: 'JACKPOT',   sublabel: '⭐ Life Spin', color: Color(0xFF4A1590), coins: 75),
  WheelSegment(label: 'Netflix',   sublabel: '1 Month Free', color: Color(0xFFB8860B), coins: 500),
];

const kSegmentRewards = <int, String>{
  1: 'ten_pct',
  5: 'twenty_pct',
};
