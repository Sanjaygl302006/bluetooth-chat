import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../models/message.dart';
import '../../models/session.dart';
import '../../providers/session_provider.dart';
import '../../widgets/status_pill.dart';
import 'participants_screen.dart';

class ChatScreen extends StatefulWidget {
  final ChatSession session;
  const ChatScreen({super.key, required this.session});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  late Timer _ticker;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = widget.session.remaining;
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
    _inputController.dispose();
    _scrollController.dispose();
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

  Future<void> _send({MessageType type = MessageType.text, String? override}) async {
    final text = (override ?? _inputController.text).trim();
    if (text.isEmpty) return;

    if (override == null) {
      _inputController.clear();
    }
    await context.read<SessionProvider>().sendMessage(text, type: type);

    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showAttachSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ENCRYPTED ATTACHMENT',
                  style: Theme.of(ctx).textTheme.labelSmall),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.description_outlined,
                    color: AppColors.signal),
                title: const Text('Share encrypted document note'),
                subtitle: const Text('Sends an AES-256-GCM tagged file marker'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _send(
                    type: MessageType.file,
                    override: '[File] lecture_notes_encrypted.pdf',
                  );
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.image_outlined, color: AppColors.crypto),
                title: const Text('Share encrypted image marker'),
                subtitle: const Text('Sends an ephemeral image reference'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _send(
                    type: MessageType.image,
                    override: '[Image] whiteboard_capture.png',
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expired = _remaining == Duration.zero;
    final provider = context.watch<SessionProvider>();
    final messages = provider.messages;
    final pendingCount = provider.pendingCount;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.session.name,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: Responsive.adaptiveFontSize(context, 16),
                  ),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              expired ? 'Session expired' : 'Expires in ${_fmt(_remaining)}',
              style: AppFonts.mono.copyWith(
                fontSize: 11,
                color: expired ? AppColors.danger : AppColors.amber,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Center(
              child: ConnectionStatusPill(
                state: expired
                    ? NearbyState.disconnected
                    : NearbyState.authenticated,
              ),
            ),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.group_outlined),
                tooltip: 'Participants',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ParticipantsScreen(session: widget.session),
                  ),
                ),
              ),
              if (pendingCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.amber,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$pendingCount',
                      style: AppFonts.mono.copyWith(
                        fontSize: 9,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: Responsive.maxContentWidth(context),
                  ),
                  child: messages.isEmpty
                      ? Center(
                          child: Text(
                            'No messages yet. Everything sent here is encrypted.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          itemCount: messages.length,
                          itemBuilder: (context, i) => _MessageBubble(
                            message: messages[i],
                          ),
                        ),
                ),
              ),
            ),
            if (expired)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: AppColors.danger.withValues(alpha: 0.12),
                child: Text(
                  'This session has expired. Messages can no longer be sent.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.danger),
                ),
              )
            else
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: Responsive.maxContentWidth(context),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.attach_file,
                              color: AppColors.textMuted),
                          tooltip: 'Attach encrypted item',
                          onPressed: _showAttachSheet,
                        ),
                        Expanded(
                          child: AutofillGroup(
                            child: TextField(
                              controller: _inputController,
                              style: Theme.of(context).textTheme.bodyLarge,
                              decoration: const InputDecoration(
                                hintText: 'Message',
                              ),
                              onSubmitted: (_) => _send(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          icon: const Icon(Icons.arrow_upward),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.signal,
                            foregroundColor: Colors.black,
                          ),
                          onPressed: () => _send(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final me = message.isMe;
    final screenWidth = MediaQuery.of(context).size.width;
    final maxBubbleWidth = min(screenWidth * 0.78, 500.0);

    return Align(
      alignment: me ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: maxBubbleWidth,
        ),
        decoration: BoxDecoration(
          color: me
              ? AppColors.signal.withValues(alpha: 0.16)
              : AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(me ? 14 : 2),
            bottomRight: Radius.circular(me ? 2 : 14),
          ),
          border: Border.all(
            color: me
                ? AppColors.signal.withValues(alpha: 0.3)
                : AppColors.divider,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!me)
              Text(
                message.senderName,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.crypto,
                    ),
              ),
            if (!me) const SizedBox(height: 2),
            Text(message.plaintext,
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 4),
            Text(
              '${message.timestamp.hour.toString().padLeft(2, '0')}:'
              '${message.timestamp.minute.toString().padLeft(2, '0')}',
              style: AppFonts.mono.copyWith(
                fontSize: 10,
                color: AppColors.textFaint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
