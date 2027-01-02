import '../../../cloud/sync/change_tracker.dart';
import '../../db.dart';

/// 同一次提交固定使用同一库和跟踪策略。纯本地模式仍保留事务。
/// 调用方负责复核数据、写表、登记哪些变更，异常原样抛出并回滚。
Future<T> trackedWrite<T>(
  BeeDatabase db,
  ChangeTracker? Function() currentTracker,
  Future<T> Function(ChangeTracker? tracker) write,
) async {
  final tracker = currentTracker();
  if (tracker != null && !identical(db, tracker.db)) {
    throw StateError('Change tracker belongs to a different database');
  }
  return db.transaction(() async {
    final result = await write(tracker);
    if (!identical(tracker, currentTracker())) {
      throw StateError('Change tracking changed during the transaction');
    }
    return result;
  });
}
