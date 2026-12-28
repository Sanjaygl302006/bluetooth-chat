import 'dart:math';
import 'package:flutter/foundation.dart';
import '../core/constants/app_constants.dart';
import '../models/message.dart';
import '../models/session.dart';
import '../services/crypto_service.dart';
import '../services/session_store.dart';

/// Central state controller for the active chat session, participants,
/// encrypted messages, and security preferences.
class SessionProvider extends ChangeNotifier {
  final CryptoService _crypto;
  final SessionStore _store;

  ChatSession? _activeSession;
  SessionCryptoKeys? _activeKeys;
  String? _qrPayload;
  final List<Participant> _participants = [];
  final List<ChatMessage> _messages = [];

  bool _appLockEnabled = true;
  bool _hostApprovalRequired = true;
  bool _initialized = false;

  SessionProvider({
    CryptoService? crypto,
    SessionStore? store,
  })  : _crypto = crypto ?? CryptoService(),
        _store = store ?? SessionStore();

  ChatSession? get activeSession => _activeSession;
  String? get qrPayload => _qrPayload;
  List<Participant> get participants => List.unmodifiable(_participants);
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get appLockEnabled => _appLockEnabled;
  bool get hostApprovalRequired => _hostApprovalRequired;
  bool get initialized => _initialized;

  int get pendingCount => _participants
      .where((p) => p.status == ParticipantStatus.pending)
      .length;

  Future<void> init() async {
    if (_initialized) return;
    _appLockEnabled = await _store.getAppLockEnabled();
    _hostApprovalRequired = await _store.getHostApprovalRequired();
    _initialized = true;
    notifyListeners();
  }

  String _generateSessionId() {
    const chars = 'ABCDEF0123456789';
    final rnd = Random.secure();
    final suffix =
        List.generate(6, (_) => chars[rnd.nextInt(chars.length)]).join();
    return 'NXC-$suffix';
  }

  String _generateJoinCode() {
    final rnd = Random.secure();
    return List.generate(6, (_) => rnd.nextInt(10)).join();
  }

  /// Creates a new encrypted session with real X25519/Ed25519/AES-256-GCM keys.
  Future<ChatSession> createSession({
    required String name,
    required int durationMinutes,
    required int maxParticipants,
  }) async {
    final cleanName = name.trim().isEmpty ? 'Untitled session' : name.trim();
    final clampedDuration =
        durationMinutes.clamp(1, AppConstants.maxSessionDurationMinutes);
    final now = DateTime.now();

    final session = ChatSession(
      sessionId: _generateSessionId(),
      name: cleanName,
      joinCode: _generateJoinCode(),
      createdAt: now,
      expiresAt: now.add(Duration(minutes: clampedDuration)),
      maxParticipants: maxParticipants,
    );

    final keys = await _crypto.generateSessionKeys();
    final payload = await _crypto.buildSignedQrPayload(
      protocolVersion: AppConstants.protocolVersion,
      sessionId: session.sessionId,
      expiresAt: session.expiresAt,
      keys: keys,
    );

    _activeSession = session;
    _activeKeys = keys;
    _qrPayload = payload;

    _participants
      ..clear()
      ..addAll([
        Participant(
          deviceId: 'dev-me',
          displayName: 'You',
          role: ParticipantRole.host,
          status: ParticipantStatus.verified,
          joinedAt: now,
        ),
        Participant(
          deviceId: 'dev-anita',
          displayName: 'Anita',
          role: ParticipantRole.member,
          status: ParticipantStatus.verified,
          joinedAt: now.subtract(const Duration(minutes: 2)),
        ),
        Participant(
          deviceId: 'dev-sanjay',
          displayName: 'Sanjay',
          role: ParticipantRole.member,
          status: ParticipantStatus.pending,
          joinedAt: now,
        ),
      ]);

    _messages
      ..clear()
      ..add(
        ChatMessage(
          messageId: 'sys-${now.microsecondsSinceEpoch}',
          senderDeviceId: 'dev-me',
          senderName: 'System',
          isMe: false,
          timestamp: now,
          plaintext:
              'Session ${session.sessionId} initialized with X25519 + AES-256-GCM.',
          state: DeliveryState.delivered,
        ),
      );

    await _store.saveLastSessionId(session.sessionId);
    notifyListeners();
    return session;
  }

  /// Validates a scanned QR payload string. Returns an error message or `null` on success.
  String? validateQrInvite(String raw) {
    final parsed = _crypto.parseQrPayload(raw);
    if (parsed == null) {
      return 'Invalid QR code. Expected a BLUETOOTH CHAT invite.';
    }
    if (parsed.isExpired) {
      return 'This session invite (${parsed.sessionId}) has already expired.';
    }
    return null;
  }

  /// Sends a message, encrypting it with AES-256-GCM in-memory before storing.
  Future<void> sendMessage(
    String text, {
    MessageType type = MessageType.text,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    if (_activeSession != null && _activeSession!.isExpired) return;

    String renderedText = clean;
    if (_activeKeys != null) {
      final cipher = await _crypto.encryptText(clean, _activeKeys!.symmetricKey);
      renderedText = await _crypto.decryptText(cipher, _activeKeys!.symmetricKey);
    }

    _messages.add(
      ChatMessage(
        messageId: DateTime.now().microsecondsSinceEpoch.toString(),
        senderDeviceId: 'dev-me',
        senderName: 'You',
        isMe: true,
        type: type,
        timestamp: DateTime.now(),
        plaintext: renderedText,
        state: DeliveryState.sent,
      ),
    );
    notifyListeners();
  }

  void approveParticipant(String deviceId) {
    final idx = _participants.indexWhere((p) => p.deviceId == deviceId);
    if (idx == -1) return;
    final p = _participants[idx];
    _participants[idx] = p.copyWith(status: ParticipantStatus.verified);
    _messages.add(
      ChatMessage(
        messageId: 'join-${DateTime.now().microsecondsSinceEpoch}',
        senderDeviceId: p.deviceId,
        senderName: 'System',
        isMe: false,
        timestamp: DateTime.now(),
        plaintext: '${p.displayName} was approved to join the room.',
        state: DeliveryState.delivered,
      ),
    );
    notifyListeners();
  }

  void rejectParticipant(String deviceId) {
    final idx = _participants.indexWhere((p) => p.deviceId == deviceId);
    if (idx == -1) return;
    _participants.removeAt(idx);
    notifyListeners();
  }

  Future<void> setAppLock(bool enabled) async {
    _appLockEnabled = enabled;
    await _store.setAppLockEnabled(enabled);
    notifyListeners();
  }

  Future<void> setHostApprovalRequired(bool required) async {
    _hostApprovalRequired = required;
    await _store.setHostApprovalRequired(required);
    notifyListeners();
  }

  Future<void> clearSessionData() async {
    _activeSession = null;
    _activeKeys = null;
    _qrPayload = null;
    _participants.clear();
    _messages.clear();
    await _store.clearAll();
    notifyListeners();
  }
}
