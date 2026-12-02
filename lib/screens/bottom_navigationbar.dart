import 'package:electronics_e_commerce_app/constant/common_button.dart';
import 'package:electronics_e_commerce_app/constant/constant.dart';
import 'package:electronics_e_commerce_app/screens/home_screen.dart';
import 'package:electronics_e_commerce_app/screens/tabs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BottomNavigationTab extends StatefulWidget {
  const BottomNavigationTab({this.initialIndex = 0, this.message, super.key});

  final int initialIndex;
  final String? message;

  @override
  State<BottomNavigationTab> createState() => _BottomNavigationTabState();
}

class _BottomNavigationTabState extends State<BottomNavigationTab> {
  late int currentIndex = widget.initialIndex;
  final List<Widget> screens = const [
    HomeScreen(),
    CategoriesScreen(),
    SearchScreen(),
    FavoritesScreen(),
    ProfileScreen()
  ];

  @override
  void initState() {
    super.initState();
    final message = widget.message;
    if (message != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(message)));
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: Theme(
        data: ThemeData(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: BottomNavigationBar(
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
                icon: const Icon(Icons.home),
                label: '',
                activeIcon: CommonButton(
                    height: 45.h,
                    width: 55.w,
                    child: const Icon(Icons.home_filled))),
            BottomNavigationBarItem(
                icon: const Icon(Icons.grid_view),
                label: '',
                activeIcon: CommonButton(
                    height: 45.h,
                    width: 55.w,
                    child: const Icon(Icons.grid_view_rounded))),
            BottomNavigationBarItem(
                icon: const Icon(Icons.search),
                label: '',
                activeIcon: CommonButton(
                    height: 45.h,
                    width: 55.w,
                    child: const Icon(Icons.search))),
            BottomNavigationBarItem(
                icon: const Icon(Icons.favorite_border_rounded),
                label: '',
                activeIcon: CommonButton(
                    height: 45.h,
                    width: 55.w,
                    child: const Icon(Icons.favorite_rounded))),
            BottomNavigationBarItem(
                icon: const Icon(Icons.person_outline),
                label: '',
                activeIcon: CommonButton(
                    height: 45.h,
                    width: 55.w,
                    child: const Icon(Icons.person))),
          ],
          type: BottomNavigationBarType.fixed,
          currentIndex: currentIndex,
          unselectedItemColor: kTextColor,
          backgroundColor: kLightYellow,
          selectedItemColor: kWhiteColor,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          iconSize: 24.sp,
          onTap: (int index) {
            setState(() {
              currentIndex = index;
            });
          },
          elevation: 23,
        ),
      ),
      body: IndexedStack(index: currentIndex, children: screens),
    );
  }
}
