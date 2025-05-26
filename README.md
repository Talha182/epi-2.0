# epi

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
# epi

=============================================== Customize App bar  ==================================================
 

1. Default App Bar with Logo

    appBar: CustomAppBar(),

2. App Bar with Back Button & Title
   
appBar: CustomAppBar(
   title: "Page Title",
   showBackButton: true,
   onBackPressed: () {
   print("Back Pressed");
   },
   ),

4. App Bar with Search & Notification Icons

appBar: CustomAppBar(
   title: "Dashboard",
   showSearchIcon: true,
   showNotificationIcon: true,
   onSearchPressed: () {
   print("Search Clicked");
   },
   onNotificationPressed: () {
   print("Notification Clicked");
   },
   ),

6. App Bar with Profile Image & Favorite Icon
   
appBar: CustomAppBar(
   title: "Profile",
   showProfileImage: true,
   showFavoriteIcon: true,
   profileImage: "images/user.png",
   onProfilePressed: () {
   print("Profile Clicked");
   },
   onFavoritePressed: () {
   print("Favorite Clicked");
   },
   ),

=============================================== Custom dialogue Box  ==================================================

12. Show Everything (Default Behavior)
    
showDialog(
    context: context,
    builder: (context) => CustomDialog(
    title: "Success",
    subtitle: "Your action was successful!",
    buttonText: "OK",
    onPressed: () {},
    ),
    );

14. Hide Button

showDialog(
context: context,
builder: (context) => CustomDialog(
title: "Notification",
subtitle: "This is just a message.",
showButton: false,
),
);

16. Hide Image

showDialog(
context: context,
builder: (context) => CustomDialog(
title: "Alert",
subtitle: "Something went wrong.",
buttonText: "Retry",
onPressed: () {},
showImage: false,
),
);

17. Hide Both Button & Image

showDialog(
context: context,
builder: (context) => CustomDialog(
title: "Info",
subtitle: "This is an information dialog.",
showButton: false,
showImage: false,
),
);

19. sfsd
