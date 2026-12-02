import 'package:electronics_e_commerce_app/model/gadget_model.dart';
import 'package:material_ui/material_ui.dart';

const Color kDarkYellow = Color(0xFFffde6a);
const Color kYellow = Color(0xFFfaebbc);
const Color kLightYellow = Color(0xfffcf4d3);

const Color kTextColor = Color(0xff525150);

const Color kLightOrange = Color(0xFFf7d49e);
const Color kOrange = Color(0xFFfeb394);
const Color kLightGreen = Color(0xFFa8d4b5);
const Color kLightBlue = Color(0xFF89b9f0);

const Color kWhiteColor = Color(0xFFFFFFFF);

/// Original demo cart contents. The live cart is kept in [Store] and starts empty.
List<GadgetDetail> cartList = [
  GadgetDetail(
      name: 'Smart watch',
      price: '120.00',
      color: kLightGreen,
      image: 'assets/images/watch-black.png'),
  GadgetDetail(
      name: 'Air pods',
      price: '150.00',
      color: kLightOrange,
      image: 'assets/images/airpods.png'),
  GadgetDetail(
      name: 'Earphone',
      price: '60.00',
      color: kOrange,
      image: 'assets/images/earphone.png'),
];

List<GadgetDetail> gadgetList = [
  GadgetDetail(
      brand: 'Samsung',
      name: 'smart watch',
      price: '100.00',
      color: kLightOrange,
      image: 'watch-black.png'),
  GadgetDetail(
      brand: 'HuaWei',
      name: 'headphone',
      price: '77.00',
      color: kOrange,
      image: 'headphone_red1.png'),
  GadgetDetail(
      brand: 'Apple',
      name: 'apple watch',
      price: '67.99',
      color: kLightBlue,
      image: 'apple-watch.png'),
  GadgetDetail(
      brand: 'Google',
      name: 'earphone',
      price: '45.50',
      color: kLightGreen,
      image: 'earphone.png'),
  GadgetDetail(
      brand: 'Apple',
      name: 'airpods',
      price: '60.00',
      color: kLightOrange,
      image: 'airpods.png'),
];
List<Map> gadgetColor = [
  {'color': kLightGreen, 'imageColor': const Color(0xff8ab797)},
  {'color': kLightOrange, 'imageColor': const Color(0xffeec183)},
  {'color': kOrange, 'imageColor': const Color(0xfff69c7a)},
  {'color': kYellow, 'imageColor': const Color(0xffefdb9f)},
  {'color': kLightGreen, 'imageColor': const Color(0xff8ab797)},
];

const List<String> brands = ['All', 'Apple', 'Samsung', 'HuaWei', 'Google'];
