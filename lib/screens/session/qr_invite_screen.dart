import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../models/session.dart';
import '../../widgets/signal_chip.dart';
import '../chat/chat_screen.dart';

class QrInviteScreen extends StatefulWidget {
  final ChatSession session;

  const QrInviteScreen({super.key, required this.session});

  @override
  State<QrInviteScreen> createState() => _QrInviteScreenState();
}

class _QrInviteScreenState extends State<QrInviteScreen> {
  late Timer _ticker;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = widget.session.remaining;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _remaining = widget.session.remaining);
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  String _fmt(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    final parts = [
      if (h > 0) h.toString().padLeft(2, '0'),
      m.toString().padLeft(2, '0'),
      s.toString().padLeft(2, '0'),
    ];
    return parts.join(':');
  }

  String get _qrPayload => jsonEncode({
        'v': AppConstants.protocolVersion,
        'sid': widget.session.sessionId,
        'exp': widget.session.expiresAt.toIso8601String(),
        'pk': 'ephemeral-pubkey-placeholder',
        'nonce': DateTime.now().microsecondsSinceEpoch.toRadixString(16),
        'sig': 'signature-placeholder',
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.session.name)),
      body: SafeArea(
        child: ResponsiveBody(
          child: Column(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final qrSize = min(constraints.maxWidth * 0.65, 210.0);
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: QrImageView(
                      data: _qrPayload,
                      version: QrVersions.auto,
                      size: qrSize,
                      backgroundColor: Colors.white,
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  SignalChip(
                    label: 'Session ID',
                    value: widget.session.sessionId,
                  ),
                  SignalChip(
                    label: 'Join code',
                    value: widget.session.joinCode,
                    accent: AppColors.crypto,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SignalChip(
                label: 'Expires in',
                value: _fmt(_remaining),
                accent: AppColors.amber,
                pulse: true,
              ),
              const SizedBox(height: 24),
              Text(
                'Anyone who scans this or enters the code must still be '
                'approved by you before they can see any messages.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(session: widget.session),
                      ),
                    );
                  },
                  child: const Text('Enter session'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
