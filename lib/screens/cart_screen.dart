import 'package:electronics_e_commerce_app/constant/common_button.dart';
import 'package:electronics_e_commerce_app/constant/constant.dart';
import 'package:electronics_e_commerce_app/constant/text_widget.dart';
import 'package:electronics_e_commerce_app/model/gadget_model.dart';
import 'package:electronics_e_commerce_app/model/store.dart';
import 'package:electronics_e_commerce_app/screens/order_detail_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    return Scaffold(
      backgroundColor: kLightYellow,
      appBar: AppBar(
        backgroundColor: kLightYellow,
        elevation: 0,
        leading: CommonButton(
            onTap: () => Navigator.pop(context),
            child: Icon(Icons.arrow_back_ios, color: kTextColor, size: 12.sp)),
        centerTitle: true,
        title: CustomText('Cart', fontSize: 18.sp, fontWeight: FontWeight.w700),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final saved = store.savedForLater
              .map(gadgetByName)
              .whereType<GadgetDetail>()
              .toList();
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.only(top: 5.h),
                  children: [
                    if (store.lines.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 40.h),
                        child: Center(
                            child: CustomText('Your cart is empty',
                                fontSize: 16.sp)),
                      ),
                    for (final l in store.lines) _CartRow(line: l),
                    if (saved.isNotEmpty) ...[
                      Padding(
                        padding:
                            EdgeInsets.only(left: 20.w, top: 15.h, bottom: 8.h),
                        child: CustomText('Saved for later',
                            fontWeight: FontWeight.w600, fontSize: 15.sp),
                      ),
                      for (final g in saved)
                        Container(
                          margin: EdgeInsets.only(
                              left: 20.w, right: 20.w, bottom: 10.h),
                          padding: EdgeInsets.all(8.r),
                          decoration: BoxDecoration(
                              color: kYellow,
                              borderRadius: BorderRadius.circular(18.r)),
                          child: Row(
                            children: [
                              Image.asset(g.imagePath,
                                  width: 45.h, height: 45.h),
                              SizedBox(width: 10.w),
                              Expanded(
                                  child: CustomText(
                                      '${g.name} ${money(g.priceCents)}',
                                      fontSize: 13.sp)),
                              TextButton(
                                  key: Key('move_${g.name}'),
                                  onPressed: () => store.add(g),
                                  child: const Text('Move to cart')),
                            ],
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                    left: 20.w, right: 20.w, bottom: 15.h, top: 5.h),
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: kYellow,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(18.r),
                          topRight: Radius.circular(18.r),
                          bottomRight: Radius.circular(18.r),
                        ),
                      ),
                      padding: EdgeInsets.symmetric(
                          horizontal: 25.h, vertical: 14.h),
                      child: Column(
                        children: [
                          _line('Sub-total', money(store.subtotalCents)),
                          SizedBox(height: 6.h),
                          _line(
                              'Delivery',
                              store.deliveryCents == 0
                                  ? 'Free'
                                  : money(store.deliveryCents)),
                          SizedBox(height: 6.h),
                          _line('Total to pay', money(store.totalCents),
                              bold: true, key: const Key('cart_total')),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),
                    GestureDetector(
                      key: const Key('place_order_cart'),
                      onTap: store.lines.isEmpty
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const OrderDetailScreen())),
                      child: Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          color: store.lines.isEmpty ? kYellow : kDarkYellow,
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                        child: Center(
                            child: CustomText('Place order',
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _line(String a, String b, {bool bold = false, Key? key}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomText(a, fontSize: 14.sp, fontWeight: FontWeight.w500),
          CustomText(b,
              key: key,
              fontSize: 14.sp,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500),
        ],
      );
}

class _CartRow extends StatelessWidget {
  const _CartRow({required this.line});
  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    final g = line.item;
    return Container(
      height: 100.h,
      margin: EdgeInsets.only(left: 20.h, right: 20.h, top: 15.h),
      child: Row(
        children: [
          Container(
            height: 100.h,
            width: 100.h,
            padding: EdgeInsets.all(10.r),
            decoration: BoxDecoration(
                color: g.color, borderRadius: BorderRadius.circular(20.h)),
            child: Image.asset(g.imagePath),
          ),
          SizedBox(width: 15.w),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(money(line.totalCents),
                    fontWeight: FontWeight.w700, fontSize: 18.sp),
                CustomText('${g.name} (${money(g.priceCents)} each)',
                    fontSize: 13.sp, fontWeight: FontWeight.w300),
                Row(
                  children: [
                    GestureDetector(
                      key: Key('dec_${g.name}'),
                      onTap: () => store.decrement(g),
                      child: CircleAvatar(
                        radius: 16.r,
                        backgroundColor: kYellow,
                        child: Icon(
                            line.qty == 1 ? Icons.delete_outline : Icons.remove,
                            size: 18.sp,
                            color: kTextColor),
                      ),
                    ),
                    Container(
                      width: 35.w,
                      alignment: Alignment.center,
                      child: CustomText('${line.qty}',
                          key: Key('qty_${g.name}'),
                          fontWeight: FontWeight.w700,
                          fontSize: 16.sp),
                    ),
                    GestureDetector(
                      key: Key('inc_${g.name}'),
                      onTap: () => store.add(g),
                      child: CircleAvatar(
                          radius: 16.r,
                          backgroundColor: kYellow,
                          child:
                              Icon(Icons.add, size: 18.sp, color: kTextColor)),
                    ),
                    SizedBox(width: 8.w),
                    GestureDetector(
                      key: Key('later_${g.name}'),
                      onTap: () => store.saveForLater(g),
                      child: CustomText('Save for later',
                          fontSize: 11.sp, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
