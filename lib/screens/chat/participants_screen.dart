import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../models/session.dart';

class ParticipantsScreen extends StatelessWidget {
  final ChatSession session;
  const ParticipantsScreen({super.key, required this.session});

  static final _participants = [
    Participant(
      deviceId: 'dev-me',
      displayName: 'You',
      role: ParticipantRole.host,
      status: ParticipantStatus.verified,
      joinedAt: DateTime.now().subtract(const Duration(minutes: 10)),
    ),
    Participant(
      deviceId: 'dev-anita',
      displayName: 'Anita',
      role: ParticipantRole.member,
      status: ParticipantStatus.verified,
      joinedAt: DateTime.now().subtract(const Duration(minutes: 6)),
    ),
    Participant(
      deviceId: 'dev-rahul',
      displayName: 'Rahul',
      role: ParticipantRole.member,
      status: ParticipantStatus.verified,
      joinedAt: DateTime.now().subtract(const Duration(minutes: 4)),
    ),
    Participant(
      deviceId: 'dev-sanjay',
      displayName: 'Sanjay',
      role: ParticipantRole.member,
      status: ParticipantStatus.pending,
      joinedAt: DateTime.now().subtract(const Duration(seconds: 20)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final pending =
        _participants.where((p) => p.status == ParticipantStatus.pending);
    final verified =
        _participants.where((p) => p.status == ParticipantStatus.verified);

    return Scaffold(
      appBar: AppBar(
        title: Text('${_participants.length} in ${session.name}'),
      ),
      body: SafeArea(
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (pending.isNotEmpty) ...[
                Text('PENDING APPROVAL',
                    style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: 8),
                ...pending.map((p) => _PendingTile(participant: p)),
                const SizedBox(height: 20),
              ],
              Text('VERIFIED PARTICIPANTS',
                  style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(height: 8),
              ...verified.map((p) => _ParticipantTile(participant: p)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ParticipantTile extends StatelessWidget {
  final Participant participant;
  const _ParticipantTile({required this.participant});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.surfaceRaised,
          child: Text(
            participant.displayName.substring(0, 1).toUpperCase(),
            style: const TextStyle(color: AppColors.textPrimary),
          ),
        ),
        title: Text(participant.displayName),
        subtitle: Text(
          participant.role == ParticipantRole.host ? 'Host' : 'Member · verified',
        ),
        trailing: const Icon(Icons.verified, color: AppColors.signal, size: 18),
      ),
    );
  }
}

class _PendingTile extends StatelessWidget {
  final Participant participant;
  const _PendingTile({required this.participant});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: AppColors.amber.withValues(alpha: 0.06),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.surfaceRaised,
              child: Text(
                participant.displayName.substring(0, 1).toUpperCase(),
                style: const TextStyle(color: AppColors.textPrimary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(participant.displayName,
                      style: Theme.of(context).textTheme.bodyLarge),
                  Text('Wants to join',
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: AppColors.danger),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.check_circle, color: AppColors.signal),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
