import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/catalog_repository.dart';
import '../domain/category.dart';
import 'no_retry.dart';

part 'categories_provider.g.dart';

/// The product category tree, alphabetical as the server sends it. Used by
/// the Home chips, the filter sheet and the Categories tab.
@Riverpod(keepAlive: true, retry: noRetry)
Future<List<Category>> categories(Ref ref) =>
    ref.watch(catalogRepositoryProvider).categories();
