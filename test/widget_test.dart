import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:social_media_pablo/calculator_screen.dart';
import 'package:social_media_pablo/dashboard_page.dart';
import 'package:social_media_pablo/image_upload_page.dart';
import 'package:social_media_pablo/login_screen.dart';
import 'package:social_media_pablo/register_screen.dart';
import 'package:social_media_pablo/social_media/post_card.dart';
import 'package:social_media_pablo/social_media/social_media.dart';

class TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (cert, host, port) => true;
  }
}

void main() {
  setUp(() {
    HttpOverrides.global = TestHttpOverrides();
  });

  testWidgets('LoginScreen validates email and password and opens Register',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'invalid-email',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();
    expect(find.text('Enter your email address.'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Create an account'));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Register'), findsOneWidget);
  });

  testWidgets('RegisterScreen validates email, password length, and match',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'student@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      '123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      '456',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
    await tester.pump();

    expect(find.text('Use at least 6 characters.'), findsOneWidget);
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('Dashboard displays account email and module buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardPage(username: 'student@example.com'),
      ),
    );

    expect(find.text('Welcome, student@example.com!'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Manage Student Records'),
      200,
    );
    expect(find.text('Manage Student Records'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Upload Image'),
      200,
    );
    expect(find.text('Upload Image'), findsOneWidget);
  });

  testWidgets('Calculator performs arithmetic operations',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: CalculatorScreen()));

    await tester.enterText(
      find.widgetWithText(TextField, 'First Number'),
      '20',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Second Number'),
      '5',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, '+'));
    await tester.pump();
    expect(find.text('25.0'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, '÷'));
    await tester.pump();
    expect(find.text('4.0'), findsOneWidget);
  });

  testWidgets('SocialMediaPage creates post under account email with likes/comments',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: SocialMediaPage(username: 'student@example.com'),
      ),
    );

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Caption'),
      'Uploaded from Cloudinary',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Image URL'),
      'https://res.cloudinary.com/demo/image/upload/sample.jpg',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Submit Post'));
    await tester.pumpAndSettle();

    expect(find.text('Uploaded from Cloudinary'), findsOneWidget);
    final postCard = find.ancestor(
      of: find.text('Uploaded from Cloudinary'),
      matching: find.byType(PostCard),
    );
    expect(
      find.descendant(
        of: postCard,
        matching: find.text('student@example.com'),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(of: postCard, matching: find.text('Like')),
    );
    await tester.pump();
    expect(
      find.descendant(of: postCard, matching: find.text('Liked')),
      findsOneWidget,
    );
  });

  testWidgets('ImageUploadPage disables Upload button before image selection',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImageUploadPage()));

    expect(find.text('No image selected'), findsOneWidget);
    final uploadButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Upload Image'),
    );
    expect(uploadButton.onPressed, isNull);
  });
}
