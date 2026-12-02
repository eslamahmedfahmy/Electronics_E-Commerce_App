import 'package:electronics_e_commerce_app/constant/constant.dart';
import 'package:electronics_e_commerce_app/constant/text_widget.dart';
import 'package:electronics_e_commerce_app/model/gadget_model.dart';
import 'package:electronics_e_commerce_app/model/store.dart';
import 'package:electronics_e_commerce_app/screens/detail_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A product row used by search, categories and favorites.
class ProductTile extends StatelessWidget {
  const ProductTile({required this.gadget, super.key});
  final GadgetDetail gadget;

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final fav = store.isFavorite(gadget);
        return InkWell(
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => DetailScreen(gadgetDetail: gadget))),
          child: Container(
            height: 100.h,
            margin: EdgeInsets.only(left: 15.w, right: 15.w, bottom: 12.h),
            padding: EdgeInsets.all(10.r),
            decoration: BoxDecoration(
                color: gadget.color, borderRadius: BorderRadius.circular(22.r)),
            child: Row(
              children: [
                Image.asset(gadget.imagePath, width: 80.h, height: 80.h),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(gadget.name!,
                          fontWeight: FontWeight.w500, fontSize: 14.sp),
                      CustomText(gadget.brand ?? '', fontSize: 11.sp),
                      SizedBox(height: 4.h),
                      CustomText(money(gadget.priceCents),
                          fontWeight: FontWeight.w700, fontSize: 15.sp),
                    ],
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      key: Key('fav_${gadget.name}'),
                      onTap: () => store.toggleFavorite(gadget),
                      child: Icon(
                          fav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: kTextColor,
                          size: 22.sp),
                    ),
                    InkWell(
                      key: Key('add_${gadget.name}'),
                      onTap: () {
                        store.add(gadget);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(
                              content: Text('${gadget.name} added to cart'),
                              duration: const Duration(seconds: 1)));
                      },
                      child: Icon(Icons.add_shopping_cart,
                          color: kTextColor, size: 22.sp),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
