import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

import '../../utils/ColorsSys.dart';

class AcknowledgmentScreen extends StatelessWidget {
  final bool? showAppBar;
  final bool? addPadding;
  AcknowledgmentScreen({super.key, this.showAppBar = true, this.addPadding = true});

  // Map storing HTML content for the acknowledgment
  final Map<String, String> acknowledgmentContent = {
    'Acknowledgments': '''
     <p>
       This application was developed in support of the Expanded Programme on Immunization (EPI) in Pakistan. We acknowledge the invaluable contributions of immunization staff, health workers, and program managers at all levels who continue to play a critical role in safeguarding public health across the country.
     </p>
     
     <p>
       We also recognize the broader public health and digital health communities whose efforts and innovations continue to shape effective, technology-enabled approaches to immunization service delivery.
     </p>
     
     <p>
       Their ongoing commitment to improving immunization outcomes has been central to the development of this tool.
     </p>
    '''
  };

  @override
  Widget build(BuildContext context) {
    final String htmlData = acknowledgmentContent['Acknowledgments'] ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: showAppBar!
          ? CustomAppBar(
        title: "Acknowledgments",
        showBackButton: true,
      )
          : null,
      body: SingleChildScrollView(
        padding: addPadding! ? EdgeInsets.all(16.0) : EdgeInsets.only(top: 0, left: 10, right: 10, bottom: 10),
        child: Html(
          data: htmlData,
          style: {
            "h1": Style(
              textAlign: TextAlign.center,
              fontSize: FontSize.xxLarge,
              fontWeight: FontWeight.bold,
              fontFamily: "noto",
              margin: Margins(),
            ),
            "h2": Style(
              fontSize: FontSize.medium,
              color: ColorSys.primary,
              fontWeight: FontWeight.bold,
              fontFamily: "noto",
              margin: Margins(bottom: Margin(0)),
            ),
            "p": Style(
              fontSize: FontSize.small,
              color: ColorSys.primary,
              fontFamily: "noto",
              margin: Margins(top: Margin(0), bottom: Margin(20)),
            ),
          },
        ),
      ),
    );
  }
}
