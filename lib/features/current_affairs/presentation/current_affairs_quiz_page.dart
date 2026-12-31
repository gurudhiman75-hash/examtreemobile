part of 'current_affairs_screen.dart';

const _quizGreen = Color(0xFF0B5D4B);
const _quizRed = Color(0xFF9B1C1C);
const _quizSkipped = Color(0xFFC9D2DF);

/// Answer value stored for a question the reader chose to skip.
const _skippedAnswer = -1;

/// One question at a time, with the answer and explanation shown straight
/// after each pick, then a results review at the end.
class _QuizPage extends ConsumerStatefulWidget {
  const _QuizPage({required this.quizId});

  final String quizId;

  @override
  ConsumerState<_QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends ConsumerState<_QuizPage> {
  int _index = 0;
  bool _finished = false;

  /// Question index -> picked option index, or [_skippedAnswer].
  final Map<int, int> _answers = {};

  void _answer(int question, int option) =>
      setState(() => _answers[question] = option);

  void _next(int total) {
    setState(() {
      if (_index + 1 >= total) {
        _finished = true;
      } else {
        _index++;
      }
    });
  }

  void _retry() => setState(() {
    _answers.clear();
    _index = 0;
    _finished = false;
  });

  @override
  Widget build(BuildContext context) {
    final quizAsync = ref.watch(currentAffairsQuizProvider(widget.quizId));
    return Scaffold(
      key: const Key('current-affairs-quiz-page'),
      appBar: AppBar(
        title: const Text('Daily quiz'),
        actions: const [
          _ReadingSizeButton(),
          SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: SafeArea(
        child: quizAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => NetworkFailureView(
            error: error,
            fallbackTitle: context.l10n.caUnableToLoadCurrentAffairs,
            onRetry: () =>
                ref.invalidate(currentAffairsQuizProvider(widget.quizId)),
          ),
          data: (questions) {
            if (questions.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: _Note(
                  title: 'No quiz for this day',
                  body:
                      'The quiz appears here when questions are published with the day\'s stories.',
                ),
              );
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                final gutter = ((constraints.maxWidth - 720) / 2)
                    .clamp(16.0, double.infinity)
                    .toDouble();
                return ListView(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    AppSpacing.sm,
                    gutter,
                    AppSpacing.xxl,
                  ),
                  children: [
                    _ReadingCard(
                      child: _finished
                          ? _QuizResults(
                              questions: questions,
                              answers: _answers,
                              onRetry: _retry,
                            )
                          : _QuizQuestionView(
                              questions: questions,
                              index: _index,
                              answers: _answers,
                              onAnswer: _answer,
                              onNext: () => _next(questions.length),
                            ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _QuizProgress extends StatelessWidget {
  const _QuizProgress({
    required this.questions,
    required this.answers,
    required this.current,
  });

  final List<QuizQuestion> questions;
  final Map<int, int> answers;
  final int current;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < questions.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: switch (answers[i]) {
                    null => i == current ? _navy : const Color(0xFFE4E9F1),
                    _skippedAnswer => _quizSkipped,
                    final picked =>
                      picked == questions[i].answer ? _quizGreen : _quizRed,
                  },
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuizQuestionView extends StatelessWidget {
  const _QuizQuestionView({
    required this.questions,
    required this.index,
    required this.answers,
    required this.onAnswer,
    required this.onNext,
  });

  final List<QuizQuestion> questions;
  final int index;
  final Map<int, int> answers;
  final void Function(int question, int option) onAnswer;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = questions[index];
    final picked = answers[index];
    final answered = picked != null;
    final skipped = picked == _skippedAnswer;
    final correct = answered && picked == q.answer;
    final last = index == questions.length - 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _QuizProgress(questions: questions, answers: answers, current: index),
        const SizedBox(height: 12),
        Text(
          'Question ${index + 1} of ${questions.length}',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: .6,
            color: _muted,
          ),
        ),
        if (q.from.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F4F9),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'From: ${q.from}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _muted,
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          q.question,
          style: theme.textTheme.titleMedium?.copyWith(
            color: _ink,
            fontWeight: FontWeight.w800,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < q.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _OptionTile(
              key: Key('quiz-${q.number}-option-$i'),
              letter: String.fromCharCode(65 + i),
              text: q.options[i],
              state: !answered
                  ? _OptionState.idle
                  : i == q.answer
                  ? _OptionState.correct
                  : i == picked
                  ? _OptionState.wrong
                  : _OptionState.idle,
              onTap: answered ? null : () => onAnswer(index, i),
            ),
          ),
        if (!answered)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const Key('quiz-skip'),
              onPressed: () => onAnswer(index, _skippedAnswer),
              child: const Text('Not sure? Skip'),
            ),
          )
        else ...[
          const SizedBox(height: 4),
          Container(
            key: const Key('quiz-feedback'),
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: correct
                  ? const Color(0xFFEAF8F2)
                  : skipped
                  ? const Color(0xFFF1F4F9)
                  : const Color(0xFFFDECEC),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  correct
                      ? 'That\'s right'
                      : skipped
                      ? 'Skipped'
                      : 'Not quite',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: correct
                        ? _quizGreen
                        : skipped
                        ? _muted
                        : _quizRed,
                  ),
                ),
                if (q.explanation.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    q.explanation,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: _ink,
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            key: const Key('quiz-next'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              backgroundColor: _navy,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: onNext,
            child: Text(last ? 'See results' : 'Next question'),
          ),
        ],
      ],
    );
  }
}

class _QuizResults extends StatelessWidget {
  const _QuizResults({
    required this.questions,
    required this.answers,
    required this.onRetry,
  });

  final List<QuizQuestion> questions;
  final Map<int, int> answers;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var score = 0;
    for (var i = 0; i < questions.length; i++) {
      if (answers[i] == questions[i].answer) score++;
    }
    return Column(
      key: const Key('quiz-results'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _QuizProgress(questions: questions, answers: answers, current: -1),
        const SizedBox(height: 16),
        Text(
          '$score of ${questions.length} correct',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: _ink,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Review each question, then read the stories again if needed.',
          style: theme.textTheme.bodyMedium?.copyWith(color: _muted),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < questions.length; i++) ...[
          _ReviewRow(question: questions[i], index: i, picked: answers[i]),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 8),
        FilledButton(
          key: const Key('quiz-retry'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            backgroundColor: _navy,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: onRetry,
          child: const Text('Try again'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          key: const Key('quiz-back'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            foregroundColor: _navy,
            side: const BorderSide(color: _navy, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: () => Navigator.of(context).maybePop(),
          child: const Text('Back to stories'),
        ),
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.question,
    required this.index,
    required this.picked,
  });

  final QuizQuestion question;
  final int index;
  final int? picked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final correct = picked == question.answer;
    final skipped = picked == null || picked == _skippedAnswer;
    final (icon, color, status) = correct
        ? (Icons.check_circle_rounded, _quizGreen, 'Correct')
        : skipped
        ? (Icons.remove_circle_outline_rounded, _muted, 'Skipped')
        : (Icons.cancel_rounded, _quizRed, 'Incorrect');
    final answerText =
        question.answer >= 0 && question.answer < question.options.length
        ? question.options[question.answer]
        : '';
    return Semantics(
      container: true,
      label: 'Question ${index + 1}, $status',
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE4E9F1)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(child: Icon(icon, color: color, size: 22)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question.question,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: _ink,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                  if (answerText.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Answer: $answerText',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: _muted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
