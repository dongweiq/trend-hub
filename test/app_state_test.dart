import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trend_hub/core/feed_service.dart';
import 'package:trend_hub/core/models.dart';
import 'package:trend_hub/core/sources.dart';
import 'package:trend_hub/core/storage.dart';
import 'package:trend_hub/state/app_state.dart';

import 'helpers.dart';

void main() {
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('trend_hub_state_');
  });

  tearDown(() async {
    try { await tmp.delete(recursive: true); } catch (_) {}
  });

  FeedItem sampleItem(String url) => FeedItem(
        id: 'id-$url',
        sourceId: 'juejin',
        sourceName: '掘金',
        title: '标题 $url',
        url: url,
      );

  test('初始化：加载热榜快照，默认设置与空选题库', () async {
    final state = await buildTestState(tmp);
    expect(state.snapshot, isNotNull);
    expect(state.snapshot!.total, 8);
    expect(state.snapshot!.sources.length, 7);
    expect(state.hotError, isNull);
    expect(state.topics, isEmpty);
    expect(state.settings.theme, 'blue');
  });

  test('加入选题：同链接去重并持久化', () async {
    final state = await buildTestState(tmp);
    final item = sampleItem('https://example.com/1');

    expect(await state.addTopic(item), isTrue);
    expect(state.topics.length, 1);
    expect(state.topics.first.status, 'inbox');

    expect(await state.addTopic(item), isFalse, reason: '重复链接不应再次加入');
    expect(state.topics.length, 1);
    expect(state.hasTopicUrl(item.url), isTrue);

    final reloaded = await LocalStore(tmp).loadTopics();
    expect(reloaded.length, 1);
    expect(reloaded.first.url, item.url);
    expect(reloaded.first.sourceName, '掘金');
  });

  test('状态流转、备注、删除都会写回本机文件', () async {
    final state = await buildTestState(tmp);
    await state.addTopic(sampleItem('https://example.com/1'));
    final id = state.topics.first.id;

    await state.updateTopicStatus(id, 'writing');
    expect(state.topics.first.status, 'writing');

    await state.updateTopicNote(id, '从成本对比切入');
    expect(state.topics.first.note, '从成本对比切入');

    var saved = await LocalStore(tmp).loadTopics();
    expect(saved.first.status, 'writing');
    expect(saved.first.note, '从成本对比切入');

    await state.deleteTopic(id);
    expect(state.topics, isEmpty);
    saved = await LocalStore(tmp).loadTopics();
    expect(saved, isEmpty);
  });

  test('切换主题色会保存到设置', () async {
    final state = await buildTestState(tmp);
    await state.setTheme('violet');
    expect(state.settings.theme, 'violet');
    expect((await LocalStore(tmp).loadSettings()).theme, 'violet');
  });

  test('重启后从本机文件恢复设置与选题', () async {
    final first = await buildTestState(tmp);
    await first.setTheme('rose');
    await first.addTopic(sampleItem('https://example.com/keep'));

    final second = AppState(
      service: FeedService(fetchText: (url, headers) async => fakeFeedBody(url)),
      store: LocalStore(tmp),
    );
    await second.init();
    expect(second.settings.theme, 'rose');
    expect(second.topics.length, 1);
    expect(second.topics.first.url, 'https://example.com/keep');

    for (var i = 0; i < 200 && !second.loadedOnce; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  });

  test('所有来源都失败时给出整体错误提示', () async {
    final svc = FeedService(
      sources: [kSources.first],
      fetchText: (url, headers) async => throw Exception('boom'),
      retryDelay: Duration.zero,
    );
    final state = await buildTestState(tmp, service: svc);
    expect(state.snapshot!.total, 0);
    expect(state.hotError, isNotNull);
  });
}
