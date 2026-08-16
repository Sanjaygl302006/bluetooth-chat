import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../models/message.dart';
import '../../models/session.dart';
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
  late Timer _ticker;
  late Duration _remaining;

  final List<ChatMessage> _messages = [
    ChatMessage(
      messageId: '1',
      senderDeviceId: 'dev-anita',
      senderName: 'Anita',
      isMe: false,
      timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
      plaintext: 'Joined — can everyone see this?',
    ),
    ChatMessage(
      messageId: '2',
      senderDeviceId: 'dev-me',
      senderName: 'You',
      isMe: true,
      timestamp: DateTime.now().subtract(const Duration(minutes: 3)),
      plaintext: 'Loud and clear 👋',
    ),
    ChatMessage(
      messageId: '3',
      senderDeviceId: 'dev-rahul',
      senderName: 'Rahul',
      isMe: false,
      timestamp: DateTime.now().subtract(const Duration(minutes: 1)),
      plaintext: 'Notes from today\'s lecture, sharing the PDF after this.',
    ),
  ];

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
    _inputController.dispose();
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

  void _send() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(ChatMessage(
        messageId: DateTime.now().microsecondsSinceEpoch.toString(),
        senderDeviceId: 'dev-me',
        senderName: 'You',
        isMe: true,
        timestamp: DateTime.now(),
        plaintext: text,
        state: DeliveryState.sent,
      ));
      _inputController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final expired = _remaining == Duration.zero;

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
          const Padding(
            padding: EdgeInsets.only(right: 4),
            child: Center(
              child: ConnectionStatusPill(state: NearbyState.authenticated),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.group_outlined),
            tooltip: 'Participants',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ParticipantsScreen(session: widget.session),
              ),
            ),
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
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    itemCount: _messages.length,
                    itemBuilder: (context, i) => _MessageBubble(
                      message: _messages[i],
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
                          onPressed: () {},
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
                          onPressed: _send,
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
            Text(message.plaintext, style: Theme.of(context).textTheme.bodyLarge),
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
