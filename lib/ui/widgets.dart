import 'package:flutter/material.dart';

import 'theme.dart';

/// 应用图标：渐变圆角方块 + 白色火焰。
class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 38});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.26),
            blurRadius: size * 0.32,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Icon(Icons.local_fire_department_rounded, color: Colors.white, size: size * 0.58),
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.faint, letterSpacing: 0.8),
    );
  }
}

class SoftBadge extends StatelessWidget {
  final String text;
  final Color fg;
  final Color bg;
  const SoftBadge({super.key, required this.text, required this.fg, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: fg, height: 1.35),
      ),
    );
  }
}

/// 来源筛选胶囊：选中为主题色填充，未选中为白底描边。
class AppChip extends StatelessWidget {
  final String label;
  final int? count;
  final bool selected;
  final bool showDot;
  final String? tooltip;
  final VoidCallback onTap;

  const AppChip({
    super.key,
    required this.label,
    this.count,
    this.selected = false,
    this.showDot = false,
    this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.ink;
    final subFg = selected ? Colors.white.withOpacity(0.78) : AppColors.faint;
    final chip = MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? AppColors.primary : AppColors.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showDot) ...[
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: selected ? Colors.white : AppColors.amber,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: fg, height: 1.2)),
              if (count != null) ...[
                const SizedBox(width: 5),
                Text('$count', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: subFg, height: 1.2)),
              ],
            ],
          ),
        ),
      ),
    );
    return tooltip == null || tooltip!.isEmpty ? chip : Tooltip(message: tooltip!, child: chip);
  }
}

/// 悬停时会轻微抬起、描边变主题色的卡片容器。
class HoverCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const HoverCard({super.key, required this.child, this.padding = const EdgeInsets.all(14)});

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        padding: widget.padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _hover ? AppColors.primary.withOpacity(0.42) : AppColors.line,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1B2A4A).withOpacity(_hover ? 0.08 : 0.035),
              blurRadius: _hover ? 18 : 8,
              offset: Offset(0, _hover ? 5 : 2),
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}

/// 只有图标的小按钮（复制、打开、删除等）。
class IconGhost extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final Color? color;
  final double size;

  const IconGhost({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onTap,
    this.color,
    this.size = 17,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          hoverColor: AppColors.soft,
          child: SizedBox(
            width: 30,
            height: 30,
            child: Icon(icon, size: size, color: color ?? AppColors.faint),
          ),
        ),
      ),
    );
  }
}

/// 统一样式的按钮：主按钮（主题色填充）/ 次按钮（白底描边）/ 危险按钮。
class AppButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool primary;
  final bool danger;
  final bool loading;
  final double height;

  const AppButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.primary = false,
    this.danger = false,
    this.loading = false,
    this.height = 38,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && !loading;
    final Color bg = primary || danger ? (danger ? AppColors.red : AppColors.primary) : Colors.white;
    final Color fg = primary || danger ? Colors.white : AppColors.ink;
    final Color border = primary || danger ? bg : AppColors.line;

    Widget? leading;
    if (loading) {
      leading = SizedBox(
        width: 14,
        height: 14,
        child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(fg)),
      );
    } else if (icon != null) {
      leading = Icon(icon, size: 17, color: primary || danger ? Colors.white : AppColors.sub);
    }

    return Opacity(
      opacity: enabled || loading ? 1 : 0.5,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: enabled ? onTap : null,
          hoverColor: primary || danger ? Colors.white.withOpacity(0.08) : AppColors.soft,
          child: Container(
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[leading, const SizedBox(width: 6)],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: primary || danger ? FontWeight.w600 : FontWeight.w500,
                    color: fg,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  const EmptyState({super.key, required this.icon, required this.title, this.subtitle = '', this.action});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(color: AppColors.soft, shape: BoxShape.circle),
              child: Icon(icon, size: 28, color: AppColors.faint),
            ),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink)),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, color: AppColors.sub, height: 1.5)),
            ],
            if (action != null) ...[const SizedBox(height: 18), action!],
          ],
        ),
      ),
    );
  }
}

/// 呼吸动画，用于加载骨架。
/// 可点击的标题文字：悬停变主题色、显示手型光标。
class HoverLink extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  final double fontSize;
  final int maxLines;

  const HoverLink({
    super.key,
    required this.text,
    required this.onTap,
    this.fontSize = 14.5,
    this.maxLines = 3,
  });

  @override
  State<HoverLink> createState() => _HoverLinkState();
}

class _HoverLinkState extends State<HoverLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Text(
          widget.text,
          maxLines: widget.maxLines,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: widget.fontSize,
            fontWeight: FontWeight.w600,
            height: 1.45,
            color: _hover ? AppColors.primary : AppColors.ink,
          ),
        ),
      ),
    );
  }
}

class Pulse extends StatefulWidget {
  final Widget child;
  const Pulse({super.key, required this.child});

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat(reverse: true);
  late final Animation<double> _a = Tween<double>(begin: 0.45, end: 1).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(opacity: _a, child: widget.child);
}

class _Bar extends StatelessWidget {
  final double width;
  final double height;
  const _Bar(this.width, this.height);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(6)),
    );
  }
}

class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Pulse(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [_Bar(40, 14), SizedBox(width: 8), _Bar(56, 14)]),
            SizedBox(height: 14),
            _Bar(double.infinity, 16),
            SizedBox(height: 8),
            _Bar(220, 16),
            SizedBox(height: 14),
            _Bar(300, 12),
            SizedBox(height: 14),
            Row(children: [
              Icon(Icons.person_outline_rounded, size: 14, color: AppColors.line),
              SizedBox(width: 4),
              _Bar(60, 11),
              SizedBox(width: 12),
              Icon(Icons.local_fire_department_outlined, size: 14, color: AppColors.line),
              SizedBox(width: 4),
              _Bar(44, 11),
            ]),
            SizedBox(height: 16),
            Row(children: [_Bar(86, 28), Spacer(), _Bar(28, 28), SizedBox(width: 6), _Bar(28, 28)]),
          ],
        ),
      ),
    );
  }
}
