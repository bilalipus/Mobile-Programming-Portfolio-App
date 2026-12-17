import 'package:flutter/foundation.dart';

import '../models/risk_question.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';

/// Turns the answers of the risk test into a score from 1 to 7.
///
/// Each answer is worth 1, 2 or 3 points. With n questions the total is
/// between n and 3n, and it is mapped linearly onto the 1–7 scale.
int calculateRiskScore(List<int> points) {
  final n = points.length;
  final total = points.fold(0, (sum, p) => sum + p);
  return (1 + (total - n) * 6 / (2 * n)).round();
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
      _profile = UserProfile(riskScore: score);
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
  void startRetake() {
    _isRetaking = true;
    _currentIndex = 0;
    _answers = List<int?>.filled(questions.length, null);
    notifyListeners();
  }

  void cancelRetake() {
    _isRetaking = false;
    notifyListeners();
  }

  /// Calculates the score, saves it on the device and shows the result.
  Future<void> finishTest() async {
    if (_answers.contains(null)) return;
    final points = _answers.map((answer) => answer! + 1).toList();
    final score = calculateRiskScore(points);
    await _storage.saveRiskScore(score);
    _profile = UserProfile(riskScore: score);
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
