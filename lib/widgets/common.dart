import 'package:flutter/material.dart';
import 'warm_theme.dart';

class BodyList extends StatelessWidget {
  const BodyList({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 24),
    this.keepChildrenMounted = false,
  });

  final List<Widget> children;
  final EdgeInsets padding;
  final bool keepChildrenMounted;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: keepChildrenMounted
              ? SingleChildScrollView(
                  padding: padding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                )
              : ListView(
                  padding: padding,
                  children: children,
                ),
        ),
      ),
    );
  }
}

class WarmCard extends StatelessWidget {
  const WarmCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(14),
    this.border,
  });

  final Widget child;
  final Color? color, border;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color ?? context.warm.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: border == null ? BorderSide.none : BorderSide(color: border!),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

class Brand extends StatelessWidget {
  const Brand({super.key});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Image.asset(
            'assets/images/brand_mark_${context.warm.dark ? 'dark' : 'light'}.png',
            width: 38,
            height: 38,
            fit: BoxFit.contain,
            semanticLabel: 'Logo KebiasaanKu',
          ),
          const SizedBox(width: 10),
          Text(
            'KebiasaanKu',
            style: TextStyle(
              color: context.warm.ink,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.title, {
    super.key,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: context.warm.ink,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      );
}

Color categoryColor(WarmPalette p, String category) => switch (category) {
      'Belajar' => p.sage,
      'Olahraga' => p.peach,
      'Tidur' => p.gold,
      _ => p.neutral,
    };

IconData categoryIcon(String category) => switch (category) {
      'Belajar' => Icons.menu_book_outlined,
      'Olahraga' => Icons.directions_run_rounded,
      'Tidur' => Icons.bedtime_outlined,
      _ => Icons.water_drop_outlined,
    };

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({
    super.key,
    required this.category,
    this.size = 42,
  });

  final String category;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: categoryColor(context.warm, category),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          categoryIcon(category),
          color: context.warm.ink,
          size: size * .52,
        ),
      );
}

class FullButton extends StatelessWidget {
  const FullButton(
    this.text, {
    super.key,
    required this.onPressed,
    this.color,
    this.outline = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final Color? color;
  final bool outline;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: outline
            ? OutlinedButton(
                onPressed: onPressed,
                child: Text(text),
              )
            : FilledButton(
                style: color == null
                    ? null
                    : FilledButton.styleFrom(
                        backgroundColor: color,
                      ),
                onPressed: onPressed,
                child: Text(text),
              ),
      );
}

class CheckCircle extends StatelessWidget {
  const CheckCircle({
    super.key,
    required this.done,
    this.onTap,
  });

  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.warm;

    final core = Container(
      width: 23,
      height: 23,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? p.forest : Colors.transparent,
        border: Border.all(
          color: done ? p.forest : p.muted.withAlpha(150),
          width: 1.3,
        ),
      ),
      child: done
          ? const Icon(
              Icons.check,
              color: WarmPalette.white,
              size: 15,
            )
          : null,
    );

    if (onTap == null) {
      return core;
    }

    return IconButton(
      tooltip: done ? 'Batalkan centang' : 'Tandai selesai',
      onPressed: onTap,
      icon: core,
    );
  }
}

class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    this.complete = false,
  });

  final double value;
  final bool complete;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: LinearProgressIndicator(
          value: value.clamp(0.0, 1.0).toDouble(),
          minHeight: 7,
          backgroundColor: context.warm.track,
          color: complete
              ? (context.warm.dark
                  ? const Color(0xff8FAD91)
                  : context.warm.forest)
              : context.warm.accent,
        ),
      );
}

/// Ilustrasi kalender dan checklist pada dashboard kosong.
class EmptyHabitArt extends StatelessWidget {
  const EmptyHabitArt({
    super.key,
    this.size = 200,
  });

  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/images/empty_habit_${context.warm.dark ? 'dark' : 'light'}.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        semanticLabel: 'Ilustrasi kalender dan checklist kebiasaan',
      );
}
