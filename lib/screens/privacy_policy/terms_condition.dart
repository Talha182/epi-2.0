import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import '../../utils/ColorsSys.dart';

class TermsConditionScreen extends StatelessWidget {
  final bool? showAppBar;
  final bool? addPadding;
  TermsConditionScreen({super.key, this.showAppBar = true, this.addPadding = true});

  // Map storing HTML content for the terms and conditions
  final Map<String, String> termsContent = {
    'Terms and Conditions': '''
      <p>
        Please note these Terms and Conditions were last revisited on <strong>[Insert Date]</strong>
      </p>
      <p>
        These <strong>Terms and Conditions</strong> govern your use of the <strong>EPI App</strong> (“the App”), operated by <strong>PHC Global Ltd.</strong By accessing or using the App, you agree to these terms. Please read them carefully.
      </p>
      
          <h2>1. Eligibility</h2>
      <p>To use the <strong>EPI App</strong>, you must:</p>
      <ul style="padding-left: 20px;">
        <li>Be a <strong>field vaccinator</strong> responsible for administering vaccines.</li>
        <li>Have completed at least <strong>10 years of schooling</strong>.</li>
        <li>Be a <strong>resident of your assigned union council.</strong></li>
      </ul>
      <p>If you do not meet these requirements, you may not be able to access the App.</p>

      
      <h2>2. Account Registration</h2>
      <ul style="padding-left: 20px;">
        <li><strong>Personal Information:</strong> Name, gender, email, and password.</li>
        <li><strong>Demographic Information</strong> Province, district, tehsil, union council.</li>
        <li><strong>Professional Information </strong>Education, years of service.</li>
      </ul>
      <p>By registering, you agree to provide us with all the details stated above.</p>
      
      <h2>3. App Usage</h2>
      <p>
        The EPI App is available for free, with no subscription fees or in-app purchases. It is designed specifically for professional training purposes within Pakistan.
      </p>
      
      <h2>4. Intellectual Property</h2>
      <p>
        All content within the EPI App, including videos, documents, training materials, and any other intellectual property, is owned by PHC Global or its licensors. You are granted a non-transferable, non-commercial license to use the content for professional training purposes only.<br>
        You may not share, sell, or distribute the App's content outside of the platform.
      </p>
      
      <h2>5. Data Privacy</h2>
      <p>
        We take your privacy seriously. By using the App, you agree to the collection, use, and storage of your personal data in accordance with our Privacy Policy. We comply with data protection laws in Pakistan including PECA and PDP Bill.
      </p>
      
      <h2>6. Termination of Access</h2>
      <p>
        Your access to the App may be revoked if you engage in abusive behavior (e.g., offensive language in chats). You will be notified of any restrictions and have the opportunity to correct your behavior. Repeated violations may lead to permanent account termination.
      </p>
      
      <h2>7. Liability</h2>
      <p>
        The EPI App is provided "as-is," and we do not guarantee uninterrupted or error-free operation. We are not responsible for any data loss, service interruptions, or damages that may occur through the use of the App.
      </p>
      
      <h2>8. Updates and Changes</h2>
      <p>
        We may update these Terms and Conditions from time to time. If there are significant changes, we will notify you via email or in-app notifications. Continued use of the App after such changes constitutes acceptance of the updated terms.
      </p>
      
      <h2>9. Governing Law</h2>
      <p>
        These Terms and Conditions are governed by the laws of Pakistan. Any legal disputes will be subject to the exclusive jurisdiction of the courts in Pakistan.
      </p>
      
      <h2>10. Contact Us</h2>
      <p>
        For questions or support, you can contact us at:<br>
        <strong>Phone:</strong> 021-34122345<br>
        <strong>Email:</strong> [Insert Email Address]<br>
        <strong>Address:</strong> Office #241, 1st Floor, Bahadur Shah Zafar Road, Karachi, Sindh 74800, Pakistan
      </p>
    '''
  };

  @override
  Widget build(BuildContext context) {
    // Retrieve the HTML data from the map using the key 'Terms and Conditions'
    final String htmlData = termsContent['Terms and Conditions'] ?? '';

    return Scaffold(
      appBar: (showAppBar!)
          ? CustomAppBar(
        title: "Terms and Conditions",
        showBackButton: true,
            )
          : null,
    
      body: SingleChildScrollView(
        padding: addPadding! ? EdgeInsets.all(16.0): EdgeInsets.only(top: 0, left: 10,right: 10,bottom: 10),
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
                margin: Margins(bottom: Margin(0), top: Margin(20)),
                padding: HtmlPaddings(
                    left: HtmlPadding(10), right: HtmlPadding(10))),
            "p": Style(
              fontSize: FontSize.small,
              color: ColorSys.primary,
              fontFamily: "noto",
              margin: Margins(top: Margin(0), bottom: Margin(0)),
            ),
            "li": Style(
              fontSize: FontSize.small,
              color: ColorSys.primary,
              fontFamily: "noto",
              padding:
                  HtmlPaddings(left: HtmlPadding(10), right: HtmlPadding(10)),
              margin: Margins(bottom: Margin(0), top: Margin(0)),
            ),
            "ul": Style(
              fontSize: FontSize.small,
              color: ColorSys.primary,
              fontFamily: "noto",
              margin: Margins(bottom: Margin(0), top: Margin(0)),
            ),
          },
        ),
      ),
    );
  }
}
