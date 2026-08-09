import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../widgets/wh_design.dart';
import 'main_shell.dart';
import 'onboarding/onboarding_screen.dart';

class SplashScreen extends StatelessWidget {
  final bool onboardingComplete;

  const SplashScreen({super.key, required this.onboardingComplete});

  @override
  Widget build(BuildContext context) {
    return WhScaffold(
      extendBody: false,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Image.asset('assets/logo.png', width: 120, height: 120),
              const SizedBox(height: 24),
              Text(
                AppStrings.t(context, 'appName'),
                style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.w300, letterSpacing: 2),
              ),
              const SizedBox(height: 8),
              Text(AppStrings.t(context, 'appTagline'), style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
              const Spacer(flex: 3),
              WhGoldButton(
                label: AppStrings.t(context, 'enterApp'),
                onPressed: () {
                  final dest = onboardingComplete ? const MainShell() : const OnboardingScreen();
                  Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => dest));
                },
              ),
              const SizedBox(height: 12),
              Text(AppStrings.t(context, 'appMotto'), style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
