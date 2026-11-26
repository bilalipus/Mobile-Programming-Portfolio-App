import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:riskfolio/services/storage_service.dart';
import 'package:riskfolio/viewmodels/risk_view_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('calculateRiskScore', () {
    test('most cautious answers give level 1', () {
      expect(calculateRiskScore([1, 1, 1, 1, 1]), 1);
    });

    test('middle answers give level 4', () {
      expect(calculateRiskScore([2, 2, 2, 2, 2]), 4);
    });

    test('most daring answers give level 7', () {
      expect(calculateRiskScore([3, 3, 3, 3, 3]), 7);
    });

    test('a total of 12 points gives level 5', () {
      expect(calculateRiskScore([3, 3, 2, 2, 2]), 5);
    });
  });

  test('finishing the test saves the score on the device', () async {
    // Replaces real device storage with an empty in-memory one.
    SharedPreferences.setMockInitialValues({});
    final vm = RiskViewModel(StorageService());
    await vm.load();
    expect(vm.hasProfile, isFalse);

    for (var i = 0; i < vm.questions.length; i++) {
      vm.selectOption(2); // always pick the most daring answer
      vm.nextQuestion();
    }
    await vm.finishTest();

    expect(vm.profile!.riskScore, 7);
    expect(await StorageService().loadRiskScore(), 7);
  });
}
