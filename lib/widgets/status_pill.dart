import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

enum NearbyState { discovering, connecting, authenticated, disconnected }

class ConnectionStatusPill extends StatelessWidget {
  final NearbyState state;

  const ConnectionStatusPill({super.key, required this.state});

  (Color, String) get _config => switch (state) {
        NearbyState.discovering => (AppColors.textFaint, 'Discovering'),
        NearbyState.connecting => (AppColors.amber, 'Connecting'),
        NearbyState.authenticated => (AppColors.signal, 'Encrypted'),
        NearbyState.disconnected => (AppColors.danger, 'Disconnected'),
      };

  @override
  Widget build(BuildContext context) {
    final (color, label) = _config;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            state == NearbyState.authenticated
                ? Icons.lock_outline
                : Icons.circle,
            size: state == NearbyState.authenticated ? 13 : 8,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppFonts.mono.copyWith(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
