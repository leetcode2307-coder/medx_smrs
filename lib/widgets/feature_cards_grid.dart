import 'dart:math' as math;

import 'package:flutter/material.dart';

class FeatureCardItem {
  final IconData icon;
  final String title;
  final String desc;
  final MaterialColor color;

  const FeatureCardItem({
    required this.icon,
    required this.title,
    required this.desc,
    required this.color,
  });
}

/// Responsive 2x2 feature card grid that preserves the side-by-side layout on
/// small phones, keeps paired cards equal height using measured minHeight (never
/// clamping maxHeight), and prevents RenderFlex overflow with async web fonts.
class FeatureCardsGrid extends StatelessWidget {
  final List<FeatureCardItem> cards;
  final AnimationController animationController;

  const FeatureCardsGrid({
    super.key,
    required this.cards,
    required this.animationController,
  });

  double _measureTextHeight({
    required String text,
    required TextStyle style,
    required double maxWidth,
    required TextScaler textScaler,
    required TextDirection textDirection,
  }) {
    if (maxWidth <= 0) return 0;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout(maxWidth: maxWidth);
    return painter.height;
  }

  double _estimateCardMinHeight({
    required FeatureCardItem card,
    required TextStyle baseStyle,
    required double titleFontSize,
    required double descFontSize,
    required double cardWidth,
    required EdgeInsets cardPadding,
    required double iconRadius,
    required double iconGap,
    required bool stackVertically,
    required TextScaler textScaler,
    required TextDirection textDirection,
  }) {
    final titleStyle = baseStyle.copyWith(
      fontSize: titleFontSize,
      fontWeight: FontWeight.bold,
      height: 1.2,
    );
    final descStyle = baseStyle.copyWith(
      fontSize: descFontSize,
      color: Colors.black54,
      height: 1.25,
    );

    final innerWidth = math.max(0.0, cardWidth - cardPadding.horizontal);
    final textWidth = stackVertically
        ? innerWidth
        : math.max(0.0, innerWidth - (iconRadius * 2) - iconGap);

    final titleH = _measureTextHeight(
      text: card.title,
      style: titleStyle,
      maxWidth: textWidth,
      textScaler: textScaler,
      textDirection: textDirection,
    );
    final descH = _measureTextHeight(
      text: card.desc,
      style: descStyle,
      maxWidth: textWidth,
      textScaler: textScaler,
      textDirection: textDirection,
    );

    final textBlockH = titleH + 4.0 + descH;
    final avatarH = iconRadius * 2;
    final contentH = stackVertically
        ? avatarH + iconGap + textBlockH
        : math.max(avatarH, textBlockH);

    // Extra 2px buffer handles subpixel rounding across platforms/web fonts.
    return contentH + cardPadding.vertical + 2.0;
  }

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final textScale = textScaler.scale(14) / 14;
    final textDirection = Directionality.of(context);
    final baseStyle = DefaultTextStyle.of(context).style;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final isCompact = maxWidth < 430;
        final isWide = maxWidth >= 600;

        final horizontalPadding = isCompact ? 12.0 : 16.0;
        final verticalPadding = isCompact ? 10.0 : 12.0;
        final spacing = isCompact ? 8.0 : 12.0;

        final contentWidth = maxWidth - (horizontalPadding * 2);
        final cardWidth = (contentWidth - spacing) / 2;

        final cardPadding = EdgeInsets.symmetric(
          horizontal: isCompact ? 10.0 : (isWide ? 16.0 : 12.0),
          vertical: isCompact ? 12.0 : (isWide ? 16.0 : 14.0),
        );
        final iconRadius = isCompact ? 17.0 : (isWide ? 24.0 : 20.0);
        final iconSize = isCompact ? 18.0 : (isWide ? 24.0 : 20.0);
        final iconGap = isCompact ? 8.0 : (isWide ? 14.0 : 10.0);
        final titleFontSize = isCompact ? 12.0 : (isWide ? 15.0 : 13.5);
        final descFontSize = isCompact ? 10.0 : (isWide ? 12.0 : 11.0);

        final availableTextWidth = cardWidth -
            cardPadding.horizontal -
            (iconRadius * 2) -
            iconGap;
        final stackVertically =
            cardWidth < 130 || (availableTextWidth < 74 && textScale > 1.15);

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
          child: Column(
            children: [
              for (var rowStart = 0; rowStart < cards.length; rowStart += 2) ...[
                if (rowStart > 0) SizedBox(height: spacing),
                Builder(
                  builder: (_) {
                    final leftHeight = _estimateCardMinHeight(
                      card: cards[rowStart],
                      baseStyle: baseStyle,
                      titleFontSize: titleFontSize,
                      descFontSize: descFontSize,
                      cardWidth: cardWidth,
                      cardPadding: cardPadding,
                      iconRadius: iconRadius,
                      iconGap: iconGap,
                      stackVertically: stackVertically,
                      textScaler: textScaler,
                      textDirection: textDirection,
                    );
                    final rightHeight = rowStart + 1 < cards.length
                        ? _estimateCardMinHeight(
                            card: cards[rowStart + 1],
                            baseStyle: baseStyle,
                            titleFontSize: titleFontSize,
                            descFontSize: descFontSize,
                            cardWidth: cardWidth,
                            cardPadding: cardPadding,
                            iconRadius: iconRadius,
                            iconGap: iconGap,
                            stackVertically: stackVertically,
                            textScaler: textScaler,
                            textDirection: textDirection,
                          )
                        : 0.0;
                    final rowMinHeight = math.max(leftHeight, rightHeight);

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildAnimatedCard(
                            context: context,
                            index: rowStart,
                            card: cards[rowStart],
                            minHeight: rowMinHeight,
                            cardPadding: cardPadding,
                            iconRadius: iconRadius,
                            iconSize: iconSize,
                            iconGap: iconGap,
                            titleFontSize: titleFontSize,
                            descFontSize: descFontSize,
                            stackVertically: stackVertically,
                          ),
                        ),
                        SizedBox(width: spacing),
                        if (rowStart + 1 < cards.length)
                          Expanded(
                            child: _buildAnimatedCard(
                              context: context,
                              index: rowStart + 1,
                              card: cards[rowStart + 1],
                              minHeight: rowMinHeight,
                              cardPadding: cardPadding,
                              iconRadius: iconRadius,
                              iconSize: iconSize,
                              iconGap: iconGap,
                              titleFontSize: titleFontSize,
                              descFontSize: descFontSize,
                              stackVertically: stackVertically,
                            ),
                          )
                        else
                          const Expanded(child: SizedBox.shrink()),
                      ],
                    );
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnimatedCard({
    required BuildContext context,
    required int index,
    required FeatureCardItem card,
    required double minHeight,
    required EdgeInsets cardPadding,
    required double iconRadius,
    required double iconSize,
    required double iconGap,
    required double titleFontSize,
    required double descFontSize,
    required bool stackVertically,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    final start = (0.1 * index).clamp(0.0, 0.4);
    final end = (0.6 + 0.1 * index).clamp(0.6, 1.0);

    final animation = Tween<Offset>(
      begin: const Offset(0, 12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: animationController,
        curve: Interval(start, end, curve: Curves.easeOut),
      ),
    );
    final opacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: animationController,
        curve: Interval(start, end, curve: Curves.easeIn),
      ),
    );

    final bgColor = isDark
        ? Color.alphaBlend(
            card.color.withValues(alpha: 0.18),
            colorScheme.surfaceContainer,
          )
        : Color.alphaBlend(
            card.color.withValues(alpha: 0.14),
            Colors.white,
          );

    final badgeColor = isDark ? card.color.shade700 : card.color;
    final titleColor = colorScheme.onSurface;
    final descColor = isDark ? colorScheme.onSurfaceVariant : Colors.black54;

    final avatar = CircleAvatar(
      radius: iconRadius,
      backgroundColor: badgeColor,
      child: Icon(card.icon, size: iconSize, color: Colors.white),
    );

    final textBlock = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment:
          stackVertically ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(
          card.title,
          textAlign: stackVertically ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            fontSize: titleFontSize,
            fontWeight: FontWeight.bold,
            color: titleColor,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          card.desc,
          textAlign: stackVertically ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            fontSize: descFontSize,
            color: descColor,
            height: 1.25,
          ),
        ),
      ],
    );

    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        return Opacity(
          opacity: opacity.value,
          child: Transform.translate(offset: animation.value, child: child),
        );
      },
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            border: isDark
                ? Border.all(
                    color: card.color.withValues(alpha: 0.30),
                    width: 0.9,
                  )
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.06),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: cardPadding,
          child: stackVertically
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    avatar,
                    SizedBox(height: iconGap),
                    textBlock,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    avatar,
                    SizedBox(width: iconGap),
                    Expanded(child: textBlock),
                  ],
                ),
        ),
      ),
    );
  }
}
