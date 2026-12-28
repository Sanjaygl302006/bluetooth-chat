import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../providers/session_provider.dart';
import '../../widgets/device_telemetry_card.dart';
import '../chat/chat_screen.dart';
import '../session/qr_invite_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 600;
    final activeSession = context.watch<SessionProvider>().activeSession;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName,
            style: TextStyle(letterSpacing: 1)),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics_outlined),
            tooltip: 'Device Telemetry',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.telemetry),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Talk to whoever\'s nearby.',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: Responsive.adaptiveFontSize(context, 32),
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Sessions are temporary and encrypted device-to-device. '
                'Nothing leaves the room, and nothing outlives the timer.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textMuted,
                      fontSize: Responsive.adaptiveFontSize(context, 14),
                    ),
              ),
              const SizedBox(height: 20),

              // Dynamic Device Telemetry Banner
              DeviceTelemetryCard(
                onTapDetail: () =>
                    Navigator.of(context).pushNamed(AppRoutes.telemetry),
              ),
              const SizedBox(height: 20),

              // Action Cards: Side-by-side on wide screens, stacked on phones
              if (isWide)
                Row(
                  children: [
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.add_circle_outline,
                        accent: AppColors.signal,
                        title: 'Create a session',
                        subtitle: 'Host a room. Set a limit. Share a code.',
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.createSession),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.qr_code_scanner,
                        accent: AppColors.crypto,
                        title: 'Join a session',
                        subtitle: 'Scan a QR invite or enter a code.',
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.joinSession),
                      ),
                    ),
                  ],
                )
              else ...[
                _ActionCard(
                  icon: Icons.add_circle_outline,
                  accent: AppColors.signal,
                  title: 'Create a session',
                  subtitle: 'Host a room. Set a limit. Share a code.',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.createSession),
                ),
                const SizedBox(height: 12),
                _ActionCard(
                  icon: Icons.qr_code_scanner,
                  accent: AppColors.crypto,
                  title: 'Join a session',
                  subtitle: 'Scan a QR invite or enter a code.',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.joinSession),
                ),
              ],
              const SizedBox(height: 28),
              Text('NEARBY SESSIONS',
                  style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(height: 12),
              if (activeSession != null && !activeSession.isExpired)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(session: activeSession),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.signal.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.lock_outline,
                                color: AppColors.signal),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  activeSession.name,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${activeSession.sessionId} · Tap to resume encrypted room',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.qr_code_2,
                                color: AppColors.crypto),
                            tooltip: 'Show QR invite',
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    QrInviteScreen(session: activeSession),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.sensors,
                          color: AppColors.textFaint, size: 32),
                      const SizedBox(height: 10),
                      Text(
                        'No active sessions detected nearby',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Compatible with Oppo F27, Oppo A, Vivo, POCO, iOS & Windows',
                        style: AppFonts.mono.copyWith(
                          fontSize: 10,
                          color: AppColors.textFaint,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: Responsive.adaptiveFontSize(context, 16),
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: Responsive.adaptiveFontSize(context, 13),
                          ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textFaint),
            ],
          ),
        ),
      ),
    );
  }
}
