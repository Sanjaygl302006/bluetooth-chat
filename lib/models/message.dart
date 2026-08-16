enum MessageType { text, image, file }

enum DeliveryState { sending, sent, delivered, failed }

/// UI-layer representation of a message. `plaintext` exists only transiently
/// in memory for rendering after local decryption — the persisted/transport
/// form is ciphertext + nonce + auth tag (see security/ once Phase 4 lands).
class ChatMessage {
  final String messageId;
  final String senderDeviceId;
  final String senderName;
  final bool isMe;
  final MessageType type;
  final String plaintext;
  final DateTime timestamp;
  final DeliveryState state;

  const ChatMessage({
    required this.messageId,
    required this.senderDeviceId,
    required this.senderName,
    required this.isMe,
    required this.timestamp,
    this.type = MessageType.text,
    this.plaintext = '',
    this.state = DeliveryState.sent,
  });
}
