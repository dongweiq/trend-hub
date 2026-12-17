import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:trend_hub/core/feed_service.dart';
import 'package:trend_hub/core/parsers.dart';
import 'package:trend_hub/core/sources.dart';

/// 构造两个测试来源（alpha / beta），用于验证缓存、重试与错误保留旧数据。
List<SourceDef> _testSources() {
  return const [
    SourceDef(
      id: 'alpha',
      name: '来源A',
      url: 'https://alpha.example/hot',
      parse: _parseJsonList,
    ),
    SourceDef(
      id: 'beta',
      name: '来源B',
      url: 'https://beta.example/hot',
      parse: _parseJsonList,
    ),
  ];
}

List<ParsedItem> _parseJsonList(String body) {
  final list = jsonDecode(body) as List;
  return [
    for (final x in list)
      ParsedItem(title: x['title'] as String, url: x['url'] as String, heat: x['heat'] as String? ?? ''),
  ];
}

void main() {
  test('并行抓取并按来源聚合，带来源名', () async {
    final calls = <String, int>{};
    final svc = FeedService(
      sources: _testSources(),
      fetchText: (url, headers) async {
        calls[url] = (calls[url] ?? 0) + 1;
        if (url.contains('alpha')) {
          return jsonEncode([
            {'title': 'A1', 'url': 'https://alpha.example/1'},
            {'title': 'A2', 'url': 'https://alpha.example/2', 'heat': '10 热度'},
          ]);
        }
        return jsonEncode([
          {'title': 'B1', 'url': 'https://beta.example/1'},
        ]);
      },
      retryDelay: Duration.zero,
    );

    final snap = await svc.load(force: true);
    expect(snap.total, 3);
    expect(snap.sourceById('alpha')!.count, 2);
    expect(snap.sourceById('beta')!.count, 1);
    expect(snap.sourceById('alpha')!.items.first.sourceName, '来源A');
    expect(snap.sourceById('alpha')!.items.first.id.length, 16);
  });

  test('TTL 内命中缓存，force 或过期后重新抓取', () async {
    var now = DateTime(2026, 12, 18, 10);
    var calls = 0;
    final svc = FeedService(
      sources: _testSources(),
      fetchText: (url, headers) async {
        calls++;
        return jsonEncode([
          {'title': 'T$calls', 'url': 'https://x.test/$calls'}
        ]);
      },
      ttl: const Duration(minutes: 10),
      now: () => now,
      retryDelay: Duration.zero,
    );

    await svc.load();
    final first = calls;
    await svc.load();
    expect(calls, first, reason: 'TTL 内不应重复抓取');

    now = now.add(const Duration(minutes: 11));
    await svc.load();
    expect(calls, greaterThan(first), reason: '过期后应重新抓取');

    final before = calls;
    await svc.load(force: true);
    expect(calls, greaterThan(before), reason: 'force 应跳过缓存');
  });

  test('失败自动重试一次；仍失败时保留上次条目并附带错误信息', () async {
    var failBeta = false;
    var betaCalls = 0;
    final svc = FeedService(
      sources: _testSources(),
      fetchText: (url, headers) async {
        if (url.contains('beta')) {
          betaCalls++;
          if (failBeta) throw Exception('HTTP 503');
        }
        return jsonEncode([
          {'title': url.contains('beta') ? 'B' : 'A', 'url': 'https://x.test/1'}
        ]);
      },
      retryDelay: Duration.zero,
    );

    final ok = await svc.load(force: true);
    expect(ok.total, 2);
    expect(betaCalls, 1);

    failBeta = true;
    betaCalls = 0;
    final failed = await svc.load(force: true);
    expect(betaCalls, 2, reason: '失败后应重试一次');
    final beta = failed.sourceById('beta')!;
    expect(beta.error, contains('HTTP 503'));
    expect(beta.count, 1, reason: '应保留上次抓到的条目');
    expect(failed.sourceById('alpha')!.error, isNull);
  });
}
