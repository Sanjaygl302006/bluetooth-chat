import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../providers/session_provider.dart';
import '../../widgets/device_telemetry_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmClearData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Clear temporary session data?'),
        content: const Text(
          'This immediately destroys active ephemeral keys, messages, and session metadata.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<SessionProvider>().clearSessionData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Temporary session data cleared.')),
      );
    }
  }

  void _showInfoDialog(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(title),
        content: Text(body, style: Theme.of(ctx).textTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SessionProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionHeader('Device Telemetry & Compatibility'),
              DeviceTelemetryCard(
                onTapDetail: () =>
                    Navigator.of(context).pushNamed(AppRoutes.telemetry),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.analytics_outlined,
                    color: AppColors.signal),
                title: const Text('Full Telemetry & Device Roster'),
                subtitle: const Text(
                  'Verified suitable for Oppo F27, Oppo A series, Vivo, POCO, Apple iOS, Windows, Realme & Redmi',
                ),
                trailing:
                    const Icon(Icons.chevron_right, color: AppColors.textFaint),
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.telemetry),
              ),
              const Divider(color: AppColors.divider),
              const _SectionHeader('Security'),
              SwitchListTile(
                value: provider.appLockEnabled,
                onChanged: (v) => provider.setAppLock(v),
                activeThumbColor: AppColors.signal,
                title: const Text('App lock'),
                subtitle: const Text('Require biometrics or PIN to open'),
              ),
              SwitchListTile(
                value: provider.hostApprovalRequired,
                onChanged: (v) => provider.setHostApprovalRequired(v),
                activeThumbColor: AppColors.signal,
                title: const Text('Host approval required'),
                subtitle: const Text('Join requests must be accepted manually'),
              ),
              ListTile(
                leading: const Icon(Icons.delete_sweep_outlined),
                title: const Text('Clear temporary session data'),
                subtitle: const Text('Removes expired sessions and cached keys'),
                onTap: () => _confirmClearData(context),
              ),
              const Divider(color: AppColors.divider),
              const _SectionHeader('Privacy & legal'),
              ListTile(
                leading: const Icon(Icons.shield_outlined),
                title: const Text('Privacy policy'),
                onTap: () => _showInfoDialog(
                  context,
                  title: 'Privacy Policy',
                  body:
                      'BLUETOOTH CHAT operates 100% offline with zero central servers, '
                      'no accounts, and no analytics tracking. Ephemeral X25519/AES-256-GCM '
                      'keys live only in memory for the duration of the session.',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Data retention policy'),
                onTap: () => _showInfoDialog(
                  context,
                  title: 'Data Retention Policy',
                  body:
                      'Sessions are capped at 5 hours maximum. At expiry or when cleared, '
                      'all session keys and transient messages are discarded.',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text('Report a problem'),
                onTap: () => _showInfoDialog(
                  context,
                  title: 'Report a Problem',
                  body:
                      'Check Device Telemetry in Settings to capture your display & BLE '
                      'stack profile, then open an issue on the project repository.',
                ),
              ),
              const Divider(color: AppColors.divider),
              const _SectionHeader('About'),
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text(AppConstants.appName),
                subtitle: Text(
                  'Protocol ${AppConstants.protocolVersion} · adaptive responsive design',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }
}
