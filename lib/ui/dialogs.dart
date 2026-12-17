import 'package:flutter/material.dart';

import '../core/author.dart';
import '../state/app_state.dart';
import 'author_dialog.dart';
import 'theme.dart';
import 'ui_util.dart';
import 'widgets.dart';

Future<void> showAppSettingsDialog(BuildContext context, AppState state) {
  return showDialog<void>(
    context: context,
    builder: (_) => _SettingsDialog(state: state),
  );
}

/// 主题色圆点，侧边栏与弹窗共用。
class PaletteDot extends StatelessWidget {
  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;
  final double size;

  const PaletteDot({
    super.key,
    required this.palette,
    required this.selected,
    required this.onTap,
    this.size = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: palette.name,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: palette.gradient,
              border: Border.all(color: Colors.white, width: selected ? 2 : 0),
              boxShadow: selected
                  ? [BoxShadow(color: palette.primary.withOpacity(0.45), blurRadius: 0, spreadRadius: 2)]
                  : null,
            ),
            child: selected ? Icon(Icons.check_rounded, size: size * 0.56, color: Colors.white) : null,
          ),
        ),
      ),
    );
  }
}

class _SettingsDialog extends StatelessWidget {
  final AppState state;
  const _SettingsDialog({required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text('外观与关于', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.ink)),
                        ),
                        IconGhost(
                          icon: Icons.close_rounded,
                          tooltip: '关闭',
                          size: 18,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _AuthorPromo(
                      onTap: () {
                        final nav = Navigator.of(context);
                        nav.pop();
                        showAuthorDialog(nav.context);
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text('主题色', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.sub)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final p in kAppPalettes)
                          _PaletteTile(
                            palette: p,
                            selected: state.settings.theme == p.key,
                            onTap: () => state.setTheme(p.key),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Divider(height: 1, color: AppColors.line),
                    const SizedBox(height: 16),
                    const Text('数据位置', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.sub)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: SelectableText(
                            state.dataDir,
                            style: const TextStyle(fontSize: 12, color: AppColors.faint, height: 1.5),
                          ),
                        ),
                        IconGhost(
                          icon: Icons.copy_rounded,
                          tooltip: '复制路径',
                          size: 15,
                          onTap: () => copyText(context, state.dataDir, message: '数据路径已复制'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '选题库与设置都保存在本机，只在抓取热榜时访问各平台公开接口，不上传任何数据。',
                      style: TextStyle(fontSize: 12, color: AppColors.faint, height: 1.55),
                    ),
                    const SizedBox(height: 18),
                    const Divider(height: 1, color: AppColors.line),
                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        AppLogo(size: 34),
                        SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('TrendHub v0.2.2', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.ink)),
                            SizedBox(height: 1),
                            Text('热点选题聚合台 · 桌面与移动客户端', style: TextStyle(fontSize: 11.5, color: AppColors.faint)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '数据来源：头条热榜、B站热门、掘金、V2EX、IT之家、少数派、Hacker News。个别来源抓取失败不影响其余来源；微博、知乎因需要登录态暂未接入。',
                      style: TextStyle(fontSize: 12, color: AppColors.faint, height: 1.55),
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerRight,
                      child: AppButton(
                        label: '完成',
                        primary: true,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 「外观与关于」顶部的作者宣传卡，点击后切到完整的「关于作者」。
class _AuthorPromo extends StatelessWidget {
  final VoidCallback onTap;
  const _AuthorPromo({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.primary.withOpacity(0.18)),
            gradient: LinearGradient(
              colors: [AppColors.primarySoft, Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              const AuthorAvatar(size: 42, fontSize: 17),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kAuthor.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink, height: 1.3),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      kAuthor.tagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.sub, height: 1.35),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '了解作者 · 网站与联系方式',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.primary, height: 1.3),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaletteTile extends StatelessWidget {
  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  const _PaletteTile({required this.palette, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: 118,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.primarySoft : Colors.white,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: selected ? AppColors.primary.withOpacity(0.5) : AppColors.line),
          ),
          child: Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: palette.gradient),
                child: selected ? const Icon(Icons.check_rounded, size: 11, color: Colors.white) : null,
              ),
              const SizedBox(width: 8),
              Text(
                palette.name,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.primary : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
