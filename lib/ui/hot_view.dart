import 'package:flutter/material.dart';

import '../core/models.dart';
import '../state/app_state.dart';
import 'theme.dart';
import 'ui_util.dart';
import 'widgets.dart';

class HotView extends StatefulWidget {
  final AppState state;
  final String sourceFilter;
  final ValueChanged<String> onSourceFilterChanged;

  const HotView({
    super.key,
    required this.state,
    required this.sourceFilter,
    required this.onSourceFilterChanged,
  });

  @override
  State<HotView> createState() => _HotViewState();
}

class _Row {
  final FeedItem item;
  final int rank;
  const _Row(this.item, this.rank);
}

class _HotViewState extends State<HotView> {
  final _searchC = TextEditingController();
  final _searchF = FocusNode();
  final _scrollC = ScrollController();
  bool _searchFocus = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchF.addListener(() => setState(() => _searchFocus = _searchF.hasFocus));
  }

  @override
  void dispose() {
    _searchC.dispose();
    _searchF.dispose();
    _scrollC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final snap = state.snapshot;
    final wide = MediaQuery.sizeOf(context).width >= 920;
    final hPad = wide ? 28.0 : 16.0;

    final header = wide
        ? Padding(
            padding: EdgeInsets.fromLTRB(hPad, 26, hPad, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('热榜', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.3, height: 1.25)),
                      SizedBox(height: 3),
                      Text('多个平台的热点汇成一屏，挑值得写的', style: TextStyle(fontSize: 12.5, color: AppColors.sub)),
                    ],
                  ),
                ),
                _searchBox(width: 300),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      snap != null ? '更新于 ${clockText(snap.updatedAt)}' : '尚未更新',
                      style: const TextStyle(fontSize: 11.5, color: AppColors.faint, height: 1.3),
                    ),
                    const SizedBox(height: 4),
                    AppButton(
                      label: state.loadingHot ? '抓取中' : '刷新热榜',
                      icon: Icons.refresh_rounded,
                      loading: state.loadingHot,
                      onTap: state.loadingHot ? null : () => state.refreshHot(force: true),
                    ),
                  ],
                ),
              ],
            ),
          )
        : Padding(
            padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 0),
            child: Row(
              children: [
                Expanded(child: _searchBox()),
                const SizedBox(width: 10),
                Text(
                  snap != null ? '更新于 ${clockText(snap.updatedAt)}' : '',
                  style: const TextStyle(fontSize: 11.5, color: AppColors.faint),
                ),
              ],
            ),
          );

    final failed = snap == null ? const <SourceResult>[] : snap.sources.where((s) => s.error != null).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        _chipsRow(snap, wide, hPad),
        if (failed.isNotEmpty)
          Padding(
            padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(color: AppColors.amberSoft, borderRadius: BorderRadius.circular(9)),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, size: 14, color: AppColors.amber),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${failed.map((s) => s.name).join('、')} 抓取失败，其余来源正常',
                      style: const TextStyle(fontSize: 12, color: AppColors.amber, height: 1.4),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        Expanded(child: _body(snap, wide, hPad)),
      ],
    );
  }

  Widget _searchBox({double? width}) {
    return Container(
      width: width,
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: _searchFocus ? AppColors.primary : AppColors.line, width: _searchFocus ? 1.3 : 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 18, color: AppColors.faint),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchC,
              focusNode: _searchF,
              onChanged: (v) => setState(() => _query = v),
              textInputAction: TextInputAction.search,
              style: const TextStyle(fontSize: 13, color: AppColors.ink),
              decoration: const InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: '搜索标题、作者、关键词…',
                hintStyle: TextStyle(fontSize: 13, color: AppColors.faint),
              ),
            ),
          ),
          if (_query.isNotEmpty)
            IconGhost(
              icon: Icons.close_rounded,
              tooltip: '清空搜索',
              size: 15,
              onTap: () {
                _searchC.clear();
                setState(() => _query = '');
              },
            ),
        ],
      ),
    );
  }

  Widget _chipsRow(HotSnapshot? snap, bool wide, double hPad) {
    final chips = <Widget>[
      AppChip(
        label: '全部',
        count: snap?.total,
        selected: widget.sourceFilter == 'all',
        onTap: () => widget.onSourceFilterChanged('all'),
      ),
      if (snap != null)
        for (final s in snap.sources)
          AppChip(
            label: s.name,
            count: s.count,
            selected: widget.sourceFilter == s.id,
            showDot: s.error != null,
            tooltip: s.error != null ? '抓取失败：${s.error}' : null,
            onTap: () => widget.onSourceFilterChanged(s.id),
          ),
    ];
    if (wide) {
      return Padding(
        padding: EdgeInsets.fromLTRB(hPad, 18, hPad, 0),
        child: Wrap(spacing: 8, runSpacing: 8, children: chips),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: hPad),
        child: Row(
          children: [
            for (final c in chips) Padding(padding: const EdgeInsets.only(right: 8), child: c),
          ],
        ),
      ),
    );
  }

  Widget _body(HotSnapshot? snap, bool wide, double hPad) {
    final state = widget.state;
    if (snap == null) {
      if (state.loadingHot || !state.loadedOnce) return _loadingGrid(wide, hPad);
      return EmptyState(
        icon: Icons.cloud_off_rounded,
        title: '热榜暂时没加载出来',
        subtitle: state.hotError ?? '请检查网络后重试',
        action: AppButton(
          label: '重新加载',
          icon: Icons.refresh_rounded,
          primary: true,
          onTap: () => state.refreshHot(force: true),
        ),
      );
    }

    final q = _query.trim().toLowerCase();
    final saved = <String>{for (final t in state.topics) t.url};
    final rows = <_Row>[];
    for (final s in snap.sources) {
      if (widget.sourceFilter != 'all' && s.id != widget.sourceFilter) continue;
      for (var i = 0; i < s.items.length; i++) {
        final it = s.items[i];
        if (q.isNotEmpty) {
          final hay = '${it.title} ${it.author} ${it.summary} ${it.sourceName} ${it.tag}'.toLowerCase();
          if (!hay.contains(q)) continue;
        }
        rows.add(_Row(it, i + 1));
      }
    }

    if (rows.isEmpty) {
      final onlySource = widget.sourceFilter != 'all' ? snap.sourceById(widget.sourceFilter) : null;
      return EmptyState(
        icon: q.isNotEmpty ? Icons.search_off_rounded : Icons.inbox_rounded,
        title: q.isNotEmpty ? '没有匹配「${_query.trim()}」的内容' : '这个来源暂时没有内容',
        subtitle: q.isNotEmpty
            ? '换个关键词，或切换来源试试'
            : (onlySource?.error != null ? '抓取失败：${onlySource!.error}\n可以点右上角刷新重试' : '点「刷新热榜」重新抓取'),
      );
    }

    return RefreshIndicator(
      onRefresh: () => state.refreshHot(force: true),
      color: AppColors.primary,
      child: Scrollbar(
        controller: _scrollC,
        child: SingleChildScrollView(
          controller: _scrollC,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 36),
          child: LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              final cols = w >= 1040 ? 3 : (w >= 680 ? 2 : 1);
              const gap = 14.0;
              final cardW = (w - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final r in rows)
                    SizedBox(
                      width: cardW,
                      child: _FeedCard(
                        item: r.item,
                        rank: r.rank,
                        saved: saved.contains(r.item.url),
                        onAdd: () => _add(r.item),
                        onCopy: () => copyText(context, r.item.title, message: '标题已复制'),
                        onOpen: () => openExternal(context, r.item.url),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _add(FeedItem item) async {
    final added = await widget.state.addTopic(item);
    if (!mounted) return;
    toast(context, added ? '已加入选题库' : '这个已经在选题库里了');
  }

  Widget _loadingGrid(bool wide, double hPad) {
    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 36),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final cols = w >= 1040 ? 3 : (w >= 680 ? 2 : 1);
          const gap = 14.0;
          final cardW = (w - gap * (cols - 1)) / cols;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (var i = 0; i < cols * 2; i++) SizedBox(width: cardW, child: const SkeletonCard()),
            ],
          );
        },
      ),
    );
  }
}

class _FeedCard extends StatelessWidget {
  final FeedItem item;
  final int rank;
  final bool saved;
  final VoidCallback onAdd;
  final VoidCallback onCopy;
  final VoidCallback onOpen;

  const _FeedCard({
    required this.item,
    required this.rank,
    required this.saved,
    required this.onAdd,
    required this.onCopy,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final top3 = rank <= 3;
    final hasMeta = item.author.isNotEmpty || item.heat.isNotEmpty;
    return HoverCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: top3 ? AppColors.primarySoft : AppColors.soft,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  rank < 10 ? '0$rank' : '$rank',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: top3 ? AppColors.primary : AppColors.faint,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(child: SoftBadge(text: item.sourceName, fg: AppColors.primary, bg: AppColors.primarySoft)),
              if (item.tag.isNotEmpty) ...[
                const SizedBox(width: 6),
                Flexible(child: SoftBadge(text: item.tag, fg: AppColors.sub, bg: AppColors.soft)),
              ],
              const Spacer(),
              if (item.time != null)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Text(timeAgo(item.time), style: const TextStyle(fontSize: 11.5, color: AppColors.faint)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          HoverLink(text: item.title, onTap: onOpen),
          if (item.summary.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              item.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, color: AppColors.sub, height: 1.55),
            ),
          ],
          if (hasMeta) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                if (item.author.isNotEmpty) ...[
                  const Icon(Icons.person_outline_rounded, size: 14, color: AppColors.faint),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      item.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppColors.faint),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                if (item.heat.isNotEmpty) ...[
                  const Icon(Icons.local_fire_department_outlined, size: 14, color: AppColors.faint),
                  const SizedBox(width: 2),
                  Text(item.heat, style: const TextStyle(fontSize: 12, color: AppColors.faint)),
                ],
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              _AddButton(saved: saved, onTap: onAdd),
              const Spacer(),
              IconGhost(icon: Icons.copy_rounded, tooltip: '复制标题', size: 16, onTap: onCopy),
              const SizedBox(width: 2),
              IconGhost(icon: Icons.open_in_new_rounded, tooltip: '打开原文', size: 16, onTap: onOpen),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final bool saved;
  final VoidCallback onTap;
  const _AddButton({required this.saved, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = saved ? AppColors.green : AppColors.primary;
    final bg = saved ? AppColors.greenSoft : AppColors.primarySoft;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        hoverColor: fg.withOpacity(0.08),
        child: Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(saved ? Icons.check_rounded : Icons.add_rounded, size: 15, color: fg),
              const SizedBox(width: 4),
              Text(
                saved ? '已加入选题' : '加入选题',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: fg, height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
