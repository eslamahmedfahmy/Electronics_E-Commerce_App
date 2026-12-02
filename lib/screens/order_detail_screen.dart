import 'package:electronics_e_commerce_app/constant/common_button.dart';
import 'package:electronics_e_commerce_app/constant/constant.dart';
import 'package:electronics_e_commerce_app/constant/text_widget.dart';
import 'package:electronics_e_commerce_app/model/store.dart';
import 'package:electronics_e_commerce_app/screens/bottom_navigationbar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Review screen before placing an order. Payment is simulated: no real payment is taken.
class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  int card = 0;

  Future<void> _editAddress() async {
    final controller = TextEditingController(text: Store.instance.address);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delivery address'),
        content: TextField(
            key: const Key('address_field'),
            controller: controller,
            maxLines: 3),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
              key: const Key('address_save'),
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('Save')),
        ],
      ),
    );
    if (result != null) Store.instance.setAddress(result);
  }

  void _place() {
    final order = Store.instance.placeOrder();
    if (order == null) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
          builder: (_) => BottomNavigationTab(
              initialIndex: 4, message: 'Order #${order.id} placed')),
      (route) => false,
    );
  }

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
        title: CustomText('Order Details',
            fontSize: 18.sp, fontWeight: FontWeight.w700),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          return ListView(
            children: [
              SizedBox(height: 15.h),
              SizedBox(
                height: 85.h,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.only(left: 15.w),
                  children: [
                    for (final l in store.lines)
                      Container(
                        height: 85.h,
                        width: 85.h,
                        padding: EdgeInsets.all(7.r),
                        margin: EdgeInsets.only(right: 10.w),
                        decoration: BoxDecoration(
                            color: l.item.color,
                            borderRadius: BorderRadius.circular(20.h)),
                        child: Stack(
                          children: [
                            Center(child: Image.asset(l.item.imagePath)),
                            Positioned(
                                right: 0,
                                top: 0,
                                child: CustomText('x${l.qty}',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.sp)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              _title('Delivery address'),
              InkWell(
                key: const Key('change_address'),
                onTap: _editAddress,
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 15.w),
                  padding: EdgeInsets.all(15.r),
                  decoration: BoxDecoration(
                      color: kLightOrange,
                      borderRadius: BorderRadius.circular(20.h)),
                  child: Row(
                    children: [
                      Container(
                        width: 50.w,
                        height: 50.h,
                        decoration: BoxDecoration(
                            color: kWhiteColor,
                            borderRadius: BorderRadius.circular(15.h)),
                        child: Icon(Icons.location_on_outlined,
                            size: 20.sp, color: kTextColor),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(store.address, fontSize: 13.sp),
                            CustomText('Change',
                                fontSize: 12.sp, fontWeight: FontWeight.w600),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _title('Pay with (simulated, no real payment)'),
              SizedBox(
                height: 110.h,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.only(left: 15.w),
                  children: [
                    for (int i = 0; i < 2; i++)
                      GestureDetector(
                        key: Key('card_$i'),
                        onTap: () => setState(() => card = i),
                        child: Container(
                          height: 110.h,
                          width: 190.h,
                          padding: EdgeInsets.all(14.r),
                          margin: EdgeInsets.only(right: 10.w),
                          decoration: BoxDecoration(
                            color: i == 0 ? kOrange : kLightGreen,
                            borderRadius: BorderRadius.circular(20.h),
                            border: Border.all(
                                color:
                                    card == i ? kTextColor : Colors.transparent,
                                width: 2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(i == 0 ? 'VISA' : 'MASTERCARD',
                                  fontSize: 12.sp, fontWeight: FontWeight.w700),
                              SizedBox(height: 5.w),
                              CustomText(money(store.totalCents),
                                  fontSize: 22.sp, fontWeight: FontWeight.w700),
                              const Spacer(),
                              CustomText(i == 0 ? '**** 0032' : '**** 4417',
                                  fontSize: 12.sp, fontWeight: FontWeight.w700),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                    left: 15.w, right: 15.w, top: 25.h, bottom: 20.h),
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
                          horizontal: 25.h, vertical: 16.h),
                      child: Column(
                        children: [
                          _row('Sub-total', money(store.subtotalCents)),
                          SizedBox(height: 8.h),
                          _row(
                              'Delivery',
                              store.deliveryCents == 0
                                  ? 'Free'
                                  : money(store.deliveryCents)),
                          SizedBox(height: 8.h),
                          _row('Total to pay', money(store.totalCents),
                              bold: true),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),
                    GestureDetector(
                      key: const Key('place_order_confirm'),
                      onTap: _place,
                      child: Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                            color: kDarkYellow,
                            borderRadius: BorderRadius.circular(30.r)),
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

  Widget _title(String t) => Padding(
        padding:
            EdgeInsets.only(left: 15.w, right: 15.w, top: 20.h, bottom: 12.h),
        child: CustomText(t, fontSize: 16.sp, fontWeight: FontWeight.w600),
      );

  Widget _row(String a, String b, {bool bold = false}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomText(a, fontSize: 14.sp, fontWeight: FontWeight.w500),
          CustomText(b,
              fontSize: 14.sp,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500),
        ],
      );
}
