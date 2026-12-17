import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trend_hub/core/feed_service.dart';
import 'package:trend_hub/core/storage.dart';
import 'package:trend_hub/state/app_state.dart';

/// 覆盖 7 个来源 URL 的假数据，供单元测试与界面测试共用。
String fakeFeedBody(String url) {
  if (url.contains('toutiao')) {
    return jsonEncode({
      'data': [
        {'Title': '头条：某地发布新政', 'Url': 'https://www.toutiao.com/trending/1/?log=1', 'HotValue': 1234567},
        {'Title': '头条：第二条热点', 'Url': 'https://www.toutiao.com/trending/2/', 'HotValue': 9999},
      ]
    });
  }
  if (url.contains('bilibili')) {
    return jsonEncode({
      'code': 0,
      'data': {
        'list': [
          {
            'title': 'B站：一个热门视频',
            'bvid': 'BV1xx',
            'short_link_v2': 'https://b23.tv/BV1xx',
            'owner': {'name': '测试UP'},
            'stat': {'view': 1078255},
            'desc': '视频简介',
            'pubdate': 1765930000,
          }
        ]
      }
    });
  }
  if (url.contains('juejin')) {
    return jsonEncode({
      'data': [
        {
          'content': {'content_id': '771', 'title': '掘金：一篇热文', 'brief': '文章简介'},
          'author': {'name': '作者甲'},
          'content_counter': {'view': 4591},
        }
      ]
    });
  }
  if (url.contains('v2ex')) {
    return jsonEncode([
      {
        'id': 1,
        'title': 'V2EX：一个热门话题',
        'url': 'https://www.v2ex.com/t/1',
        'content': '话题正文',
        'replies': 133,
        'created': 1765930000,
        'member': {'username': 'alice'},
        'node': {'title': '职场话题'},
      }
    ]);
  }
  if (url.contains('ithome') || url.contains('sspai') || url.contains('hnrss')) {
    final name = url.contains('ithome') ? 'IT之家' : (url.contains('sspai') ? '少数派' : 'Hacker News');
    return '<rss><channel><item><title>$name：一条 RSS 内容</title>'
        '<link>$url/item-1</link><description>RSS 摘要</description></item></channel></rss>';
  }
  throw Exception('未知来源地址：$url');
}

Future<AppState> buildTestState(Directory tmpDir, {FeedService? service}) async {
  final state = AppState(
    service: service ?? FeedService(fetchText: (url, headers) async => fakeFeedBody(url), retryDelay: Duration.zero),
    store: LocalStore(tmpDir),
  );
  await state.init();
  for (var i = 0; i < 200 && !state.loadedOnce; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  expect(state.loadedOnce, isTrue, reason: '热榜应在测试等待时间内完成加载');
  return state;
}
