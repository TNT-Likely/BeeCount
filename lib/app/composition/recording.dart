import '../../data/repositories/base_repository.dart';
import '../../data/repositories/local/local_repository.dart';
import '../../modules/recording/recording.dart';

/// 与现有仓储共用数据库和追踪策略。缺少能力时禁止退回默认库。
ChangeNotes bindChangeNotes(BaseRepository repository) {
  if (repository is LocalRepository) {
    return ChangeNotes(repository.transactionNotes);
  }
  throw UnsupportedError('Transaction note writes are unavailable');
}
