import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../models/device_telemetry.dart';

class TelemetryScreen extends StatelessWidget {
  const TelemetryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final telemetry = DeviceTelemetryInfo.fromContext(context);
    final media = MediaQuery.of(context);
    final size = media.size;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Device Telemetry & Compatibility'),
      ),
      body: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Live Hardware Specs Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.analytics_outlined,
                            color: AppColors.signal),
                        const SizedBox(width: 10),
                        Text(
                          'ACTIVE HARDWARE & DISPLAY TELEMETRY',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _TelemetryRow(
                      icon: Icons.aspect_ratio,
                      label: 'Logical Resolution',
                      value: '${size.width.toInt()} × ${size.height.toInt()} dp',
                    ),
                    _TelemetryRow(
                      icon: Icons.branding_watermark,
                      label: 'Physical Pixels',
                      value:
                          '${telemetry.screenWidthPx.toInt()} × ${telemetry.screenHeightPx.toInt()} px',
                    ),
                    _TelemetryRow(
                      icon: Icons.screen_search_desktop,
                      label: 'Device Pixel Ratio',
                      value: '${telemetry.devicePixelRatio.toStringAsFixed(2)}x (${media.devicePixelRatio > 2.5 ? "Ultra High DPI" : "Standard DPI"})',
                    ),
                    _TelemetryRow(
                      icon: Icons.crop_portrait,
                      label: 'Display Aspect Ratio',
                      value: '${telemetry.aspectRatio.toStringAsFixed(2)}:1',
                    ),
                    _TelemetryRow(
                      icon: Icons.cut_outlined,
                      label: 'Safe Area Cutout & Insets',
                      value:
                          'Top: ${telemetry.safeAreaInsets.top.toInt()}dp | Bottom: ${telemetry.safeAreaInsets.bottom.toInt()}dp',
                    ),
                    _TelemetryRow(
                      icon: Icons.devices,
                      label: 'Platform & Category',
                      value: '${telemetry.osName} · ${telemetry.deviceModelName}',
                    ),
                    _TelemetryRow(
                      icon: Icons.bluetooth,
                      label: 'Bluetooth LE Radio Stack',
                      value: telemetry.bleStackVersion,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'SUPPORTED & VERIFIED DEVICE MODELS',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'UI layouts and encrypted offline mesh transport are dynamically optimized and tested across the following hardware series:',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ...telemetry.verifiedProfiles.map(
              (profile) => _DeviceProfileTile(profile: profile),
            ),
          ],
        ),
      ),
    );
  }
}

class _TelemetryRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _TelemetryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppFonts.mono.copyWith(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppFonts.body.copyWith(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeviceProfileTile extends StatelessWidget {
  final SupportedDeviceProfile profile;

  const _DeviceProfileTile({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.signal.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(profile.icon, color: AppColors.signal, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceRaised,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          profile.brand,
                          style: AppFonts.mono.copyWith(
                            fontSize: 10,
                            color: AppColors.signal,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          profile.modelName,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontSize: 14,
                              ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    profile.screenSpecs,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${profile.osDetails} · ${profile.compatibilityStatus}',
                    style: AppFonts.mono.copyWith(
                      fontSize: 10,
                      color: AppColors.textFaint,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.check_circle, color: AppColors.signal, size: 18),
          ],
        ),
      ),
    );
  }
}
