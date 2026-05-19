import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhost_flutter_auth/nhost_flutter_auth.dart';

/// NhostClient provider — created once in main() and passed via overrideWithValue.
/// Never create NhostClient inside a provider's build().
final nhostClientProvider = Provider<NhostClient>((ref) {
  throw UnimplementedError(
    'nhostClientProvider must be overridden with overrideWithValue in main().',
  );
});
