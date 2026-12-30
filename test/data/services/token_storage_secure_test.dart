import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/data/services/auth/token_storage.dart';
import 'package:interview_loop/data/services/auth/token_storage_secure.dart';

void main() {
  const storage = TokenStorageSecure();
  const tokens = AuthTokens(accessToken: 'a1', refreshToken: 'r1');

  test('Android reports errors on read and write, and resets on '
      'clear', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final resets = <String, Object?>{};
    messenger.setMockMethodCallHandler(channel, (call) async {
      final arguments = call.arguments as Map<Object?, Object?>;
      final options = arguments['options']! as Map<Object?, Object?>;
      resets[call.method] = options['resetOnError'];
      return null;
    });
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      messenger.setMockMethodCallHandler(channel, null);
    });

    await storage.read();
    await storage.write(const StoredSession(tokens: tokens));
    await storage.clear();

    expect(resets, {'read': 'false', 'write': 'false', 'delete': 'true'});
  });

  test('writes, reads and clears', () async {
    FlutterSecureStorage.setMockInitialValues({});
    expect(await storage.read(), isNull);

    await storage.write(const StoredSession(tokens: tokens, email: 'a@b.co'));
    final session = (await storage.read())!;
    expect(session.tokens!.accessToken, 'a1');
    expect(session.tokens!.refreshToken, 'r1');
    expect(session.email, 'a@b.co');

    await storage.write(const StoredSession(email: 'a@b.co'));
    final expired = (await storage.read())!;
    expect(expired.tokens, isNull);
    expect(expired.email, 'a@b.co');

    await storage.clear();
    expect(await storage.read(), isNull);
  });

  test('an unreadable entry throws without quoting it', () async {
    for (final value in ['SECRET not json', '["SECRET"]', '{"email":1}']) {
      FlutterSecureStorage.setMockInitialValues({'auth_session': value});
      await expectLater(
        storage.read(),
        throwsA(
          isA<FormatException>().having(
            (e) => '$e',
            'text',
            isNot(contains('SECRET')),
          ),
        ),
      );
    }
  });
}
