// 视觉快照：用真实系统中文字体渲染几张界面 PNG，便于人工检查排版。
// 运行（仅本机，不参与常规单测）：
//   flutter test tool/visual_snapshot_test.dart --update-goldens
// 产物：tool/preview/*.png
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trend_hub/core/author.dart';
import 'package:trend_hub/core/feed_service.dart';
import 'package:trend_hub/core/models.dart';
import 'package:trend_hub/core/storage.dart';
import 'package:trend_hub/main.dart';
import 'package:trend_hub/state/app_state.dart';

import '../test/helpers.dart';

Future<void> _loadFont(String family, String path) async {
  final f = File(path);
  if (!await f.exists()) return;
  try {
    final bytes = await f.readAsBytes();
    final loader = FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  } catch (e) {
    debugPrint('加载字体失败 $path: $e');
  }
}

Future<AppState> _stateWithTopics(Directory tmp) async {
  final state = AppState(
    service: FeedService(fetchText: (url, headers) async => fakeFeedBody(url), retryDelay: Duration.zero),
    store: LocalStore(tmp),
  );
  await state.init();
  for (var i = 0; i < 200 && !state.loadedOnce; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  return state;
}

void main() {
  late Directory tmp;

  setUpAll(() async {
    for (final family in ['Roboto', 'Microsoft YaHei UI', '.SF UI Text', 'Segoe UI']) {
      await _loadFont(family, 'C:/Windows/Fonts/Deng.ttf');
      await _loadFont(family, 'C:/Windows/Fonts/Dengb.ttf');
    }
    await _loadFont('MaterialIcons', 'E:/Flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf');
  });

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('trend_hub_visual_');
  });

  tearDown(() async {
    try {
      await tmp.delete(recursive: true);
    } catch (_) {}
  });

  void setSurface(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('desktop hot', (tester) async {
    setSurface(tester, const Size(1400, 900));
    late AppState state;
    await tester.runAsync(() async {
      state = await _stateWithTopics(tmp);
    });
    await tester.pumpWidget(TrendHubApp(state: state));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('preview/desktop_hot.png'));
  });

  testWidgets('desktop topics', (tester) async {
    setSurface(tester, const Size(1400, 900));
    late AppState state;
    await tester.runAsync(() async {
      state = await _stateWithTopics(tmp);
      const items = [
        FeedItem(id: '1', sourceId: 'juejin', sourceName: '掘金', title: 'OpenAI 发布新工具：普通人如何用它做出第一个自动化工作流', url: 'https://example.com/1', summary: '从注册到落地，三步做出能每天省半小时的自动化流程。'),
        FeedItem(id: '2', sourceId: 'toutiao', sourceName: '头条热榜', title: '多地公布明年公积金缴存基数调整方案', url: 'https://example.com/2'),
        FeedItem(id: '3', sourceId: 'bilibili', sourceName: 'B站热门', title: '实测五款国产 AI 编程助手：谁最懂中文需求', url: 'https://example.com/3', summary: '同一道题五款工具横向对比，附完整提示词。'),
      ];
      for (final it in items) {
        await state.addTopic(it);
      }
      await state.updateTopicStatus(state.topics[0].id, 'writing');
      await state.updateTopicNote(state.topics[0].id, '从「今天就能用」的 3 个场景切入');
      await state.updateTopicStatus(state.topics[2].id, 'done');
    });
    await tester.pumpWidget(TrendHubApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.text('选题库').first);
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('preview/desktop_topics.png'));
  });

  testWidgets('mobile hot', (tester) async {
    setSurface(tester, const Size(390, 844));
    late AppState state;
    await tester.runAsync(() async {
      state = await _stateWithTopics(tmp);
    });
    await tester.pumpWidget(TrendHubApp(state: state));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('preview/mobile_hot.png'));
  });

  testWidgets('mobile topics', (tester) async {
    setSurface(tester, const Size(390, 844));
    late AppState state;
    await tester.runAsync(() async {
      state = await _stateWithTopics(tmp);
      await state.addTopic(const FeedItem(
        id: '1', sourceId: 'juejin', sourceName: '掘金',
        title: 'OpenAI 发布新工具：普通人如何用它做出第一个自动化工作流',
        url: 'https://example.com/1',
      ));
      await state.updateTopicNote(state.topics.first.id, '从「今天就能用」的 3 个场景切入');
    });
    await tester.pumpWidget(TrendHubApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.text('选题库').last);
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('preview/mobile_topics.png'));
  });

  testWidgets('desktop author', (tester) async {
    setSurface(tester, const Size(1400, 900));
    late AppState state;
    await tester.runAsync(() async {
      state = await _stateWithTopics(tmp);
    });
    await tester.pumpWidget(TrendHubApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.text(kAuthor.name));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('preview/desktop_author.png'));
  });

  testWidgets('mobile author', (tester) async {
    setSurface(tester, const Size(390, 844));
    late AppState state;
    await tester.runAsync(() async {
      state = await _stateWithTopics(tmp);
    });
    await tester.pumpWidget(TrendHubApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('外观与关于'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('了解作者 · 网站与联系方式'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('preview/mobile_author.png'));
  });
}
