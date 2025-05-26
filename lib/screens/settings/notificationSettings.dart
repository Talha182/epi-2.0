// ignore_for_file: file_names, library_private_types_in_public_api

import 'package:flutter/material.dart';

import '../../utils/ColorsSys.dart';
import '../../widgets/customAppBar.dart';

class NotificationSettingScreen extends StatelessWidget {
  const NotificationSettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: CustomAppBar(
        showSearchIcon: true,
        showBackButton: true,
        showNotificationIcon: true,
        showProfileImage: true,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
        child: ListView(
          children: [
            NotificationSettingsSection(title: 'Common', settings: [
              {'label': 'Sound', 'initialValue': false},
              {'label': 'Vibrate', 'initialValue': true},
            ]),
            NotificationSettingsSection(title: 'Reminders', settings: [
              {'label': 'Daily Reminder', 'initialValue': true},
              {'label': 'Module Inactivity', 'initialValue': false},
              {'label': 'Module Update', 'initialValue': true},
            ]),
            NotificationSettingsSection(title: 'Engagement', settings: [
              {'label': 'Discussion Forum', 'initialValue': true},
              {'label': 'Likes', 'initialValue': true},
              {'label': 'Chats', 'initialValue': true},
              {'label': 'Feedback', 'initialValue': false},
            ]),
          ],
        ),
      ),
    );
  }
}

class NotificationSettingsSection extends StatefulWidget {
  final String title;
  final List<Map<String, dynamic>> settings;

  const NotificationSettingsSection({
    super.key,
    required this.title,
    required this.settings,
  });

  @override
  _NotificationSettingsSectionState createState() => _NotificationSettingsSectionState();
}

class _NotificationSettingsSectionState extends State<NotificationSettingsSection> {
  late List<bool> switchValues;

  @override
  void initState() {
    super.initState();
    switchValues = widget.settings.map((setting) => setting['initialValue'] as bool).toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final appTheme = Theme.of(context).textTheme;


    return Padding(
      padding: EdgeInsets.only(top: screenHeight * 0.02),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              widget.title,
              style: appTheme.bodyLarge?.copyWith(
                color: ColorSys.primary, fontWeight: FontWeight.bold
              )
            ),
          ),
          ...List.generate(widget.settings.length, (index) {
            return SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
              title: Text(widget.settings[index]['label'],
              style: appTheme.bodyLarge 
              ),
              value: switchValues[index],
              onChanged: (value) {
                setState(() {
                  switchValues[index] = value;
                });
              },
              activeColor: ColorSys.primary,
            );
          }),
          const Divider(),
        ],
      ),
    );
  }
}
