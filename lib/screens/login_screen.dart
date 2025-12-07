import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = '/login';

  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isRegister = false;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _authenticate(BuildContext context) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل البريد وكلمة المرور لإكمال العملية')),
      );
      return;
    }
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 600));
    context.read<AppState>().signIn(name: 'مستخدم Idea2App', email: email);
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
  }

  void _signInGuest(BuildContext context) {
    context.read<AppState>().signInGuest();
    Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'مرحبًا بك في',
                style: theme.textTheme.bodyLarge,
              ),
              Text(
                'Idea2App',
                style: theme.textTheme.displayLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontSize: 48,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'حوّل كل خاطر إلى مشروع واضح المعالم وشارك تقريرك مع فريقك.',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 32),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _AuthCard(
                        title: 'سجّل بسرعة',
                        subtitle:
                            'استخدم حساب Google لتتزامن أفكارك بين الأجهزة.',
                        child: OutlinedButton.icon(
                          onPressed:
                              _loading ? null : () => _authenticate(context),
                          icon: Icon(
                            Icons.g_mobiledata_rounded,
                            size: 28,
                            color: theme.colorScheme.primary,
                          ),
                          label: Text(
                            'تابع بحساب Google',
                            style: theme.textTheme.titleMedium,
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _AuthCard(
                        title:
                            _isRegister ? 'إنشاء حساب جديد' : 'تسجيل الدخول',
                        subtitle: _isRegister
                            ? 'خزّن أفكارك السابقة وارجع لها لاحقًا.'
                            : 'أكمل بياناتك لتتابع أفكارك المحفوظة.',
                        child: Column(
                          children: [
                            TextField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration:
                                  const InputDecoration(hintText: 'بريدك الإلكتروني'),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _passwordController,
                              obscureText: true,
                              decoration:
                                  const InputDecoration(hintText: 'كلمة المرور'),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _loading
                                    ? null
                                    : () => _authenticate(context),
                                child: _loading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(_isRegister ? 'إنشاء حساب' : 'تسجيل'),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () => setState(() {
                                _isRegister = !_isRegister;
                              }),
                              child: Text(_isRegister
                                  ? 'لدي حساب مسبقاً'
                                  : 'ليس لديك حساب؟ سجّل الآن'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () => _signInGuest(context),
                        child: const Text('الدخول كضيف ملهم'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'بالدخول، أنت توافق على شروط الاستخدام وسياسة الخصوصية.',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthCard extends StatelessWidget {
  const _AuthCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(subtitle, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}
