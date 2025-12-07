import 'package:flutter/material.dart';

class IdeaAnalysisResult {
  const IdeaAnalysisResult({
    required this.summary,
    required this.frontendStack,
    required this.backendStack,
    required this.databaseOptions,
    required this.estimatedCost,
    required this.timelineWeeks,
    required this.difficulty,
    required this.highlights,
  });

  final String summary;
  final List<String> frontendStack;
  final List<String> backendStack;
  final List<String> databaseOptions;
  final String estimatedCost;
  final int timelineWeeks;
  final DifficultyLevel difficulty;
  final List<String> highlights;

  factory IdeaAnalysisResult.fromJson(Map<String, dynamic> json) {
    return IdeaAnalysisResult(
      summary: json['summary']?.toString() ?? '',
      frontendStack: _stringList(json['frontend']),
      backendStack: _stringList(json['backend']),
      databaseOptions: _stringList(json['database']),
      estimatedCost: json['estimated_cost']?.toString() ?? '',
      timelineWeeks:
          int.tryParse(json['timeline_weeks']?.toString() ?? '') ?? 0,
      difficulty: DifficultyLevelX.fromString(json['difficulty']?.toString()),
      highlights: _stringList(json['highlights']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'summary': summary,
      'frontend': frontendStack,
      'backend': backendStack,
      'database': databaseOptions,
      'estimated_cost': estimatedCost,
      'timeline_weeks': timelineWeeks,
      'difficulty': difficulty.name,
      'highlights': highlights,
    };
  }
}

List<String> _stringList(dynamic value) {
  if (value == null) return const [];
  if (value is List) {
    return value.map((item) => item.toString()).toList();
  }
  return value.toString().split(',').map((e) => e.trim()).toList();
}

enum DifficultyLevel { low, medium, high }

extension DifficultyLevelX on DifficultyLevel {
  static DifficultyLevel fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'low':
        return DifficultyLevel.low;
      case 'high':
        return DifficultyLevel.high;
      default:
        return DifficultyLevel.medium;
    }
  }

  Color get color {
    switch (this) {
      case DifficultyLevel.low:
        return Colors.green;
      case DifficultyLevel.medium:
        return Colors.orange;
      case DifficultyLevel.high:
        return Colors.redAccent;
    }
  }

  String get arabicLabel {
    switch (this) {
      case DifficultyLevel.low:
        return 'منخفضة';
      case DifficultyLevel.medium:
        return 'متوسطة';
      case DifficultyLevel.high:
        return 'مرتفعة';
    }
  }
}
