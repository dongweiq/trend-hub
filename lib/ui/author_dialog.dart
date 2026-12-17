import 'package:flutter/material.dart';

import '../core/author.dart';
import 'theme.dart';
import 'ui_util.dart';
import 'widgets.dart';

/// 作者卡片头像：渐变圆形 + 首字母。
class AuthorAvatar extends StatelessWidget {
  final double size;
  final double fontSize;
  const AuthorAvatar({super.key, this.size = 40, this.fontSize = 16});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.gradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.25),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: Text(
        kAuthor.initial,
        style: TextStyle(color: Colors.white, fontSize: fontSize, fontWeight: FontWeight.w700, height: 1.2),
      ),
    );
  }
}

Future<void> showAuthorDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const _AuthorDialog(),
  );
}

class _AuthorDialog extends StatelessWidget {
  const _AuthorDialog();

  @override
  Widget build(BuildContext context) {
    const a = kAuthor;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconGhost(
                  icon: Icons.close_rounded,
                  tooltip: '关闭',
                  size: 18,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
              const AuthorAvatar(size: 72, fontSize: 30),
              const SizedBox(height: 14),
              Text(
                a.name,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.ink, height: 1.3),
              ),
              const SizedBox(height: 4),
              Text(
                a.tagline,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12.5, color: AppColors.sub, height: 1.5),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(12)),
                child: Text(
                  a.bio,
                  style: const TextStyle(fontSize: 13, color: AppColors.sub, height: 1.65),
                ),
              ),
              if (a.primary != null) ...[
                const SizedBox(height: 16),
                _PrimaryLink(link: a.primary!),
              ],
              if (a.links.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Align(alignment: Alignment.centerLeft, child: SectionLabel('其他作品与站点')),
                const SizedBox(height: 10),
                for (var i = 0; i < a.links.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _LinkTile(link: a.links[i]),
                ],
              ],
              if (a.contacts.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Align(alignment: Alignment.centerLeft, child: SectionLabel('联系我')),
                const SizedBox(height: 10),
                for (var i = 0; i < a.contacts.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _ContactTile(contact: a.contacts[i]),
                ],
              ],
              if (a.qrAsset != null) ...[
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(a.qrAsset!, width: 144, height: 144, fit: BoxFit.cover),
                ),
                const SizedBox(height: 8),
                const Text('扫码联系 / 关注', style: TextStyle(fontSize: 11.5, color: AppColors.faint)),
              ],
              const SizedBox(height: 20),
              const Divider(height: 1, color: AppColors.line),
              const SizedBox(height: 12),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppLogo(size: 16),
                  SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'TrendHub · 本地运行的热点选题工具',
                      style: TextStyle(fontSize: 11.5, color: AppColors.faint),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrimaryLink extends StatelessWidget {
  final AuthorLink link;
  const _PrimaryLink({required this.link});

  @override
  Widget build(BuildContext context) {
    final sub = link.note.isNotEmpty ? link.note : link.domain;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: () => openExternal(context, link.url),
        child: Ink(
          decoration: BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.28),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        link.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Colors.white, height: 1.3),
                      ),
                      if (sub.isNotEmpty)
                        Text(
                          sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.82), height: 1.3),
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_outward_rounded, size: 19, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

IconData _iconForLink(String label) {
  final l = label.toLowerCase();
  if (l.contains('github') || l.contains('git')) return Icons.code_rounded;
  if (l.contains('订阅') || l.contains('shop')) return Icons.shopping_bag_outlined;
  if (l.contains('视频') || l.contains('b站') || l.contains('抖音') || l.contains('youtube')) return Icons.smart_display_outlined;
  if (l.contains('文档') || l.contains('笔记') || l.contains('博客')) return Icons.article_outlined;
  return Icons.public_rounded;
}

IconData _iconForContact(String label) {
  if (label.contains('邮')) return Icons.mail_outline_rounded;
  if (label.contains('视频')) return Icons.smart_display_outlined;
  if (label.contains('公众号')) return Icons.article_outlined;
  if (label.contains('微信')) return Icons.chat_bubble_outline_rounded;
  return Icons.contact_page_outlined;
}

class _LinkTile extends StatelessWidget {
  final AuthorLink link;
  const _LinkTile({required this.link});

  @override
  Widget build(BuildContext context) {
    final sub = link.note.isNotEmpty ? '${link.note} · ${link.domain}' : link.domain;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        hoverColor: AppColors.primarySoft,
        onTap: () => openExternal(context, link.url),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(10)),
                child: Icon(_iconForLink(link.label), size: 17, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      link.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink, height: 1.35),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.faint, height: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.open_in_new_rounded, size: 15, color: AppColors.faint),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final AuthorContact contact;
  const _ContactTile({required this.contact});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 4, top: 8, bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(10)),
            child: Icon(_iconForContact(contact.label), size: 17, color: AppColors.sub),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(contact.label, style: const TextStyle(fontSize: 11.5, color: AppColors.faint, height: 1.3)),
                const SizedBox(height: 1),
                Text(
                  contact.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink, height: 1.35),
                ),
              ],
            ),
          ),
          if (contact.copyable)
            IconGhost(
              icon: Icons.copy_rounded,
              tooltip: '复制${contact.label}',
              size: 15,
              onTap: () => copyText(context, contact.value, message: '已复制${contact.label}'),
            ),
        ],
      ),
    );
  }
}
