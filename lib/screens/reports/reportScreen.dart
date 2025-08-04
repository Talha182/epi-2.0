// ignore_for_file: file_names

import 'package:epi/floor/database_service.dart';
import 'package:epi/floor/Entities/user_xp_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../utils/ColorsSys.dart';
import '../../widgets/customAppBar.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  Future<List<UserXP>> _fetchUserXP() async {
    final dbService = DatabaseService();
    final userId = GetStorage().read('userId');
    if (userId == null) return [];
    return await dbService.userXpDao.getUserXPRecords(userId);
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    final appTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: CustomAppBar(
        showSearchIcon: true,
        showNotificationIcon: true,
        showProfileImage: true,
      ),
      body: FutureBuilder<List<UserXP>>(
        future: _fetchUserXP(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final userXpList = snapshot.data!;

          // Group by moduleId
          Map<int, List<UserXP>> moduleMap = {};
          for (var xp in userXpList) {
            moduleMap.putIfAbsent(xp.moduleId, () => []).add(xp);
          }

          // Calculate average performance percentage per module - FIXED
          List<MapEntry<int, double>> moduleAvgList =
              moduleMap.entries.map((entry) {
            // Calculate individual test percentages first
            final testPercentages = entry.value.map((xp) {
              return xp.totalQuestions > 0
                  ? (xp.correctQuestions / xp.totalQuestions) * 100
                  : 0.0;
            }).toList();
            
            // Calculate average of all test percentages for this module
            final avgPerformance = testPercentages.isNotEmpty
                ? testPercentages.reduce((a, b) => a + b) / testPercentages.length
                : 0.0;
            
            return MapEntry(entry.key, avgPerformance);
          }).toList();

          // Sort to find best and worst scored modules
          moduleAvgList.sort((a, b) => b.value.compareTo(a.value));

          String goodScoredModuleTitle = moduleAvgList.isNotEmpty
              ? moduleMap[moduleAvgList.first.key]!.first.moduleTitle
              : "-";

          String badScoredModuleTitle = moduleAvgList.length > 1
              ? moduleMap[moduleAvgList.last.key]!.first.moduleTitle
              : "-";

          // Prepare data for chart
          final List<ChartData> chartData = [];
          for (int i = 0; i < moduleAvgList.length; i++) {
            chartData.add(ChartData(i + 1, moduleAvgList[i].value));
          }

          final preTest =
              userXpList.firstWhereOrNull((e) => e.testType == 'pre-test');
          final postTest =
              userXpList.firstWhereOrNull((e) => e.testType == 'post-test');

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
            child: ListView(
              children: [
                SizedBox(height: screenHeight * 0.02),
                Text(
                  "Reports",
                  style: appTheme.titleMedium?.copyWith(
                      color: ColorSys.primary, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Let's review your progress",
                  style: appTheme.bodySmall?.copyWith(color: ColorSys.primary),
                ),
                SizedBox(height: screenHeight * 0.04),
                SizedBox(
                  height: screenHeight * 0.25,
                  child: SfCartesianChart(
                    margin: EdgeInsets.only(right: screenWidth * 0.1),
                    primaryXAxis: CategoryAxis(
                      title: AxisTitle(
                        text: 'Modules',
                        textStyle: appTheme.bodySmall?.copyWith(
                            fontSize: screenWidth * 0.035,
                            fontWeight: FontWeight.bold,
                            color: ColorSys.primary),
                      ),
                      axisLine: AxisLine(width: 3, color: ColorSys.primary),
                      majorGridLines: MajorGridLines(
                          width: 1, dashArray: [5, 0], color: Colors.red),
                      majorTickLines: MajorTickLines(width: 0),
                      placeLabelsNearAxisLine: true,
                      labelAlignment: LabelAlignment.start,
                    ),
                    primaryYAxis: NumericAxis(
                      title: AxisTitle(
                        text: 'Performance (%)',
                        textStyle: appTheme.bodySmall?.copyWith(
                            fontSize: screenWidth * 0.035,
                            fontWeight: FontWeight.bold,
                            color: ColorSys.primary),
                      ),
                      axisLine: AxisLine(width: 3, color: ColorSys.primary),
                      majorGridLines: MajorGridLines(
                          width: 0.5,
                          dashArray: [1, 1],
                          color: Color(0xffD9D9D9)),
                      majorTickLines: MajorTickLines(width: 0),
                      minimum: 0,
                      maximum: 100,
                      isInversed: false,
                    ),
                    plotAreaBorderWidth: 0,
                    series: <CartesianSeries<ChartData, int>>[
                      ColumnSeries<ChartData, int>(
                        dataSource: chartData,
                        xValueMapper: (ChartData data, _) => data.module,
                        yValueMapper: (ChartData data, _) => data.performance,
                        color: ColorSys.primary,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(10),
                        ),
                        width: chartData.length == 1 ? 0.2 : 0.6,
                        spacing: chartData.length == 1 ? 0.0 : 0.3,
                        pointColorMapper: (ChartData data, _) =>
                            ColorSys.primary,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),
                _buildTestProgress(
                    screenWidth, screenHeight, preTest, postTest),
                SizedBox(height: screenHeight * 0.04),
                _buildFeedbackSection(screenWidth, screenHeight, context,
                    goodScoredModuleTitle, badScoredModuleTitle),
                SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTestProgress(double screenWidth, double screenHeight,
      UserXP? preTest, UserXP? postTest) {
    // Fixed percentage calculations for pre/post tests
    String pre = preTest != null && preTest.totalQuestions > 0
        ? "${((preTest.correctQuestions / preTest.totalQuestions) * 100).round()}%"
        : "-";
    String post = postTest != null && postTest.totalQuestions > 0
        ? "${((postTest.correctQuestions / postTest.totalQuestions) * 100).round()}%"
        : "-";
    
    return Container(
      padding: EdgeInsets.symmetric(
          vertical: screenHeight * 0.015, horizontal: screenWidth * 0.04),
      decoration: BoxDecoration(
        color: ColorSys.secondaryLight,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
      ),
      child: Column(
        children: [
          _buildTestRow(screenWidth, "Pre test", pre),
          Divider(color: ColorSys.gray, thickness: screenHeight * 0.001),
          _buildTestRow(screenWidth, "Post test", post),
        ],
      ),
    );
  }

  Widget _buildTestRow(double screenWidth, String title, String percentage) {
    return ListTile(
      leading: SvgPicture.asset(
        'assets/images/reports.svg',
        width: screenWidth * 0.06,
      ),
      title: Text(
        title,
        style: Theme.of(Get.context!).textTheme.bodyMedium?.copyWith(
              color: ColorSys.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
      trailing: Text(
        percentage,
        style: Theme.of(Get.context!).textTheme.bodyMedium?.copyWith(
              color: ColorSys.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
    );
  }

  Widget _buildFeedbackSection(
      double screenWidth,
      double screenHeight,
      BuildContext context,
      String goodScoredModuleTitle,
      String badScoredModuleTitle) {
    final appTheme = Theme.of(context).textTheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.05, vertical: screenHeight * 0.02),
          decoration: BoxDecoration(
            color: ColorSys.primaryLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Feedback",
                        style: appTheme.titleMedium?.copyWith(
                            color: ColorSys.primary,
                            fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    RichText(
                      text: TextSpan(
                        style: appTheme.bodySmall
                            ?.copyWith(color: ColorSys.primary),
                        children: [
                          TextSpan(
                              text:
                                  "You're a vaccine detective! You've cracked the code on every disease and its vaccine—nothing escapes your expertise in "),
                          TextSpan(
                            text: goodScoredModuleTitle,
                            style: appTheme.bodySmall?.copyWith(
                                color: ColorSys.primary,
                                fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                              text:
                                  ".\n\nSometimes, you might second-guess the needle size or depth in "),
                          TextSpan(
                            text: badScoredModuleTitle,
                            style: appTheme.bodySmall?.copyWith(
                                color: ColorSys.primary,
                                fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                              text:
                                  " Review those steps, and you'll nail it next time!"),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: -screenHeight * 0.06,
          right: screenWidth * 0.02,
          child: Image.asset(
            "assets/images/feedback_image.png",
            width: screenWidth * 0.22,
          ),
        ),
      ],
    );
  }
}

class ChartData {
  final int module;
  final double performance;
  ChartData(this.module, this.performance);
}