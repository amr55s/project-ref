import 'analysis_result.dart';

class Idea {
  Idea({
    required this.id,
    required this.body,
    required this.category,
    required this.createdAt,
    this.result,
  });

  final String id;
  final String body;
  final IdeaCategory category;
  final DateTime createdAt;
  final IdeaAnalysisResult? result;

  Idea copyWith({
    String? id,
    String? body,
    IdeaCategory? category,
    DateTime? createdAt,
    IdeaAnalysisResult? result,
  }) {
    return Idea(
      id: id ?? this.id,
      body: body ?? this.body,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      result: result ?? this.result,
    );
  }
}

enum IdeaCategory { mobile, web, platform, store, other }

extension IdeaCategoryX on IdeaCategory {
  String get label {
    switch (this) {
      case IdeaCategory.mobile:
        return 'تطبيق موبايل';
      case IdeaCategory.web:
        return 'تطبيق ويب';
      case IdeaCategory.platform:
        return 'منصة';
      case IdeaCategory.store:
        return 'متجر';
      case IdeaCategory.other:
        return 'فكرة أخرى';
    }
  }

  String get emoji {
    switch (this) {
      case IdeaCategory.mobile:
        return '📱';
      case IdeaCategory.web:
        return '💻';
      case IdeaCategory.platform:
        return '🌐';
      case IdeaCategory.store:
        return '🛍️';
      case IdeaCategory.other:
        return '💡';
    }
  }
}
