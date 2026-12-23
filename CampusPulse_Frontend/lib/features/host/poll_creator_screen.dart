import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/responsive.dart';
import '../../core/utils/plural.dart';
import '../../core/validation/validators.dart';
import '../../core/widgets/widgets.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models.dart';
import '../../state/actions.dart';
import '../../state/live_session.dart';
import '../../state/session_providers.dart';
import 'host_room_scope.dart';

const _minOptions = 2;

/// Same limit as the server (2-6 options).
const _maxOptions = 6;

class PollCreatorScreen extends StatelessWidget {
  const PollCreatorScreen({super.key, required this.roomId, this.editPollId});
  final String roomId;

  /// A saved poll to edit instead of writing a new one.
  final String? editPollId;

  @override
  Widget build(BuildContext context) => HostRoomScope(
    roomId: roomId,
    builder: (context, room) => room.status == RoomStatus.ended
        ? PageFrame(
            section: AppSection.host,
            roomId: room.id,
            child: FeedbackPanel(
              FeedbackCase.roomEnded,
              actions: [
                PrimaryButton(
                  label: 'Back to room',
                  onPressed: () => context.go(AppRoutes.hostRoom(room.id)),
                ),
              ],
            ),
          )
        : _forPoll(room),
  );

  Widget _forPoll(Room room) {
    final id = editPollId;
    if (id == null) return _Creator(room: room);
    return Consumer(
      builder: (context, ref, _) {
        final saved = ref
            .watch(savedPollsProvider(room.id))
            .where((p) => p.id == id)
            .firstOrNull;
        if (saved != null) {
          return _Creator(key: ValueKey(id), room: room, editing: saved);
        }
        // Started or deleted meanwhile (another tab, or an old link).
        return PageFrame(
          section: AppSection.host,
          roomId: room.id,
          maxWidth: 560,
          child: StatusPanel(
            icon: Icons.edit_off_outlined,
            title: 'This poll can no longer be edited',
            message: 'It has already started, or it was deleted.',
            actions: [
              PrimaryButton(
                label: 'Back to polls',
                onPressed: () => context.go(AppRoutes.hostPolls(room.id)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Creator extends ConsumerStatefulWidget {
  const _Creator({super.key, required this.room, this.editing});
  final Room room;

  /// The saved poll being edited, or null for a new one.
  final Poll? editing;

  @override
  ConsumerState<_Creator> createState() => _CreatorState();
}

class _CreatorState extends ConsumerState<_Creator> {
  final _question = TextEditingController();
  final List<TextEditingController> _options = [
    TextEditingController(),
    TextEditingController(),
  ];
  final List<Key> _keys = [UniqueKey(), UniqueKey()];

  String? _questionError;
  Map<int, String> _optionErrors = {};
  String? _countError;
  bool _loading = false;
  bool _saving = false;

  /// Poll kind (live mode only; demo mode makes single-choice polls).
  PollKind _kind = PollKind.choice;

  /// Quiz: index of the right option.
  int? _correct;
  String? _correctError;
  int _ratingMin = 1;
  int _ratingMax = 5;

  void _pickKind(PollKind k) => setState(() {
    _touched = true;
    _kind = k;
    _correctError = null;
    _optionErrors = {};
    _countError = null;
  });

  bool get _usesOptionFields =>
      _kind != PollKind.rating && _kind != PollKind.wordCloud;
  int? _duration;
  String? _durationError;

  bool get _dirty {
    final e = widget.editing;
    if (e != null) return _question.text != e.question || _touched;
    return _question.text.trim().isNotEmpty ||
        _options.any((c) => c.text.trim().isNotEmpty);
  }

  /// Editing: something other than the question was changed.
  bool _touched = false;

  void _fill(Poll p) {
    _question.text = p.question;
    _kind = p.kind;
    final ms = p.timer?.durationMs;
    _duration = ms == null ? null : ms ~/ 1000;
    if (p.kind == PollKind.rating) {
      _ratingMin = int.tryParse(p.options.first.label) ?? _ratingMin;
      _ratingMax = int.tryParse(p.options.last.label) ?? _ratingMax;
    } else if (p.kind != PollKind.wordCloud) {
      while (_options.length < p.options.length) {
        _options.add(TextEditingController());
        _keys.add(UniqueKey());
      }
      for (var i = 0; i < p.options.length; i++) {
        _options[i].text = p.options[i].label;
      }
      // The right answer of a quiz never leaves the server before the
      // reveal, so it has to be marked again.
      if (p.kind == PollKind.quiz) {
        _correctError = 'Mark the right answer again before you save.';
      }
    }
  }

  @override
  void initState() {
    super.initState();
    final editing = widget.editing;
    if (editing != null) _fill(editing);
    _question.addListener(_changed);
    for (final c in _options) {
      c.addListener(_optionChanged);
    }
  }

  void _changed() => setState(() {});

  void _optionChanged() => setState(() => _touched = true);

  @override
  void dispose() {
    _question.dispose();
    for (final c in _options) {
      c.dispose();
    }
    super.dispose();
  }

  void _addOption([String text = '']) {
    if (_options.length >= _maxOptions) return;
    final c = TextEditingController(text: text)..addListener(_optionChanged);
    setState(() {
      _options.add(c);
      _keys.add(UniqueKey());
      _countError = null;
    });
  }

  void _removeOption(int i) {
    if (_options.length <= _minOptions) return;
    if (_correct != null) {
      _correct = _correct == i
          ? null
          : (_correct! > i ? _correct! - 1 : _correct);
    }
    final c = _options.removeAt(i);
    _keys.removeAt(i);
    setState(() => _optionErrors = {});
    c.dispose();
  }

  void _useExample() {
    _question.text = MockData.templateQuestion;
    while (_options.length < MockData.templateOptions.length) {
      _addOption();
    }
    while (_options.length > MockData.templateOptions.length) {
      _removeOption(_options.length - 1);
    }
    for (var i = 0; i < _options.length; i++) {
      _options[i].text = MockData.templateOptions[i];
    }
    setState(() {
      _questionError = null;
      _optionErrors = {};
      _countError = null;
    });
  }

  Future<void> _cancel() async {
    if (_dirty) {
      final discard = await ConfirmDialogs.cancelPoll(context);
      if (!discard || !mounted) return;
    }
    context.go(
      widget.editing == null
          ? AppRoutes.hostRoom(widget.room.id)
          : AppRoutes.hostPolls(widget.room.id),
    );
  }

  /// The option texts when the form is valid; otherwise shows the errors
  /// and returns null.
  List<String>? _validTexts() {
    if (_durationError != null) {
      setState(() {});
      return null;
    }
    final qOnly = Validators.pollQuestion(_question.text);
    if (!_usesOptionFields) {
      if (qOnly != null) {
        setState(() => _questionError = qOnly);
        return null;
      }
      return const [];
    }
    if (_kind == PollKind.quiz &&
        (_correct == null || _correct! >= _options.length)) {
      setState(() {
        _questionError = qOnly;
        _correctError = 'Tap a letter to mark the right answer.';
      });
      return null;
    }
    final texts = _options.map((c) => c.text).toList();
    final qError = Validators.pollQuestion(_question.text);
    final oErrors = Validators.pollOptionErrors(texts);
    final cError = Validators.optionCount(texts.length);
    if (qError != null || oErrors.isNotEmpty || cError != null) {
      setState(() {
        _questionError = qError;
        _optionErrors = oErrors;
        _countError = cError;
      });
      return null;
    }
    return texts;
  }

  /// Live mode: keeps the poll as a draft for "Next poll" and clears the
  /// form so the host can queue another one. When editing: saves the
  /// changes and returns to the list.
  Future<void> _saveForLater() async {
    if (_loading) return;
    final texts = _validTexts();
    if (texts == null) return;
    final editing = widget.editing;
    setState(() => _saving = true);
    try {
      final live = ref.read(liveSessionProvider);
      final correct = _kind == PollKind.quiz ? _correct : null;
      final ratingMin = _kind == PollKind.rating ? _ratingMin : null;
      final ratingMax = _kind == PollKind.rating ? _ratingMax : null;
      if (editing != null) {
        await live.updateDraft(
          editing,
          question: _question.text,
          options: texts,
          kind: _kind,
          correctOption: correct,
          ratingMin: ratingMin,
          ratingMax: ratingMax,
          durationSeconds: _duration,
        );
        if (mounted) context.go(AppRoutes.hostPolls(widget.room.id));
        return;
      }
      await live.saveDraft(
        roomId: widget.room.id,
        question: _question.text,
        options: texts,
        kind: _kind,
        correctOption: correct,
        ratingMin: ratingMin,
        ratingMax: ratingMax,
        durationSeconds: _duration,
      );
      if (!mounted) return;
      final queued = ref.read(savedPollsProvider(widget.room.id)).length;
      final timer = _duration;
      _question.clear();
      for (final c in _options) {
        c.clear();
      }
      setState(() {
        _saving = false;
        _correct = null;
      });
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            '${timer == null ? 'Saved for later.' : 'Saved for later with '
                      'its ${formatClock(timer * 1000)} timer.'} '
            '${plural(queued, 'poll')} waiting for \u201cNext poll\u201d.',
          ),
        ),
      );
    } on LiveError catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _launch() async {
    if (_loading || _saving) return;
    final texts = _validTexts();
    if (texts == null) return;
    setState(() => _loading = true);
    if (AppConfig.isLive) return _launchLive(texts);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    final poll = launchPoll(
      ref,
      roomId: widget.room.id,
      question: _question.text,
      options: texts.map((t) => t.trim()).toList(),
      durationSeconds: _duration,
    );
    if (poll == null) {
      setState(() => _loading = false);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('This room has ended, so a new poll can\u2019t start.'),
        ),
      );
      return;
    }
    context.go(AppRoutes.hostPoll(widget.room.id, poll.id));
  }

  /// Live mode: the server creates and starts the poll in one step and
  /// closes any poll still running in the room.
  Future<void> _launchLive(List<String> texts) async {
    try {
      final poll = await ref
          .read(liveSessionProvider)
          .launchPoll(
            roomId: widget.room.id,
            question: _question.text,
            options: texts,
            durationSeconds: _duration,
            kind: _kind,
            correctOption: _kind == PollKind.quiz ? _correct : null,
            ratingMin: _kind == PollKind.rating ? _ratingMin : null,
            ratingMax: _kind == PollKind.rating ? _ratingMax : null,
          );
      if (!mounted) return;
      context.go(AppRoutes.hostPoll(widget.room.id, poll.id));
    } on LiveError catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final liveNow = ref
        .watch(pollsProvider)
        .any((p) => p.roomId == room.id && p.status == PollStatus.live);

    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeIn(
          child: Text(
            widget.editing == null ? 'NEW POLL' : 'EDIT SAVED POLL',
            style: AppText.label(color: AppColors.accent, spacing: 4),
          ),
        ),
        const SizedBox(height: 16),
        FadeIn(
          delay: const Duration(milliseconds: 80),
          child: Text('Ask the room', style: AppText.headline(context)),
        ),
        const SizedBox(height: 28),
        FadeIn(
          delay: const Duration(milliseconds: 160),
          child: GlassCard(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GTextField(
                  label: 'Question',
                  hint: 'What would you like to ask?',
                  controller: _question,
                  maxLines: 2,
                  maxLength: 200,
                  autofocus: true,
                  errorText: _questionError,
                  onChanged: (_) {
                    if (_questionError != null) {
                      setState(() => _questionError = null);
                    }
                  },
                ),
                if (AppConfig.isLive) ...[
                  const SizedBox(height: 26),
                  Text(
                    'POLL TYPE',
                    style: AppText.label(
                      size: 11.5,
                      color: AppColors.textMuted,
                      spacing: 2.8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final k in PollKind.values)
                        // One type at a time: announced as radio buttons.
                        Semantics(
                          inMutuallyExclusiveGroup: true,
                          checked: _kind == k,
                          label: k.label,
                          onTap: _loading || _saving
                              ? null
                              : () => _pickKind(k),
                          excludeSemantics: true,
                          child: ChoiceChip(
                            label: Text(k.label),
                            selected: _kind == k,
                            onSelected: _loading || _saving
                                ? null
                                : (_) => _pickKind(k),
                          ),
                        ),
                    ],
                  ),
                ],
                if (_kind == PollKind.rating) ...[
                  const SizedBox(height: 26),
                  _ScaleFields(
                    min: _ratingMin,
                    max: _ratingMax,
                    onChanged: (min, max) => setState(() {
                      _touched = true;
                      _ratingMin = min;
                      _ratingMax = max;
                    }),
                  ),
                ],
                if (_kind == PollKind.wordCloud) ...[
                  const SizedBox(height: 22),
                  Text(
                    'People answer with a word or a short phrase (up to 3 '
                    'words). Matching answers are counted together.',
                    style: AppText.body(),
                  ),
                ],
                if (_usesOptionFields) ...[
                  const SizedBox(height: 26),
                  Text(
                    'ANSWER OPTIONS',
                    style: AppText.label(
                      size: 11.5,
                      color: AppColors.textMuted,
                      spacing: 2.8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_kind == PollKind.quiz)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _correctError ??
                            'Tap a letter to mark the right answer. Nobody sees '
                                'it until you reveal the results.',
                        style: AppText.caption(
                          color: _correctError != null
                              ? AppColors.danger
                              : AppColors.textMuted,
                        ),
                      ),
                    ),
                  for (var i = 0; i < _options.length; i++)
                    Padding(
                      key: _keys[i],
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Semantics(
                              button: _kind == PollKind.quiz,
                              selected: _kind == PollKind.quiz && _correct == i,
                              label: _kind == PollKind.quiz
                                  ? 'Mark option ${optionLetter(i)} as the right '
                                        'answer'
                                  : null,
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: _kind != PollKind.quiz
                                    ? null
                                    : () => setState(() {
                                        _touched = true;
                                        _correct = i;
                                        _correctError = null;
                                      }),
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color:
                                        _kind == PollKind.quiz && _correct == i
                                        ? AppColors.accent
                                        : Colors.white.withValues(alpha: 0.08),
                                  ),
                                  child: _kind == PollKind.quiz && _correct == i
                                      ? const Icon(
                                          Icons.check_rounded,
                                          size: 18,
                                          color: AppColors.navy,
                                        )
                                      : Text(
                                          optionLetter(i),
                                          style: AppText.label(
                                            size: 13,
                                            color: AppColors.textMuted,
                                            spacing: 0,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GTextField(
                              controller: _options[i],
                              hint: 'Option ${optionLetter(i)}',
                              maxLength: 80,
                              errorText: _optionErrors[i],
                              textInputAction: i == _options.length - 1
                                  ? TextInputAction.done
                                  : TextInputAction.next,
                              onChanged: (_) {
                                if (_optionErrors.containsKey(i)) {
                                  setState(
                                    () =>
                                        _optionErrors = {..._optionErrors}
                                          ..remove(i),
                                  );
                                }
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: IconButton(
                              tooltip: _options.length <= _minOptions
                                  ? 'A poll needs at least $_minOptions options'
                                  : 'Remove option',
                              onPressed: _options.length <= _minOptions
                                  ? null
                                  : () => _removeOption(i),
                              icon: const Icon(Icons.close_rounded),
                              color: AppColors.textMuted,
                              disabledColor: AppColors.textMuted.withValues(
                                alpha: 0.25,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_countError != null) ...[
                    InlineBanner(
                      message: _countError!,
                      tone: FeedbackTone.error,
                    ),
                    const SizedBox(height: 12),
                  ],
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      SecondaryButton(
                        label: 'Add option',
                        icon: Icons.add_rounded,
                        compact: true,
                        onPressed: _options.length >= _maxOptions
                            ? null
                            : _addOption,
                      ),
                      GhostButton(
                        label: 'Use an example',
                        icon: Icons.auto_awesome_rounded,
                        compact: true,
                        onPressed: _useExample,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        FadeIn(
          delay: const Duration(milliseconds: 200),
          child: GlassCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader('Voting timer'),
                DurationPicker(
                  initialSeconds: _duration,
                  onChanged: (seconds, error) => setState(() {
                    _touched = true;
                    _duration = seconds;
                    _durationError = error;
                  }),
                ),
              ],
            ),
          ),
        ),
        if (liveNow && widget.editing == null) ...[
          const SizedBox(height: 16),
          const InlineBanner(
            message:
                'A poll is live right now. Launching this one will end it.',
          ),
        ],
        const SizedBox(height: 24),
        FadeIn(
          delay: const Duration(milliseconds: 240),
          child: Wrap(
            spacing: 14,
            runSpacing: 12,
            children: [
              if (widget.editing != null)
                PrimaryButton(
                  label: 'Save changes',
                  icon: Icons.check_rounded,
                  loading: _saving,
                  onPressed: _saveForLater,
                )
              else
                PrimaryButton(
                  label: 'Launch poll',
                  icon: Icons.bolt_rounded,
                  loading: _loading,
                  onPressed: _saving ? null : _launch,
                ),
              if (AppConfig.isLive && widget.editing == null)
                SecondaryButton(
                  label: 'Save for later',
                  icon: Icons.playlist_add_rounded,
                  loading: _saving,
                  onPressed: _loading ? null : _saveForLater,
                ),
              GhostButton(
                label: 'Cancel',
                onPressed: _loading || _saving ? null : _cancel,
              ),
            ],
          ),
        ),
      ],
    );

    final preview = Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'WHAT PARTICIPANTS SEE',
          style: AppText.label(
            size: 11.5,
            color: AppColors.textMuted,
            spacing: 2.8,
          ),
        ),
        const SizedBox(height: 18),
        PollPreview(
          roomName: room.name,
          question: _question.text,
          options: switch (_kind) {
            PollKind.rating => [
              for (var v = _ratingMin; v <= _ratingMax; v++) '$v',
            ],
            PollKind.wordCloud => const ['A word or a short phrase'],
            _ => [for (final c in _options) c.text],
          },
          durationSeconds: _duration,
        ),
      ],
    );

    return PageFrame(
      section: AppSection.host,
      roomId: room.id,
      showBack: true,
      onBack: _cancel,
      child: Padding(
        padding: const EdgeInsets.only(top: 36),
        child: context.isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: form),
                  const SizedBox(width: 56),
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: preview,
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [form, const SizedBox(height: 48), preview],
              ),
      ),
    );
  }
}

/// Rating scale ends: from 0 or 1 up to 2-10.
class _ScaleFields extends StatelessWidget {
  const _ScaleFields({
    required this.min,
    required this.max,
    required this.onChanged,
  });
  final int min;
  final int max;
  final void Function(int min, int max) onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 18,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Scale from', style: AppText.body()),
        DropdownButton<int>(
          value: min,
          items: [
            for (final v in [0, 1])
              DropdownMenuItem(value: v, child: Text('$v')),
          ],
          onChanged: (v) => onChanged(v ?? min, max),
        ),
        Text('to', style: AppText.body()),
        DropdownButton<int>(
          value: max,
          items: [
            for (var v = 2; v <= 10; v++)
              DropdownMenuItem(value: v, child: Text('$v')),
          ],
          onChanged: (v) => onChanged(min, v ?? max),
        ),
      ],
    );
  }
}
