import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:riskfolio/models/risk_question.dart';
import 'package:riskfolio/services/storage_service.dart';
import 'package:riskfolio/viewmodels/risk_view_model.dart';
import 'package:riskfolio/viewmodels/settings_view_model.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('name and age are saved and loaded back', () async {
    await SettingsViewModel(StorageService()).save(name: ' Bilal ', age: 27);

    final reopened = SettingsViewModel(StorageService());
    await reopened.load();
    expect(reopened.name, 'Bilal');
    expect(reopened.age, 27);
  });

  test('clearing forgets both', () async {
    final vm = SettingsViewModel(StorageService());
    await vm.save(name: 'Bilal', age: 27);
    await vm.clear();

    final reopened = SettingsViewModel(StorageService());
    await reopened.load();
    expect(reopened.name, isNull);
    expect(reopened.age, isNull);
  });

  test('age check', () {
    expect(validateAge(''), isNull); // optional
    expect(validateAge('27'), isNull);
    expect(validateAge('12'), isNotNull);
    expect(validateAge('121'), isNotNull);
    expect(validateAge('abc'), isNotNull);
  });

  test('age picks the matching answer of the age question', () {
    expect(ageOptionIndex(22), 0); // Under 30
    expect(ageOptionIndex(30), 1); // 30–39
    expect(ageOptionIndex(59), 3); // 50–59
    expect(ageOptionIndex(70), 5); // 70 or older
    expect(riskQuestions.first.options[ageOptionIndex(45)].text, '40–49');
  });

  test('a retake with an age starts with the age answered', () async {
    final vm = RiskViewModel(StorageService());
    await vm.load();
    vm.startRetake(age: 45);
    expect(vm.selectedOption, ageOptionIndex(45));
  });
}
