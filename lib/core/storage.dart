/// 本机存储：选题库与设置，纯 JSON 文件，放在应用支持目录。
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'models.dart';

class LocalStore {
  final Directory dir;

  LocalStore(this.dir);

  static Future<LocalStore> open() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory(base.path);
    if (!await dir.exists()) await dir.create(recursive: true);
    return LocalStore(dir);
  }

  String get topicsPath => p.join(dir.path, 'topics.json');
  String get settingsPath => p.join(dir.path, 'settings.json');

  Future<List<Topic>> loadTopics() async {
    final f = File(topicsPath);
    if (!await f.exists()) return [];
    try {
      final data = jsonDecode(await f.readAsString());
      if (data is! List) return [];
      final out = <Topic>[];
      for (final raw in data) {
        if (raw is! Map) continue;
        final t = Topic.fromJson(Map<String, dynamic>.from(raw));
        if (t.id.isNotEmpty && t.title.isNotEmpty && t.url.isNotEmpty) out.add(t);
      }
      return out;
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTopics(List<Topic> list) {
    return _writeAtomic(topicsPath, jsonEncode(list.map((t) => t.toJson()).toList()));
  }

  Future<AppSettings> loadSettings() async {
    final f = File(settingsPath);
    if (!await f.exists()) return AppSettings();
    try {
      final data = jsonDecode(await f.readAsString());
      if (data is Map) return AppSettings.fromJson(Map<String, dynamic>.from(data));
    } catch (_) {}
    return AppSettings();
  }

  Future<void> saveSettings(AppSettings settings) {
    return _writeAtomic(settingsPath, jsonEncode(settings.toJson()));
  }

  Future<void> _writeAtomic(String path, String content) async {
    final tmp = File('$path.tmp');
    await tmp.writeAsString(content, flush: true);
    await tmp.rename(path);
  }
}
