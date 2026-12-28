import 'dart:convert';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';

/// Holds ephemeral cryptographic key material for a single chat session.
class SessionCryptoKeys {
  final SimpleKeyPair x25519KeyPair;
  final String publicKeyBase64;
  final SimpleKeyPair signingKeyPair;
  final SecretKey symmetricKey;

  const SessionCryptoKeys({
    required this.x25519KeyPair,
    required this.publicKeyBase64,
    required this.signingKeyPair,
    required this.symmetricKey,
  });
}

/// Result of parsing and validating a QR invite payload.
class ParsedQrInvite {
  final String version;
  final String sessionId;
  final DateTime expiresAt;
  final String publicKey;
  final String nonce;
  final String signature;

  const ParsedQrInvite({
    required this.version,
    required this.sessionId,
    required this.expiresAt,
    required this.publicKey,
    required this.nonce,
    required this.signature,
  });

  bool get isExpired => expiresAt.isBefore(DateTime.now());
}

/// Provides real X25519 key generation, Ed25519 invite signing, and
/// AES-256-GCM message encryption/decryption using `package:cryptography`.
class CryptoService {
  final X25519 _x25519 = X25519();
  final Ed25519 _ed25519 = Ed25519();
  final AesGcm _aesGcm = AesGcm.with256bits();

  Future<SessionCryptoKeys> generateSessionKeys() async {
    final x25519Pair = await _x25519.newKeyPair();
    final x25519Pub = await x25519Pair.extractPublicKey();
    final signingPair = await _ed25519.newKeyPair();
    final symmetricKey = await _aesGcm.newSecretKey();

    return SessionCryptoKeys(
      x25519KeyPair: x25519Pair,
      publicKeyBase64: base64UrlEncode(x25519Pub.bytes),
      signingKeyPair: signingPair,
      symmetricKey: symmetricKey,
    );
  }

  Future<String> buildSignedQrPayload({
    required String protocolVersion,
    required String sessionId,
    required DateTime expiresAt,
    required SessionCryptoKeys keys,
  }) async {
    final nonceBytes = _aesGcm.newNonce();
    final nonce = base64UrlEncode(nonceBytes);
    final expIso = expiresAt.toIso8601String();
    final canonical = '$protocolVersion|$sessionId|$expIso|${keys.publicKeyBase64}|$nonce';

    final signature = await _ed25519.sign(
      utf8.encode(canonical),
      keyPair: keys.signingKeyPair,
    );

    return jsonEncode({
      'v': protocolVersion,
      'sid': sessionId,
      'exp': expIso,
      'pk': keys.publicKeyBase64,
      'nonce': nonce,
      'sig': base64UrlEncode(signature.bytes),
    });
  }

  /// Parses and validates a QR invite JSON string.
  /// Returns `null` if the payload is malformed.
  ParsedQrInvite? parseQrPayload(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;

      final v = decoded['v'];
      final sid = decoded['sid'];
      final exp = decoded['exp'];
      final pk = decoded['pk'];
      final nonce = decoded['nonce'];
      final sig = decoded['sig'];

      if (v is! String ||
          sid is! String ||
          exp is! String ||
          pk is! String ||
          nonce is! String ||
          sig is! String) {
        return null;
      }

      final expiresAt = DateTime.tryParse(exp);
      if (expiresAt == null || sid.isEmpty || pk.isEmpty || sig.isEmpty) {
        return null;
      }

      return ParsedQrInvite(
        version: v,
        sessionId: sid,
        expiresAt: expiresAt,
        publicKey: pk,
        nonce: nonce,
        signature: sig,
      );
    } catch (_) {
      return null;
    }
  }

  /// Encrypts [plaintext] with AES-256-GCM and returns a compact base64 payload.
  Future<String> encryptText(String plaintext, SecretKey key) async {
    final secretBox = await _aesGcm.encrypt(
      utf8.encode(plaintext),
      secretKey: key,
    );
    final combined = Uint8List.fromList([
      ...secretBox.nonce,
      ...secretBox.mac.bytes,
      ...secretBox.cipherText,
    ]);
    return base64UrlEncode(combined);
  }

  /// Decrypts an AES-256-GCM payload produced by [encryptText].
  Future<String> decryptText(String encoded, SecretKey key) async {
    final bytes = base64Url.decode(encoded);
    const nonceLength = 12;
    const macLength = 16;
    if (bytes.length < nonceLength + macLength) {
      throw const FormatException('Ciphertext payload too short');
    }
    final nonce = bytes.sublist(0, nonceLength);
    final mac = Mac(bytes.sublist(nonceLength, nonceLength + macLength));
    final cipherText = bytes.sublist(nonceLength + macLength);

    final clearBytes = await _aesGcm.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: mac),
      secretKey: key,
    );
    return utf8.decode(clearBytes);
  }
}
