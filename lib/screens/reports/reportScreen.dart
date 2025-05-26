// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
// import 'package:syncfusion_flutter_charts/charts.dart';

import '../../utils/ColorsSys.dart';
import '../../widgets/customAppBar.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    final appTheme = Theme.of(context).textTheme;

    // Sample Data for Chart
    final List<ChartData> chartData = [
      ChartData(1, 10),
      ChartData(2, 80),
      ChartData(3, 45),
      ChartData(4, 90),
      ChartData(5, 50),
    ];

    return Scaffold(
      appBar: CustomAppBar(
        showSearchIcon: true,
        showNotificationIcon: true,
        showProfileImage: true,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
        child: ListView(
          children: [
            SizedBox(height: screenHeight * 0.02),

            // Report Heading
            Text(
              "Reports",
              style: appTheme.bodyLarge?.copyWith(
                  color: ColorSys.primary, fontWeight: FontWeight.bold),
            ),
            Text(
              "Let’s review your progress",
              style: appTheme.bodySmall?.copyWith(color: ColorSys.primary),
            ),

            SizedBox(height: screenHeight * 0.04),

            // Syncfusion Bar Chart (Fixed alignment + Light X-axis grid lines)
            // SizedBox(
            //   height: screenHeight * 0.25,
            //   child: SfCartesianChart(
            //     margin: EdgeInsets.only(right: screenWidth * 0.1),
            //     primaryXAxis: CategoryAxis(
            //       title: AxisTitle(
            //         text: 'Modules',
            //         textStyle: appTheme.bodySmall?.copyWith(
            //             fontSize: screenWidth * 0.035,
            //             fontWeight: FontWeight.bold,
            //             color: ColorSys.primary),
            //       ),
            //       axisLine: AxisLine(
            //         width: 3, // Keep axis line subtle
            //         color: ColorSys.primary,
            //       ),
            //       majorGridLines: MajorGridLines(
            //         width: 1, // Add very light grid lines
            //         dashArray: [5, 0], // Dotted lines for subtle effect
            //         color: Colors.red,
            //       ),
            //       majorTickLines: MajorTickLines(width: 0),
            //     ),
            //     primaryYAxis: NumericAxis(
            //       title: AxisTitle(
            //         text: 'Performance',
            //         textStyle: appTheme.bodySmall?.copyWith(
            //             fontSize: screenWidth * 0.035,
            //             fontWeight: FontWeight.bold,
            //             color: ColorSys.primary),
            //       ),
            //       axisLine: AxisLine(
            //         width: 3,
            //         color: ColorSys.primary,
            //       ),
            //       majorGridLines: MajorGridLines(
            //         width: 0.5, // Add light grid lines
            //         dashArray: [1, 1], // Dotted style
            //         color: Color(0xffD9D9D9),
            //       ),
            //       majorTickLines: MajorTickLines(width: 0),
            //       minimum: 0,
            //       maximum: 100,
            //     ),
            //     plotAreaBorderWidth: 0,
            //     series: <CartesianSeries<ChartData, int>>[
            //       ColumnSeries<ChartData, int>(
            //         dataSource: chartData,
            //         xValueMapper: (ChartData data, _) => data.module,
            //         yValueMapper: (ChartData data, _) => data.performance,
            //         color: ColorSys.primary,
            //         borderRadius: BorderRadius.only(
            //             topLeft: Radius.circular(10),
            //             topRight: Radius.circular(10)),
            //       ),
            //     ],
            //   ),
            // ),

            SizedBox(height: screenHeight * 0.03),

            _buildTestProgress(screenWidth, screenHeight),

            SizedBox(height: screenHeight * 0.04),

            _buildFeedbackSection(screenWidth, screenHeight, context),
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Feedback Section Widget
  Widget _buildFeedbackSection(
      double screenWidth, double screenHeight, BuildContext context) {
    final appTheme = Theme.of(context).textTheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Main Container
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
                        style: appTheme.bodyLarge?.copyWith(
                            color: ColorSys.primary, fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    RichText(
                      text: TextSpan(
                        style:
                        appTheme.bodySmall?.copyWith(color: ColorSys.primary),
                        children: [
                          TextSpan(
                              text:
                              "You're a vaccine detective! You’ve cracked the code on every disease and its vaccine—nothing escapes your expertise in "),
                          TextSpan(
                            text: "Targeted Diseases",
                            style: appTheme.bodySmall?.copyWith(
                                color: ColorSys.primary,
                                fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                              text:
                              ".\n\nSometimes, you might second-guess the needle size or depth in "),
                          TextSpan(
                            text: "Safe Administration of Vaccines",
                            style: appTheme.bodySmall?.copyWith(
                                color: ColorSys.primary,
                                fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                              text:
                              " Review those steps, and you’ll nail it next time!"),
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

  // Widget for Pre-Test & Post-Test Section
  Widget _buildTestProgress(double screenWidth, double screenHeight) {
    return Container(
      padding: EdgeInsets.symmetric(
          vertical: screenHeight * 0.015, horizontal: screenWidth * 0.04),
      decoration: BoxDecoration(
        color: ColorSys.secondaryLight,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
      ),
      child: Column(
        children: [
          _buildTestRow(screenWidth, "Pre test", "23%"),
          Divider(color: ColorSys.gray, thickness: screenHeight * 0.001),
          _buildTestRow(screenWidth, "Post test", "63%"),
        ],
      ),
    );
  }

  // Widget for a single row (Pre-Test / Post-Test)
  Widget _buildTestRow(double screenWidth, String title, String percentage) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenWidth * 0.02),
      child: Row(
        children: [
          SvgPicture.asset('assets/images/reports.svg', width: screenWidth * 0.06),
          SizedBox(width: screenWidth * 0.03),
          Text(
            title,
            style: TextStyle(
                fontSize: screenWidth * 0.04,
                fontWeight: FontWeight.bold,
                color: ColorSys.primary),
          ),
          Spacer(),
          Text(
            percentage,
            style: TextStyle(
                fontSize: screenWidth * 0.045,
                fontWeight: FontWeight.bold,
                color: ColorSys.primary),
          ),
        ],
      ),
    );
  }
}

// Model for Chart Data
class ChartData {
  final int module;
  final double performance;
  ChartData(this.module, this.performance);
}