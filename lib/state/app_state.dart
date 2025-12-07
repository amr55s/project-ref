import 'dart:math';

import 'package:flutter/material.dart';

import '../models/analysis_result.dart';
import '../models/idea.dart';

class AppState extends ChangeNotifier {
  final List<Idea> _ideas = [];
  final List<IdeaAnalysisResult> _analysisHistory = [];

  bool _isDarkMode = false;
  bool _isLoggedIn = false;
  String? _userName;
  String? _userEmail;

  List<Idea> get ideas => List.unmodifiable(_ideas);
  List<IdeaAnalysisResult> get analysisHistory =>
      List.unmodifiable(_analysisHistory);

  bool get isDarkMode => _isDarkMode;
  bool get isLoggedIn => _isLoggedIn;
  String get displayName => _userName ?? 'ضيف إبداعي';
  String get email => _userEmail ?? 'guest@idea2app.dev';

  int get ideasCount => _ideas.length;
  int get reportsCount => _analysisHistory.length;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void signIn({
    required String name,
    required String email,
  }) {
    _userName = name;
    _userEmail = email;
    _isLoggedIn = true;
    notifyListeners();
  }

  void signInGuest() {
    signIn(name: 'ضيف ملهم', email: 'guest@idea2app.dev');
  }

  void logout() {
    _isLoggedIn = false;
    _userName = null;
    _userEmail = null;
    _ideas.clear();
    _analysisHistory.clear();
    notifyListeners();
  }

  Idea addIdea(String body, IdeaCategory category,
      {IdeaAnalysisResult? result}) {
    final idea = Idea(
      id: _randomId(),
      body: body,
      category: category,
      createdAt: DateTime.now(),
      result: result,
    );
    _ideas.insert(0, idea);
    if (result != null) {
      _analysisHistory.insert(0, result);
    }
    notifyListeners();
    return idea;
  }

  void deleteIdea(String id) {
    _ideas.removeWhere((idea) => idea.id == id);
    notifyListeners();
  }

  void saveAnalysis(
    String body,
    IdeaCategory category,
    IdeaAnalysisResult result,
  ) {
    addIdea(body, category, result: result);
  }

  String _randomId() {
    final random = Random();
    final millis = DateTime.now().millisecondsSinceEpoch;
    return '${millis}_${random.nextInt(10000)}';
  }
}

