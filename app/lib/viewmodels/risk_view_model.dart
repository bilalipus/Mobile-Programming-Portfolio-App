import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/risk_question.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';

/// Ability, willingness and the resulting risk level.
typedef RiskProfileResult = ({int capacity, int tolerance, int score});

/// Turns the answers of the risk test into a level from 1 to 7.
///
/// Every answer supports a risk level (its points). For each dimension
/// the levels are averaged and rounded:
///   capacity  = ability to take risk (age, time, savings, income)
///   tolerance = willingness to take risk (loss limits, reactions, goals)
/// The profile is the LOWER of the two: someone who wants risk but cannot
/// afford a loss, or who can afford it but would panic, should not get a
/// risky portfolio.
RiskProfileResult calculateRiskProfile(
  List<RiskQuestion> questions,
  List<int> answers,
) {
  int levelOf(RiskDimension dimension) {
    final points = [
      for (var i = 0; i < questions.length; i++)
        if (questions[i].dimension == dimension)
          questions[i].options[answers[i]].points,
    ];
    final average = points.reduce((a, b) => a + b) / points.length;
    return min(7, max(1, average.round()));
  }

  final capacity = levelOf(RiskDimension.capacity);
  final tolerance = levelOf(RiskDimension.tolerance);
  return (
    capacity: capacity,
    tolerance: tolerance,
    score: capacity < tolerance ? capacity : tolerance,
  );
}

/// State and logic of the risk test. Screens read from it and
/// rebuild whenever it calls notifyListeners().
class RiskViewModel extends ChangeNotifier {
  RiskViewModel(this._storage);

  final StorageService _storage;
  final List<RiskQuestion> questions = riskQuestions;

  bool _isLoading = true;
  UserProfile? _profile;
  bool _showingResult = false;
  bool _isRetaking = false;
  int _currentIndex = 0;
  late List<int?> _answers = List<int?>.filled(questions.length, null);

  bool get isLoading => _isLoading;
  UserProfile? get profile => _profile;
  bool get hasProfile => _profile != null;
  bool get showingResult => _showingResult;

  /// True while a user who already has a score takes the test again.
  bool get isRetaking => _isRetaking;

  int get currentIndex => _currentIndex;
  RiskQuestion get currentQuestion => questions[_currentIndex];
  int? get selectedOption => _answers[_currentIndex];
  bool get isLastQuestion => _currentIndex == questions.length - 1;
  bool get canGoBack => _currentIndex > 0;

  /// Reads a previously saved score when the app starts.
  Future<void> load() async {
    final score = await _storage.loadRiskScore();
    if (score != null) {
      final (capacity, tolerance) = await _storage.loadRiskParts();
      _profile = UserProfile(
        riskScore: score,
        capacity: capacity,
        tolerance: tolerance,
      );
    }
    _isLoading = false;
    notifyListeners();
  }

  void selectOption(int optionIndex) {
    _answers[_currentIndex] = optionIndex;
    notifyListeners();
  }

  void nextQuestion() {
    if (selectedOption == null || isLastQuestion) return;
    _currentIndex++;
    notifyListeners();
  }

  void previousQuestion() {
    if (!canGoBack) return;
    _currentIndex--;
    notifyListeners();
  }

  /// Starts the test again from the first question (from Profile).
  /// The old score stays saved until the new test is finished.
  /// Starts the test again. With [age] (from Settings), the age question
  /// is answered already; the user can still change it.
  void startRetake({int? age}) {
    _isRetaking = true;
    _currentIndex = 0;
    _answers = List<int?>.filled(questions.length, null);
    if (age != null) _answers[0] = ageOptionIndex(age);
    notifyListeners();
  }

  void cancelRetake() {
    _isRetaking = false;
    notifyListeners();
  }

  /// Calculates the score, saves it on the device and shows the result.
  Future<void> finishTest() async {
    if (_answers.contains(null)) return;
    final result = calculateRiskProfile(
      questions,
      _answers.map((answer) => answer!).toList(),
    );
    await _storage.saveRiskScore(result.score);
    await _storage.saveRiskParts(result.capacity, result.tolerance);
    _profile = UserProfile(
      riskScore: result.score,
      capacity: result.capacity,
      tolerance: result.tolerance,
    );
    _isRetaking = false;
    _showingResult = true;
    notifyListeners();
  }

  /// Leaves the result screen and clears the answers.
  void closeResult() {
    _showingResult = false;
    _currentIndex = 0;
    _answers = List<int?>.filled(questions.length, null);
    notifyListeners();
  }
}
