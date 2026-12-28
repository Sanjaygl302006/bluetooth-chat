# BLUETOOTH CHAT — Secure Offline Nearby Messaging

Privacy-first, temporary-session, encrypted nearby-device chat built with
Flutter. Designed with a dark "signal in the dark" console aesthetic and
adaptive layouts across mobile, tablet, and desktop.

## Run it

```bash
flutter pub get
flutter run
```

Requires **Flutter 3.27+ / Dart 3.6+** (uses `Color.withValues()` and
`CardThemeData`).

## Features & Architecture

| Area | Status | Details |
|---|---|---|
| Navigation, theming & adaptive UI | Implemented | `AppTheme.dark`, `ResponsiveBody`, safe-area & notch telemetry |
| Session creation & countdowns | Implemented | Secure random `NXC-XXXXXX` ID, 6-digit join code, 5-hour hard cap |
| Cryptography (`CryptoService`) | Implemented | Ephemeral `X25519` keypair, `Ed25519` signed QR invite payloads, `AES-256-GCM` message encryption/decryption |
| State & secure preferences | Implemented | `SessionProvider` (`provider`) + `SessionStore` (`flutter_secure_storage` with in-memory fallback) |
| QR invite & join flow | Implemented | Stable signed QR payload, tap-to-copy chips, scan deduplication, QR JSON validation, 6-digit code entry with backspace navigation & desktop paste fallback |
| Chat & host approval | Implemented | Live `SessionProvider` messages, auto-scroll, encrypted attachment markers, working Approve/Decline participant controls |
| Device telemetry | Implemented | Live resolution, DPR, aspect ratio, cutout/safe-area detection, and verified device profile roster (`TelemetryScreen`) |
| Bluetooth / Nearby transport | Planned | `nearby_connections` / platform BLE L2CAP mesh layer (Phase 2 transport) |

## Project Structure

```
lib/
├── main.dart                         # ChangeNotifierProvider + MaterialApp + route table
├── core/
│   ├── constants/                    # Session durations, limits, route names
│   ├── theme/                        # AppColors, AppFonts, AppTheme
│   └── utils/                        # Responsive layout helpers & ResponsiveBody
├── models/                           # ChatSession, Participant, ChatMessage, DeviceTelemetryInfo
├── providers/
│   └── session_provider.dart         # Active session, messages, participants & settings state
├── services/
│   ├── crypto_service.dart           # X25519, Ed25519 QR signing, AES-256-GCM AEAD
│   └── session_store.dart            # Secure storage wrapper for preferences & session metadata
├── screens/
│   ├── splash/                       # Splash screen
│   ├── home/                         # Home screen with active session resume & telemetry banner
│   ├── session/                      # Create session, QR invite, Join session (QR + code)
│   ├── chat/                         # Chat room & host participant approval screen
│   ├── settings/                     # Security toggles, clear data, policy & report dialogs
│   └── telemetry/                    # Live hardware telemetry & supported device roster
└── widgets/
    ├── device_telemetry_card.dart    # Live telemetry summary card
    ├── signal_chip.dart              # Session ID / join code / countdown chip
    └── status_pill.dart              # Connection/encryption status pill
```

## Design Direction

Dark, console-like "signal in the dark" aesthetic: near-black background
(`#0A0E13`), teal-green (`#35E0A1`) for active nearby signals, violet
(`#8B7CFF`) for cryptographic material, and amber (`#FFB454`) reserved
strictly for time-pressure UI (session countdowns and pending approvals).
Session IDs, join codes, and timers render through `SignalChip` for
consistent readability.

## Testing

```bash
flutter analyze
flutter test
```
