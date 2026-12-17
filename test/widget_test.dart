import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trend_hub/core/author.dart';
import 'package:trend_hub/main.dart';
import 'package:trend_hub/state/app_state.dart';

import 'helpers.dart';

void main() {
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('trend_hub_widget_');
  });

  tearDown(() async {
    try { await tmp.delete(recursive: true); } catch (_) {}
  });

  Future<AppState> prepare(WidgetTester tester) async {
    late AppState state;
    await tester.runAsync(() async {
      state = await buildTestState(tmp);
    });
    return state;
  }

  void setSurface(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('桌面宽屏：侧边栏、搜索、加入选题、选题库状态流转', (tester) async {
    setSurface(tester, const Size(1400, 900));
    final state = await prepare(tester);
    await tester.pumpWidget(TrendHubApp(state: state));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('TrendHub'), findsOneWidget);
    expect(find.text('工作台'), findsOneWidget);
    expect(find.text('数据源'), findsOneWidget);
    expect(find.text('主题色'), findsOneWidget);
    expect(find.textContaining('B站：一个热门视频'), findsOneWidget);
    expect(find.textContaining('头条：某地发布新政'), findsOneWidget);
    expect(find.text('加入选题'), findsNWidgets(8));

    // 搜索过滤
    await tester.enterText(find.byType(TextField).first, 'B站');
    await tester.pumpAndSettle();
    expect(find.textContaining('B站：一个热门视频'), findsOneWidget);
    expect(find.textContaining('头条：某地发布新政'), findsNothing);

    // 清空搜索
    await tester.tap(find.byTooltip('清空搜索'));
    await tester.pumpAndSettle();
    expect(find.textContaining('头条：某地发布新政'), findsOneWidget);

    // 加入选题
    await tester.tap(find.text('加入选题').first);
    await tester.pumpAndSettle();
    expect(state.topics.length, 1);
    expect(find.text('已加入选题'), findsOneWidget);

    // 重复加入 → 提示已存在且不重复入库
    await tester.tap(find.text('已加入选题'));
    await tester.pumpAndSettle();
    expect(state.topics.length, 1);
    expect(find.text('这个已经在选题库里了'), findsOneWidget);

    // 切换到选题库
    await tester.tap(find.text('选题库').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(state.topics.first.title), findsOneWidget);

    // 状态流转：待写 → 写作中
    await tester.tap(find.text('待写').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('写作中').last);
    await tester.pumpAndSettle();
    expect(state.topics.first.status, 'writing');

    // 写备注，焦点离开后自动保存
    await tester.enterText(find.byType(TextField).last, '从价格对比切入');
    await tester.pump();
    await tester.tap(find.text('选题库').first);
    await tester.pumpAndSettle();
    expect(state.topics.first.note, '从价格对比切入');

    // 更换主题色
    await tester.tap(find.byTooltip('紫藤'));
    await tester.pumpAndSettle();
    expect(state.settings.theme, 'violet');
  });

  testWidgets('手机竖屏：底部导航、空选题库、去热榜', (tester) async {
    setSurface(tester, const Size(390, 844));
    final state = await prepare(tester);
    await tester.pumpWidget(TrendHubApp(state: state));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.textContaining('B站：一个热门视频'), findsOneWidget);
    expect(find.text('加入选题'), findsNWidgets(8));

    // 底部导航切到选题库
    await tester.tap(find.text('选题库').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('选题库还是空的'), findsOneWidget);

    // 空状态按钮回到热榜并加入一条
    await tester.tap(find.text('去热榜逛逛'));
    await tester.pumpAndSettle();
    expect(find.textContaining('B站：一个热门视频'), findsOneWidget);

    await tester.tap(find.text('加入选题').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('选题库').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(state.topics.length, 1);
    expect(find.text(state.topics.first.title), findsOneWidget);
  });

  testWidgets('作者宣传：侧边栏入口、关于作者弹窗与外观弹窗里的宣传卡', (tester) async {
    setSurface(tester, const Size(1400, 900));
    final state = await prepare(tester);
    await tester.pumpWidget(TrendHubApp(state: state));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // 侧边栏底部有作者入口
    expect(find.text(kAuthor.name), findsOneWidget);
    expect(find.text(kAuthor.tagline), findsOneWidget);

    // 点击进入「关于作者」
    await tester.tap(find.text(kAuthor.name));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(kAuthor.bio), findsOneWidget);
    expect(find.text(kAuthor.primary!.label), findsOneWidget);
    expect(find.text(kAuthor.links.first.label), findsOneWidget);
    expect(find.text('其他作品与站点'), findsOneWidget);
    // 配置了联系方式：显示「联系我」区块与每一项
    expect(find.text('联系我'), findsOneWidget);
    for (final c in kAuthor.contacts) {
      expect(find.text(c.label), findsWidgets);
      expect(find.text(c.value), findsWidgets);
    }
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
    expect(find.text(kAuthor.bio), findsNothing);

    // 「关于与数据」弹窗里也带作者宣传卡
    await tester.tap(find.text('关于与数据'));
    await tester.pumpAndSettle();
    expect(find.text('外观与关于'), findsOneWidget);
    expect(find.text('了解作者 · 网站与联系方式'), findsOneWidget);
    await tester.tap(find.text('了解作者 · 网站与联系方式'));
    await tester.pumpAndSettle();
    expect(find.text('外观与关于'), findsNothing);
    expect(find.text('其他作品与站点'), findsOneWidget);
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
  });

  testWidgets('作者宣传：手机端在「外观与关于」里也能看到', (tester) async {
    setSurface(tester, const Size(390, 844));
    final state = await prepare(tester);
    await tester.pumpWidget(TrendHubApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('外观与关于'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('了解作者 · 网站与联系方式'), findsOneWidget);
    await tester.tap(find.text('了解作者 · 网站与联系方式'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(kAuthor.primary!.label), findsOneWidget);
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
  });
}
