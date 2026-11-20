// GetX 4 uses the Flutter SDK's Material types for its navigator and themes.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../routes/app_routes.dart';

const tabIcons = [
  Icons.dashboard_outlined,
  Icons.apartment,
  Icons.group_outlined,
  Icons.description_outlined,
  Icons.account_balance_wallet_outlined,
];

class MainNav extends StatelessWidget {
  final int index;
  const MainNav(this.index, {super.key});
  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: index,
    labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
    onDestinationSelected: (i) {
      if (i != index) Get.offAllNamed(AppRoutes.tabs[i]);
    },
    destinations: [
      for (var i = 0; i < 5; i++)
        NavigationDestination(
          icon: Icon(tabIcons[i]),
          label: AppRoutes.tabs[i].substring(1).tr,
        ),
    ],
  );
}
