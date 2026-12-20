import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'resource_pack_service.dart';

/// Provider layanan sinkronisasi resource pack; bisa di-override pada tes.
final resourcePackSyncServiceProvider = Provider<ResourcePackSyncService>(
  (ref) => ResourcePackSyncService.instance,
);
