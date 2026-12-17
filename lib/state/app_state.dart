/// 应用状态：热榜快照、选题库、设置。界面通过 AnimatedBuilder 监听。
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/feed_service.dart';
import '../core/models.dart';
import '../core/storage.dart';

class AppState extends ChangeNotifier {
  final FeedService service;
  final LocalStore store;

  AppState({required this.service, required this.store});

  HotSnapshot? snapshot;
  bool loadingHot = false;
  String? hotError;
  bool loadedOnce = false;

  List<Topic> topics = [];
  AppSettings settings = AppSettings();

  String get dataDir => store.dir.path;

  /// 启动时调用：读取本机设置与选题库，随后在后台抓取热榜（不阻塞界面）。
  Future<void> init() async {
    settings = await store.loadSettings();
    topics = await store.loadTopics();
    notifyListeners();
    unawaited(refreshHot());
  }

  Future<void> refreshHot({bool force = true}) async {
    if (loadingHot) return;
    loadingHot = true;
    hotError = null;
    notifyListeners();
    try {
      final snap = await service.load(force: force);
      snapshot = snap;
      if (snap.total == 0 && snap.sources.every((s) => s.error != null)) {
        hotError = '所有来源都没有抓到内容，请检查网络后重试';
      }
    } catch (e) {
      hotError = '加载失败：$e';
    } finally {
      loadingHot = false;
      loadedOnce = true;
      notifyListeners();
    }
  }

  bool hasTopicUrl(String url) {
    for (final t in topics) {
      if (t.url == url) return true;
    }
    return false;
  }

  /// 返回 false 表示该链接已在选题库中。
  Future<bool> addTopic(FeedItem item) async {
    if (hasTopicUrl(item.url)) return false;
    final rand = Random();
    final id = '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${rand.nextInt(0xFFFFF).toRadixString(36)}';
    final t = Topic(
      id: id,
      title: item.title,
      url: item.url,
      sourceName: item.sourceName,
      summary: item.summary,
    );
    topics = [t, ...topics];
    notifyListeners();
    await store.saveTopics(topics);
    return true;
  }

  Future<void> updateTopicStatus(String id, String status) async {
    for (final t in topics) {
      if (t.id == id) {
        t.status = status;
        break;
      }
    }
    notifyListeners();
    await store.saveTopics(topics);
  }

  Future<void> updateTopicNote(String id, String note) async {
    for (final t in topics) {
      if (t.id == id) {
        if (t.note == note) return;
        t.note = note;
        break;
      }
    }
    await store.saveTopics(topics);
  }

  Future<void> deleteTopic(String id) async {
    topics = topics.where((t) => t.id != id).toList();
    notifyListeners();
    await store.saveTopics(topics);
  }

  Future<void> setTheme(String key) async {
    if (settings.theme == key) return;
    settings.theme = key;
    notifyListeners();
    await store.saveSettings(settings);
  }
}
