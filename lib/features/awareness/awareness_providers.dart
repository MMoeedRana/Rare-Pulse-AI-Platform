import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/awareness_article.dart';
import '../../data/repositories/repository_providers.dart';

final articlesProvider = FutureProvider<List<AwarenessArticle>>(
  (ref) => ref.watch(awarenessRepositoryProvider).articles(),
);
