import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  static const routeName = '/profile';

  const ProfileScreen({
    super.key,
    this.isEmbedded = false,
    this.onLogout,
  });

  final bool isEmbedded;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final body = _ProfileBody(onLogout: onLogout);
    if (isEmbedded) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: body,
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('الملف الشخصي')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: body,
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({this.onLogout});

  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: theme.colorScheme.primary.withOpacity(0.15),
                  child: Text(
                    appState.displayName.characters.first,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(color: theme.colorScheme.primary),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(appState.displayName,
                          style: theme.textTheme.titleLarge),
                      Text(appState.email, style: theme.textTheme.bodyLarge),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                label: 'أفكار محفوظة',
                valueSelector: (state) => state.ideasCount,
                icon: Icons.lightbulb_outline,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _StatTile(
                label: 'تقارير منجزة',
                valueSelector: (state) => state.reportsCount,
                icon: Icons.file_present_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text('التفضيلات', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        _SettingsTile(
          title: 'الوضع الليلي',
          subtitle: 'اختر المظهر الذي يريحك أثناء الكتابة',
          trailing: Switch(
            value: appState.isDarkMode,
            onChanged: (_) => context.read<AppState>().toggleTheme(),
          ),
        ),
        _SettingsTile(
          title: 'اللغة',
          subtitle: 'العربية (قريباً دعم الإنجليزية)',
          trailing: const Icon(Icons.translate),
        ),
        _SettingsTile(
          title: 'تسجيل الخروج',
          subtitle: 'أعد تسجيل الدخول بحساب آخر',
          trailing: IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AppState>().logout();
              if (onLogout != null) {
                onLogout!();
              } else {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  LoginScreen.routeName,
                  (route) => false,
                );
              }
            },
          ),
        ),
        const SizedBox(height: 28),
        Text('التقارير السابقة', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        if (appState.analysisHistory.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: theme.cardTheme.color ?? theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              'لا توجد تقارير محفوظة بعد.',
              style: theme.textTheme.bodyLarge,
            ),
          )
        else
          Column(
            children: appState.analysisHistory
                .map(
                  (report) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('وصف مختصر',
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(report.summary,
                              style: theme.textTheme.bodyLarge),
                          const SizedBox(height: 8),
                          Text(
                            'المكدس الأمامي: ${report.frontendStack.join(', ')}',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.valueSelector,
    required this.icon,
  });

  final String label;
  final int Function(AppState) valueSelector;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = valueSelector(context.watch<AppState>());
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(height: 8),
          Text(
            '$value',
            style: theme.textTheme.displaySmall ??
                theme.textTheme.titleLarge?.copyWith(fontSize: 32),
          ),
          Text(label, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                Text(subtitle, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

