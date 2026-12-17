/// TrendHub 数据模型：热榜条目、来源结果、快照、选题、设置。
library;

class FeedItem {
  final String id;
  final String sourceId;
  final String sourceName;
  final String title;
  final String url;
  final String author;
  final String heat;
  final String tag;
  final String summary;
  final DateTime? time;

  const FeedItem({
    required this.id,
    required this.sourceId,
    required this.sourceName,
    required this.title,
    required this.url,
    this.author = '',
    this.heat = '',
    this.tag = '',
    this.summary = '',
    this.time,
  });
}

class SourceResult {
  final String id;
  final String name;
  final List<FeedItem> items;
  final String? error;
  final DateTime? fetchedAt;

  const SourceResult({
    required this.id,
    required this.name,
    required this.items,
    this.error,
    this.fetchedAt,
  });

  int get count => items.length;
}

class HotSnapshot {
  final DateTime updatedAt;
  final List<SourceResult> sources;

  const HotSnapshot({required this.updatedAt, required this.sources});

  int get total => sources.fold(0, (sum, s) => sum + s.count);

  SourceResult? sourceById(String id) {
    for (final s in sources) {
      if (s.id == id) return s;
    }
    return null;
  }
}

const kTopicStatuses = <String>['inbox', 'writing', 'done'];

String topicStatusLabel(String status) {
  switch (status) {
    case 'writing':
      return '写作中';
    case 'done':
      return '已发布';
    default:
      return '待写';
  }
}

class Topic {
  final String id;
  String title;
  final String url;
  final String sourceName;
  final String summary;
  String note;
  String status;
  final DateTime createdAt;

  Topic({
    required this.id,
    required this.title,
    required this.url,
    this.sourceName = '',
    this.summary = '',
    this.note = '',
    this.status = 'inbox',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Topic.fromJson(Map<String, dynamic> j) {
    return Topic(
      id: (j['id'] ?? '').toString(),
      title: (j['title'] ?? '').toString(),
      url: (j['url'] ?? '').toString(),
      sourceName: (j['sourceName'] ?? '').toString(),
      summary: (j['summary'] ?? '').toString(),
      note: (j['note'] ?? '').toString(),
      status: kTopicStatuses.contains(j['status']) ? j['status'] as String : 'inbox',
      createdAt: DateTime.tryParse((j['createdAt'] ?? '').toString()) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'url': url,
        'sourceName': sourceName,
        'summary': summary,
        'note': note,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
      };
}

class AppSettings {
  String theme;

  AppSettings({this.theme = 'blue'});

  factory AppSettings.fromJson(Map<String, dynamic> j) {
    return AppSettings(theme: (j['theme'] ?? 'blue').toString());
  }

  Map<String, dynamic> toJson() => {'theme': theme};
}
