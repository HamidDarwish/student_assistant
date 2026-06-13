import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/neumorphism.dart';
import '../../services/gemma_service.dart';

class SummarizerScreen extends StatefulWidget {
  const SummarizerScreen({super.key});

  @override
  State<SummarizerScreen> createState() => _SummarizerScreenState();
}

class _SummarizerScreenState extends State<SummarizerScreen> {
  final TextEditingController _controller = TextEditingController();
  String _summary = '';
  bool _isLoading = false;

  Future<void> _summarize() async {
	final text = _controller.text.trim();
	if (text.isEmpty) return;
	setState(() {
	  _isLoading = true;
	  _summary = '';
	});

	try {
	  final result = await GemmaService.summarize(text: text);
	  setState(() => _summary = result);
	} catch (e) {
	  setState(() => _summary = 'خطا در خلاصه‌سازی');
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
						style: TextStyle(
						  fontFamily: 'Vazirmatn',
						  color: textColor,
						  fontSize: 14,
						),
						decoration: InputDecoration.collapsed(hintText: 'متن را وارد کنید...'),
					  ),
					),
					const SizedBox(height: 16),
					ElevatedButton(
					  onPressed: _isLoading ? null : _summarize,
					  style: ButtonStyle(
						backgroundColor: MaterialStateProperty.all(NeumorphismTheme.lightPrimary),
						padding: MaterialStateProperty.all(const EdgeInsets.symmetric(vertical: 14)),
						shape: MaterialStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
					  ),
					  child: _isLoading
						  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
						  : const Text('خلاصه کن', style: TextStyle(fontFamily: 'Vazirmatn')),
					),
					const SizedBox(height: 16),
					if (_summary.isNotEmpty) ...[
					  const SizedBox(height: 8),
					  Text('خلاصه:', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Vazirmatn', color: textColor)),
					  const SizedBox(height: 8),
					  Expanded(
						child: SingleChildScrollView(
						  child: Container(
							width: double.infinity,
							padding: const EdgeInsets.all(12),
							decoration: NeumorphismTheme.neuBox(isDark: isDark),
							child: Text(_summary, textDirection: TextDirection.rtl, style: TextStyle(fontFamily: 'Vazirmatn', color: textColor, height: 1.6)),
						  ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),
						),
					  ),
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