// ignore_for_file: deprecated_member_use

import 'package:epi/screens/chat/starred_messages.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../utils/ColorsSys.dart';

class GroupSettingsScreen extends StatelessWidget {
  const GroupSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final double horizontalPadding = size.width * 0.05;
    final double verticalPadding = size.height * 0.02;
    final double avatarSize = size.width * 0.35;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Group Profile Section
                Center(
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: avatarSize,
                            height: avatarSize,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Icon(
                                Icons.group,
                                color: ColorSys.primary,
                                size: avatarSize * 0.5,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                                padding: EdgeInsets.all(size.width * 0.02),
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: ColorSys.primary)),
                                child:
                                    SvgPicture.asset('assets/images/edit.svg')),
                          ),
                        ],
                      ),
                      SizedBox(height: verticalPadding),
                      Text(
                        'Group A',
                        style: textTheme.titleLarge?.copyWith(
                          color: ColorSys.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: verticalPadding * 1.2),
                Text(
                  'Add group description',
                  style: textTheme.bodyMedium?.copyWith(
                      color: ColorSys.primary, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                  height: verticalPadding * 0.4,
                ),
                Text(
                  'Lorem ipsum dolor sit amet, consectetur adipiscing elit',
                  style: textTheme.bodySmall?.copyWith(
                    color: ColorSys.textGrey,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                  height: verticalPadding * 0.6,
                ),
        
                Divider(
                  color: ColorSys.gray,
                ),
        
                _buildMenuItem(
                  context: context,
                  icon: "assets/images/reports.svg",
                  title: 'Community Guidelines',
                  onTap: () {},
                ),
        
                Divider(
                  color: ColorSys.gray,
                ),
        
                _buildMenuItem(
                  context: context,
                  icon: "assets/images/star.svg",
                  title: 'Starred Messages',
                  onTap: () {
                    Get.to(() => StarredMessages());
        
                  },
                ),
        
                Divider(
                  color: ColorSys.gray,
                ),
        
                _buildMenuItem(
                  context: context,
                  icon: "assets/images/media.svg",
                  title: 'Media',
                  trailing: Icons.chevron_right,
                  onTap: () {},
                ),
        
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: verticalPadding,
                    horizontal: horizontalPadding,
                  ),
                  child: Row(
                    children: [
                      for (int i = 0; i < 3; i++)
                        Expanded(
                          child: Container(
                            height: size.width * 0.2,
                            margin: EdgeInsets.symmetric(
                              horizontal: horizontalPadding * 0.25,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
        
                Divider(
                  color: ColorSys.gray,
                ),
        
                _buildMenuItem(
                  context: context,
                  icon: "assets/images/notification-icon.svg",
                  title: 'Notifications',
                  trailing: Transform.scale(
                    scale: 0.8,
                    child: Switch(
                      value: true,
                      onChanged: (value) {},
                      activeColor: ColorSys.primary,
                    ),
                  ),
                  verticalPadding: size.height * 0.0001,
                  onTap: () {},
                ),
        
        
                Divider(
                  color: ColorSys.gray,
                ),
                SizedBox(height: verticalPadding,),
        
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '15 Members',
                      style: textTheme.titleLarge,
                    ),
                    SvgPicture.asset('assets/images/search.svg')
                  ],
                ),
                SizedBox(height: verticalPadding * 0.5,),
                for (int i = 0; i < 5; i++)
                  _buildMemberItem(
                    context: context,
                    name: 'Member ${i + 1}',
                    isAdmin: i == 0,
                  ),
        
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                   color: ColorSys.primaryLight,
                    borderRadius: BorderRadius.circular(20)
                      
                  ),
                  child: Text(
                    'View all (5 more)',
                    style: textTheme.bodySmall?.copyWith(
                      color: ColorSys.primary,
                    ),
                  ),
                ),
                SizedBox(height: verticalPadding * 0.5,),
        
                Divider(color: ColorSys.gray,),
                _buildMenuItem(
                  context: context,
                  icon: "assets/images/exit.svg",
                  title: 'Exit group',
                  onTap: () {},
                ),
                SizedBox(height: verticalPadding ),
        
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required String icon,
    required String title,
    dynamic trailing,
    Color? color,
    required VoidCallback onTap,
    double? verticalPadding,
  }) {
    final Size size = MediaQuery.of(context).size;
    final double iconSize = size.width * 0.06;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final double actualVerticalPadding = verticalPadding ?? size.height * 0.01;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: size.width * 0.03,
          vertical: actualVerticalPadding,
        ),
        child: Row(
          children: [
            SvgPicture.asset(
              icon,
              color: color,
            ),
            SizedBox(width: size.width * 0.04),
            Expanded(
              child: Text(
                title,
                style: textTheme.bodyLarge?.copyWith(
                  color: color,
                ),
              ),
            ),
            if (trailing != null)
              trailing is IconData
                  ? Icon(trailing, size: iconSize, color: ColorSys.primary)
                  : trailing,
          ],
        ),
      ),
    );
  }


  Widget _buildMemberItem({
    required BuildContext context,
    required String name,
    bool isAdmin = false,
  }) {
    final Size size = MediaQuery.of(context).size;
    final double avatarSize = size.width * 0.12;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: size.height * 0.01,
      ),
      child: Row(
        children: [
          Container(
            width: avatarSize,
            height: avatarSize,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person,
              color: ColorSys.gray,
              size: avatarSize * 0.6,
            ),
          ),
          SizedBox(width: size.width * 0.04),
          Expanded(
            child: Text(
              name,
              style: textTheme.bodyLarge,
            ),
          ),
          if (isAdmin)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.02,
                vertical: size.height * 0.005,
              ),
              decoration: BoxDecoration(
                color: ColorSys.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Admin',
                style: textTheme.bodySmall?.copyWith(
                  color: ColorSys.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
