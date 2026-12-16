// GEÇİCİ İSKELET: özellik uygulaması bu dosyayı değiştirecek.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) context.go('/home');
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});
  @override
  Widget build(BuildContext context) => const Placeholder();
}

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});
  @override
  Widget build(BuildContext context) => const Placeholder();
}

class AuthChoiceScreen extends StatelessWidget {
  const AuthChoiceScreen({super.key});
  @override
  Widget build(BuildContext context) => const Placeholder();
}

class StylePrefsScreen extends StatelessWidget {
  const StylePrefsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Placeholder();
}
