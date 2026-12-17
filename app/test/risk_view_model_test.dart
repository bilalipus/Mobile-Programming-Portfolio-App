import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:riskfolio/models/risk_question.dart';
import 'package:riskfolio/services/storage_service.dart';
import 'package:riskfolio/viewmodels/risk_math.dart';
import 'package:riskfolio/viewmodels/risk_view_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// For every question, the index of the option with the most / fewest
  /// points.
  List<int> pick({required bool daring}) => [
    for (final q in riskQuestions)
      q.options.indexOf(
        q.options.reduce(
          (a, b) => (daring ? a.points >= b.points : a.points <= b.points)
              ? a
              : b,
        ),
      ),
  ];

  /// Picks, for every question, an option worth [capacity] points on
  /// capacity questions and [tolerance] on tolerance questions (or the
  /// nearest one).
  List<int> answersFor(int capacity, int tolerance) => [
    for (final q in riskQuestions)
      () {
        final target = q.dimension == RiskDimension.capacity
            ? capacity
            : tolerance;
        var best = 0;
        for (var i = 0; i < q.options.length; i++) {
          if ((q.options[i].points - target).abs() <
              (q.options[best].points - target).abs()) {
            best = i;
          }
        }
        return best;
      }(),
  ];

  group('calculateRiskProfile', () {
    test('most daring answers give level 7', () {
      final r = calculateRiskProfile(riskQuestions, pick(daring: true));
      expect((r.capacity, r.tolerance, r.score), (7, 7, 7));
    });

    test('most cautious answers give level 2 or lower', () {
      final r = calculateRiskProfile(riskQuestions, pick(daring: false));
      expect(r.score, lessThanOrEqualTo(2));
    });

    test('the profile is the lower of ability and willingness', () {
      final wantsRiskButCannot = calculateRiskProfile(
        riskQuestions,
        answersFor(3, 7),
      );
      expect(wantsRiskButCannot.capacity, 3);
      expect(wantsRiskButCannot.tolerance, 7);
      expect(wantsRiskButCannot.score, 3);

      final canButDoesNotWant = calculateRiskProfile(
        riskQuestions,
        answersFor(7, 2),
      );
      expect(canButDoesNotWant.score, 2);
    });

    test('loss limits match the volatility bands of the portfolio', () {
      // "Up to L% in a bad year" -> volatility L / 1.645 -> its risk class.
      final lossQuestion = riskQuestions.firstWhere(
        (q) => q.text.contains('largest loss'),
      );
      const limits = {'3%': 0.03, '7%': 0.07, '15%': 0.15, '22%': 0.22,
        '35%': 0.35};
      for (final option in lossQuestion.options) {
        for (final entry in limits.entries) {
          if (option.text == 'Up to ${entry.key}') {
            expect(
              option.points,
              riskClassForVolatility(entry.value / badYearZ),
              reason: option.text,
            );
          }
        }
      }
    });

    test('outcome ranges match the volatility bands', () {
      final rangeQuestion = riskQuestions.firstWhere(
        (q) => q.text.contains('range of outcomes'),
      );
      for (final option in rangeQuestion.options) {
        // '₺94,000 to ₺120,000' -> worst -6%, best +20%
        final numbers = RegExp(r'[\d,]+')
            .allMatches(option.text)
            .map((m) => double.parse(m[0]!.replaceAll(',', '')))
            .toList();
        final volatility =
            (numbers[1] - numbers[0]) / 100000 / (2 * badYearZ);
        expect(
          option.points,
          riskClassForVolatility(volatility),
          reason: option.text,
        );
      }
    });
  });

  test('finishing the test saves the score on the device', () async {
    // Replaces real device storage with an empty in-memory one.
    SharedPreferences.setMockInitialValues({});
    final vm = RiskViewModel(StorageService());
    await vm.load();
    expect(vm.hasProfile, isFalse);

    final answers = pick(daring: true);
    for (var i = 0; i < vm.questions.length; i++) {
      vm.selectOption(answers[i]);
      vm.nextQuestion();
    }
    await vm.finishTest();

    expect(vm.profile!.riskScore, 7);
    expect(vm.profile!.capacity, 7);
    expect(await StorageService().loadRiskScore(), 7);
    expect(await StorageService().loadRiskParts(), (7, 7));
  });

  test('retaking the test keeps the old score until it is finished', () async {
    SharedPreferences.setMockInitialValues({'risk_score': 3});
    final vm = RiskViewModel(StorageService());
    await vm.load();

    vm.startRetake();
    expect(vm.isRetaking, isTrue);
    expect(vm.profile!.riskScore, 3);

    vm.cancelRetake();
    expect(vm.isRetaking, isFalse);
    expect(vm.profile!.riskScore, 3);

    vm.startRetake();
    final answers = answersFor(5, 5);
    for (var i = 0; i < vm.questions.length; i++) {
      vm.selectOption(answers[i]);
      vm.nextQuestion();
    }
    await vm.finishTest();
    expect(vm.isRetaking, isFalse);
    expect(vm.profile!.riskScore, 5);
  });
}
