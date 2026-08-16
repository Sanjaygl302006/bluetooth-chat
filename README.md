# BLUETOOTH CHAT — Flutter scaffold (Phase 1: UI)

Secure offline Bluetooth/nearby messaging, mini-project scaffold. This drop
is **UI only** — screens, navigation, theming, and mock data — matching
Phase 1 of the build plan. No Bluetooth, no encryption, no persistence yet.

## Run it

```
flutter pub get
flutter run
```

Requires **Flutter 3.27+ / Dart 3.6+** (uses `Color.withValues()` and
`CardThemeData`, both introduced around that release). If your installed
SDK is older, either `flutter upgrade`, or swap `withValues(alpha: x)` back
to `.withOpacity(x)` and `CardThemeData` back to `CardTheme` in
`lib/core/theme/app_theme.dart`.

Dependencies in `pubspec.yaml` for later phases (`mobile_scanner`,
`sqflite`, `flutter_secure_storage`, `cryptography`, `nearby_connections`)
are declared now so the project structure won't need to move once those
phases start — they're pulled by `pub get` but their real logic isn't
wired in yet.

## What's real vs. placeholder

| Area | Status |
|---|---|
| Navigation, theming, screens | Real |
| Session ID / join code generation | Real (uses `Random.secure()`) |
| QR payload shape | Real shape, placeholder `pk`/`sig` values — Phase 4 fills these from the actual key-exchange output |
| Countdown timers | Real, driven by the in-memory `ChatSession.expiresAt` |
| Messages, participants, join requests | Mock data — Phase 2–3 replace this with real transport/approval logic |
| Encryption, Bluetooth, database | Not implemented — this phase is UI-only by design |

## Structure

```
lib/
├── main.dart                    # MaterialApp + route table
├── core/
│   ├── constants/                # session durations, limits, route names
│   └── theme/                    # AppColors, AppFonts, ThemeData
├── models/                       # ChatSession, Participant, ChatMessage
├── screens/
│   ├── splash/
│   ├── home/
│   ├── session/                  # create, QR invite, join (scan + code)
│   ├── chat/                     # chat room, participants/approval
│   └── settings/
└── widgets/
    ├── signal_chip.dart          # session ID / code / countdown chip
    └── status_pill.dart          # connection/encryption status pill
```

Deliberately not present yet: `bluetooth/`, `security/`, `database/`,
`admin/` — these land with Phases 2–4 of the build plan and shouldn't be
scaffolded empty, since their shape depends on which transport package
(`nearby_connections` vs. a custom platform channel) and crypto library
end up being used.

## Design direction

Dark, console-like "signal in the dark" aesthetic rather than a generic
chat-app look: near-black background, one teal-green accent for an active
nearby signal, violet reserved for cryptographic material, amber reserved
strictly for time-pressure UI (session countdowns) so it never gets
diluted by decorative use. Session IDs, join codes, and timers all render
through one recurring widget (`SignalChip`) so "this is machine-generated,
security-relevant data" reads consistently everywhere it appears.

## Next

- Phase 2: two-device Bluetooth/Nearby connection PoC (`bluetooth/` module)
- Phase 3: session create/join/approve/expire logic (`session/` module — the
  screens above already assume this shape, e.g. `JoinSessionScreen`'s
  "waiting for host approval" flow)
- Phase 4: real X25519 + AES-256-GCM encryption behind `SignalChip`'s
  placeholder QR payload
