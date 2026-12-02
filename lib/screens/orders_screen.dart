import 'package:electronics_e_commerce_app/constant/common_button.dart';
import 'package:electronics_e_commerce_app/constant/constant.dart';
import 'package:electronics_e_commerce_app/constant/text_widget.dart';
import 'package:electronics_e_commerce_app/model/store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

String _date(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Order history, saved on the device.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightYellow,
      appBar: AppBar(
        backgroundColor: kLightYellow,
        elevation: 0,
        leading: CommonButton(
            onTap: () => Navigator.pop(context),
            child: Icon(Icons.arrow_back_ios, color: kTextColor, size: 12.sp)),
        centerTitle: true,
        title: CustomText('My orders',
            fontSize: 18.sp, fontWeight: FontWeight.w700),
      ),
      body: ListenableBuilder(
        listenable: Store.instance,
        builder: (context, _) {
          final orders = Store.instance.orders;
          if (orders.isEmpty) return Center(child: CustomText('No orders yet'));
          return ListView(
            padding: EdgeInsets.only(top: 10.h),
            children: [
              for (final o in orders)
                Container(
                  key: Key('order_${o.id}'),
                  margin:
                      EdgeInsets.only(left: 15.w, right: 15.w, bottom: 12.h),
                  padding: EdgeInsets.all(15.r),
                  decoration: BoxDecoration(
                      color: kYellow,
                      borderRadius: BorderRadius.circular(20.r)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText('Order #${o.id}',
                              fontWeight: FontWeight.w700),
                          CustomText(_date(o.date), fontSize: 12.sp),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      for (final l in o.lines)
                        Padding(
                          padding: EdgeInsets.only(bottom: 4.h),
                          child: Row(
                            children: [
                              Image.asset(l.image, width: 32.h, height: 32.h),
                              SizedBox(width: 8.w),
                              Expanded(
                                  child: CustomText('${l.qty} x ${l.name}',
                                      fontSize: 13.sp)),
                              CustomText(money(l.priceCents * l.qty),
                                  fontSize: 13.sp),
                            ],
                          ),
                        ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                              'Total (delivery ${money(o.deliveryCents)})',
                              fontSize: 12.sp),
                          CustomText(money(o.totalCents),
                              fontWeight: FontWeight.w700),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      CustomText(o.address, fontSize: 11.sp),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
