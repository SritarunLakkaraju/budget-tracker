import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/date_utils.dart';

/// The month currently shown on the Home and Analytics screens, always
/// normalized to the 1st of the month. Drives the month selector's slide
/// transition and every "this month" total across the app.
class SelectedMonthNotifier extends StateNotifier<DateTime> {
  SelectedMonthNotifier() : super(AppDateUtils.startOfMonth(DateTime.now()));

  void next() => state = AppDateUtils.addMonths(state, 1);

  void previous() => state = AppDateUtils.addMonths(state, -1);

  void setMonth(DateTime month) => state = AppDateUtils.startOfMonth(month);
}

final selectedMonthProvider =
    StateNotifierProvider<SelectedMonthNotifier, DateTime>((ref) {
  return SelectedMonthNotifier();
});
