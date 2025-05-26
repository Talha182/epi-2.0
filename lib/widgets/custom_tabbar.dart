import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/ColorsSys.dart';

class CustomTabBar extends StatefulWidget {
  final List<String> tabTitles;
  final List<Widget> tabScreens;

  const CustomTabBar({
    super.key,
    required this.tabTitles,
    required this.tabScreens,
  });

  @override
  State<CustomTabBar> createState() => _CustomTabBarState();
}

class _CustomTabBarState extends State<CustomTabBar> {
  final tabIndexCtrl = Get.put(TabIndexCtrl());

  @override
  Widget build(BuildContext context) {
    final screenHeight = context.height;

    return DefaultTabController(
      length: widget.tabTitles.length,
      child: Column(
        children: [
          Container(
            height: screenHeight * 0.05,
            decoration: BoxDecoration(
              color: ColorSys.primaryLight,
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
            child: Padding(
              padding: EdgeInsets.all(4),
              child: TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: ColorSys.primary,
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: ColorSys.primary,
                tabs: widget.tabTitles
                    .map((title) => TabItem(title: title))
                    .toList(),
              ),
            ),
          ),

          // Tab Bar View
          Expanded(
            child: Padding(
                padding: EdgeInsets.only(top: screenHeight * 0.02),
                child: TabBarView(children: widget.tabScreens)),
          ),
        ],
      ),
    );
  }
}

class TabIndexCtrl extends GetxController {
  Rx<int> initialTabIndex = 0.obs;

  void setInitialTabIndex(int index) {
    initialTabIndex.value = index;
    update();
  }
}

class TabItem extends StatelessWidget {
  final String title;

  const TabItem({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Text(
        title,
        style: const TextStyle(
            fontFamily: "noto", fontSize: 12, fontWeight: FontWeight.w600),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
