import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';

/// A short explanation for a card on the weather screen.
class CardHelp {
  const CardHelp({
    required this.title,
    required this.summary,
    this.points = const [],
  });

  final String title;
  final String summary;
  final List<String> points;
}

/// Opens a bottom sheet that explains what a card means.
Future<void> showCardHelp(BuildContext context, CardHelp help) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (context) => _HelpSheet(help: help),
  );
}

class _HelpSheet extends StatelessWidget {
  const _HelpSheet({required this.help});

  final CardHelp help;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final s = AppStrings.of(context);
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.info_outline,
                    size: 22,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    help.title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              help.summary,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.4),
            ),
            if (help.points.isNotEmpty) ...[
              const SizedBox(height: 16),
              for (final point in help.points)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          point,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.4,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton.tonal(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(s.gotIt),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small info button for a section title.
class HelpButton extends StatelessWidget {
  const HelpButton({super.key, required this.help, this.color});

  final CardHelp help;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AppStrings.of(context).helpTooltip(help.title),
      visualDensity: VisualDensity.compact,
      iconSize: 18,
      onPressed: () => showCardHelp(context, help),
      icon: Icon(Icons.info_outline, color: color),
    );
  }
}
