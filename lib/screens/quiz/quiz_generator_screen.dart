import 'package:flutter/material.dart';
import '../../core/theme/neumorphism.dart';
import '../../services/gemma_service.dart';
import '../../data/models/quiz_model.dart';
import 'quiz_play_screen.dart';

class QuizGeneratorScreen extends StatefulWidget {
  const QuizGeneratorScreen({super.key});

  @override
  State<QuizGeneratorScreen> createState() => _QuizGeneratorScreenState();
}

class _QuizGeneratorScreenState extends State<QuizGeneratorScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;
  String? _error;

  Future<void> _generateQuiz() async {
	final text = _controller.text.trim();
	if (text.isEmpty) return;
	setState(() {
	  _isLoading = true;
	  _error = null;
	});

	try {
	  final json = await GemmaService.generateQuiz(text: text);
	  final questions = QuizModel.parseFromJson(json);
	  if (questions.isEmpty) {
		setState(() => _error = 'خطا در تولید کوییز');
	  } else {
		final quiz = QuizModel(title: 'کوییز تولیدشده', questions: questions);
		if (!mounted) return;
		Navigator.push(context, MaterialPageRoute(builder: (_) => QuizPlayScreen(quiz: quiz)));
	  }
	} catch (e) {
	  setState(() => _error = 'خطا: $e');
	} finally {
	  setState(() => _isLoading = false);
	}
  }

  @override
  Widget build(BuildContext context) {
	final isDark = Theme.of(context).brightness == Brightness.dark;
	final bg = isDark ? NeumorphismTheme.darkBackground : NeumorphismTheme.lightBackground;
	final textColor = isDark ? NeumorphismTheme.darkText : NeumorphismTheme.lightText;

	return Scaffold(
	  backgroundColor: bg,
	  body: SafeArea(
		child: Padding(
		  padding: const EdgeInsets.all(16),
		  child: Column(
			children: [
			  Expanded(
				child: Column(
				  crossAxisAlignment: CrossAxisAlignment.stretch,
				  children: [
					Container(
					  padding: const EdgeInsets.all(12),
					  decoration: NeumorphismTheme.neuInner(isDark: isDark, radius: 12),
					  child: TextField(
						controller: _controller,
						textDirection: TextDirection.rtl,
						maxLines: null,
						style: TextStyle(fontFamily: 'Vazirmatn', color: textColor),
						decoration: const InputDecoration.collapsed(hintText: 'متن یا درس را وارد کنید...'),
					  ),
					),
					const SizedBox(height: 16),
					ElevatedButton(
					  onPressed: _isLoading ? null : _generateQuiz,
					  style: ButtonStyle(
						backgroundColor: MaterialStateProperty.all(NeumorphismTheme.lightPrimary),
						padding: MaterialStateProperty.all(const EdgeInsets.symmetric(vertical: 14)),
						shape: MaterialStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
					  ),
					  child: _isLoading
						  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
						  : const Text('کوییز بساز', style: TextStyle(fontFamily: 'Vazirmatn')),
					),
					if (_error != null) ...[
					  const SizedBox(height: 12),
					  Text(_error!, style: const TextStyle(color: Colors.red, fontFamily: 'Vazirmatn')),
					],
				  ],
				),
			  ),
			],
		  ),
		),
	  ),
	);
  }

  @override
  void dispose() {
	_controller.dispose();
	super.dispose();
  }
}