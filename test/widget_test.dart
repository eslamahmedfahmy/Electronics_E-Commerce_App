import 'dart:io';

import 'package:electronics_e_commerce_app/constant/constant.dart';
import 'package:electronics_e_commerce_app/constant/text_widget.dart';
import 'package:electronics_e_commerce_app/main.dart';
import 'package:electronics_e_commerce_app/model/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2280);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> loadFonts() async {
  for (final f in const {
    'Roboto': 'Roboto-Regular.ttf',
    'Roboto_Medium': 'Roboto-Medium.ttf',
    'Roboto_Bold': 'Roboto-Bold.ttf',
  }.entries) {
    final bytes = File('assets/fonts/${f.value}').readAsBytesSync();
    final loader = FontLoader(f.key)
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  }
}

Future<void> freshStore() async {
  SharedPreferences.setMockInitialValues({});
  await Store.instance.load();
}

String txt(WidgetTester tester, Key key) =>
    tester.widget<CustomText>(find.byKey(key)).text;

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));
}

Future<void> startApp(WidgetTester tester) async {
  phone(tester);
  await freshStore();
  await tester.pumpWidget(const MyApp());
  await settle(tester);
}

Future<void> tapTab(WidgetTester tester, IconData icon) async {
  await tester.tap(find.byIcon(icon));
  await settle(tester);
}

void main() {
  setUpAll(loadFonts);

  group('Store', () {
    final watch = gadgetList[0]; // 100.00
    final earphone = gadgetList[3]; // 45.50

    setUp(freshStore);

    test('adds, counts and totals', () {
      final s = Store.instance;
      s.add(watch);
      s.add(watch);
      s.add(earphone);
      expect(s.itemCount, 3);
      expect(s.subtotalCents, 24550);
      expect(s.qtyOf(watch), 2);
    });

    test('decrement removes the line at zero', () {
      final s = Store.instance;
      s.add(watch);
      s.add(watch);
      s.decrement(watch);
      expect(s.qtyOf(watch), 1);
      s.decrement(watch);
      expect(s.lines, isEmpty);
    });

    test('delivery is 9.99 under 200 and free from 200', () {
      final s = Store.instance;
      expect(s.deliveryCents, 0);
      s.add(watch);
      expect(s.deliveryCents, 999);
      expect(s.totalCents, 10999);
      s.add(watch);
      expect(s.subtotalCents, 20000);
      expect(s.deliveryCents, 0);
      expect(s.totalCents, 20000);
    });

    test('save for later moves the item out of the cart and back', () {
      final s = Store.instance;
      s.add(watch);
      s.saveForLater(watch);
      expect(s.lines, isEmpty);
      expect(s.savedForLater, ['smart watch']);
      s.add(watch);
      expect(s.savedForLater, isEmpty);
      expect(s.qtyOf(watch), 1);
    });

    test('placeOrder stores the order and empties the cart', () {
      final s = Store.instance;
      expect(s.placeOrder(), isNull);
      s.add(watch);
      s.add(earphone);
      s.setAddress('1 Test Street');
      final o = s.placeOrder(now: DateTime(2026, 12, 2))!;
      expect(o.id, 1001);
      expect(o.itemCount, 2);
      expect(o.subtotalCents, 14550);
      expect(o.deliveryCents, 999);
      expect(o.totalCents, 15549);
      expect(o.address, '1 Test Street');
      expect(s.lines, isEmpty);
      s.add(watch);
      expect(s.placeOrder()!.id, 1002);
      expect(s.orders.first.id, 1002);
    });

    test('state survives a restart', () async {
      final s = Store.instance;
      s.add(watch);
      s.add(watch);
      s.toggleFavorite(earphone);
      s.setAddress('9 Persist Road');
      s.add(earphone);
      s.placeOrder(now: DateTime(2026, 12, 2));
      s.add(watch);
      await Future<void>.delayed(const Duration(milliseconds: 100));

      // Simulate a new app start: wipe memory, reload from saved data.
      s.lines.clear();
      s.favorites.clear();
      s.orders.clear();
      s.address = '';
      await s.load();

      expect(s.qtyOf(watch), 1);
      expect(s.favorites, {'earphone'});
      expect(s.address, '9 Persist Road');
      expect(s.orders.length, 1);
      expect(s.orders.first.lines.first.name, 'smart watch');
      expect(s.orders.first.date, DateTime(2026, 12, 2));
    });

    test('a corrupted save is ignored', () async {
      SharedPreferences.setMockInitialValues({'store_v1': 'not json'});
      await Store.instance.load();
      expect(Store.instance.lines, isEmpty);
      expect(Store.instance.address, Store.defaultAddress);
    });
  });

  group('App', () {
    testWidgets('home shows the gadget store content', (tester) async {
      await startApp(tester);
      expect(find.text('Gadget'), findsOneWidget);
      expect(find.text('Recommended'), findsOneWidget);
      expect(find.text('Buy Now'), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsOneWidget);
    });

    testWidgets('brand chips filter the product row', (tester) async {
      await startApp(tester);
      // Product row + recommended row both show the watch.
      expect(find.text('smart watch'), findsNWidgets(2));
      await tester.tap(find.byKey(const Key('chip_Apple')));
      await settle(tester);
      expect(find.text('smart watch'), findsOneWidget);
      expect(find.text('airpods'), findsNWidgets(2));
      await tester.tap(find.byKey(const Key('chip_All')));
      await settle(tester);
      expect(find.text('smart watch'), findsNWidgets(2));
    });

    testWidgets('detail -> cart -> quantity -> order -> history',
        (tester) async {
      await startApp(tester);
      await tester.tap(find.text('smart watch').first);
      await settle(tester);
      expect(find.text('\$100.00/mo'), findsOneWidget);

      await tester.tap(find.byKey(const Key('add_to_cart')));
      await settle(tester);
      expect(find.text('Cart'), findsOneWidget);
      expect(find.byKey(const Key('qty_smart watch')), findsOneWidget);
      expect(txt(tester, const Key('cart_total')), '\$109.99');

      await tester.tap(find.byKey(const Key('inc_smart watch')));
      await settle(tester);
      expect(txt(tester, const Key('qty_smart watch')), '2');
      expect(txt(tester, const Key('cart_total')), '\$200.00');

      await tester.tap(find.byKey(const Key('place_order_cart')));
      await settle(tester);
      expect(find.text('Order Details'), findsOneWidget);

      await tester.tap(find.byKey(const Key('change_address')));
      await settle(tester);
      await tester.enterText(
          find.byKey(const Key('address_field')), '5 Widget Way');
      await tester.tap(find.byKey(const Key('address_save')));
      await settle(tester);
      expect(find.text('5 Widget Way'), findsOneWidget);

      await tester.tap(find.byKey(const Key('place_order_confirm')));
      await settle(tester);
      expect(find.text('Order #1001 placed'), findsOneWidget);
      expect(Store.instance.lines, isEmpty);
      expect(Store.instance.orders.single.address, '5 Widget Way');
      expect(Store.instance.orders.single.totalCents, 20000);

      await tester.tap(find.byKey(const Key('profile_orders')));
      await settle(tester);
      expect(find.byKey(const Key('order_1001')), findsOneWidget);
      expect(find.text('2 x smart watch'), findsOneWidget);
    });

    testWidgets('cart: delete at one, save for later, empty state',
        (tester) async {
      await startApp(tester);
      Store.instance.add(gadgetList[1]);
      await tester.tap(find.byKey(const Key('cart_button')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('later_headphone')));
      await settle(tester);
      expect(find.text('Your cart is empty'), findsOneWidget);
      expect(find.text('Saved for later'), findsOneWidget);
      await tester.tap(find.byKey(const Key('move_headphone')));
      await settle(tester);
      expect(find.text('Saved for later'), findsNothing);
      await tester.tap(find.byKey(const Key('dec_headphone')));
      await settle(tester);
      expect(find.text('Your cart is empty'), findsOneWidget);
      expect(txt(tester, const Key('cart_total')), '\$0.00');
    });

    testWidgets('search tab filters products', (tester) async {
      await startApp(tester);
      await tapTab(tester, Icons.search);
      expect(find.text('earphone'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('search_field')), 'apple');
      await settle(tester);
      expect(find.text('airpods'), findsOneWidget);
      expect(find.text('apple watch'), findsOneWidget);
      expect(find.text('earphone'), findsNothing);
      await tester.enterText(find.byKey(const Key('search_field')), 'zzz');
      await settle(tester);
      expect(find.textContaining('No gadgets match'), findsOneWidget);
    });

    testWidgets('categories open a brand list and add to cart', (tester) async {
      await startApp(tester);
      await tapTab(tester, Icons.grid_view);
      await tester.tap(find.byKey(const Key('brand_Apple')));
      await settle(tester);
      expect(find.text('airpods'), findsOneWidget);
      expect(find.text('smart watch'), findsNothing);
      await tester.tap(find.byKey(const Key('add_airpods')));
      await tester.pump();
      expect(Store.instance.qtyOf(gadgetList[4]), 1);
    });

    testWidgets('favorites tab shows hearted products', (tester) async {
      await startApp(tester);
      await tapTab(tester, Icons.favorite_border_rounded);
      expect(find.textContaining('No favorites yet'), findsOneWidget);
      Store.instance.toggleFavorite(gadgetList[3]);
      await settle(tester);
      expect(find.text('earphone'), findsOneWidget);
      await tester.tap(find.byKey(const Key('fav_earphone')));
      await settle(tester);
      expect(find.textContaining('No favorites yet'), findsOneWidget);
    });

    testWidgets('profile edits the address', (tester) async {
      await startApp(tester);
      await tapTab(tester, Icons.person_outline);
      expect(find.text(Store.defaultAddress), findsOneWidget);
      await tester.tap(find.byKey(const Key('profile_address')));
      await settle(tester);
      await tester.enterText(
          find.byKey(const Key('address_field')), '12 Nile St');
      await tester.tap(find.byKey(const Key('address_save')));
      await settle(tester);
      expect(find.text('12 Nile St'), findsOneWidget);
      expect(Store.instance.address, '12 Nile St');
    });
  });
}
