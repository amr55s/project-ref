import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/idea.dart';
import '../state/app_state.dart';
import 'idea_input_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  static const routeName = '/home';

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  void _onNavTap(int index) {
    setState(() => _currentIndex = index);
  }

  void _logout(BuildContext context) {
    context.read<AppState>().logout();
    Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shadowColor = theme.brightness == Brightness.light
        ? Colors.blueGrey.withOpacity(0.12)
        : Colors.black.withOpacity(0.4);
    final pages = [
      _DashboardView(onTapCompose: () => _onNavTap(1)),
      const IdeaInputScreen(isEmbedded: true),
      ProfileScreen(isEmbedded: true, onLogout: () => _logout(context)),
    ];

    return Scaffold(
      extendBody: true,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: IndexedStack(
            key: ValueKey(_currentIndex),
            index: _currentIndex,
            children: pages,
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Container(
          decoration: BoxDecoration(
            color: theme.cardTheme.color ?? theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                blurRadius: 22,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: 'الرئيسية',
                isSelected: _currentIndex == 0,
                onTap: () => _onNavTap(0),
              ),
              _NavItem(
                icon: Icons.edit_note_rounded,
                label: 'أفكاري',
                isSelected: _currentIndex == 1,
                onTap: () => _onNavTap(1),
              ),
              _NavItem(
                icon: Icons.person_rounded,
                label: 'ملفي',
                isSelected: _currentIndex == 2,
                onTap: () => _onNavTap(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView({required this.onTapCompose});

  final VoidCallback onTapCompose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = context.watch<AppState>();
    final ideas = appState.ideas;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'أهلاً ${appState.displayName} ',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'دوّن خواطرك السريعة واطلب تحليلاً فورياً لمسار التنفيذ.',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 20),
                _HeroCard(onTapCompose: onTapCompose),
                const SizedBox(height: 24),
                Text('روابط سريعة', style: theme.textTheme.titleLarge),
                const SizedBox(height: 14),
                const _QuickLinksRow(),
                const SizedBox(height: 32),
                Text('مذكراتك الأخيرة', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
        if (ideas.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyState(onTapCompose: onTapCompose),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverList.separated(
              itemCount: ideas.length,
              itemBuilder: (context, index) => _IdeaCard(
                idea: ideas[index],
                onDelete: () {
                  context.read<AppState>().deleteIdea(ideas[index].id);
                },
              ),
              separatorBuilder: (_, __) => const SizedBox(height: 14),
            ),
          ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.onTapCompose});

  final VoidCallback onTapCompose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'فرّغ دماغك الآن',
            style: theme.textTheme.displayLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'كتبي اللي في بالك…',
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onTapCompose,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: theme.colorScheme.primary,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            ),
            icon: const Icon(Icons.bolt_rounded),
            label: const Text('ابدأ الفكرة الآن'),
          ),
        ],
      ),
    );
  }
}

class _QuickLinksRow extends StatelessWidget {
  const _QuickLinksRow();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.cardTheme.color ?? theme.colorScheme.surface;
    final shadowColor = theme.brightness == Brightness.light
        ? Colors.blueGrey.withOpacity(0.08)
        : Colors.black.withOpacity(0.3);
    final List<(IconData, String)> items = [
      (Icons.auto_awesome, 'نماذج أفكار'),
      (Icons.stacked_line_chart, 'مشاريع ناجحة'),
      (Icons.chat_bubble_rounded, 'مجتمع صناع'),
    ];
    return Row(
      children: items
          .map(
            (item) => Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: shadowColor,
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(item.$1, color: Colors.blueAccent),
                    const SizedBox(height: 8),
                    Text(
                      item.$2,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _IdeaCard extends StatelessWidget {
  const _IdeaCard({required this.idea, required this.onDelete});

  final Idea idea;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(idea.category.label, style: theme.textTheme.titleLarge),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(idea.body, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 12),
            Text(
              'حُفظت في ${idea.createdAt.day}/${idea.createdAt.month}/${idea.createdAt.year}',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onTapCompose});

  final VoidCallback onTapCompose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.draw_rounded,
          size: 84,
          color: theme.colorScheme.primary.withOpacity(0.4),
        ),
        const SizedBox(height: 16),
        Text('لا توجد أفكار بعد', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(
          'ابدأ بكتابة وصف سريع للفكرة لنعرض عليك تحليل جاهز.',
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 18),
        FilledButton(onPressed: onTapCompose, child: const Text('أكتب الآن')),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withOpacity(0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? theme.colorScheme.primary
                  : Colors.blueGrey.shade300,
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
