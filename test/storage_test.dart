import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:trend_hub/core/models.dart';
import 'package:trend_hub/core/storage.dart';

void main() {
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('trend_hub_test_');
  });

  tearDown(() async {
    try { await tmp.delete(recursive: true); } catch (_) {}
  });

  test('文件不存在时返回空选题与默认设置', () async {
    final store = LocalStore(tmp);
    expect(await store.loadTopics(), isEmpty);
    expect((await store.loadSettings()).theme, 'blue');
  });

  test('选题库保存与读取保持字段一致', () async {
    final store = LocalStore(tmp);
    final list = [
      Topic(
        id: 'abc123',
        title: '标题一',
        url: 'https://example.com/1',
        sourceName: '掘金',
        summary: '摘要',
        note: '从成本对比切入',
        status: 'writing',
        createdAt: DateTime(2026, 12, 18, 2, 30),
      ),
      Topic(id: 'def456', title: '标题二', url: 'https://example.com/2'),
    ];
    await store.saveTopics(list);

    final loaded = await store.loadTopics();
    expect(loaded.length, 2);
    expect(loaded[0].id, 'abc123');
    expect(loaded[0].note, '从成本对比切入');
    expect(loaded[0].status, 'writing');
    expect(loaded[0].createdAt, DateTime(2026, 12, 18, 2, 30));
    expect(loaded[1].status, 'inbox');
    expect(await File(p.join(tmp.path, 'topics.json.tmp')).exists(), isFalse, reason: '临时文件应已改名，不留残留');
  });

  test('损坏的 JSON 不导致崩溃', () async {
    final store = LocalStore(tmp);
    await File(store.topicsPath).writeAsString('{not json');
    await File(store.settingsPath).writeAsString('[1,2,3]');
    expect(await store.loadTopics(), isEmpty);
    expect((await store.loadSettings()).theme, 'blue');
  });

  test('设置保存与读取', () async {
    final store = LocalStore(tmp);
    await store.saveSettings(AppSettings(theme: 'violet'));
    expect((await store.loadSettings()).theme, 'violet');
  });
}
