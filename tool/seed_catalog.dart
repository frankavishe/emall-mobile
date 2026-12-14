// Dev-only: seeds catalog data through the existing backend APIs (quickstart
// Prerequisites). It is safe to run more than once: categories, shops and
// products are skipped by name.
//
//   dart run tool/seed_catalog.dart --api http://localhost:8000/api/ \
//       --admin admin@example.com --admin-password <password>
//
// It never runs in the app and adds nothing to the build.
import 'dart:io';

import 'package:dio/dio.dart';

const _vendorPassword = 'SeedPass!2026';

class _Vendor {
  const _Vendor(
    this.name,
    this.email,
    this.shop, {
    this.primary,
    this.accent,
    required this.description,
  });
  final String name;
  final String email;
  final String shop;
  final String? primary;
  final String? accent;
  final String description;
}

const _vendors = [
  _Vendor(
    'Kofi Mensah',
    'seed.kofi@example.com',
    "Kofi's Electronics",
    primary: '#0f2a4a',
    accent: '#2dd4bf',
    description:
        'Phones, cables and accessories, delivered across Dar es Salaam.',
  ),
  _Vendor(
    'Neema Mushi',
    'seed.neema@example.com',
    'Neema Home & Kitchen',
    description: 'Cookware, textiles and everyday household goods.',
  ),
];

/// Top-level category -> children.
const _categories = {
  'Electronics': ['Phones', 'Accessories', 'Audio'],
  'Home & Kitchen': ['Cookware', 'Textiles'],
};

/// (vendor index, name, child category, price TZS, stock, image count)
const _products = <(int, String, String, int, int, int)>[
  (0, 'USB-C Cable 1m', 'Accessories', 9500, 40, 3),
  (0, 'USB-C Cable 2m', 'Accessories', 12500, 25, 1),
  (0, 'Fast Charger 20W', 'Accessories', 25000, 3, 1), // low stock
  (0, 'Power Bank 10000mAh', 'Accessories', 45000, 12, 2),
  (0, 'Phone Case Clear', 'Accessories', 1000, 100, 0), // no images
  (0, 'Screen Protector', 'Accessories', 3500, 60, 1),
  (0, 'Budget Smartphone A1', 'Phones', 180000, 8, 3),
  (0, 'Smartphone Pro X', 'Phones', 500000, 0, 2), // out of stock
  (0, 'Feature Phone Classic', 'Phones', 35000, 20, 1),
  (0, 'Bluetooth Earbuds', 'Audio', 55000, 15, 2),
  (0, 'Over-ear Headphones', 'Audio', 85000, 6, 1),
  (0, 'Portable Speaker', 'Audio', 65000, 9, 1),
  (0, 'Car Phone Holder', 'Accessories', 15000, 30, 1),
  (1, 'Non-stick Frying Pan', 'Cookware', 28000, 14, 2),
  (1, 'Cooking Pot Set', 'Cookware', 95000, 5, 1),
  (1, 'Charcoal Stove (Jiko)', 'Cookware', 22000, 18, 1),
  (1, 'Wooden Spoon Set', 'Cookware', 6000, 50, 1),
  (1, 'Pressure Cooker 6L', 'Cookware', 120000, 2, 1), // low stock
  (1, 'Kitenge Fabric 6 yards', 'Textiles', 30000, 25, 3),
  (1, 'Kanga Pair', 'Textiles', 15000, 40, 1),
  (1, 'Cotton Bedsheet Set', 'Textiles', 48000, 10, 1),
  (1, 'Bath Towel Large', 'Textiles', 18000, 22, 1),
  (1, 'Mosquito Net Double', 'Textiles', 25000, 35, 1),
  (1, 'Table Cloth', 'Textiles', 12000, 16, 0),
  (1, 'Kitchen Knife Set', 'Cookware', 38000, 11, 1),
  (1, 'Thermos Flask 1.8L', 'Cookware', 21000, 0, 1), // out of stock
];

Map<String, String> _parseArgs(List<String> args) {
  final out = <String, String>{};
  for (var i = 0; i < args.length; i++) {
    final a = args[i];
    if (!a.startsWith('--')) continue;
    final eq = a.indexOf('=');
    if (eq > 0) {
      out[a.substring(2, eq)] = a.substring(eq + 1);
    } else if (i + 1 < args.length) {
      out[a.substring(2)] = args[++i];
    }
  }
  return out;
}

Dio _dio(String api, {String? token}) => Dio(
      BaseOptions(
        baseUrl: api.endsWith('/') ? api : '$api/',
        headers: {
          'X-Client': 'mobile',
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        validateStatus: (_) => true,
      ),
    );

Never _fail(String what, Response<dynamic> r) {
  stderr.writeln('$what failed: HTTP ${r.statusCode} ${r.data}');
  exit(1);
}

Future<String> _login(String api, String email, String password) async {
  final r = await _dio(
    api,
  ).post<dynamic>('auth/login', data: {'email': email, 'password': password});
  if (r.statusCode != 200) _fail('login $email', r);
  return (r.data as Map)['access'] as String;
}

List<dynamic> _results(dynamic data) => data is Map && data['results'] is List
    ? data['results'] as List
    : data as List;

Future<void> main(List<String> argv) async {
  final args = _parseArgs(argv);
  final api = args['api'] ?? 'http://localhost:8000/api/';
  final adminEmail = args['admin'];
  final adminPassword = args['admin-password'];
  if (adminEmail == null || adminPassword == null) {
    stderr.writeln(
      'Usage: dart run tool/seed_catalog.dart --api <url> --admin <email> --admin-password <pw>',
    );
    exit(64);
  }

  final admin = _dio(api, token: await _login(api, adminEmail, adminPassword));

  // 1. Categories (admin).
  final leafSlugs = <String, String>{}; // child name -> slug
  var tree = _results((await admin.get<dynamic>('admin/categories')).data);
  Map<String, dynamic>? byName(List<dynamic> list, String name) => list
      .cast<Map<String, dynamic>>()
      .where((c) => c['name'] == name)
      .firstOrNull;
  for (final MapEntry(key: parentName, value: children)
      in _categories.entries) {
    var parent = byName(tree, parentName);
    if (parent == null) {
      final r = await admin.post<dynamic>(
        'admin/categories',
        data: {'name': parentName, 'kind': 'PRODUCT'},
      );
      if (r.statusCode != 201) _fail('create category $parentName', r);
      parent = r.data as Map<String, dynamic>;
    }
    final existingChildren = (parent['children'] as List?) ?? const [];
    for (final childName in children) {
      var child = byName(existingChildren, childName);
      if (child == null) {
        final r = await admin.post<dynamic>(
          'admin/categories',
          data: {'name': childName, 'parent': parent['id'], 'kind': 'PRODUCT'},
        );
        if (r.statusCode != 201) _fail('create category $childName', r);
        child = r.data as Map<String, dynamic>;
      }
      leafSlugs[childName] = child['slug'] as String;
    }
    tree = _results((await admin.get<dynamic>('admin/categories')).data);
  }
  stdout.writeln('categories: $leafSlugs');

  // 2. Vendors and shops.
  final vendorTokens = <String>[];
  final shopIds = <int>[];
  for (final v in _vendors) {
    final reg = await _dio(api).post<dynamic>(
      'auth/register/vendor',
      data: {
        'name': v.name,
        'email': v.email,
        'password': _vendorPassword,
        'shop_name': v.shop,
        'business_type': 'GOODS',
      },
    );
    if (reg.statusCode != 201 &&
        reg.statusCode != 200 &&
        reg.statusCode != 400) {
      _fail('register ${v.email}', reg);
    }
    final token = await _login(api, v.email, _vendorPassword);
    final vendor = _dio(api, token: token);
    final shops = _results(
      (await vendor.get<dynamic>('vendor/shops')).data,
    ).cast<Map<String, dynamic>>();
    final shop = shops.where((s) => s['name'] == v.shop).firstOrNull;
    if (shop == null) {
      stderr.writeln(
        'shop "${v.shop}" not found for ${v.email}; was the name taken by another account?',
      );
      exit(1);
    }
    final id = shop['id'] as int;
    if (shop['status'] == 'PENDING') {
      final r = await admin.post<dynamic>('admin/shops/$id/approve');
      if (r.statusCode != 200) _fail('approve shop $id', r);
    }
    await vendor.patch<dynamic>(
      'vendor/shops/$id/theme',
      data: {'primary_color': v.primary ?? '', 'accent_color': v.accent ?? ''},
    );
    await vendor.patch<dynamic>(
      'vendor/shops/$id/description',
      data: {'description': v.description},
    );
    vendorTokens.add(token);
    shopIds.add(id);
    stdout.writeln('shop ${v.shop}: id $id');
  }

  // 3. Products (vendor), published.
  final images = Directory('tool/seed_images')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.toLowerCase().endsWith('.jpg'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (var vi = 0; vi < _vendors.length; vi++) {
    final vendor = _dio(api, token: vendorTokens[vi]);
    final existing = _results(
      (await vendor.get<dynamic>(
        'vendor/products',
        queryParameters: {'shop_id': shopIds[vi], 'page_size': 100},
      ))
          .data,
    ).cast<Map<String, dynamic>>().map((p) => p['name'] as String).toSet();
    for (final (owner, name, category, price, stock, imageCount) in _products) {
      if (owner != vi) continue;
      if (existing.contains(name)) {
        stdout.writeln('skip  $name');
        continue;
      }
      final form = FormData.fromMap({
        'shop_id': shopIds[vi],
        'name': name,
        'description': '$name. Seeded for MangiMall mobile development.',
        'price': '$price.00',
        'stock_quantity': stock,
        'category': leafSlugs[category],
        'images': [
          for (var i = 0; i < imageCount && images.isNotEmpty; i++)
            await MultipartFile.fromFile(images[i % images.length].path),
        ],
      }, ListFormat.multi);
      final r = await vendor.post<dynamic>('vendor/products', data: form);
      if (r.statusCode != 201) _fail('create product $name', r);
      final id = (r.data as Map)['id'];
      final pub = await vendor.post<dynamic>('vendor/products/$id/publish');
      if (pub.statusCode != 200) _fail('publish product $name', pub);
      stdout.writeln('added $name: id $id');
    }
  }
  stdout.writeln(
    'done: ${_products.length} products across ${_vendors.length} shops',
  );
}
