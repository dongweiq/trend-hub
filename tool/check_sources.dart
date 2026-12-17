// ignore_for_file: avoid_print
// 真实网络冒烟：用应用同款抓取逻辑跑一遍所有来源。
// 用法：dart run tool/check_sources.dart
import 'package:trend_hub/core/feed_service.dart';

Future<void> main() async {
  final svc = FeedService();
  final snap = await svc.load(force: true);
  for (final s in snap.sources) {
    final status = s.error == null ? 'OK' : '失败：${s.error}';
    print('${s.name}  ${s.count} 条  $status');
  }
  print('合计 ${snap.total} 条');
}
