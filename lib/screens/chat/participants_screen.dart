import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../models/session.dart';
import '../../providers/session_provider.dart';

class ParticipantsScreen extends StatelessWidget {
  final ChatSession session;
  const ParticipantsScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SessionProvider>();
    final participants = provider.participants;

    final pending = participants
        .where((p) => p.status == ParticipantStatus.pending)
        .toList();
    final verified = participants
        .where((p) => p.status == ParticipantStatus.verified)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('${participants.length} in ${session.name}'),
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
                ...pending.map(
                  (p) => _PendingTile(
                    participant: p,
                    onApprove: () {
                      provider.approveParticipant(p.deviceId);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${p.displayName} approved'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    onReject: () {
                      provider.rejectParticipant(p.deviceId);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${p.displayName} declined'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
              ],
              Text('VERIFIED PARTICIPANTS',
                  style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(height: 8),
              if (verified.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'No verified participants in this session.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              else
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
          participant.role == ParticipantRole.host
              ? 'Host'
              : 'Member · verified',
        ),
        trailing: const Icon(Icons.verified, color: AppColors.signal, size: 18),
      ),
    );
  }
}

class _PendingTile extends StatelessWidget {
  final Participant participant;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _PendingTile({
    required this.participant,
    required this.onApprove,
    required this.onReject,
  });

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
              tooltip: 'Decline',
              onPressed: onReject,
            ),
            IconButton(
              icon: const Icon(Icons.check_circle, color: AppColors.signal),
              tooltip: 'Approve',
              onPressed: onApprove,
            ),
          ],
        ),
      ),
    );
  }
}
