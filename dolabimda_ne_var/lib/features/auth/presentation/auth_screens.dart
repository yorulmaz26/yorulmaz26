// GEÇİCİ İSKELET: özellik uygulaması bu dosyayı değiştirecek.
import 'package:material_ui/material_ui.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});
  
  @override
  Widget build(BuildContext context) => const Placeholder();
}

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});
  
  @override
  Widget build(BuildContext context) => const Placeholder();
}

class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key});
  
  @override
  Widget build(BuildContext context) => const Placeholder();
}

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key, this.email});
  final String? email;
  @override
  Widget build(BuildContext context) => const Placeholder();
}
