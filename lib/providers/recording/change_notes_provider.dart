import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/composition/recording.dart';
import '../../modules/recording/recording.dart';
import '../database_providers.dart';

final changeNotesProvider = Provider<ChangeNotes>(
  (ref) => bindChangeNotes(ref.watch(repositoryProvider)),
  dependencies: [repositoryProvider],
);
