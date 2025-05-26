import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

import '../../utils/ColorsSys.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  final bool? showAppBar;
  final bool? addPadding;
  PrivacyPolicyScreen({super.key, this.showAppBar = true, this.addPadding = true});

  // Map storing HTML content for the privacy policy
  final Map<String, String> privacyPolicyContent = {
    'Privacy Policy': '''
     <p>
       Please note the Privacy Policy was last revisited on
     </p>
     <h2>1. Information We Collect</h2>
     <p>
       We collect personal information you provide when registering for the EPI App, including your name, email, password, CNIC, province, district, union council, EPI center, years of school, and experience. This information helps us personalize your learning experience, verify your identity, and improve app functionality.
     </p>
     
     <h2>2. How We Use Your Information</h2>
     <p>
       Your data is used to create a personalized learning experience and to provide essential app features. It is securely stored and only retained as long as necessary for the app's operation.
     </p>
     
     <h2>3. Consent</h2>
     <p>
       By signing up for the EPI App, you consent to our Terms and Conditions and Privacy Policy. Once you’ve registered, there’s no option to withdraw your consent. We don’t require any permissions for location, contacts, or microphone access.
     </p>
     
     <h2>4. Tracking & Analytics</h2>
     <p>
       We do not use cookies, web beacons, or any third-party analytics tools. Your data is not tracked or shared for analytics purposes.
     </p>
     
     <h2>5. Sharing Your Information</h2>
     <p>
       We do not share your data with third parties, affiliates, or advertisers. We ensure compliance with Pakistan's PECA law2 and data protection standards.
     </p>
     
     <h2>6. Your Data Rights</h2>
     <p>
       At this time, users can access their personal data but cannot make changes except for updating their avatar. For security data, users can change their password only but cannot access, update, or transfer other security-related data. Additionally, users cannot access or transfer demographic data.
     </p>
     
     <h2>7. Security</h2>
     <p>
       We take steps to protect your data in line with Pakistan’s data protection guidelines. While we adhere to the PDP Bill3, we do not have specific breach protocols or access controls in place.
     </p>
     
     <h2>8. Children’s Privacy</h2>
     <p>
       The EPI App is not intended for users under 18. We do not knowingly collect data from minors. If we discover such data, it will be deleted.
     </p>
     
     <h2>9. Policy Updates</h2>
     <p>
       We may update this Privacy Policy from time to time. When we do, we’ll notify you via in-app notifications. Each update will include a version history and an effective date.
     </p>
     
     <h2>10. Contact Us</h2>
     <p>
       If you have questions or concerns about our privacy practices, please reach out to us at:
     </p>
     <p>
       <strong>Phone:</strong> 021-34122345<br>
       <strong>Email:</strong> [Insert Email Address]<br>
       <strong>Address:</strong> Office #241, 1st Floor, Bahadur Shah Zafar Road, Karachi, Sindh 74800, Pakistan
     </p>
     
     <p>
       By using the EPI App, you agree to this Privacy Policy.
     </p>
    '''
  };

  @override
  Widget build(BuildContext context) {
    final String htmlData = privacyPolicyContent['Privacy Policy'] ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: showAppBar!
          ? CustomAppBar(
              title: "Privacy Policy",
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
              // Reduce spacing before and after the h2 tag
              margin: Margins(bottom: Margin(0)),
            ),
            "p": Style(
              fontSize: FontSize.small,
              color: ColorSys.primary,
              fontFamily: "noto",
              // Adjust paragraph spacing as needed
              margin: Margins(top: Margin(0),bottom: Margin(20)),
            ),
          },
        ),
      ),
    );
  }
}
