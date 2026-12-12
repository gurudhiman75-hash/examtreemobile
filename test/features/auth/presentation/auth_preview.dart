import 'dart:io';

import 'package:examtree/core/theme/app_theme.dart';
import 'package:examtree/features/auth/presentation/widgets/auth_entry_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  var fontsLoaded = false;
  const phoneSize = Size(390, 844);

  Future<void> loadFont(String family, String path) async {
    final bytes = await File(path).readAsBytes();
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }

  Future<void> loadFonts() async {
    if (fontsLoaded) return;
    await loadFont(
      'Roboto',
      'test/features/auth/presentation/previews/Roboto-Regular.ttf',
    );
    await loadFont(
      'MaterialIcons',
      'test/features/auth/presentation/previews/MaterialIcons-Regular.otf',
    );
    fontsLoaded = true;
  }

  ThemeData previewTheme() {
    final base = AppTheme.lightTheme;
    final text = base.textTheme.apply(fontFamily: 'Roboto');
    return base.copyWith(
      textTheme: text,
      appBarTheme: base.appBarTheme.copyWith(
        titleTextStyle: base.appBarTheme.titleTextStyle?.copyWith(
          fontFamily: 'Roboto',
        ),
      ),
    );
  }

  Future<void> configurePhone(WidgetTester tester) async {
    await tester.runAsync(loadFonts);
    tester.view
      ..physicalSize = phoneSize
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget preview({required bool registering}) {
    final phone = TextEditingController();
    final otp = TextEditingController();
    final name = TextEditingController();
    final email = TextEditingController();
    final password = TextEditingController();
    final confirmation = TextEditingController();
    addTearDown(phone.dispose);
    addTearDown(otp.dispose);
    addTearDown(name.dispose);
    addTearDown(email.dispose);
    addTearDown(password.dispose);
    addTearDown(confirmation.dispose);

    return ProviderScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: previewTheme(),
        home: MediaQuery(
          data: const MediaQueryData(
            size: phoneSize,
            devicePixelRatio: 1,
            disableAnimations: true,
          ),
          child: AuthEntryView(
            registering: registering,
            isLoading: false,
            obscurePassword: true,
            loadingMessage: null,
            phoneController: phone,
            otpController: otp,
            phoneCodeSent: false,
            phoneNumber: null,
            nameController: name,
            emailController: email,
            passwordController: password,
            confirmPasswordController: confirmation,
            showApple: false,
            onPhoneContinue: () {},
            onVerifyPhoneCode: () {},
            onResendPhoneCode: () {},
            onChangePhone: () {},
            onApple: () {},
            onGoogle: () {},
            onSubmit: () {},
            onTogglePassword: () {},
            onForgotPassword: () {},
            onToggleMode: () {},
            autoAdvanceCarousel: false,
          ),
        ),
      ),
    );
  }

  testWidgets('render modern Login phone preview', (tester) async {
    await configurePhone(tester);
    await tester.pumpWidget(preview(registering: false));
    await tester.pump(const Duration(milliseconds: 250));

    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('previews/login_modern_390x844.png'),
    );
  });

  testWidgets('render modern registration phone preview', (tester) async {
    await configurePhone(tester);
    await tester.pumpWidget(preview(registering: true));
    await tester.pump(const Duration(milliseconds: 250));

    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('previews/register_modern_390x844.png'),
    );
  });
}
