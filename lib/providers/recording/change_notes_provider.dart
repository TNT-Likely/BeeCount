import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../modules/recording/recording.dart';
import '../database_providers.dart';

final changeNotesProvider = Provider<ChangeNotes>(
  (ref) => ChangeNotes(ref.watch(repositoryProvider)),
  dependencies: [repositoryProvider],
);
