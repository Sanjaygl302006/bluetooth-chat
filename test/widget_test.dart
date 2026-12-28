import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_chat/core/constants/app_constants.dart';
import 'package:nexus_chat/main.dart';
import 'package:nexus_chat/models/session.dart';
import 'package:nexus_chat/providers/session_provider.dart';
import 'package:nexus_chat/services/crypto_service.dart';

void main() {
  group('CryptoService', () {
    test('generates keys, signs QR payload, and round-trips AES-256-GCM', () async {
      final crypto = CryptoService();
      final keys = await crypto.generateSessionKeys();
      expect(keys.publicKeyBase64, isNotEmpty);

      final expiresAt = DateTime.now().add(const Duration(minutes: 30));
      final qrJson = await crypto.buildSignedQrPayload(
        protocolVersion: AppConstants.protocolVersion,
        sessionId: 'NXC-TEST01',
        expiresAt: expiresAt,
        keys: keys,
      );

      final parsed = crypto.parseQrPayload(qrJson);
      expect(parsed, isNotNull);
      expect(parsed!.sessionId, 'NXC-TEST01');
      expect(parsed.isExpired, isFalse);

      const secretMessage = 'Hello offline mesh';
      final encrypted = await crypto.encryptText(secretMessage, keys.symmetricKey);
      expect(encrypted, isNot(secretMessage));
      final decrypted = await crypto.decryptText(encrypted, keys.symmetricKey);
      expect(decrypted, secretMessage);
    });

    test('rejects malformed QR payloads', () {
      final crypto = CryptoService();
      expect(crypto.parseQrPayload('not-json'), isNull);
      expect(crypto.parseQrPayload('{"v":"v0.1"}'), isNull);
    });
  });

  group('SessionProvider', () {
    test('creates session, approves/rejects participants, sends & clears', () async {
      final provider = SessionProvider();
      await provider.init();

      final session = await provider.createSession(
        name: 'Study Room',
        durationMinutes: 30,
        maxParticipants: 10,
      );

      expect(provider.activeSession, isNotNull);
      expect(session.name, 'Study Room');
      expect(session.sessionId, startsWith('NXC-'));
      expect(session.joinCode.length, 6);
      expect(provider.qrPayload, isNotNull);
      expect(provider.pendingCount, 1);

      final pending = provider.participants
          .firstWhere((p) => p.status == ParticipantStatus.pending);
      provider.approveParticipant(pending.deviceId);
      expect(provider.pendingCount, 0);

      await provider.sendMessage('Test encrypted message');
      expect(
        provider.messages.any((m) => m.plaintext == 'Test encrypted message'),
        isTrue,
      );

      await provider.clearSessionData();
      expect(provider.activeSession, isNull);
      expect(provider.messages, isEmpty);
      expect(provider.participants, isEmpty);
    });
  });

  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const NexusChatApp());
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(NexusChatApp), findsOneWidget);
  });
}
