/// 热榜抓取服务：并行抓取各来源、解析、10 分钟缓存、失败重试一次。
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'models.dart';
import 'parsers.dart';
import 'sources.dart';

typedef TextFetcher = Future<String> Function(String url, Map<String, String> headers);

/// 默认抓取实现：dart:io HttpClient（自动处理 gzip，跟随重定向）。
Future<String> httpGetText(String url, Map<String, String> headers) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  try {
    final req = await client.getUrl(Uri.parse(url)).timeout(const Duration(seconds: 10));
    req.followRedirects = true;
    req.maxRedirects = 5;
    headers.forEach((k, v) => req.headers.set(k, v));
    final resp = await req.close().timeout(const Duration(seconds: 12));
    final bytes = await resp.fold<List<int>>(<int>[], (a, b) => a..addAll(b));
    final text = utf8.decode(bytes, allowMalformed: true);
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw _HttpStatusException(resp.statusCode);
    }
    return text;
  } finally {
    client.close(force: true);
  }
}

class _HttpStatusException implements Exception {
  final int status;
  const _HttpStatusException(this.status);
}

String describeFetchError(Object e) {
  if (e is _HttpStatusException) return 'HTTP ${e.status}';
  if (e is FormatException) return e.message;
  if (e is TimeoutException) return '请求超时';
  if (e is SocketException) return '网络连接失败';
  final s = e.toString().replaceFirst('Exception: ', '');
  return s.length > 60 ? '${s.substring(0, 60)}…' : s;
}

class FeedService {
  final List<SourceDef> sources;
  final Duration ttl;
  final DateTime Function() _now;
  final TextFetcher _fetchText;
  final Duration retryDelay;
  final Map<String, SourceResult> _cache = {};

  FeedService({
    List<SourceDef>? sources,
    this.ttl = const Duration(minutes: 10),
    DateTime Function()? now,
    TextFetcher? fetchText,
    this.retryDelay = const Duration(milliseconds: 500),
  })  : sources = sources ?? kSources,
        _now = now ?? DateTime.now,
        _fetchText = fetchText ?? httpGetText;

  Future<HotSnapshot> load({bool force = false}) async {
    final results = await Future.wait(sources.map((s) => _loadOne(s, force: force)));
    return HotSnapshot(updatedAt: _now(), sources: results);
  }

  Future<SourceResult> _loadOne(SourceDef def, {required bool force}) async {
    final cached = _cache[def.id];
    if (!force && cached != null && _now().difference(cached.fetchedAt ?? DateTime(2000)) < ttl) {
      return cached;
    }
    try {
      final items = await _fetchWithRetry(def);
      final res = SourceResult(id: def.id, name: def.name, items: items, fetchedAt: _now());
      _cache[def.id] = res;
      return res;
    } catch (e) {
      // 抓取失败：保留上一次的条目（如果有），并把错误抛给界面提示
      return SourceResult(
        id: def.id,
        name: def.name,
        items: cached?.items ?? const [],
        error: describeFetchError(e),
        fetchedAt: cached?.fetchedAt,
      );
    }
  }

  Future<List<FeedItem>> _fetchWithRetry(SourceDef def) async {
    try {
      return await _fetchOnce(def);
    } catch (_) {
      await Future<void>.delayed(retryDelay);
      return _fetchOnce(def);
    }
  }

  Future<List<FeedItem>> _fetchOnce(SourceDef def) async {
    final text = await _fetchText(def.url, def.headers ?? kDefaultHeaders);
    final parsed = def.parse(text);
    final items = <FeedItem>[];
    for (final x in parsed) {
      if (x.title.isEmpty || x.url.isEmpty) continue;
      items.add(FeedItem(
        id: stableId('${def.id}|${x.url}'),
        sourceId: def.id,
        sourceName: def.name,
        title: x.title,
        url: x.url,
        author: x.author,
        heat: x.heat,
        tag: x.tag,
        summary: x.summary,
        time: x.time,
      ));
    }
    return items;
  }
}
