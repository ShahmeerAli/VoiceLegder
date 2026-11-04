import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/ledger_repository.dart';
import '../../domain/pending_queue.dart';

/// Whether the phone has any network. Tests override this.
final onlineProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  bool online(List<ConnectivityResult> r) =>
      !r.contains(ConnectivityResult.none);
  yield online(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(online);
});

final pendingQueueProvider = Provider<PendingQueue>(
  (ref) => PendingQueue(
    ref.watch(ledgerRepositoryProvider),
    ref.watch(entryParserProvider),
  ),
);

/// Items said offline, oldest first.
final pendingItemsProvider = StreamProvider<List<PendingParse>>(
  (ref) => ref.watch(ledgerRepositoryProvider).watchPending(),
);

/// Runs the queue whenever the phone comes online (and at start if it is
/// online). Watched by the home screen so it lives as long as the app.
final pendingRunnerProvider = Provider<void>((ref) {
  ref.listen<AsyncValue<bool>>(onlineProvider, (previous, next) {
    if (next.value == true && previous?.value != true) {
      ref.read(pendingQueueProvider).run();
    }
  }, fireImmediately: true);
});
