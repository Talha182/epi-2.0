import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import '../../utils/ColorsSys.dart';

class StarredMessages extends StatelessWidget {
  const StarredMessages({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "Starred Messages",
        showBackButton: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildChatBubble(context,
                  senderName: 'Khuram + Group A',
                  message:
                      'Lorem ipsum dolor sit amet, consectetur adipiscing elit',
                  date: '19/02/25',
                  time: '12:48 pm',
                  image: "assets/images/men.png"),
              SizedBox(
                height: 20,
              ),
              _buildChatBubble(context,
                  senderName: 'Khuram + Group B',
                  message:
                      'Lorem ipsum dolor sit amet, consectetur adipiscing elit',
                  date: '19/02/25',
                  time: '12:48 pm',
                  image: "assets/images/men.png"),
              SizedBox(
                height: 20,
              ),
              _buildChatBubble(context,
                  senderName: 'You',
                  message:
                      'Lorem ipsum dolor sit amet, consectetur adipiscing elit',
                  date: '19/02/25',
                  time: '12:48 pm',
                  image: "assets/images/women.png"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatBubble(
    BuildContext context, {
    required String senderName,
    required String message,
    required String date,
    required String time,
    required String image,
  }) {
    double screenWidth = MediaQuery.of(context).size.width;
    TextTheme textTheme = Theme.of(context).textTheme;

    return SizedBox(
      width: screenWidth,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.04,
              vertical: screenWidth * 0.03,
            ),
            decoration: BoxDecoration(
              color: ColorSys.primaryLight,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(screenWidth * 0.04),
                topRight: Radius.circular(screenWidth * 0.04),
                bottomLeft: Radius.circular(screenWidth * 0.04),
                bottomRight: Radius.circular(screenWidth * 0.04),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: screenWidth * 0.1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        senderName,
                        style: textTheme.bodyLarge?.copyWith(
                            color: ColorSys.primary,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        date,
                        style: textTheme.bodyLarge?.copyWith(
                          color: ColorSys.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: screenWidth * 0.02),
                Text(
                  message,
                  style: textTheme.bodyMedium?.copyWith(
                    color: ColorSys.primary,
                  ),
                ),
                SizedBox(height: screenWidth * 0.015),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star,
                        size: screenWidth * 0.03,
                        color: ColorSys.primary.withOpacity(0.5),
                      ),
                      SizedBox(width: screenWidth * 0.01),
                      Text(
                        time,
                        style: textTheme.bodySmall?.copyWith(
                          color: ColorSys.primary.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: -screenWidth * 0.035,
            left: -screenWidth * 0.015,
            child: CircleAvatar(
              backgroundImage: AssetImage(image),
              radius: screenWidth * 0.065,
              backgroundColor: Colors.purple.shade100,
            ),
          ),
        ],
      ),
    );
  }
}
