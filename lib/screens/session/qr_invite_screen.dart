import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../models/session.dart';
import '../../providers/session_provider.dart';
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
  late final String _qrPayload;

  @override
  void initState() {
    super.initState();
    _remaining = widget.session.remaining;
    final providerPayload = context.read<SessionProvider>().qrPayload;
    _qrPayload = providerPayload ??
        jsonEncode({
          'v': AppConstants.protocolVersion,
          'sid': widget.session.sessionId,
          'exp': widget.session.expiresAt.toIso8601String(),
          'pk': 'ephemeral-pubkey-fallback',
          'nonce': DateTime.now().microsecondsSinceEpoch.toRadixString(16),
          'sig': 'signature-fallback',
        });

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final next = widget.session.remaining;
      if (mounted) {
        setState(() => _remaining = next);
      }
      if (next == Duration.zero) {
        _ticker.cancel();
      }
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

  Future<void> _copyValue(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied to clipboard'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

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
                  GestureDetector(
                    onTap: () =>
                        _copyValue('Session ID', widget.session.sessionId),
                    child: SignalChip(
                      label: 'Session ID',
                      value: widget.session.sessionId,
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        _copyValue('Join code', widget.session.joinCode),
                    child: SignalChip(
                      label: 'Join code',
                      value: widget.session.joinCode,
                      accent: AppColors.crypto,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SignalChip(
                label: 'Expires in',
                value: _fmt(_remaining),
                accent: _remaining == Duration.zero
                    ? AppColors.danger
                    : AppColors.amber,
                pulse: _remaining != Duration.zero,
              ),
              const SizedBox(height: 24),
              Text(
                'Anyone who scans this or enters the code must still be '
                'approved by you before they can see any messages. Tap a chip to copy.',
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
