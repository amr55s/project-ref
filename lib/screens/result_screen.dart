import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/analysis_result.dart';
import '../models/idea.dart';
import '../state/app_state.dart';

class ResultScreenArgs {
  const ResultScreenArgs({
    required this.ideaText,
    required this.category,
    required this.result,
  });

  final String ideaText;
  final IdeaCategory category;
  final IdeaAnalysisResult result;
}

class ResultScreen extends StatelessWidget {
  static const routeName = '/result';

  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as ResultScreenArgs?;

    if (args == null) {
      return const _ResultFallback();
    }

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('نتيجة التحليل'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummaryCard(args: args),
              const SizedBox(height: 18),
              _StackSection(
                label: 'الواجهة الأمامية',
                items: args.result.frontendStack,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              _StackSection(
                label: 'الواجهة الخلفية',
                items: args.result.backendStack,
                color: Colors.orange,
              ),
              const SizedBox(height: 12),
              _StackSection(
                label: 'قواعد البيانات',
                items: args.result.databaseOptions,
                color: Colors.teal,
              ),
              const SizedBox(height: 18),
              _MetricsRow(result: args.result),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.read<AppState>().saveAnalysis(
                              args.ideaText,
                              args.category,
                              args.result,
                            );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم حفظ التقرير بنجاح')),
                        );
                      },
                      icon: const Icon(Icons.bookmark_added_outlined),
                      label: const Text('احفظ النتيجة'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('قريباً: مشاركة ملف PDF 🔜'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: const Text('شارك التقرير'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.args});

  final ResultScreenArgs args;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              args.category.label,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text(
              args.result.summary,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _StackSection extends StatelessWidget {
  const _StackSection({
    required this.label,
    required this.items,
    required this.color,
  });

  final String label;
  final List<String> items;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                Text(label, style: theme.textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: items
                  .map(
                    (item) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        item,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricsRow extends StatelessWidget {
  const _MetricsRow({required this.result});

  final IdeaAnalysisResult result;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _MetricTile(
        icon: Icons.monetization_on_outlined,
        color: Colors.green,
        title: 'التكلفة',
        value: result.estimatedCost,
      ),
      _MetricTile(
        icon: Icons.schedule_rounded,
        color: Colors.deepPurple,
        title: 'المدة',
        value: '${result.timelineWeeks} أسابيع',
      ),
      _MetricTile(
        icon: Icons.bar_chart_rounded,
        color: result.difficulty.color,
        title: 'الصعوبة',
        value: result.difficulty.arabicLabel,
      ),
    ];

    return Row(
      children: tiles
          .map(
            (tile) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: tile,
              ),
            ),
          )
          .toList(),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(title, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _ResultFallback extends StatelessWidget {
  const _ResultFallback();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(
              'لا توجد بيانات لعرضها',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('الرجوع'),
            ),
          ],
        ),
      ),
    );
  }
}

