import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_update_service.dart';

/// Provider layanan pembaruan; bisa di-override pada pengujian.
final appUpdateServiceProvider = Provider<AppUpdateService>(
  (ref) => AppUpdateService.instance,
);
