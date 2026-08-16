/// Central place for values referenced by both UI and (later) the
/// session/security layers, so a limit only ever needs to change once.
class AppConstants {
  AppConstants._();

  static const appName = 'BLUETOOTH CHAT';

  static const protocolVersion = 'v0.1';

  /// Selectable session lifetimes, in minutes. 5 hours is the hard cap —
  /// no session, including host-extended ones, may exceed this.
  static const List<int> sessionDurationsMinutes = [
    5,
    10,
    20,
    30,
    60,
    120,
    300,
  ];

  static const int maxSessionDurationMinutes = 300;

  static const List<int> participantLimitOptions = [10, 20, 50, 80];

  /// Below this, the UI should stop presenting a limit as "tested" —
  /// see project notes on Bluetooth topology limits.
  static const int testedParticipantCap = 20;
}

class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const home = '/home';
  static const createSession = '/create-session';
  static const qrInvite = '/qr-invite';
  static const joinSession = '/join-session';
  static const joinApproval = '/join-approval';
  static const chat = '/chat';
  static const participants = '/participants';
  static const settings = '/settings';
  static const telemetry = '/telemetry';
}
