import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../utils/ColorsSys.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // Constants for consistent spacing
    const double verticalSpacingSmall = 8.0; // For between cards
    const double verticalSpacingLarge = 24.0; // For between sections
    const double horizontalPadding = 16.0; // For body padding
    const double titlePadding = 16.0; // For title padding

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        title: "Notifications",
        showBackButton: true,
        showProfileImage: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Today Section
              Padding(
                padding: EdgeInsets.only(
                    bottom: titlePadding, left: horizontalPadding),
                child: Text(
                  'Today',
                  style: textTheme.titleLarge?.copyWith(
                    color: ColorSys.primary,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: ColorSys.primaryLight,
                ),
                child: NotificationCard(
                  image: "assets/images/noti1.png",
                  messageParts: [
                    TextSpan(
                      text: 'Your popularity is growing! ',
                      style: textTheme.bodyMedium?.copyWith(
                        color: ColorSys.primary,
                      ),
                    ),
                    TextSpan(
                      text: 'View your likes.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: ColorSys.primary,
                        fontWeight: FontWeight.bold,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          // Handle "View your likes" tap action
                        },
                    ),
                  ],
                  onTap: () {
                    // Handle card tap action (if needed)
                  },
                ),
              ),
              SizedBox(height: verticalSpacingSmall),
        
              // Yesterday Section
              SizedBox(height: verticalSpacingLarge),
              Padding(
                padding: EdgeInsets.only(
                    bottom: titlePadding, left: horizontalPadding),
                child: Text(
                  'Yesterday',
                  style: textTheme.bodyLarge?.copyWith(
                    color: ColorSys.primary,
                    fontWeight: FontWeight.bold
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: ColorSys.primaryLight,
                ),
                child: Column(
                  children: [
                    NotificationCard(
                      image: "assets/images/noti4.png",
        
                      messageParts: [
                        TextSpan(
                          text: "It's been a week since your last session. ",
                          style: textTheme.bodySmall?.copyWith(
                            color: ColorSys.primary,
                          ),
                        ),
                        TextSpan(
                          text: 'Keep learning!',
                          style: textTheme.bodySmall?.copyWith(
                            color: ColorSys.primary,
                            fontWeight: FontWeight.bold,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              // Handle "Keep learning" tap action
                            },
                        ),
                      ],
                      onTap: () {
                        // Handle card tap action
                      },
                    ),
                    SizedBox(height: verticalSpacingSmall),
                    NotificationCard(
                      image: "assets/images/men.png",
        
                      messageParts: [
                        TextSpan(
                          text: '[Name] replied to your chat. ',
                          style: textTheme.bodySmall?.copyWith(
                            color: ColorSys.primary,
                          ),
                        ),
                        TextSpan(
                          text: 'Click to view.',
                          style: textTheme.bodySmall?.copyWith(
                            color: ColorSys.primary,
                            fontWeight: FontWeight.bold,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              // Handle "Click to view" tap action
                            },
                        ),
                      ],
                      onTap: () {
                        // Handle card tap action
                      },
                    ),
                    SizedBox(height: verticalSpacingSmall),
                    NotificationCard(
                      image: "assets/images/noti1.png",
        
                      messageParts: [
                        TextSpan(
                          text: 'Your rank has changed. ',
                          style: textTheme.bodySmall?.copyWith(
                            color: ColorSys.primary,
                          ),
                        ),
                        TextSpan(
                          text: 'Click to view your spot',
                          style: textTheme.bodySmall?.copyWith(
                            color: ColorSys.primary,
                            fontWeight: FontWeight.bold,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              // Handle "Click to view your spot" tap action
                            },
                        ),
                      ],
                      onTap: () {
                        // Handle card tap action
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: verticalSpacingSmall),
        
              // Last 7 Days Section
              SizedBox(height: verticalSpacingLarge),
              Padding(
                padding: EdgeInsets.only(
                    bottom: titlePadding, left: horizontalPadding),
                child: Text(
                  'Last 7 days',
                  style: textTheme.bodyLarge?.copyWith(
                    color: ColorSys.primary,
                      fontWeight: FontWeight.bold

                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: ColorSys.primaryLight,
                ),
                child: Column(
                  children: [
                    NotificationCard(
                      image: "assets/images/noti1.png",
        
                      messageParts: [
                        TextSpan(
                          text: 'Your rank has changed. ',
                          style: textTheme.bodySmall?.copyWith(
                            color: ColorSys.primary,
                          ),
                        ),
                        TextSpan(
                          text: 'Click to view your spot',
                          style: textTheme.bodySmall?.copyWith(
                            color: ColorSys.primary,
                            fontWeight: FontWeight.bold,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              // Handle "Click to view your spot" tap action
                            },
                        ),
                      ],
                      onTap: () {
                        // Handle card tap action
                      },
                    ),
                    SizedBox(height: verticalSpacingSmall),
                    NotificationCard(
                      image: "assets/images/noti2.png",
        
                      messageParts: [
                        TextSpan(
                          text: "We've updated our Terms and Conditions. ",
                          style: textTheme.bodySmall?.copyWith(
                            color: ColorSys.primary,
                          ),
                        ),
                        TextSpan(
                          text: 'Click to view',
                          style: textTheme.bodySmall?.copyWith(
                            color: ColorSys.primary,
                            fontWeight: FontWeight.bold,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              // Handle "Click to view" tap action
                            },
                        ),
                      ],
                      onTap: () {
                        // Handle card tap action
                      },
                    ),
                    SizedBox(height: verticalSpacingSmall),
                    NotificationCard(
                      image: "assets/images/noti3.png",
        
                      messageParts: [
                        TextSpan(
                          text: 'Time for feedback, we value your intake.',
                          style: textTheme.bodySmall?.copyWith(
                            color: ColorSys.primary,
                          ),
                        ),
                      ],
                      onTap: () {
                        // Handle card tap action
                      },
                    ),
        
                  ],
                ),
              ),
              SizedBox(height: verticalSpacingLarge),
        
            ],
          ),
        ),
      ),
    );
  }
}

class NotificationCard extends StatelessWidget {
  final String image;
  final List<TextSpan> messageParts; // Changed from String to List<TextSpan>
  final VoidCallback onTap;

  const NotificationCard({
    super.key, 
    required this.image,
    required this.messageParts,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: ColorSys.primaryLight,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              image,
              width: 50,
              height: 50,
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: RichText(
                text: TextSpan(
                  children: messageParts,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
