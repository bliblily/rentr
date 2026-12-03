import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Index of the visible owner tab, so other screens can jump to a tab.
final ownerTabIndexProvider = StateProvider<int>((ref) => OwnerTab.home);

abstract final class OwnerTab {
  static const home = 0;
  static const rooms = 1;
  static const tenants = 2;
  static const rent = 3;
  static const more = 4;
}
