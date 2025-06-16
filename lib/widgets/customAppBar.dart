import 'package:epi/screens/notification/notification_screen.dart';
import 'package:epi/screens/chatbot_screen.dart';
import 'package:epi/utils/ColorsSys.dart';
import 'package:epi/floor/database_service.dart';
import 'package:epi/floor/Entities/content_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:showcaseview/showcaseview.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String? title;
  final bool showBackButton;
  final bool showSearchIcon;
  final bool showNotificationIcon;
  final bool showProfileImage;
  final bool showFavoriteIcon;
  final bool showThreeDots;
  final bool showBookmark;
  final VoidCallback? onBackPressed;
  final VoidCallback? onSearchPressed;
  final VoidCallback? onNotificationPressed;
  final VoidCallback? onProfilePressed;
  final VoidCallback? onFavoritePressed;
  final VoidCallback? onThreeDotsPressed;
  final VoidCallback? onBookmarkPressed;
  final List<GlobalKey>? showcaseKeys;

  const CustomAppBar({
    super.key,
    this.title,
    this.showBackButton = false,
    this.showSearchIcon = false,
    this.showNotificationIcon = false,
    this.showProfileImage = false,
    this.showFavoriteIcon = false,
    this.showThreeDots = false,
    this.showBookmark = false,
    this.onBackPressed,
    this.onSearchPressed,
    this.onNotificationPressed,
    this.onProfilePressed,
    this.onFavoritePressed,
    this.onThreeDotsPressed,
    this.onBookmarkPressed,
    this.showcaseKeys,
  });

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _CustomAppBarState extends State<CustomAppBar> {
  final RxBool isBookmarked = false.obs;
  final RxBool isSearchActive = false.obs;
  final RxList<ContentEntity> searchResults = <ContentEntity>[].obs;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  OverlayEntry? _overlayEntry;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _removeOverlay();
    super.dispose();
  }

  void startShowcase(BuildContext context) {
    if (widget.showcaseKeys != null && widget.showcaseKeys!.isNotEmpty) {
      ShowCaseWidget.of(context).startShowCase(widget.showcaseKeys!);
    }
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createOverlayEntry(BuildContext context) {
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    final size = renderBox?.size ?? Size.zero;
    final offset = renderBox?.localToGlobal(Offset.zero) ?? Offset.zero;
    final screenWidth = MediaQuery.of(context).size.width;
    final appTheme = Theme.of(context).textTheme;

    return OverlayEntry(
      builder: (context) => Positioned(
        left: offset.dx + 16,
        top: offset.dy + size.height,
        width: screenWidth - 32,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: ColorSys.primary.withOpacity(0.2)),
            ),
            child: Obx(
                  () => searchResults.isEmpty
                  ? const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No results found'),
              )
                  : ListView.builder(
                shrinkWrap: true,
                itemCount: searchResults.length,
                itemBuilder: (context, index) {
                  final content = searchResults[index];
                  return ListTile(
                    title: Text(
                      content.title,
                      style: appTheme.bodyMedium?.copyWith(
                        color: ColorSys.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      content.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: appTheme.bodySmall?.copyWith(
                        color: ColorSys.primary.withOpacity(0.7),
                      ),
                    ),
                    onTap: () {
// Add navigation or action for content tap
                      print('Tapped content: ${content.title}');
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _searchContents(String query) async {
    if (query.isEmpty) {
      searchResults.clear();
      _removeOverlay();
      return;
    }
    try {
      final dbService = DatabaseService();
      final results = await dbService.contentDao.searchContents('%$query%');
      searchResults.assignAll(results);
      if (results.isNotEmpty) {
        _removeOverlay();
        _overlayEntry = _createOverlayEntry(context);
        Overlay.of(context).insert(_overlayEntry!);
      } else {
        _removeOverlay();
        _overlayEntry = _createOverlayEntry(context);
        Overlay.of(context).insert(_overlayEntry!);
      }
    } catch (e) {
      searchResults.clear();
      _removeOverlay();
      print('Search error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double iconSize = screenWidth * 0.07;
    iconSize = iconSize.clamp(20.0, 30.0);
    const double actionIconSpacing = 16.0;

    return Obx(
          () => AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        elevation: 0,
        title: isSearchActive.value
            ? TextField(
          controller: _searchController,
          focusNode: _searchFocusNode,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search contents...',
            border: InputBorder.none,
            hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: ColorSys.primary.withOpacity(0.6),
            ),
          ),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: ColorSys.primary,
          ),
          onChanged: (value) async {
            await _searchContents(value);
          },
          onSubmitted: (value) {
            if (widget.onSearchPressed != null) {
              widget.onSearchPressed!();
            }
          },
        )
            : widget.title != null
            ? Text(
          widget.title!,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: ColorSys.primary,
            fontWeight: FontWeight.bold,
          ),
        )
            : const SizedBox.shrink(),
        centerTitle: false,
        leading: widget.showBackButton
            ? GestureDetector(
          onTap: widget.onBackPressed ??
                  () {
                if (isSearchActive.value) {
                  isSearchActive.value = false;
                  _searchController.clear();
                  searchResults.clear();
                  _removeOverlay();
                } else {
                  Get.back();
                }
              },
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: ColorSys.colorBlue1000,
            size: iconSize * 0.8,
          ),
        )
            : Padding(
          padding: const EdgeInsets.only(left: 24),
          child: Image.asset(
            "assets/images/app-logo.png",
          ),
        ),
        actions: isSearchActive.value
            ? [
          Padding(
            padding: const EdgeInsets.only(right: actionIconSpacing),
            child: GestureDetector(
              onTap: () {
                isSearchActive.value = false;
                _searchController.clear();
                searchResults.clear();
                _removeOverlay();
              },
              child: Icon(
                Icons.close,
                color: ColorSys.colorBlue1000,
                size: iconSize,
              ),
            ),
          ),
        ]
            : [
          if (widget.showSearchIcon)
            Padding(
              padding: const EdgeInsets.only(right: actionIconSpacing),
              child: GestureDetector(
                onTap: () {
                  isSearchActive.value = true;
                  _searchFocusNode.requestFocus();
                  if (widget.onSearchPressed != null) {
                    widget.onSearchPressed!();
                  }
                },
                child: Image.asset(
                  "assets/images/Search.png",
                  width: iconSize * 0.8,
                ),
              ),
            ),
          if (widget.showNotificationIcon)
            Padding(
              padding: const EdgeInsets.only(right: actionIconSpacing),
              child: GestureDetector(
                onTap: () {
                  Get.to(() => NotificationScreen());
                },
                child: Image.asset(
                  "assets/images/Notification.png",
                  width: iconSize,
                ),
              ),
            ),
          if (widget.showFavoriteIcon)
            Padding(
              padding: const EdgeInsets.only(right: actionIconSpacing),
              child: IconButton(
                icon: Image.asset(
                  "assets/images/ic-fav.png",
                  width: iconSize,
                ),
                onPressed: widget.onFavoritePressed,
              ),
            ),
          if (widget.showBookmark)
            Padding(
              padding: const EdgeInsets.only(right: actionIconSpacing),
              child: GestureDetector(
                onTap: () {
                  isBookmarked.value = !isBookmarked.value;
                  if (widget.onBookmarkPressed != null) {
                    widget.onBookmarkPressed!();
                  }
                },
                child: Obx(
                      () => SvgPicture.asset(
                    isBookmarked.value
                        ? "assets/images/bookmark-filled.svg"
                        : "assets/images/bookmark.svg",
                    width: iconSize * 0.7,
                  ),
                ),
              ),
            ),
          if (widget.showThreeDots)
            Padding(
              padding: const EdgeInsets.only(right: actionIconSpacing),
              child: IconButton(
                icon: Icon(
                  Icons.more_vert,
                  color: ColorSys.colorBlue1000,
                  size: iconSize,
                ),
                onPressed: widget.onThreeDotsPressed,
              ),
            ),
          if (widget.showProfileImage)
            GestureDetector(
              onTap: () {
                if (widget.showcaseKeys != null &&
                    widget.showcaseKeys!.isNotEmpty) {
                  startShowcase(context);
                } else {
                  Get.to(() => ChatbotScreen());
                }
              },
              child: Padding(
                padding: const EdgeInsets.only(right: 15.0),
                child: Image.asset(
                  "assets/images/app-bird.png",
                  width: iconSize,
                  fit: BoxFit.cover,
                ),
              ),
            ),
        ],
      ),
    );
  }
}