import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/theme_provider.dart';

class ThemeSwitch extends StatelessWidget {
  const ThemeSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return IconButton(
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder:
            (child, animation) =>
                RotationTransition(turns: animation, child: child),
        child:
            themeProvider.hasError
                ? const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  key: ValueKey('error'),
                )
                : themeProvider.themeMode == ThemeMode.dark
                ? const Icon(Icons.light_mode, key: ValueKey('light'))
                : const Icon(Icons.dark_mode, key: ValueKey('dark')),
      ),
      onPressed: () async {
        final isDark = themeProvider.themeMode != ThemeMode.dark;
        await themeProvider.toggleTheme(isDark);
        if (themeProvider.hasError && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to save theme preference'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      },
    );
  }
}
