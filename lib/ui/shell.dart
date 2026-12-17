import 'package:flutter/material.dart';

import '../core/author.dart';
import '../core/models.dart';
import '../state/app_state.dart';
import 'author_dialog.dart';
import 'dialogs.dart';
import 'hot_view.dart';
import 'theme.dart';
import 'topics_view.dart';
import 'widgets.dart';

class AppShell extends StatefulWidget {
  final AppState state;
  const AppShell({super.key, required this.state});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  String _sourceFilter = 'all';

  AppState get state => widget.state;

  void _goTab(int i) => setState(() => _tab = i);

  void _selectSource(String id) {
    setState(() {
      _sourceFilter = id;
      _tab = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final wide = MediaQuery.sizeOf(context).width >= 920;
        final body = IndexedStack(
          index: _tab,
          children: [
            HotView(
              state: state,
              sourceFilter: _sourceFilter,
              onSourceFilterChanged: (v) => setState(() => _sourceFilter = v),
            ),
            TopicsView(state: state, onGoHot: () => _goTab(0)),
          ],
        );

        if (wide) {
          return Scaffold(
            body: Row(
              children: [
                _Sidebar(
                  state: state,
                  tab: _tab,
                  sourceFilter: _sourceFilter,
                  onTab: _goTab,
                  onSource: _selectSource,
                  onOpenSettings: () => showAppSettingsDialog(context, state),
                  onOpenAuthor: () => showAuthorDialog(context),
                ),
                Container(width: 1, color: AppColors.line),
                Expanded(child: body),
              ],
            ),
          );
        }

        return Scaffold(
          body: Column(
            children: [
              _MobileHeader(
                state: state,
                tab: _tab,
                onRefresh: () => state.refreshHot(force: true),
                onOpenSettings: () => showAppSettingsDialog(context, state),
              ),
              Expanded(child: body),
            ],
          ),
          bottomNavigationBar: _MobileNav(state: state, tab: _tab, onTab: _goTab),
        );
      },
    );
  }
}

class _Sidebar extends StatelessWidget {
  final AppState state;
  final int tab;
  final String sourceFilter;
  final ValueChanged<int> onTab;
  final ValueChanged<String> onSource;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenAuthor;

  const _Sidebar({
    required this.state,
    required this.tab,
    required this.sourceFilter,
    required this.onTab,
    required this.onSource,
    required this.onOpenSettings,
    required this.onOpenAuthor,
  });

  @override
  Widget build(BuildContext context) {
    final snap = state.snapshot;
    return Container(
      width: 240,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 22, 20, 18),
            child: Row(
              children: [
                AppLogo(size: 38),
                SizedBox(width: 11),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('TrendHub', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: -0.2, height: 1.25)),
                    SizedBox(height: 1),
                    Text('热点选题聚合台', style: TextStyle(fontSize: 11.5, color: AppColors.faint)),
                  ],
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(22, 0, 22, 8),
            child: SectionLabel('工作台'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                _NavTile(
                  icon: Icons.local_fire_department_rounded,
                  label: '热榜',
                  count: snap?.total,
                  selected: tab == 0,
                  onTap: () => onTab(0),
                ),
                const SizedBox(height: 4),
                _NavTile(
                  icon: Icons.bookmarks_rounded,
                  label: '选题库',
                  count: state.topics.length,
                  selected: tab == 1,
                  onTap: () => onTab(1),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
            child: Row(
              children: [
                const SectionLabel('数据源'),
                const Spacer(),
                if (state.loadingHot)
                  const SizedBox(
                    width: 11,
                    height: 11,
                    child: CircularProgressIndicator(strokeWidth: 1.6),
                  ),
              ],
            ),
          ),
          Expanded(
            child: snap == null
                ? ListView(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    children: [
                      for (var i = 0; i < 7; i++)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                          child: Row(
                            children: [
                              _Dot(color: AppColors.line),
                              SizedBox(width: 9),
                              _BarPlaceholder(width: 72),
                            ],
                          ),
                        ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    itemCount: snap.sources.length,
                    itemBuilder: (ctx, i) {
                      final s = snap.sources[i];
                      return _SourceRow(
                        source: s,
                        selected: tab == 0 && sourceFilter == s.id,
                        onTap: () => onSource(s.id),
                      );
                    },
                  ),
          ),
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AuthorEntry(onTap: onOpenAuthor),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const SectionLabel('主题色'),
                    const Spacer(),
                    Text(AppColors.palette.name, style: const TextStyle(fontSize: 11.5, color: AppColors.faint)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final p in kAppPalettes)
                      Padding(
                        padding: const EdgeInsets.only(right: 9),
                        child: PaletteDot(
                          palette: p,
                          selected: state.settings.theme == p.key,
                          onTap: () => state.setTheme(p.key),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(9),
                  onTap: onOpenSettings,
                  hoverColor: AppColors.soft,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 7),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline_rounded, size: 16, color: AppColors.faint),
                        SizedBox(width: 7),
                        Text('关于与数据', style: TextStyle(fontSize: 12.5, color: AppColors.sub)),
                        Spacer(),
                        Text('v0.2.2', style: TextStyle(fontSize: 11.5, color: AppColors.faint)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 侧边栏底部的作者入口：点头像打开「关于作者」。
class _AuthorEntry extends StatelessWidget {
  final VoidCallback onTap;
  const _AuthorEntry({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarySoft.withOpacity(0.55),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        hoverColor: AppColors.primarySoft,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              const AuthorAvatar(size: 28, fontSize: 12),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kAuthor.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.ink, height: 1.3),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      kAuthor.tagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10.5, color: AppColors.faint, height: 1.3),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 17, color: AppColors.faint),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  const _Dot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
  }
}

class _BarPlaceholder extends StatelessWidget {
  final double width;
  const _BarPlaceholder({required this.width});

  @override
  Widget build(BuildContext context) {
    return Container(width: width, height: 10, decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(5)));
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  const _NavTile({
    required this.icon,
    required this.label,
    this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        hoverColor: selected ? AppColors.primarySoft : AppColors.soft,
        child: Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(icon, size: 19, color: selected ? AppColors.primary : AppColors.sub),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.primary : AppColors.ink,
                ),
              ),
              const Spacer(),
              if (count != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: selected ? Colors.white.withOpacity(0.75) : AppColors.soft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: selected ? AppColors.primary : AppColors.sub,
                      height: 1.2,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourceRow extends StatelessWidget {
  final SourceResult source;
  final bool selected;
  final VoidCallback onTap;

  const _SourceRow({required this.source, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final failed = source.error != null;
    final dotColor = failed ? AppColors.amber : (selected ? AppColors.primary : AppColors.faint.withOpacity(0.5));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Material(
        color: selected ? AppColors.primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: onTap,
          hoverColor: selected ? AppColors.primarySoft : AppColors.soft,
          child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                _Dot(color: dotColor),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    source.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? AppColors.primary : AppColors.sub,
                    ),
                  ),
                ),
                if (failed)
                  Tooltip(
                    message: '抓取失败：${source.error}',
                    child: const Icon(Icons.error_outline_rounded, size: 14, color: AppColors.amber),
                  ),
                if (failed && source.count > 0) const SizedBox(width: 4),
                if (source.count > 0 || !failed)
                  Text(
                    '${source.count}',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: selected ? AppColors.primary : AppColors.faint,
                      fontWeight: FontWeight.w500,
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

class _MobileHeader extends StatelessWidget {
  final AppState state;
  final int tab;
  final VoidCallback onRefresh;
  final VoidCallback onOpenSettings;

  const _MobileHeader({
    required this.state,
    required this.tab,
    required this.onRefresh,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
        child: Row(
          children: [
            const AppLogo(size: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tab == 0 ? '热榜' : '选题库',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, height: 1.2, letterSpacing: -0.2),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    tab == 0 ? '今日热点，一屏看完' : '攒下的选题与进度',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.faint),
                  ),
                ],
              ),
            ),
            if (tab == 0)
              IconButton(
                tooltip: '刷新热榜',
                onPressed: state.loadingHot ? null : onRefresh,
                icon: state.loadingHot
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.refresh_rounded, size: 22, color: AppColors.sub),
              ),
            IconButton(
              tooltip: '外观与关于',
              onPressed: onOpenSettings,
              icon: const Icon(Icons.tune_rounded, size: 21, color: AppColors.sub),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileNav extends StatelessWidget {
  final AppState state;
  final int tab;
  final ValueChanged<int> onTab;

  const _MobileNav({required this.state, required this.tab, required this.onTab});

  @override
  Widget build(BuildContext context) {
    final count = state.topics.length;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: NavigationBar(
        height: 62,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: AppColors.primarySoft,
        selectedIndex: tab,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: onTab,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.local_fire_department_outlined, color: AppColors.sub),
            selectedIcon: Icon(Icons.local_fire_department_rounded, color: AppColors.primary),
            label: '热榜',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: count > 0,
              backgroundColor: AppColors.primary,
              label: Text('$count'),
              child: const Icon(Icons.bookmarks_outlined, color: AppColors.sub),
            ),
            selectedIcon: Badge(
              isLabelVisible: count > 0,
              backgroundColor: AppColors.primary,
              label: Text('$count'),
              child: Icon(Icons.bookmarks_rounded, color: AppColors.primary),
            ),
            label: '选题库',
          ),
        ],
      ),
    );
  }
}
