import 'package:electronics_e_commerce_app/constant/common_button.dart';
import 'package:electronics_e_commerce_app/constant/constant.dart';
import 'package:electronics_e_commerce_app/constant/product_tile.dart';
import 'package:electronics_e_commerce_app/constant/text_widget.dart';
import 'package:electronics_e_commerce_app/model/gadget_model.dart';
import 'package:electronics_e_commerce_app/model/store.dart';
import 'package:electronics_e_commerce_app/screens/orders_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

List<GadgetDetail> productsOfBrand(String brand) => brand == 'All'
    ? gadgetList
    : gadgetList.where((g) => g.brand == brand).toList();

String _plural(int n, String word) => '$n $word${n == 1 ? '' : 's'}';

class _Header extends StatelessWidget {
  const _Header(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 15.h),
        child: CustomText(title, fontSize: 20.sp, fontWeight: FontWeight.w700),
      );
}

/// Categories tab: one card per brand, opens the brand's products.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = [kLightOrange, kOrange, kLightBlue, kLightGreen, kYellow];
    return Scaffold(
      backgroundColor: kLightYellow,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Header('Categories'),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                padding: EdgeInsets.symmetric(horizontal: 15.w),
                mainAxisSpacing: 12.h,
                crossAxisSpacing: 12.w,
                childAspectRatio: 1.1,
                children: [
                  for (int i = 0; i < brands.length; i++)
                    InkWell(
                      key: Key('brand_${brands[i]}'),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BrandScreen(brand: brands[i]))),
                      child: Container(
                        padding: EdgeInsets.all(14.r),
                        decoration: BoxDecoration(
                            color: colors[i % colors.length],
                            borderRadius: BorderRadius.circular(22.r)),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                                productsOfBrand(brands[i]).first.imagePath,
                                height: 60.h),
                            SizedBox(height: 8.h),
                            CustomText(brands[i],
                                fontWeight: FontWeight.w600, fontSize: 15.sp),
                            CustomText(
                                _plural(productsOfBrand(brands[i]).length,
                                    'product'),
                                fontSize: 11.sp),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BrandScreen extends StatelessWidget {
  const BrandScreen({required this.brand, super.key});
  final String brand;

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
        title: CustomText(brand, fontSize: 18.sp, fontWeight: FontWeight.w700),
      ),
      body: ListView(
        padding: EdgeInsets.only(top: 10.h),
        children: [
          for (final g in productsOfBrand(brand)) ProductTile(gadget: g)
        ],
      ),
    );
  }
}

/// Search tab: filters products by name or brand as you type.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();
    final results = gadgetList
        .where((g) =>
            q.isEmpty ||
            g.name!.toLowerCase().contains(q) ||
            (g.brand ?? '').toLowerCase().contains(q))
        .toList();
    return Scaffold(
      backgroundColor: kLightYellow,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Header('Search'),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 15.w),
              child: TextField(
                key: const Key('search_field'),
                onChanged: (v) => setState(() => query = v),
                decoration: InputDecoration(
                  hintText: 'Search gadgets or brands',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: kYellow,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25.r),
                      borderSide: BorderSide.none),
                ),
              ),
            ),
            SizedBox(height: 15.h),
            Expanded(
              child: results.isEmpty
                  ? Center(child: CustomText('No gadgets match "$query"'))
                  : ListView(children: [
                      for (final g in results) ProductTile(gadget: g)
                    ]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Favorites tab.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightYellow,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Store.instance,
          builder: (context, _) {
            final favs = gadgetList.where(Store.instance.isFavorite).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Header('Favorites'),
                Expanded(
                  child: favs.isEmpty
                      ? Center(
                          child: CustomText(
                              'No favorites yet. Tap the heart on a product.'))
                      : ListView(children: [
                          for (final g in favs) ProductTile(gadget: g)
                        ]),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Profile tab: delivery address, cart summary and order history.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editAddress(BuildContext context) async {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightYellow,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Store.instance,
          builder: (context, _) {
            final s = Store.instance;
            return ListView(
              children: [
                const _Header('Profile'),
                _card(
                  kLightOrange,
                  Icons.location_on_outlined,
                  'Delivery address',
                  s.address,
                  onTap: () => _editAddress(context),
                  key: const Key('profile_address'),
                ),
                _card(kLightGreen, Icons.shopping_bag_outlined, 'Cart',
                    '${_plural(s.itemCount, 'item')}, ${money(s.totalCents)}'),
                _card(
                  kOrange,
                  Icons.receipt_long_outlined,
                  'My orders',
                  s.orders.isEmpty
                      ? 'No orders yet'
                      : _plural(s.orders.length, 'order'),
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const OrdersScreen())),
                  key: const Key('profile_orders'),
                ),
                _card(kLightBlue, Icons.favorite_border_rounded, 'Favorites',
                    '${s.favorites.length} saved'),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _card(Color color, IconData icon, String title, String subtitle,
      {VoidCallback? onTap, Key? key}) {
    return InkWell(
      key: key,
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(left: 15.w, right: 15.w, bottom: 12.h),
        padding: EdgeInsets.all(15.r),
        decoration: BoxDecoration(
            color: color, borderRadius: BorderRadius.circular(20.r)),
        child: Row(
          children: [
            Container(
              width: 46.w,
              height: 46.w,
              decoration: BoxDecoration(
                  color: kWhiteColor,
                  borderRadius: BorderRadius.circular(14.r)),
              child: Icon(icon, color: kTextColor, size: 22.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(title,
                      fontWeight: FontWeight.w600, fontSize: 14.sp),
                  CustomText(subtitle, fontSize: 12.sp),
                ],
              ),
            ),
            if (onTap != null)
              Icon(Icons.arrow_forward_ios, size: 12.sp, color: kTextColor),
          ],
        ),
      ),
    );
  }
}
