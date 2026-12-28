enum SessionStatus { active, expired }

class ChatSession {
  final String sessionId; // e.g. NXC-7F4A92
  final String name;
  final String joinCode; // e.g. 582914
  final DateTime createdAt;
  final DateTime expiresAt;
  final int maxParticipants;
  final SessionStatus status;

  const ChatSession({
    required this.sessionId,
    required this.name,
    required this.joinCode,
    required this.createdAt,
    required this.expiresAt,
    required this.maxParticipants,
    this.status = SessionStatus.active,
  });

  Duration get remaining {
    final diff = expiresAt.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  bool get isExpired => remaining == Duration.zero;
}

enum ParticipantRole { host, member }

enum ParticipantStatus { pending, verified, blocked }

class Participant {
  final String deviceId; // pseudonymous, not a real identity
  final String displayName;
  final ParticipantRole role;
  final ParticipantStatus status;
  final DateTime joinedAt;

  const Participant({
    required this.deviceId,
    required this.displayName,
    required this.role,
    required this.status,
    required this.joinedAt,
  });

  Participant copyWith({
    String? deviceId,
    String? displayName,
    ParticipantRole? role,
    ParticipantStatus? status,
    DateTime? joinedAt,
  }) {
    return Participant(
      deviceId: deviceId ?? this.deviceId,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      status: status ?? this.status,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}
