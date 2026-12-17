/// 数据源定义：URL、请求头、正文解析方式。
library;

import 'dart:convert';

import 'parsers.dart';

const kUserAgent =
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36';

const kDefaultHeaders = <String, String>{
  'User-Agent': kUserAgent,
  'Accept': '*/*',
  'Accept-Language': 'zh-CN,zh;q=0.9,en;q=0.8',
};

/// 只带 UA 的请求头：B 站风控会拒绝带 Referer / Accept-Language 的请求（code -352）。
const kUaOnlyHeaders = <String, String>{'User-Agent': kUserAgent};

class SourceDef {
  final String id;
  final String name;
  final String url;
  final Map<String, String>? headers;
  final List<ParsedItem> Function(String body) parse;

  const SourceDef({
    required this.id,
    required this.name,
    required this.url,
    required this.parse,
    this.headers,
  });
}

List<ParsedItem> _parseJson(String body, List<ParsedItem> Function(dynamic) f) {
  return f(jsonDecode(body));
}

final List<SourceDef> kSources = [
  SourceDef(
    id: 'toutiao',
    name: '头条热榜',
    url: 'https://www.toutiao.com/hot-event/hot-board/?origin=toutiao_pc',
    parse: (b) => _parseJson(b, parseToutiao),
  ),
  SourceDef(
    id: 'bilibili',
    name: 'B站热门',
    url: 'https://api.bilibili.com/x/web-interface/popular?ps=30',
    headers: kUaOnlyHeaders,
    parse: (b) => _parseJson(b, parseBilibili),
  ),
  SourceDef(
    id: 'juejin',
    name: '掘金',
    url: 'https://api.juejin.cn/content_api/v1/content/article_rank?category_id=1&type=hot',
    parse: (b) => _parseJson(b, parseJuejin),
  ),
  SourceDef(
    id: 'v2ex',
    name: 'V2EX',
    url: 'https://www.v2ex.com/api/topics/hot.json',
    parse: (b) => _parseJson(b, parseV2ex),
  ),
  const SourceDef(
    id: 'ithome',
    name: 'IT之家',
    url: 'https://www.ithome.com/rss/',
    parse: parseRss,
  ),
  const SourceDef(
    id: 'sspai',
    name: '少数派',
    url: 'https://sspai.com/feed',
    parse: parseRss,
  ),
  const SourceDef(
    id: 'hn',
    name: 'Hacker News',
    url: 'https://hnrss.org/frontpage',
    parse: parseRss,
  ),
];
