import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../widgets/device_telemetry_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                value: true,
                onChanged: (_) {},
                activeThumbColor: AppColors.signal,
                title: const Text('App lock'),
                subtitle: const Text('Require biometrics or PIN to open'),
              ),
              SwitchListTile(
                value: true,
                onChanged: (_) {},
                activeThumbColor: AppColors.signal,
                title: const Text('Host approval required'),
                subtitle: const Text('Join requests must be accepted manually'),
              ),
              ListTile(
                leading: const Icon(Icons.delete_sweep_outlined),
                title: const Text('Clear temporary session data'),
                subtitle: const Text('Removes expired sessions and cached keys'),
                onTap: () {},
              ),
              const Divider(color: AppColors.divider),
              const _SectionHeader('Privacy & legal'),
              ListTile(
                leading: const Icon(Icons.shield_outlined),
                title: const Text('Privacy policy'),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Data retention policy'),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text('Report a problem'),
                onTap: () {},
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
