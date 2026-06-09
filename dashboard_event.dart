// lib/features/dashboard/presentation/bloc/dashboard_event.dart

abstract class DashboardEvent {
  const DashboardEvent();
}

class DashboardDataRequested extends DashboardEvent {
  const DashboardDataRequested();
}

class DashboardRefreshed extends DashboardEvent {
  const DashboardRefreshed();
}
