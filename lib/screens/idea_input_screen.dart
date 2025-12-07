import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/idea.dart';
import '../services/idea_api_service.dart';
import '../state/app_state.dart';
import 'result_screen.dart';

class IdeaInputScreen extends StatefulWidget {
  static const routeName = '/idea-input';

  const IdeaInputScreen({
    super.key,
    this.isEmbedded = false,
  });

  final bool isEmbedded;

  @override
  State<IdeaInputScreen> createState() => _IdeaInputScreenState();
}

class _IdeaInputScreenState extends State<IdeaInputScreen> {
  final _controller = TextEditingController();
  final _service = IdeaApiService();

  IdeaCategory _selectedCategory = IdeaCategory.mobile;
  bool _loading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _analyze(BuildContext context) async {
    final text = _controller.text.trim();
    if (text.length < 30) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أكتب وصفًا أعمق لا يقل عن 30 حرفًا')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final result = await _service.analyzeIdea(
        ideaBody: text,
        category: _selectedCategory,
      );
      if (!mounted) return;
      Navigator.of(context).pushNamed(
        ResultScreen.routeName,
        arguments: ResultScreenArgs(
          ideaText: text,
          category: _selectedCategory,
          result: result,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = _IdeaInputBody(
      controller: _controller,
      selectedCategory: _selectedCategory,
      onCategoryChanged: (category) {
        setState(() => _selectedCategory = category);
      },
      loading: _loading,
      onAnalyze: () => _analyze(context),
    );

    if (widget.isEmbedded) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: body,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('اكتب فكرتك'),
        actions: [
          IconButton(
            tooltip: 'حفظ مسودة',
            onPressed: () {
              final text = _controller.text.trim();
              if (text.isEmpty) return;
              context
                  .read<AppState>()
                  .addIdea(text, _selectedCategory, result: null);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم حفظ المسودة')),
              );
            },
            icon: const Icon(Icons.bookmark_add_outlined),
          )
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: body,
        ),
      ),
    );
  }
}

class _IdeaInputBody extends StatelessWidget {
  const _IdeaInputBody({
    required this.controller,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.loading,
    required this.onAnalyze,
  });

  final TextEditingController controller;
  final IdeaCategory selectedCategory;
  final ValueChanged<IdeaCategory> onCategoryChanged;
  final bool loading;
  final VoidCallback onAnalyze;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chips = IdeaCategory.values;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الوصف التفصيلي للفكرة',
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          minLines: 6,
          maxLines: 10,
          decoration: const InputDecoration(
            hintText: 'صف الفكرة، جمهورك، القيمة المقترحة، الميزات الأساسية...',
          ),
        ),
        const SizedBox(height: 20),
        Text('نوع الفكرة', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: chips
              .map(
                (chip) => ChoiceChip(
                  label: Text(chip.label),
                  selected: chip == selectedCategory,
                  onSelected: (_) => onCategoryChanged(chip),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: theme.cardTheme.color ?? theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.blueGrey.withOpacity(0.1)),
          ),
          child: Row(
            children: [
              const Icon(Icons.attach_file, color: Colors.blueGrey),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'أرفق مراجع أو روابط (اختياري)',
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.cloud_upload_outlined),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: loading ? null : onAnalyze,
            icon: loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.auto_graph_rounded),
            label: Text(loading ? 'جارٍ التحليل...' : 'حلل الفكرة'),
          ),
        ),
      ],
    );
  }
}

