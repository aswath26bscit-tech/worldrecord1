import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class _QuizQuestion {
  const _QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class SafetyAwarenessQuizCard extends StatefulWidget {
  const SafetyAwarenessQuizCard({super.key});

  @override
  State<SafetyAwarenessQuizCard> createState() =>
      _SafetyAwarenessQuizCardState();
}

class _SafetyAwarenessQuizCardState extends State<SafetyAwarenessQuizCard> {
  static const _questions = [
    _QuizQuestion(
      question: 'Which exit should you use when a fire alarm sounds on Floor 3?',
      options: [
        'Central passenger elevator',
        'Nearest fire stairwell following green EXIT signs',
        'Wait inside the server room until called',
      ],
      correctIndex: 1,
      explanation:
          'Never use elevators during a fire alarm. Always take the nearest designated fire stairwell.',
    ),
    _QuizQuestion(
      question: 'What does the "A" stand for in the P.A.S.S. extinguisher method?',
      options: [
        'Alert the lobby desk',
        'Aim the nozzle low at the base of the fire',
        'Always stand 1 foot from the flame',
      ],
      correctIndex: 1,
      explanation:
          'P.A.S.S. stands for Pull the pin, Aim low at the base, Squeeze the lever, and Sweep side to side.',
    ),
    _QuizQuestion(
      question: 'What should you do when closing an office door as you evacuate?',
      options: [
        'Leave it wide open for airflow',
        'Close it firmly without locking it',
        'Block it with a chair',
      ],
      correctIndex: 1,
      explanation:
          'Closing doors without locking slows smoke and fire spread while keeping rooms accessible to responders.',
    ),
    _QuizQuestion(
      question: 'During an earthquake, what is the safest immediate action?',
      options: [
        'Drop, Cover, and Hold On away from glass',
        'Run down the stairs while the floor shakes',
        'Stand beneath a hanging light fixture',
      ],
      correctIndex: 0,
      explanation:
          'Drop under sturdy cover, protect your head and neck, and evacuate only after shaking stops.',
    ),
    _QuizQuestion(
      question: 'How far clear of building glass should you stand at the assembly zone?',
      options: [
        'Right beside the main lobby door',
        'At least 50 meters away keeping fire lanes clear',
        'Inside the basement parking bay',
      ],
      correctIndex: 1,
      explanation:
          'Staying 50 m clear protects you from falling glass and leaves fire truck lanes unobstructed.',
    ),
    _QuizQuestion(
      question: 'What is the unified national emergency dispatch number in this guide?',
      options: [
        '112',
        '1805',
        '2208',
      ],
      correctIndex: 0,
      explanation:
          '112 connects to unified emergency dispatch (fire, police, ambulance) 24/7.',
    ),
  ];

  int _currentIndex = 0;
  int? _selectedOption;
  int _score = 0;
  bool _finished = false;

  void _selectOption(int index) {
    if (_selectedOption != null) return;
    setState(() {
      _selectedOption = index;
      if (index == _questions[_currentIndex].correctIndex) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      if (_currentIndex < _questions.length - 1) {
        _currentIndex++;
        _selectedOption = null;
      } else {
        _finished = true;
      }
    });
  }

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _selectedOption = null;
      _score = 0;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final total = _questions.length;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.accentAmber.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.quiz_rounded,
                    color: AppTheme.accentAmber,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Safety Awareness Quiz',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        _finished
                            ? 'Quiz complete — review your score below'
                            : 'Question ${_currentIndex + 1} of $total • Score: $_score',
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: _finished ? 1.0 : (_currentIndex + 1) / total,
                minHeight: 7,
                backgroundColor: colors.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _finished ? AppTheme.accentTeal : AppTheme.accentAmber,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_finished)
              _buildResults(context, total)
            else
              _buildQuestion(context, _questions[_currentIndex]),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context, _QuizQuestion q) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final answered = _selectedOption != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          q.question,
          style: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < q.options.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          Builder(
            builder: (context) {
              final isSelected = _selectedOption == i;
              final isCorrect = i == q.correctIndex;
              Color borderColor =
                  isDark ? const Color(0xFF243041) : const Color(0xFFE2E8F0);
              Color bgColor =
                  isDark ? const Color(0xFF0E1520) : const Color(0xFFF8FAFC);
              IconData trailingIcon = Icons.radio_button_unchecked_rounded;
              Color iconColor = colors.onSurfaceVariant;

              if (answered) {
                if (isCorrect) {
                  borderColor = AppTheme.accentTeal;
                  bgColor = AppTheme.accentTeal.withValues(alpha: 0.12);
                  trailingIcon = Icons.check_circle_rounded;
                  iconColor = AppTheme.accentTeal;
                } else if (isSelected) {
                  borderColor = AppTheme.accentRose;
                  bgColor = AppTheme.accentRose.withValues(alpha: 0.12);
                  trailingIcon = Icons.cancel_rounded;
                  iconColor = AppTheme.accentRose;
                }
              }

              return Material(
                color: bgColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: borderColor, width: answered && (isCorrect || isSelected) ? 1.8 : 1),
                ),
                child: InkWell(
                  onTap: () => _selectOption(i),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Icon(trailingIcon, color: iconColor, size: 19),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            q.options[i],
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: isSelected || (answered && isCorrect)
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
        if (answered) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (_selectedOption == q.correctIndex
                      ? AppTheme.accentTeal
                      : AppTheme.accentAmber)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  _selectedOption == q.correctIndex
                      ? Icons.verified_rounded
                      : Icons.info_outline_rounded,
                  size: 18,
                  color: _selectedOption == q.correctIndex
                      ? AppTheme.accentTeal
                      : AppTheme.accentAmber,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    q.explanation,
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.32,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: _nextQuestion,
              icon: Icon(
                _currentIndex == _questions.length - 1
                    ? Icons.emoji_events_rounded
                    : Icons.arrow_forward_rounded,
                size: 17,
              ),
              label: Text(
                _currentIndex == _questions.length - 1
                    ? 'See Results'
                    : 'Next Question',
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildResults(BuildContext context, int total) {
    final textTheme = Theme.of(context).textTheme;
    final percent = ((_score / total) * 100).round();
    final passed = percent >= 70;
    final accent = passed ? AppTheme.accentTeal : AppTheme.accentAmber;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.28)),
      ),
      child: Column(
        children: [
          Icon(
            passed ? Icons.emoji_events_rounded : Icons.school_rounded,
            color: accent,
            size: 40,
          ),
          const SizedBox(height: 10),
          Text(
            'You scored $_score / $total ($percent%)',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            passed
                ? 'Great job! You are prepared for workplace emergency evacuation.'
                : 'Good try — review the evacuation guide and retake to score 70% or higher.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(height: 1.35),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: accent),
            onPressed: _restart,
            icon: const Icon(Icons.replay_rounded, size: 18),
            label: const Text('Retake Quiz'),
          ),
        ],
      ),
    );
  }
}
