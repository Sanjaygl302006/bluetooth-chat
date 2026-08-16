import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/device_telemetry.dart';

/// Interactive Telemetry card displayed on Home or Settings screen.
class DeviceTelemetryCard extends StatelessWidget {
  final VoidCallback? onTapDetail;

  const DeviceTelemetryCard({super.key, this.onTapDetail});

  @override
  Widget build(BuildContext context) {
    final telemetry = DeviceTelemetryInfo.fromContext(context);
    final size = MediaQuery.of(context).size;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTapDetail,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.surfaceRaised,
                AppColors.surface,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.signal.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AppColors.signal.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.signal,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'LIVE TELEMETRY',
                          style: AppFonts.mono.copyWith(
                            fontSize: 10,
                            color: AppColors.signal,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.cell_tower,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Display & Hardware Telemetry',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Screen: ${size.width.toInt()}×${size.height.toInt()} dp · Ratio ${telemetry.aspectRatio.toStringAsFixed(2)}:1 · ${telemetry.osName}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 10),
              const Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _Chip(label: 'Oppo F27 ✓'),
                  _Chip(label: 'Oppo A Series ✓'),
                  _Chip(label: 'Vivo ✓'),
                  _Chip(label: 'POCO ✓'),
                  _Chip(label: 'Apple iOS ✓'),
                  _Chip(label: 'Realme ✓'),
                  _Chip(label: 'Redmi ✓'),
                  _Chip(label: 'Windows ✓'),
                ],
              ),
              if (onTapDetail != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      'View detailed telemetry & specs',
                      style: AppFonts.mono.copyWith(
                        fontSize: 11,
                        color: AppColors.crypto,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 10,
                      color: AppColors.crypto,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.divider),
      ),
      child: Text(
        label,
        style: AppFonts.mono.copyWith(
          fontSize: 10,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
