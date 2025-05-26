import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';
import '../../floor/database_service.dart';
import '../profile/profileScreen.dart';
import '../../utils/ColorsSys.dart';
import 'package:get_storage/get_storage.dart';

// Assume you have a DatabaseService available that gives access to your DAOs.
final _databaseService = DatabaseService();
// And that you're using GetStorage (or similar) to persist the current user ID.
final box = GetStorage();

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double baseHeight = screenWidth * 0.26;

    return FutureBuilder<List<LeaderboardModel>>(
      future: _getLeaderboardData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else {
          final leaderboard = snapshot.data!;
          return Padding(
            padding: EdgeInsets.symmetric(vertical: screenWidth * 0.14),
            child: Column(
              children: [
                // TOP 3 LEADERS - Aligned at the Bottom
                SizedBox(
                  height: baseHeight * 1.6,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.of(context).size.width * 0.05),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TopUserCard(
                            user: leaderboard[1],
                            height: baseHeight * 1.2,
                            onTap: () {
                              Get.to(() => ProfileScreen(
                                    name: leaderboard[1].name,
                                    xpPoints: leaderboard[1].xp,
                                    rank: leaderboard[1].rank,
                                    imageUrl: leaderboard[1].avatar,
                                  ));
                            },
                          ),
                        ),
                        Expanded(
                          child: TopUserCard(
                            user: leaderboard[0],
                            height: baseHeight * 1.4,
                            onTap: () {
                              Get.to(() => ProfileScreen(
                                    name: leaderboard[0].name,
                                    xpPoints: leaderboard[0].xp,
                                    rank: leaderboard[0].rank,
                                    imageUrl: leaderboard[0].avatar,
                                  ));
                            },
                          ),
                        ),
                        Expanded(
                          child: TopUserCard(
                            user: leaderboard[2],
                            height: baseHeight,
                            onTap: () {
                              Get.to(() => ProfileScreen(
                                    name: leaderboard[2].name,
                                    xpPoints: leaderboard[2].xp,
                                    rank: leaderboard[2].rank,
                                    imageUrl: leaderboard[2].avatar,
                                  ));
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: screenWidth * 0.05),
                // LEADERBOARD LIST
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: ColorSys.secondaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: AnimationLimiter(
                      child: ListView.builder(
                        itemCount: leaderboard.length - 3,
                        itemBuilder: (context, index) {
                          final user = leaderboard[index + 3]; // Skip top 3
                          return AnimationConfiguration.staggeredList(
                            position: index,
                            duration: Duration(milliseconds: 500),
                            child: SlideAnimation(
                              verticalOffset: 50.0,
                              child: FadeInAnimation(
                                child: LeaderboardTile(
                                    user: user, screenWidth: screenWidth),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 0,
                )
              ],
            ),
          );
        }
      },
    );
  }

  /// Fetches all users from the database, adds dummy users,
  /// sorts them by XP (highest first), and maps them to a LeaderboardModel.
  Future<List<LeaderboardModel>> _getLeaderboardData() async {
    // Get the current user id from storage (if needed to mark current user)
    final currentUserId = box.read('userId');
    List<LeaderboardModel> leaderboardList = [];

    // Fetch all users from the database
    final users = await _databaseService.userDao.findAllUsers();
    for (var user in users) {
      // Get total XP from the user_xp table; if no record, assume 0
      int? xp = await _databaseService.userXpDao.getTotalXPForUser(user.id!);
      xp = xp ?? 0;
      // Create a LeaderboardModel using the user's imagePath as the avatar
      // Example usage in your _getLeaderboardData method:
      leaderboardList.add(LeaderboardModel.safe(
        name: user.name,
        avatar: user.imagePath,
        xp: xp, // calculated or retrieved XP
        rank: 0, // will be updated later
        // You can also pass color if needed:
        color: null,
        isTopUser: false,
        isCurrentUser: user.id == currentUserId,
      ));
    }

    // Define some dummy users to ensure a full leaderboard
    List<LeaderboardModel> dummyUsers = [
      LeaderboardModel("Hamza Ali", "assets/images/men.png", 5745, 0,
          Color(0xFFF6C066), true, false),
      LeaderboardModel("Ahmad Khan", "assets/images/girl.png", 2980, 0,
          Color(0xFFF894AE), false, false),
      LeaderboardModel("Laila Khan", "assets/images/women.png", 1490, 0,
          Color(0xFF90BCE1), false, false),
      LeaderboardModel("Syed Ahmad", "assets/images/men.png", 1120, 0),
      LeaderboardModel("Hadia Ali", "assets/images/women.png", 1085, 0),
      LeaderboardModel("Raza Shaikh", "assets/images/boy.png", 950, 0),
      LeaderboardModel("Syed Taha", "assets/images/men.png", 650, 0),
      LeaderboardModel("Raza Shaikh", "assets/images/men.png", 550, 0),
      LeaderboardModel("Sameer Khan", "assets/images/boy.png", 300, 0),
    ];

    // Add dummy users to the leaderboard list.
    leaderboardList.addAll(dummyUsers);

    // Sort descending by XP
    leaderboardList.sort((a, b) => b.xp.compareTo(a.xp));

    // Update rank and mark top users based on their sorted position.
    for (int i = 0; i < leaderboardList.length; i++) {
      leaderboardList[i] = LeaderboardModel(
        leaderboardList[i].name,
        leaderboardList[i].avatar,
        leaderboardList[i].xp,
        i + 1, // rank starting at 1
        leaderboardList[i].color,
        i < 3, // top 3 flag
        leaderboardList[i].isCurrentUser,
      );
    }
    return leaderboardList;
  }
}

class TopUserCard extends StatelessWidget {
  final LeaderboardModel user;
  final double height;
  final VoidCallback onTap;

  const TopUserCard(
      {super.key,
      required this.user,
      required this.height,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    double avatarSize = height * 0.3; // Adjust avatar size based on height
    final appTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end, // Align at bottom
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // User Card
            GestureDetector(
              onTap: onTap,
              child: Container(
                width: double.infinity,
                height: height,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: user.color ?? Colors.grey.shade300,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                    bottomLeft: Radius.circular(10),
                    bottomRight: Radius.circular(10),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: avatarSize * 0.8),
                    Text(
                      user.name,
                      textAlign: TextAlign.center,
                      style: appTheme.bodySmall?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${user.xp} XP",
                      textAlign: TextAlign.center,
                      style: appTheme.bodySmall?.copyWith(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Text(
                          "${user.rank}${_getRankSuffix(user.rank)}",
                          textAlign: TextAlign.center,
                          style: appTheme.bodySmall?.copyWith(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Avatar (Overlapping Container)
            Positioned(
              top: -avatarSize * 1.2,
              child: CircleAvatar(
                radius: avatarSize,
                backgroundColor: Colors.transparent,
                child: Image.asset(
                  user.avatar,
                  width: avatarSize * 1.5,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            // Crown for First Place
            if (user.rank == 1)
              Positioned(
                top: -avatarSize * 1.4,
                right: avatarSize * 0.5,
                child: Image.asset(
                  'assets/images/crown.png',
                  width: avatarSize,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class LeaderboardTile extends StatelessWidget {
  final LeaderboardModel user;
  final double screenWidth;

  const LeaderboardTile(
      {super.key, required this.user, required this.screenWidth});

  @override
  Widget build(BuildContext context) {
    final appTheme = Theme.of(context).textTheme;
    return GestureDetector(
      onTap: () {
        Get.to(() => ProfileScreen(
              name: user.name,
              xpPoints: user.xp,
              rank: user.rank,
              imageUrl: user.avatar,
            ));
      },
      child: Container(
        margin: EdgeInsets.symmetric(vertical: screenWidth * 0.01),
        padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.03, vertical: screenWidth * 0.02),
        decoration: BoxDecoration(
          color: user.isCurrentUser ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Text(
              user.rank.toString().padLeft(2, '0'),
              style: appTheme.bodyMedium?.copyWith(
                color: user.isCurrentUser ? Colors.black : ColorSys.textGrey,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: screenWidth * 0.02),
            CircleAvatar(
              backgroundColor: Colors.transparent,
              backgroundImage: AssetImage(user.avatar),
              radius: screenWidth * 0.04,
            ),
            SizedBox(width: screenWidth * 0.02),
            Expanded(
              child: Text(user.name,
                  style: appTheme.bodyLarge?.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  )),
            ),
            Text("${user.xp} XP",
                style: appTheme.bodyMedium?.copyWith(
                  color: user.isCurrentUser ? Colors.black : ColorSys.textGrey,
                  fontWeight: FontWeight.bold,
                )),
          ],
        ),
      ),
    );
  }
}

/// Model for leaderboard users
class LeaderboardModel {
  final String name;
  final String avatar;
  final int xp;
  final int rank;
  final Color? color;
  final bool isTopUser;
  final bool isCurrentUser;

  LeaderboardModel(
    this.name,
    this.avatar,
    this.xp,
    this.rank, [
    this.color,
    this.isTopUser = false,
    this.isCurrentUser = false,
  ]);

  /// Factory constructor that passes safe defaults if null values are provided.
  factory LeaderboardModel.safe({
    String? name,
    String? avatar,
    int? xp,
    int? rank,
    Color? color,
    bool? isTopUser,
    bool? isCurrentUser,
  }) {
    return LeaderboardModel(
      name ?? "Unknown", // default name if null
      avatar ?? "assets/images/men.png", // default avatar if null
      xp ?? 0, // default xp to 0
      rank ?? 0, // default rank to 0
      color, // color is nullable so no default is necessary, or you can set one
      isTopUser ?? false,
      isCurrentUser ?? false,
    );
  }
}

/// Function to get suffix for ranking (1st, 2nd, 3rd)
String _getRankSuffix(int rank) {
  if (rank == 1) return "st";
  if (rank == 2) return "nd";
  if (rank == 3) return "rd";
  return "th";
}
