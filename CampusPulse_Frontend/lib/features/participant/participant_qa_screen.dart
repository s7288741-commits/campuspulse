import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/validation/validators.dart';
import '../../core/widgets/live_feedback.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models.dart';
import '../../domain/qa.dart';
import '../../state/actions.dart';
import '../../state/live_session.dart';
import '../../state/qa_providers.dart';
import 'participant_scope.dart';
import '../../core/utils/plural.dart';

/// Participant Q&A: ask, see approved questions, upvote.
class ParticipantQaScreen extends ConsumerWidget {
  const ParticipantQaScreen({super.key, required this.roomId});
  final String roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ParticipantScope(
      roomId: roomId,
      redirectIfEnded: false,
      builder: (context, room, me) => _Qa(room: room, me: me!),
    );
  }
}

class _Qa extends ConsumerStatefulWidget {
  const _Qa({required this.room, required this.me});
  final Room room;
  final Participant me;

  @override
  ConsumerState<_Qa> createState() => _QaState();
}

class _QaState extends ConsumerState<_Qa> {
  final _text = TextEditingController();
  String? _error;
  bool _sending = false;
  bool _sent = false;
  QuestionSort _sort = QuestionSort.mostUpvoted;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending) return;
    final invalid = Validators.question(_text.text);
    if (invalid != null) {
      setState(() {
        _error = invalid;
        _sent = false;
      });
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
      _sent = false;
    });
    QuestionSubmitResult? result;
    if (AppConfig.isLive) {
      try {
        result = await ref
            .read(liveSessionProvider)
            .submitQuestion(widget.room.id, _text.text);
      } on LiveError catch (e) {
        if (!mounted) return;
        setState(() {
          _sending = false;
          _error = e.message;
        });
        return;
      }
      if (!mounted) return;
    } else {
      // Stand-in for the network round trip.
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      result = submitQuestion(
        ref,
        roomId: widget.room.id,
        me: widget.me,
        text: _text.text,
      );
    }
    setState(() {
      _sending = false;
      switch (result) {
        case QuestionSubmitResult.accepted:
          _text.clear();
          _sent = true;
        case QuestionSubmitResult.duplicate:
          _error = 'This question was already asked. Upvote it below instead.';
        case QuestionSubmitResult.tooManyPending:
          _error =
              'You have ${plural(QuestionsNotifier.maxPendingPerPerson, 'question')} waiting for review. Please wait for the host.';
        case QuestionSubmitResult.invalid:
          _error = 'That question can\u2019t be sent. Please check the text.';
        case null:
          _error = 'This room has ended, so questions are closed.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final me = widget.me;
    final ended = room.status == RoomStatus.ended;
    final all = ref.watch(roomQuestionsProvider(room.id));
    final mine = [
      for (final q in all)
        if (q.authorId == me.id) q,
    ];
    final publicList = sortQuestions(
      ref.watch(publicQuestionsProvider(room.id)),
      _sort,
    );
    final hasPendingMine = mine.any((q) => q.status == QuestionStatus.pending);

    return ParticipantFrame(
      room: room,
      me: me,
      child: Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ParticipantTabs(roomId: room.id, current: 'qa'),
            LivePollNotice(roomId: room.id),
            const SizedBox(height: 24),
            Text('Ask the host', style: AppText.headlineSm(context)),
            const SizedBox(height: 8),
            Text(
              'The host reviews every question before the room sees it.',
              style: AppText.body(),
            ),
            const SizedBox(height: 20),
            if (ended)
              const InlineBanner(
                message: 'This room has ended. Questions are read-only.',
              )
            else
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GTextField(
                      controller: _text,
                      hint: 'What would you like to ask?',
                      maxLength: 200,
                      maxLines: 3,
                      errorText: _error,
                      textInputAction: TextInputAction.newline,
                      onChanged: (_) {
                        if (_error != null || _sent) {
                          setState(() {
                            _error = null;
                            _sent = false;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    PrimaryButton(
                      label: 'Send question',
                      icon: Icons.send_rounded,
                      expand: true,
                      loading: _sending,
                      onPressed: _submit,
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      child: _sent
                          ? Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: InlineBanner(
                                message: 'Sent. The host will review it before others can see it.',
                                tone: FeedbackTone.success,
                                icon: Icons.check_circle_outline_rounded,
                              ),
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                  ],
                ),
              ),
            if (mine.isNotEmpty) ...[
              const SizedBox(height: 32),
              Text(
                'YOUR QUESTIONS',
                style: AppText.label(
                  color: AppColors.textMuted,
                  size: 11,
                  spacing: 2.6,
                ),
              ),
              const SizedBox(height: 14),
              for (final q in mine)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: QuestionCard(
                    question: q,
                    byYou: true,
                    statusLabel: switch (q.status) {
                      QuestionStatus.pending => 'In review',
                      QuestionStatus.approved => 'Shown to the room',
                      QuestionStatus.answered => 'Answered',
                      QuestionStatus.rejected => 'Not shown',
                      QuestionStatus.hidden => 'Hidden by host',
                    },
                  ),
                ),
            ],
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'FROM THE ROOM',
                    style: AppText.label(
                      color: AppColors.textMuted,
                      size: 11,
                      spacing: 2.6,
                    ),
                  ),
                ),
                _SortChips(
                  value: _sort,
                  onChanged: (s) => setState(() => _sort = s),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (publicList.isEmpty)
              const EmptyState(
                icon: Icons.forum_outlined,
                title: 'No questions yet',
                message: 'Approved questions from the room will appear here.',
                compact: true,
              )
            else
              for (final q in publicList)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: QuestionCard(
                    question: q,
                    showStatus: q.status == QuestionStatus.answered,
                    byYou: q.authorId == me.id,
                    upvote: UpvoteButton(
                      count: q.upvotes,
                      upvoted: q.upvotedBy(me.id),
                      onPressed:
                          ended || q.authorId == me.id || q.upvotedBy(me.id)
                          ? null
                          : AppConfig.isLive
                          ? () => runLive(
                              context,
                              (live) => live.upvoteQuestion(q),
                              ref: ref,
                            )
                          : () => upvoteQuestion(ref, q, me),
                    ),
                  ),
                ),
            const SizedBox(height: 24),
            DemoControls(
              children: [
                SecondaryButton(
                  label: 'Approve my questions',
                  icon: Icons.check_rounded,
                  compact: true,
                  onPressed: hasPendingMine && !ended
                      ? () {
                          for (final q in mine) {
                            if (q.status == QuestionStatus.pending) {
                              moderateQuestion(
                                ref,
                                q,
                                ModerationAction.approve,
                              );
                            }
                          }
                        }
                      : null,
                ),
                GhostButton(
                  label: 'Back to room',
                  compact: true,
                  onPressed: () =>
                      context.go(AppRoutes.participantWaiting(room.id)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SortChips extends StatelessWidget {
  const _SortChips({required this.value, required this.onChanged});
  final QuestionSort value;
  final ValueChanged<QuestionSort> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, QuestionSort s) {
      final on = value == s;
      return InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: () => onChanged(s),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            label,
            style: AppText.sans(
              12.5,
              color: on ? AppColors.accentLight : AppColors.textMuted,
              weight: on ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        chip('Top', QuestionSort.mostUpvoted),
        chip('New', QuestionSort.newest),
      ],
    );
  }
}
