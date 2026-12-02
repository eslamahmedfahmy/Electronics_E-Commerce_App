import 'package:electronics_e_commerce_app/main.dart';
import 'package:electronics_e_commerce_app/constant/constant.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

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

void main() {
  setUpAll(loadFonts);

  testWidgets('Home screen shows the gadget store content', (tester) async {
    phone(tester);
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Gadget'), findsOneWidget);
    expect(find.text('Recommended'), findsOneWidget);
    expect(find.text('Buy Now'), findsOneWidget);
    expect(find.text('Apple'), findsOneWidget);
  });

  testWidgets('Bottom navigation has five tabs and switching keeps Home', (tester) async {
    phone(tester);
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    final bar = tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
    expect(bar.items.length, 5);

    await tester.tap(find.byIcon(Icons.search));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar)).currentIndex, 2);
    expect(find.text('Gadget'), findsOneWidget);
  });

  test('sample data is consistent', () {
    expect(gadgetList.length, 5);
    expect(cartList.length, 3);
    for (final g in gadgetList) {
      expect(double.tryParse(g.price!), isNotNull);
    }
  });
}
