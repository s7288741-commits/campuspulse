import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/actions.dart';
import '../../state/session_providers.dart';
import '../models.dart';

/// MOCK ONLY. Stands in for the rest of the room: while a poll is live, the
/// other participants vote one at a time. Delete this widget when the
/// real-time backend supplies genuine votes.
class MockSimulation extends ConsumerStatefulWidget {
  const MockSimulation({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<MockSimulation> createState() => _MockSimulationState();
}

class _MockSimulationState extends ConsumerState<MockSimulation> {
  final _random = Random();
  Timer? _timer;
  Timer? _expiry;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 1300), (_) => _tick());
    // Stands in for the server closing a poll when its timer runs out.
    _expiry = Timer.periodic(const Duration(milliseconds: 400), (_) {
      if (mounted) closeExpiredPolls(ref);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _expiry?.cancel();
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    final me = ref.read(currentParticipantIdProvider);
    for (final poll in ref.read(pollsProvider)) {
      if (poll.status != PollStatus.live) continue;
      // A paused or finished timer stops everyone voting.
      final timer = poll.timer;
      if (timer != null &&
          (timer.isPaused ||
              timer.isExpired(ref.read(serverClockProvider).now()))) {
        continue;
      }
      final waiting = ref
          .read(participantsForRoomProvider(poll.roomId))
          .where((p) => !p.hasVoted && p.id != me)
          .toList();
      if (waiting.isEmpty) continue;
      final voter = waiting[_random.nextInt(waiting.length)];
      // Earlier options are a little more popular, like a real room.
      final index = (pow(_random.nextDouble(), 1.5) * poll.options.length)
          .floor()
          .clamp(0, poll.options.length - 1);
      final option = poll.options[index].id;
      if (!ref
          .read(ballotsProvider.notifier)
          .record(poll.id, voter.id, option)) {
        continue;
      }
      ref.read(pollsProvider.notifier).recordVote(poll.id, option);
      ref.read(participantsProvider.notifier).markVoted(voter.id);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
