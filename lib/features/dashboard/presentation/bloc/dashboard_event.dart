import 'package:flutter/foundation.dart';

@immutable
abstract class DashboardEvent {
  const DashboardEvent();
}

class FetchDashboardDataEvent extends DashboardEvent {
  const FetchDashboardDataEvent();
}

class RefreshDashboardDataEvent extends DashboardEvent {
  const RefreshDashboardDataEvent();
}
