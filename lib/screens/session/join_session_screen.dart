import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/theme/app_theme.dart';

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

  @override
  void dispose() {
    _tabs.dispose();
    for (final c in _digits) {
      c.dispose();
    }
    super.dispose();
  }

  void _handleScan(BarcodeCapture capture) {
    if (capture.barcodes.isEmpty) return;
    final raw = capture.barcodes.first.rawValue;
    if (raw == null) return;
    // Phase 3 wires this into session validation: expiry check, signature
    // check, then a join request sent to the host for approval.
    _showRequestSentSheet(context, source: 'QR invite');
  }

  void _submitCode() {
    final code = _digits.map((c) => c.text).join();
    if (code.length != 6) return;
    _showRequestSentSheet(context, source: 'code $code');
  }

  void _showRequestSentSheet(BuildContext context, {required String source}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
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
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel request'),
            ),
          ],
        ),
      ),
    );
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
          _ScanTab(onDetect: _handleScan),
          _CodeTab(digits: _digits, onSubmit: _submitCode),
        ],
      ),
    );
  }
}

class _ScanTab extends StatelessWidget {
  final void Function(BarcodeCapture) onDetect;
  const _ScanTab({required this.onDetect});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(onDetect: onDetect),
        Center(
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.signal, width: 2),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        Positioned(
          bottom: 32,
          left: 24,
          right: 24,
          child: Text(
            'Point at a BLUETOOTH CHAT invite. The QR only carries join '

            'credentials — never message content.',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}

class _CodeTab extends StatelessWidget {
  final List<TextEditingController> digits;
  final VoidCallback onSubmit;

  const _CodeTab({required this.digits, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Text('6-digit join code', style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 14),
            AutofillGroup(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (i) {
                  return SizedBox(
                    width: 44,
                    child: TextField(
                      controller: digits[i],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      maxLength: 1,
                      style: AppFonts.mono.copyWith(
                        fontSize: 22,
                        color: AppColors.textPrimary,
                      ),
                      decoration: const InputDecoration(counterText: ''),
                      onChanged: (v) {
                        if (v.isNotEmpty && i < 5) {
                          FocusScope.of(context).nextFocus();
                        }
                      },
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: onSubmit,
              child: const Text('Request to join'),
            ),
          ],
        ),
      ),
    );
  }
}
