import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/neumorphism.dart';
import '../../core/constants/app_constants.dart';
import '../chat/chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  Widget _screenForIndex(int index) {
    switch (index) {
      case 0:
        return const ChatScreen();
      case 1:
        return _buildPlaceholder('خلاصه');
      case 2:
        return _buildPlaceholder('کوییز');
      default:
        return const ChatScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark
        ? NeumorphismTheme.darkBackground
        : NeumorphismTheme.lightBackground;
    final textColor =
    isDark ? NeumorphismTheme.darkText : NeumorphismTheme.lightText;

    return Scaffold(
      backgroundColor: bg,
      body: _screenForIndex(_selectedIndex),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: NeumorphismTheme.neuBox(isDark: isDark, radius: 30),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(
              icon: Icons.chat_bubble_rounded,
              label: 'گفتگو',
              index: 0,
              isDark: isDark,
              textColor: textColor,
            ),
            _navItem(
              icon: Icons.summarize_rounded,
              label: 'خلاصه',
              index: 1,
              isDark: isDark,
              textColor: textColor,
            ),
            _navItem(
              icon: Icons.quiz_rounded,
              label: 'کوییز',
              index: 2,
              isDark: isDark,
              textColor: textColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required String label,
    required int index,
    required bool isDark,
    required Color textColor,
  }) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: isSelected
            ? NeumorphismTheme.neuInner(isDark: isDark, radius: 20)
            : const BoxDecoration(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? NeumorphismTheme.lightPrimary
                  : textColor.withOpacity(0.5),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontFamily: 'Vazirmatn',
                color: isSelected
                    ? NeumorphismTheme.lightPrimary
                    : textColor.withOpacity(0.5),
                fontWeight:
                isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? NeumorphismTheme.darkText : NeumorphismTheme.lightText;
    return Center(
      child: Text(
        title,
        style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 20, color: textColor),
      ),
    );
  }
}