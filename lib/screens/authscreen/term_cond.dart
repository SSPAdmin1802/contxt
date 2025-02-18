import 'package:flutter/material.dart';

class TermsAndConditionsScreen extends StatefulWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  State<TermsAndConditionsScreen> createState() =>
      _TermsAndConditionsScreenState();
}

class _TermsAndConditionsScreenState extends State<TermsAndConditionsScreen> {
  // bool _isChecked = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms and Conditions'),
      ),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome to Contxt App!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Contxt is a social media platform designed to connect people and share content. Please read these terms and conditions carefully before using our app. By accessing or using the app, you agree to be bound by these terms and conditions.',
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 16),
                    Text(
                      '1. Acceptance of Terms',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'By using our app, you agree to comply with and be bound by these terms and conditions. If you do not agree to these terms, please do not use the app.',
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 16),
                    Text(
                      '2. Use of the App',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'You may use the app for lawful purposes only. You agree not to use the app in any way that violates any applicable laws or regulations. You must be at least 13 years old to create an account. You are responsible for maintaining the confidentiality of your account credentials.',
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 16),
                    Text(
                      '3. Intellectual Property',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'You retain ownership of the content you post on the app. By posting content, you grant us a non-exclusive, worldwide, royalty-free license to use, reproduce, and distribute your content.',
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 16),
                    Text(
                      '4. Disclaimer',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'We make no warranties, expressed or implied, regarding the app\'s functionality or availability.',
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 16),
                    Text(
                      '5. Limitation of Liability',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'We shall not be liable for any direct, indirect, incidental, or consequential damages arising from your use of the app. We do not guarantee the accuracy, completeness, or reliability of any content on the app. We are not liable for any misuse of app features by users, including but not limited to unauthorized access, data breaches, or any other form of misuse.',
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 16),
                    Text(
                      '6. User Responsibilities',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'You agree to use the app in compliance with all applicable laws and regulations. You are responsible for all content you post and the consequences of sharing it and you must respect the rights and privacy of other users.',
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 16),
                    Text(
                      '7. Prohibited Activities',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'You are prohibited from Harassing, bullying, or threatening other users, posting illegal, harmful, or offensive content. Spamming or engaging in unauthorized advertising..',
                      style: TextStyle(fontSize: 16),
                    ),
                    Text(
                      'Impersonating others or creating fake accounts, or any other any kind of activities that causes social, mental damages that cause disrespect to the other users of the app',
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 16),
                    Text(
                      '8. Changes to Terms',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'We reserve the right to modify these terms and conditions at any time. Your continued use of the app after any changes indicates your acceptance of the new terms.',
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 16),
                    Text(
                      '9. Contact Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'For questions or concerns about these terms, please contact us at support@contxt.com.',
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            // Row(
            //   children: [
            //     Checkbox(
            //       value: _isChecked,
            //       onChanged: (bool? value) {
            //         setState(() {
            //           _isChecked = value!;
            //         });
            //       },
            //     ),
            //     const Text('I agree to the Terms and Conditions'),
            //   ],
            // ),
            // ElevatedButton(
            //   onPressed: _isChecked
            //       ? () {
            //           // Navigate to the next screen or perform an action
            //           Navigator.pop(context, _isChecked);
            //         }
            //       : null,
            //   child: const Text('Continue'),
            // ),
          ],
        ),
      ),
    );
  }
}
