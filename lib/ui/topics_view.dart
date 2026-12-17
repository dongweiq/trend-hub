import 'package:flutter/material.dart';

import '../core/models.dart';
import '../state/app_state.dart';
import 'theme.dart';
import 'ui_util.dart';
import 'widgets.dart';

class TopicsView extends StatefulWidget {
  final AppState state;
  final VoidCallback onGoHot;

  const TopicsView({super.key, required this.state, required this.onGoHot});

  @override
  State<TopicsView> createState() => _TopicsViewState();
}

class _TopicsViewState extends State<TopicsView> {
  String _statusFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final wide = MediaQuery.sizeOf(context).width >= 920;
    final hPad = wide ? 28.0 : 16.0;

    final counts = <String, int>{'all': state.topics.length, 'inbox': 0, 'writing': 0, 'done': 0};
    for (final t in state.topics) {
      counts[t.status] = (counts[t.status] ?? 0) + 1;
    }
    final list = state.topics.where((t) => _statusFilter == 'all' || t.status == _statusFilter).toList();

    final header = wide
        ? Padding(
            padding: EdgeInsets.fromLTRB(hPad, 26, hPad, 0),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('选题库', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.3, height: 1.25)),
                      SizedBox(height: 3),
                      Text('把值得写的热点攒在这里，按进度一步步推进', style: TextStyle(fontSize: 12.5, color: AppColors.sub)),
                    ],
                  ),
                ),
                AppButton(
                  label: '复制全部标题',
                  icon: Icons.copy_all_rounded,
                  onTap: list.isEmpty ? null : () => _copyAll(context, list),
                ),
              ],
            ),
          )
        : Padding(
            padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    state.topics.isEmpty ? '还没有选题' : '共 ${state.topics.length} 条，${counts['inbox']} 条待写',
                    style: const TextStyle(fontSize: 12.5, color: AppColors.sub),
                  ),
                ),
                AppButton(
                  label: '复制全部标题',
                  icon: Icons.copy_all_rounded,
                  height: 34,
                  onTap: list.isEmpty ? null : () => _copyAll(context, list),
                ),
              ],
            ),
          );

    final chips = <Widget>[
      AppChip(label: '全部', count: counts['all'], selected: _statusFilter == 'all', onTap: () => setState(() => _statusFilter = 'all')),
      for (final s in kTopicStatuses)
        AppChip(
          label: topicStatusLabel(s),
          count: counts[s] ?? 0,
          selected: _statusFilter == s,
          onTap: () => setState(() => _statusFilter = s),
        ),
    ];

    final chipsRow = wide
        ? Padding(padding: EdgeInsets.fromLTRB(hPad, 18, hPad, 0), child: Wrap(spacing: 8, runSpacing: 8, children: chips))
        : Padding(
            padding: const EdgeInsets.only(top: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: hPad),
              child: Row(children: [for (final c in chips) Padding(padding: const EdgeInsets.only(right: 8), child: c)]),
            ),
          );

    Widget body;
    if (list.isEmpty) {
      body = EmptyState(
        icon: state.topics.isEmpty ? Icons.bookmarks_outlined : Icons.filter_list_off_rounded,
        title: state.topics.isEmpty ? '选题库还是空的' : '这个状态下还没有选题',
        subtitle: state.topics.isEmpty ? '在「热榜」里看到值得写的，点「加入选题」就会出现在这里' : '换个状态筛选看看',
        action: state.topics.isEmpty
            ? AppButton(label: '去热榜逛逛', icon: Icons.local_fire_department_rounded, primary: true, onTap: widget.onGoHot)
            : null,
      );
    } else {
      body = Scrollbar(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(
                children: [
                  for (var i = 0; i < list.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _TopicCard(key: ValueKey(list[i].id), topic: list[i], state: state),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        chipsRow,
        Expanded(child: body),
      ],
    );
  }

  void _copyAll(BuildContext context, List<Topic> list) {
    final lines = <String>[];
    for (var i = 0; i < list.length; i++) {
      final t = list[i];
      final note = t.note.trim();
      lines.add('${i + 1}. ${t.title}${note.isEmpty ? '' : '（$note）'}');
    }
    copyText(context, lines.join('\n'), message: '已复制 ${list.length} 条选题标题');
  }
}

class _TopicCard extends StatelessWidget {
  final Topic topic;
  final AppState state;

  const _TopicCard({super.key, required this.topic, required this.state});

  @override
  Widget build(BuildContext context) {
    return HoverCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _StatusMenu(
                      status: topic.status,
                      onChanged: (v) => _changeStatus(context, v),
                    ),
                    const SizedBox(width: 8),
                    if (topic.sourceName.isNotEmpty) ...[
                      Flexible(child: SoftBadge(text: topic.sourceName, fg: AppColors.primary, bg: AppColors.primarySoft)),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        '加入于 ${timeAgo(topic.createdAt)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11.5, color: AppColors.faint),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                HoverLink(
                  text: topic.title,
                  maxLines: 4,
                  onTap: () => openExternal(context, topic.url),
                ),
                const SizedBox(height: 10),
                _NoteField(
                  initial: topic.note,
                  onSave: (v) => state.updateTopicNote(topic.id, v),
                ),
                if (topic.summary.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    topic.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AppColors.faint, height: 1.5),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              IconGhost(
                icon: Icons.copy_rounded,
                tooltip: '复制标题',
                size: 16,
                onTap: () => copyText(context, topic.title, message: '标题已复制'),
              ),
              const SizedBox(height: 2),
              IconGhost(
                icon: Icons.open_in_new_rounded,
                tooltip: '打开原文',
                size: 16,
                onTap: () => openExternal(context, topic.url),
              ),
              const SizedBox(height: 2),
              IconGhost(
                icon: Icons.delete_outline_rounded,
                tooltip: '删除',
                size: 17,
                color: AppColors.faint,
                onTap: () => _confirmDelete(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _changeStatus(BuildContext context, String status) async {
    await state.updateTopicStatus(topic.id, status);
    if (!context.mounted) return;
    toast(context, '状态已改为「${topicStatusLabel(status)}」');
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除这条选题？'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(topic.title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.ink, height: 1.5)),
            const SizedBox(height: 8),
            const Text('删除后无法恢复，确定从选题库移除吗？', style: TextStyle(fontSize: 13, color: AppColors.sub)),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消', style: TextStyle(color: AppColors.sub)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await state.deleteTopic(topic.id);
      if (context.mounted) toast(context, '已删除');
    }
  }
}

class _StatusMenu extends StatelessWidget {
  final String status;
  final ValueChanged<String> onChanged;

  const _StatusMenu({required this.status, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final st = statusStyle(status);
    return PopupMenuButton<String>(
      tooltip: '更改状态',
      position: PopupMenuPosition.under,
      offset: const Offset(0, 4),
      onSelected: onChanged,
      itemBuilder: (ctx) => [
        for (final s in kTopicStatuses)
          PopupMenuItem<String>(
            value: s,
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Container(width: 6, height: 6, decoration: BoxDecoration(color: statusStyle(s).fg, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Text(
                  topicStatusLabel(s),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: s == status ? FontWeight.w700 : FontWeight.w500,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        height: 28,
        padding: const EdgeInsets.only(left: 10, right: 6),
        decoration: BoxDecoration(color: st.bg, borderRadius: BorderRadius.circular(999)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 6, height: 6, decoration: BoxDecoration(color: st.fg, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(topicStatusLabel(status), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: st.fg, height: 1.2)),
            const SizedBox(width: 2),
            Icon(Icons.arrow_drop_down_rounded, size: 17, color: st.fg),
          ],
        ),
      ),
    );
  }
}

class _NoteField extends StatefulWidget {
  final String initial;
  final ValueChanged<String> onSave;

  const _NoteField({required this.initial, required this.onSave});

  @override
  State<_NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<_NoteField> {
  late final TextEditingController _c = TextEditingController(text: widget.initial);
  late final FocusNode _f = FocusNode();

  @override
  void initState() {
    super.initState();
    _f.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _f.removeListener(_onFocusChange);
    _f.dispose();
    _c.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_f.hasFocus) return;
    final v = _c.text.trim();
    if (v != widget.initial.trim()) widget.onSave(v);
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _c,
      focusNode: _f,
      minLines: 1,
      maxLines: 3,
      style: const TextStyle(fontSize: 12.5, color: AppColors.ink, height: 1.45),
      onTapOutside: (_) => _f.unfocus(),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.soft,
        hintText: '写一句选题角度或备注…',
        hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.faint),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: BorderSide(color: AppColors.primary.withOpacity(0.55), width: 1.2),
        ),
      ),
    );
  }
}
