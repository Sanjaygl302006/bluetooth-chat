import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../providers/session_provider.dart';

class JoinSessionScreen extends StatefulWidget {
  const JoinSessionScreen({super.key});

  @override
  State<JoinSessionScreen> createState() => _JoinSessionScreenState();
}

class _JoinSessionScreenState extends State<JoinSessionScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  final List<TextEditingController> _digits =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  MobileScannerController? _scannerController;
  bool _hasScanned = false;

  bool get _isCameraSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    if (_isCameraSupported) {
      _scannerController = MobileScannerController();
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    _scannerController?.dispose();
    for (final c in _digits) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _handleScan(BarcodeCapture capture) {
    if (_hasScanned || capture.barcodes.isEmpty) return;
    final raw = capture.barcodes.first.rawValue;
    if (raw == null || raw.isEmpty) return;

    _hasScanned = true;
    _processQrPayload(raw);
  }

  void _processQrPayload(String raw) {
    final error = context.read<SessionProvider>().validateQrInvite(raw);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColors.danger,
        ),
      );
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) _hasScanned = false;
      });
      return;
    }

    _showRequestSentSheet(context, source: 'QR invite');
  }

  void _submitCode() {
    final code = _digits.map((c) => c.text).join();
    if (code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter all 6 digits.')),
      );
      return;
    }
    _showRequestSentSheet(context, source: 'code $code');
  }

  Future<void> _pasteQrDialog() async {
    final controller = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Paste QR Invite JSON'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          style: AppFonts.mono.copyWith(fontSize: 12),
          decoration: const InputDecoration(
            hintText: '{"v":"v0.1","sid":"NXC-..."}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Validate'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (raw != null && raw.isNotEmpty && mounted) {
      _processQrPayload(raw);
    }
  }

  Future<void> _showRequestSentSheet(
    BuildContext context, {
    required String source,
  }) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.hourglass_top, color: AppColors.amber, size: 32),
              const SizedBox(height: 14),
              Text('Waiting for host approval',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                'Request sent via $source. You\'ll be let in once the host '
                'accepts — nothing is visible until then.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel request'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted) {
      _hasScanned = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Join session'),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AppColors.signal,
          labelColor: AppColors.textPrimary,
          unselectedLabelColor: AppColors.textMuted,
          tabs: const [
            Tab(text: 'Scan QR'),
            Tab(text: 'Enter code'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _ScanTab(
            isCameraSupported: _isCameraSupported,
            controller: _scannerController,
            onDetect: _handleScan,
            onPasteFallback: _pasteQrDialog,
          ),
          _CodeTab(
            digits: _digits,
            focusNodes: _focusNodes,
            onSubmit: _submitCode,
          ),
        ],
      ),
    );
  }
}

class _ScanTab extends StatelessWidget {
  final bool isCameraSupported;
  final MobileScannerController? controller;
  final void Function(BarcodeCapture) onDetect;
  final VoidCallback onPasteFallback;

  const _ScanTab({
    required this.isCameraSupported,
    required this.controller,
    required this.onDetect,
    required this.onPasteFallback,
  });

  @override
  Widget build(BuildContext context) {
    if (!isCameraSupported || controller == null) {
      return SafeArea(
        child: ResponsiveBody(
          child: Column(
            children: [
              const SizedBox(height: 32),
              const Icon(Icons.qr_code_2, size: 64, color: AppColors.crypto),
              const SizedBox(height: 16),
              Text(
                'Camera QR scanning is available on Android & iOS.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'On desktop or web, switch to the "Enter code" tab or paste a QR invite payload below.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: onPasteFallback,
                icon: const Icon(Icons.paste),
                label: const Text('Paste QR invite payload'),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final boxSize = min(constraints.maxWidth * 0.65, 250.0);
        return Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(controller: controller, onDetect: onDetect),
            Center(
              child: Container(
                width: boxSize,
                height: boxSize,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.signal, width: 2),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            Positioned(
              bottom: 24,
              left: 20,
              right: 20,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Text(
                  'Point at a BLUETOOTH CHAT invite. The QR only carries join '
                  'credentials — never message content.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.textPrimary, fontSize: 12),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CodeTab extends StatelessWidget {
  final List<TextEditingController> digits;
  final List<FocusNode> focusNodes;
  final VoidCallback onSubmit;

  const _CodeTab({
    required this.digits,
    required this.focusNodes,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ResponsiveBody(
        child: Column(
          children: [
            const SizedBox(height: 10),
            Text('6-digit join code',
                style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final availableWidth = constraints.maxWidth;
                const spacing = 6.0;
                final boxWidth =
                    ((availableWidth - (spacing * 5)) / 6).clamp(32.0, 52.0);

                return AutofillGroup(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(6, (i) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: SizedBox(
                          width: boxWidth,
                          child: TextField(
                            controller: digits[i],
                            focusNode: focusNodes[i],
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            autofillHints: const [AutofillHints.oneTimeCode],
                            maxLength: 1,
                            style: AppFonts.mono.copyWith(
                              fontSize: boxWidth * 0.45,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: const InputDecoration(
                              counterText: '',
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 12),
                            ),
                            onChanged: (v) {
                              if (v.isNotEmpty && i < 5) {
                                focusNodes[i + 1].requestFocus();
                              } else if (v.isEmpty && i > 0) {
                                focusNodes[i - 1].requestFocus();
                              }
                            },
                            onSubmitted: (_) {
                              if (i == 5) onSubmit();
                            },
                          ),
                        ),
                      );
                    }),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onSubmit,
                child: const Text('Request to join'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
