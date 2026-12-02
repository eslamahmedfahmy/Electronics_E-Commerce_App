import 'package:material_ui/material_ui.dart';

class GadgetDetail {
  String? name;
  Color? color;
  String? image;
  String? price;
  String? brand;

  GadgetDetail({this.name, this.color, this.price, this.image, this.brand});

  /// Price in cents, parsed from the price string.
  int get priceCents => ((double.tryParse(price ?? '0') ?? 0) * 100).round();

  /// Asset path, whether [image] was stored with or without the folder.
  String get imagePath =>
      image!.startsWith('assets/') ? image! : 'assets/images/$image';
}
