import 'dart:convert';

import 'package:electronics_e_commerce_app/constant/constant.dart';
import 'package:electronics_e_commerce_app/model/gadget_model.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

String money(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

GadgetDetail? gadgetByName(String name) {
  for (final g in gadgetList) {
    if (g.name == name) return g;
  }
  return null;
}

class CartLine {
  CartLine(this.item, this.qty);
  final GadgetDetail item;
  int qty;
  int get totalCents => item.priceCents * qty;
}

class OrderLine {
  OrderLine(this.name, this.image, this.priceCents, this.qty);
  final String name;
  final String image;
  final int priceCents;
  final int qty;

  Map<String, dynamic> toJson() =>
      {'name': name, 'image': image, 'price': priceCents, 'qty': qty};
  factory OrderLine.fromJson(Map<String, dynamic> j) => OrderLine(
      j['name'] as String,
      j['image'] as String,
      j['price'] as int,
      j['qty'] as int);
}

class Order {
  Order({
    required this.id,
    required this.date,
    required this.lines,
    required this.subtotalCents,
    required this.deliveryCents,
    required this.address,
  });
  final int id;
  final DateTime date;
  final List<OrderLine> lines;
  final int subtotalCents;
  final int deliveryCents;
  final String address;
  int get totalCents => subtotalCents + deliveryCents;
  int get itemCount => lines.fold(0, (a, l) => a + l.qty);

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'lines': lines.map((l) => l.toJson()).toList(),
        'subtotal': subtotalCents,
        'delivery': deliveryCents,
        'address': address,
      };
  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: j['id'] as int,
        date: DateTime.parse(j['date'] as String),
        lines: (j['lines'] as List)
            .map((e) => OrderLine.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        subtotalCents: j['subtotal'] as int,
        deliveryCents: j['delivery'] as int,
        address: j['address'] as String,
      );
}

/// App state: cart, saved-for-later, favorites, address and order history.
/// Everything is kept on the device with shared_preferences. There is no backend.
class Store extends ChangeNotifier {
  Store._();
  static final Store instance = Store._();

  static const defaultAddress =
      '8 Terrell Ave, Staten Island, NY 10312, United States';
  static const freeDeliveryFromCents = 20000;
  static const deliveryFeeCents = 999;
  static const _key = 'store_v1';

  final List<CartLine> lines = [];
  final List<String> savedForLater = [];
  final Set<String> favorites = {};
  final List<Order> orders = [];
  String address = defaultAddress;

  int get itemCount => lines.fold(0, (a, l) => a + l.qty);
  int get subtotalCents => lines.fold(0, (a, l) => a + l.totalCents);
  int get deliveryCents =>
      lines.isEmpty || subtotalCents >= freeDeliveryFromCents
          ? 0
          : deliveryFeeCents;
  int get totalCents => subtotalCents + deliveryCents;

  int qtyOf(GadgetDetail g) {
    for (final l in lines) {
      if (l.item.name == g.name) return l.qty;
    }
    return 0;
  }

  void add(GadgetDetail g) {
    final i = lines.indexWhere((l) => l.item.name == g.name);
    if (i >= 0) {
      lines[i].qty++;
    } else {
      lines.add(CartLine(g, 1));
    }
    savedForLater.remove(g.name);
    _changed();
  }

  /// Lowers the quantity by one and removes the line at zero.
  void decrement(GadgetDetail g) {
    final i = lines.indexWhere((l) => l.item.name == g.name);
    if (i < 0) return;
    if (lines[i].qty > 1) {
      lines[i].qty--;
    } else {
      lines.removeAt(i);
    }
    _changed();
  }

  void remove(GadgetDetail g) {
    lines.removeWhere((l) => l.item.name == g.name);
    _changed();
  }

  void saveForLater(GadgetDetail g) {
    lines.removeWhere((l) => l.item.name == g.name);
    if (!savedForLater.contains(g.name)) savedForLater.add(g.name!);
    _changed();
  }

  bool isFavorite(GadgetDetail g) => favorites.contains(g.name);

  void toggleFavorite(GadgetDetail g) {
    if (!favorites.remove(g.name)) favorites.add(g.name!);
    _changed();
  }

  void setAddress(String value) {
    address = value.trim().isEmpty ? defaultAddress : value.trim();
    _changed();
  }

  /// Turns the cart into a saved order and empties the cart. Returns null when the cart is empty.
  Order? placeOrder({DateTime? now}) {
    if (lines.isEmpty) return null;
    final order = Order(
      id: orders.isEmpty ? 1001 : orders.first.id + 1,
      date: now ?? DateTime.now(),
      lines: lines
          .map((l) => OrderLine(
              l.item.name!, l.item.imagePath, l.item.priceCents, l.qty))
          .toList(),
      subtotalCents: subtotalCents,
      deliveryCents: deliveryCents,
      address: address,
    );
    orders.insert(0, order);
    lines.clear();
    _changed();
    return order;
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'cart': lines.map((l) => {'name': l.item.name, 'qty': l.qty}).toList(),
        'saved': savedForLater,
        'favorites': favorites.toList(),
        'orders': orders.map((o) => o.toJson()).toList(),
        'address': address,
      }),
    );
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    lines.clear();
    savedForLater.clear();
    favorites.clear();
    orders.clear();
    address = defaultAddress;
    if (raw != null) {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        for (final e in (j['cart'] as List? ?? [])) {
          final g = gadgetByName((e as Map)['name'] as String);
          if (g != null) lines.add(CartLine(g, e['qty'] as int));
        }
        savedForLater.addAll((j['saved'] as List? ?? []).cast<String>());
        favorites.addAll((j['favorites'] as List? ?? []).cast<String>());
        for (final o in (j['orders'] as List? ?? [])) {
          orders.add(Order.fromJson(Map<String, dynamic>.from(o as Map)));
        }
        address = (j['address'] as String?) ?? defaultAddress;
      } catch (_) {
        // A corrupted save is ignored and the app starts fresh.
      }
    }
    notifyListeners();
  }
}
