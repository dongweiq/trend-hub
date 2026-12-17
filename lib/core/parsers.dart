/// 纯函数解析器：RSS / 各平台 JSON → ParsedItem。不依赖网络与 Flutter，方便单测。
library;

import 'dart:convert';
import 'dart:io' show HttpDate;

class ParsedItem {
  final String title;
  final String url;
  final String author;
  final String heat;
  final String tag;
  final String summary;
  final DateTime? time;

  const ParsedItem({
    required this.title,
    required this.url,
    this.author = '',
    this.heat = '',
    this.tag = '',
    this.summary = '',
    this.time,
  });
}

String fmtCount(dynamic raw) {
  final n = raw is num ? raw.toDouble() : double.tryParse('$raw') ?? 0;
  String cut(double v) {
    final s = v.toStringAsFixed(1);
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }

  if (n >= 1e8) return '${cut(n / 1e8)} 亿';
  if (n >= 1e4) return '${cut(n / 1e4)} 万';
  return n.round().toString();
}

String decodeEntities(String input) {
  var s = input.replaceAllMapped(RegExp(r'<!\[CDATA\[([\s\S]*?)\]\]>'), (m) => m.group(1) ?? '');
  s = s
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>');
  s = s.replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);'), (m) {
    final code = int.tryParse(m.group(1) ?? '', radix: 16);
    return code == null ? m.group(0)! : String.fromCharCode(code);
  });
  s = s.replaceAllMapped(RegExp(r'&#(\d+);'), (m) {
    final code = int.tryParse(m.group(1) ?? '');
    return code == null ? m.group(0)! : String.fromCharCode(code);
  });
  return s.replaceAll('&amp;', '&');
}

String stripHtml(String input) {
  // 先解开 CDATA（否则 <![CDATA[...]]> 会被当成 HTML 标签整段剥掉），再剥标签、还原实体。
  final unwrapped = input.replaceAllMapped(RegExp(r'<!\[CDATA\[([\s\S]*?)\]\]>'), (m) => m.group(1) ?? '');
  final noTags = unwrapped.replaceAll(RegExp(r'<[^>]+>'), ' ');
  return decodeEntities(noTags).replaceAll(RegExp(r'\s+'), ' ').trim();
}

String _collapse(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

String _str(dynamic v) => v == null ? '' : '$v';

/// 稳定的短 ID：同一来源下相同 URL（或标题）始终得到同一个 ID。
String stableId(String input) {
  var h1 = 0x811c9dc5;
  var h2 = 0xc2b2ae35;
  for (final c in utf8.encode(input)) {
    h1 = ((h1 ^ c) * 0x01000193) & 0xFFFFFFFF;
    h2 = (((h2 ^ c) * 0x85ebca6b) & 0xFFFFFFFF) ^ (h2 >> 13);
  }
  return h1.toRadixString(16).padLeft(8, '0') + h2.toRadixString(16).padLeft(8, '0');
}

DateTime? _parseRssDate(String raw) {
  if (raw.isEmpty) return null;
  try {
    return HttpDate.parse(raw).toLocal();
  } catch (_) {}
  final t = DateTime.tryParse(raw);
  return t?.toLocal();
}

List<ParsedItem> parseRss(String xml) {
  final out = <ParsedItem>[];
  final blocks = RegExp(r'<item[\s>][\s\S]*?</item>').allMatches(xml);
  for (final b in blocks) {
    final block = b.group(0)!;
    String pick(String tag) {
      final m = RegExp('<$tag[^>]*>([\\s\\S]*?)</$tag>').firstMatch(block);
      return m == null ? '' : (m.group(1) ?? '').trim();
    }

    final title = stripHtml(pick('title'));
    var link = decodeEntities(pick('link')).trim();
    if (link.isEmpty) link = decodeEntities(pick('guid')).trim();
    if (title.isEmpty || link.isEmpty) continue;
    var desc = pick('description');
    if (desc.isEmpty) desc = pick('content:encoded');
    final summary = stripHtml(desc);
    out.add(ParsedItem(
      title: title,
      url: link,
      summary: summary.length > 110 ? summary.substring(0, 110) : summary,
      time: _parseRssDate(pick('pubDate').isNotEmpty ? pick('pubDate') : pick('updated')),
    ));
  }
  return out;
}

List<ParsedItem> parseToutiao(dynamic json) {
  final data = (json is Map ? json['data'] : null);
  if (data is! List) return const [];
  return data.whereType<Map>().map((v) {
    final url = _str(v['Url']).split('?').first;
    return ParsedItem(
      title: _str(v['Title']).trim(),
      url: url,
      heat: '${fmtCount(v['HotValue'])} 热度',
    );
  }).toList();
}

List<ParsedItem> parseBilibili(dynamic json) {
  final map = json is Map ? json : const <String, dynamic>{};
  final code = map['code'];
  if (code is num && code != 0) {
    throw FormatException('B站接口返回 code $code（触发风控）');
  }
  final list = ((map['data'] as Map?)?['list'] as List?) ?? const [];
  return list.whereType<Map>().map((v) {
    final owner = v['owner'] as Map?;
    final stat = v['stat'] as Map?;
    final bvid = _str(v['bvid']);
    final shortLink = _str(v['short_link_v2']);
    final pub = v['pubdate'];
    final desc = _collapse(_str(v['desc']));
    return ParsedItem(
      title: _str(v['title']).trim(),
      url: shortLink.isNotEmpty ? shortLink : 'https://www.bilibili.com/video/$bvid',
      author: _str(owner?['name']),
      heat: '${fmtCount(stat?['view'])} 播放',
      summary: desc.length > 90 ? desc.substring(0, 90) : desc,
      time: pub is num ? DateTime.fromMillisecondsSinceEpoch(pub.toInt() * 1000, isUtc: true).toLocal() : null,
    );
  }).toList();
}

List<ParsedItem> parseJuejin(dynamic json) {
  final data = (json is Map ? json['data'] : null);
  if (data is! List) return const [];
  return data.whereType<Map>().map((d) {
    final content = d['content'] as Map? ?? const {};
    final author = d['author'] as Map? ?? const {};
    final counter = d['content_counter'] as Map? ?? const {};
    final brief = _collapse(_str(content['brief']));
    return ParsedItem(
      title: _str(content['title']).trim(),
      url: 'https://juejin.cn/post/${_str(content['content_id'])}',
      author: _str(author['name']),
      heat: '${fmtCount(counter['view'])} 阅读',
      summary: brief.length > 90 ? brief.substring(0, 90) : brief,
    );
  }).toList();
}

List<ParsedItem> parseV2ex(dynamic json) {
  if (json is! List) return const [];
  return json.whereType<Map>().map((t) {
    final member = t['member'] as Map?;
    final node = t['node'] as Map?;
    final created = t['created'];
    final content = _collapse(_str(t['content']));
    return ParsedItem(
      title: _str(t['title']).trim(),
      url: _str(t['url']).isNotEmpty ? _str(t['url']) : 'https://www.v2ex.com/t/${_str(t['id'])}',
      author: _str(member?['username']),
      heat: '${_str(t['replies']).isEmpty ? '0' : _str(t['replies'])} 回复',
      tag: _str(node?['title']),
      summary: content.length > 90 ? content.substring(0, 90) : content,
      time: created is num ? DateTime.fromMillisecondsSinceEpoch(created.toInt() * 1000, isUtc: true).toLocal() : null,
    );
  }).toList();
}
