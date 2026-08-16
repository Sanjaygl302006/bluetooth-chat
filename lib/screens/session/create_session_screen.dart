import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../models/session.dart';
import 'qr_invite_screen.dart';

class CreateSessionScreen extends StatefulWidget {
  const CreateSessionScreen({super.key});

  @override
  State<CreateSessionScreen> createState() => _CreateSessionScreenState();
}

class _CreateSessionScreenState extends State<CreateSessionScreen> {
  final _nameController = TextEditingController();
  int _durationMinutes = 30;
  int _maxParticipants = AppConstants.participantLimitOptions.first;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _formatDuration(int minutes) {
    if (minutes < 60) return '$minutes min';
    final hours = minutes / 60;
    return hours == hours.roundToDouble()
        ? '${hours.toInt()} hr'
        : '${hours.toStringAsFixed(1)} hr';
  }

  String _generateSessionId() {
    const chars = 'ABCDEF0123456789';
    final rnd = Random.secure();
    final suffix =
        List.generate(6, (_) => chars[rnd.nextInt(chars.length)]).join();
    return 'NXC-$suffix';
  }

  String _generateJoinCode() {
    final rnd = Random.secure();
    return List.generate(6, (_) => rnd.nextInt(10)).join();
  }

  void _createSession() {
    final name = _nameController.text.trim().isEmpty
        ? 'Untitled session'
        : _nameController.text.trim();
    final now = DateTime.now();
    final session = ChatSession(
      sessionId: _generateSessionId(),
      name: name,
      joinCode: _generateJoinCode(),
      createdAt: now,
      expiresAt: now.add(Duration(minutes: _durationMinutes)),
      maxParticipants: _maxParticipants,
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => QrInviteScreen(session: session)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create session')),
      body: SafeArea(
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Session name',
                  style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(height: 8),
              AutofillGroup(
                child: TextField(
                  controller: _nameController,
                  style: Theme.of(context).textTheme.bodyLarge,
                  autofillHints: const [AutofillHints.name],
                  decoration: const InputDecoration(
                    hintText: 'e.g. BCA Computer Science',
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text('Duration', style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(height: 4),
              Text(
                'Sessions cannot exceed ${AppConstants.maxSessionDurationMinutes ~/ 60} hours. '
                'Keys are destroyed and the room closes automatically at expiry.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.sessionDurationsMinutes.map((m) {
                  final selected = m == _durationMinutes;
                  return ChoiceChip(
                    label: Text(_formatDuration(m)),
                    selected: selected,
                    onSelected: (_) => setState(() => _durationMinutes = m),
                    selectedColor: AppColors.signal.withValues(alpha: 0.18),
                    backgroundColor: AppColors.surfaceRaised,
                    labelStyle: TextStyle(
                      color: selected ? AppColors.signal : AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide(
                      color: selected
                          ? AppColors.signal.withValues(alpha: 0.5)
                          : AppColors.divider,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),
              Text('Maximum participants',
                  style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(height: 4),
              Text(
                'Groups above ${AppConstants.testedParticipantCap} rely on '
                'experimental mesh relaying and haven\'t been load-tested yet.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.participantLimitOptions.map((n) {
                  final selected = n == _maxParticipants;
                  final experimental = n > AppConstants.testedParticipantCap;
                  return ChoiceChip(
                    label: Text(experimental ? '$n · mesh' : '$n'),
                    selected: selected,
                    onSelected: (_) => setState(() => _maxParticipants = n),
                    selectedColor: AppColors.crypto.withValues(alpha: 0.18),
                    backgroundColor: AppColors.surfaceRaised,
                    labelStyle: TextStyle(
                      color: selected ? AppColors.crypto : AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide(
                      color: selected
                          ? AppColors.crypto.withValues(alpha: 0.5)
                          : AppColors.divider,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 36),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _createSession,
                  child: const Text('Create session'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
