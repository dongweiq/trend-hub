import 'package:flutter_test/flutter_test.dart';
import 'package:trend_hub/core/parsers.dart';

void main() {
  group('fmtCount', () {
    test('万 / 亿 与普通数字', () {
      expect(fmtCount(987), '987');
      expect(fmtCount(12345), '1.2 万');
      expect(fmtCount(10000), '1 万');
      expect(fmtCount(125000000), '1.3 亿');
      expect(fmtCount('25000'), '2.5 万');
      expect(fmtCount(null), '0');
    });
  });

  group('parseRss', () {
    test('解析 CDATA、实体、HTML 摘要与 pubDate', () {
      const xml = '''
<rss><channel>
<item>
  <title><![CDATA[OpenAI 发布新模型 &amp; 工具链]]></title>
  <link>https://example.com/a?x=1&amp;y=2</link>
  <description><![CDATA[<p>这是一段 <b>摘要</b> 文本</p>]]></description>
  <pubDate>Thu, 17 Dec 2026 12:00:00 GMT</pubDate>
</item>
<item>
  <title>没有链接的条目</title>
  <description>应被跳过</description>
</item>
<item>
  <title>第二条 &lt;正常&gt; 新闻</title>
  <link>https://example.com/b</link>
</item>
</channel></rss>
''';
      final items = parseRss(xml);
      expect(items.length, 2);
      expect(items[0].title, 'OpenAI 发布新模型 & 工具链');
      expect(items[0].url, 'https://example.com/a?x=1&y=2');
      expect(items[0].summary, '这是一段 摘要 文本');
      expect(items[0].time, isNotNull);
      expect(items[0].time!.toUtc().hour, 12);
      expect(items[1].title, '第二条 <正常> 新闻');
    });
  });

  group('JSON 来源', () {
    test('头条热榜：去掉跟踪参数、格式化热度', () {
      final items = parseToutiao({
        'data': [
          {'Title': '某热点', 'Url': 'https://www.toutiao.com/trending/1/?log_pb=abc', 'HotValue': '12345678'}
        ]
      });
      expect(items.single.title, '某热点');
      expect(items.single.url, 'https://www.toutiao.com/trending/1/');
      expect(items.single.heat, '1234.6 万 热度');
    });

    test('B站热门：正常返回与风控报错', () {
      final ok = parseBilibili({
        'code': 0,
        'data': {
          'list': [
            {
              'title': '一个视频',
              'bvid': 'BV1abc',
              'short_link_v2': 'https://b23.tv/BV1abc',
              'desc': '视频简介',
              'pubdate': 1765930000,
              'owner': {'name': 'UP主'},
              'stat': {'view': 1078255},
            }
          ]
        }
      });
      expect(ok.single.title, '一个视频');
      expect(ok.single.url, 'https://b23.tv/BV1abc');
      expect(ok.single.author, 'UP主');
      expect(ok.single.heat, '107.8 万 播放');
      expect(ok.single.time, isNotNull);

      expect(() => parseBilibili({'code': -352, 'message': '-352'}), throwsFormatException);
    });

    test('掘金热榜', () {
      final items = parseJuejin({
        'data': [
          {
            'content': {'content_id': '771', 'title': '文章标题', 'brief': '简介'},
            'author': {'name': '作者'},
            'content_counter': {'view': 4591},
          }
        ]
      });
      expect(items.single.url, 'https://juejin.cn/post/771');
      expect(items.single.heat, '4591 阅读');
      expect(items.single.author, '作者');
    });

    test('V2EX 热门', () {
      final items = parseV2ex([
        {
          'id': 1265343,
          'title': '话题标题',
          'url': 'https://www.v2ex.com/t/1265343',
          'content': '正文内容',
          'replies': 133,
          'created': 1765930000,
          'member': {'username': 'alice'},
          'node': {'title': '职场话题'},
        }
      ]);
      expect(items.single.tag, '职场话题');
      expect(items.single.heat, '133 回复');
      expect(items.single.author, 'alice');
      expect(items.single.time, isNotNull);
    });
  });

  test('stableId 稳定且不同输入不同结果', () {
    expect(stableId('a|b'), stableId('a|b'));
    expect(stableId('a|b'), isNot(stableId('a|c')));
    expect(stableId('a|b').length, 16);
  });
}
