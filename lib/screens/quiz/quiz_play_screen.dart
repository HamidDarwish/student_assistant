import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/neumorphism.dart';
import '../../data/models/quiz_model.dart';

class QuizPlayScreen extends StatefulWidget {
  final QuizModel quiz;
  const QuizPlayScreen({super.key, required this.quiz});

  @override
  State<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends State<QuizPlayScreen> {
  int _index = 0;

  void _selectAnswer(int idx) {
    setState(() {
      widget.quiz.questions[_index].selectedAnswer = idx;
    });
  }

  void _next() {
    if (_index < widget.quiz.totalQuestions - 1) {
      setState(() => _index++);
    } else {
      // show result
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('نتیجه'),
          content: Text('نمره: ${widget.quiz.score.toInt()}%'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('باشه'))
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? NeumorphismTheme.darkText : NeumorphismTheme.lightText;
    final question = widget.quiz.questions[_index];

    return Scaffold(
      appBar: AppBar(title: Text(widget.quiz.title, style: const TextStyle(fontFamily: 'Vazirmatn'))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('سوال ${_index + 1}/${widget.quiz.totalQuestions}', style: TextStyle(color: textColor.withOpacity(0.8))),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: NeumorphismTheme.neuBox(isDark: isDark),
              child: Text(question.question, textDirection: TextDirection.rtl, style: TextStyle(fontFamily: 'Vazirmatn', color: textColor)),
            ),
            const SizedBox(height: 16),
            ...List.generate(question.options.length, (i) {
              final selected = question.selectedAnswer == i;
              return GestureDetector(
                onTap: () => _selectAnswer(i),
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: selected ? NeumorphismTheme.lightPrimary : null,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: selected ? Colors.transparent : Colors.grey.withOpacity(0.2)),
                  ),
                  child: Text(question.options[i], style: TextStyle(color: selected ? Colors.white : textColor, fontFamily: 'Vazirmatn')),
                ),
              );
            }),
            const Spacer(),
            GestureDetector(
              onTap: _next,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: NeumorphismTheme.neuBox(isDark: isDark, radius: 12),
                child: Center(child: Text(_index == widget.quiz.totalQuestions - 1 ? 'نتیجه را ببین' : 'سوال بعدی', style: const TextStyle(fontFamily: 'Vazirmatn'))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}