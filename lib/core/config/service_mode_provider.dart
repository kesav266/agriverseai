import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'env_config.dart';

final mockServicesEnabledProvider = Provider<bool>((ref) {
  return EnvConfig.useMockServices;
});
