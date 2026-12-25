import 'package:flutter/material.dart';
import 'package:medx/theme/theme_controller.dart';

/// Human-readable label for the active [ThemeMode].
String themeModeLabel(ThemeMode mode) {
  switch (mode) {
    case ThemeMode.dark:
      return 'Dark mode';
    case ThemeMode.light:
      return 'Light mode';
    case ThemeMode.system:
      return 'System';
  }
}

/// Opens the Appearance bottom sheet so users can pick Dark, Light, or System.
Future<void> showAppearanceSheet(
  BuildContext context, {
  ThemeController? controller,
}) {
  final activeController = controller ?? ThemeController.instance;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => AppearanceSheet(controller: activeController),
  );
}

class AppearanceSheet extends StatelessWidget {
  final ThemeController controller;

  const AppearanceSheet({
    super.key,
    required this.controller,
  });

  static const _options = <({
    ThemeMode mode,
    String title,
    String subtitle,
  })>[
    (
      mode: ThemeMode.dark,
      title: 'Dark mode',
      subtitle: 'Always uses dark mode.',
    ),
    (
      mode: ThemeMode.light,
      title: 'Light mode',
      subtitle: 'Always uses light mode.',
    ),
    (
      mode: ThemeMode.system,
      title: 'System',
      subtitle: "Uses your device's settings.",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: controller,
      builder: (context, activeMode, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;

        return SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark
                      ? colorScheme.surfaceContainerLow
                      : colorScheme.surfaceContainerLowest,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24)),
                  border: isDark
                      ? Border(
                          top: BorderSide(
                            color: colorScheme.outlineVariant,
                            width: 0.8,
                          ),
                        )
                      : null,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Drag handle
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Header
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Appearance',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Close',
                            icon: Icon(
                              Icons.close_rounded,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Theme options
                      for (var i = 0; i < _options.length; i++) ...[
                        if (i > 0) const SizedBox(height: 12),
                        _AppearanceOptionCard(
                          title: _options[i].title,
                          subtitle: _options[i].subtitle,
                          selected: activeMode == _options[i].mode,
                          onTap: () =>
                              controller.setThemeMode(_options[i].mode),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AppearanceOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _AppearanceOptionCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final cardColor = selected
        ? (isDark
            ? colorScheme.primaryContainer.withValues(alpha: 0.45)
            : colorScheme.primaryContainer.withValues(alpha: 0.35))
        : (isDark ? colorScheme.surfaceContainer : Colors.white);

    final borderColor = selected
        ? colorScheme.primary
        : colorScheme.outlineVariant.withValues(alpha: isDark ? 0.9 : 0.7);

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: borderColor,
            width: selected ? 1.4 : 1.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected) ...[
                  const SizedBox(width: 12),
                  Icon(
                    Icons.check_circle_outline_rounded,
                    color: colorScheme.primary,
                    size: 24,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
