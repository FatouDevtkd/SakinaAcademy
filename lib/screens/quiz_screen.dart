import 'package:flutter/material.dart';

class QuizScreen extends StatefulWidget {
  final String title;
  final List<Map<String, dynamic>> questions;

  const QuizScreen({super.key, required this.title, required this.questions});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Map<int, int> _answers = {};
  bool _submitted = false;

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    final questions = widget.questions;
    final score = questions.indexed
        .where((entry) => _answers[entry.$1] == entry.$2['correctOption'])
        .length;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (var index = 0; index < questions.length; index++)
            _QuizQuestionCard(
              index: index,
              question: questions[index],
              selectedOption: _answers[index],
              showAnswer: _submitted,
              onSelected: _submitted
                  ? null
                  : (option) => setState(() => _answers[index] = option),
            ),
          if (_submitted)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Résultat : $score / ${questions.length}',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
          FilledButton(
            onPressed: _submitted
                ? () => Navigator.pop(context, true)
                : questions.isEmpty || _answers.length != questions.length
                    ? null
                    : () => setState(() => _submitted = true),
            child: Text(_submitted ? 'Terminer le quiz' : 'Voir mon résultat'),
          ),
        ],
      ),
    );
  }
}

class _QuizQuestionCard extends StatelessWidget {
  final int index;
  final Map<String, dynamic> question;
  final int? selectedOption;
  final bool showAnswer;
  final ValueChanged<int>? onSelected;

  const _QuizQuestionCard({
    required this.index,
    required this.question,
    required this.selectedOption,
    required this.showAnswer,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final options = (question['options'] as List<dynamic>? ?? [])
        .map((option) => option.toString())
        .toList();
    final correctOption = question['correctOption'] as int?;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${index + 1}. ${question['prompt'] as String? ?? ''}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (var option = 0; option < options.length; option++)
              RadioListTile<int>(
                value: option,
                groupValue: selectedOption,
                onChanged:
                    onSelected == null ? null : (_) => onSelected!(option),
                title: Text(options[option]),
                secondary: showAnswer && option == correctOption
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}
