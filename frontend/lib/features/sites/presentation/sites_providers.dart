import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/sites_repository.dart';
import '../domain/site_models.dart';

final sitesStatusFilterProvider = StateProvider<String?>((ref) => null);
final sitesSearchQueryProvider = StateProvider<String>((ref) => '');

final sitesListProvider = FutureProvider.autoDispose<List<SiteModel>>((ref) {
  final status = ref.watch(sitesStatusFilterProvider);
  final search = ref.watch(sitesSearchQueryProvider);
  return ref
      .watch(sitesRepositoryProvider)
      .fetchSites(status: status, search: search);
});

final siteSummaryProvider = FutureProvider.autoDispose
    .family<SiteSummaryModel, int>((ref, siteId) {
      return ref.watch(sitesRepositoryProvider).fetchSiteSummary(siteId);
    });
