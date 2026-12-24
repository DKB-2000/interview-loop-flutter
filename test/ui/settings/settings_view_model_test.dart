import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/ui/settings/view_models/settings_view_model.dart';

import '../../testing/fakes.dart';

void main() {
  late FakeAppInfoRepository appInfo;

  SettingsViewModel create() {
    final viewModel = SettingsViewModel(appInfoRepository: appInfo);
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  setUp(() => appInfo = FakeAppInfoRepository());

  test('loads the app version', () async {
    final viewModel = create();
    expect(viewModel.version, isNull);

    await viewModel.load.execute();

    expect(viewModel.version?.version, '0.1.0');
    expect(viewModel.version?.buildNumber, '3');
  });

  test('a failure leaves the version unknown', () async {
    appInfo.error = const NetworkException('no platform');
    final viewModel = create();

    await viewModel.load.execute();

    expect(viewModel.load.error, isTrue);
    expect(viewModel.version, isNull);
  });
}
