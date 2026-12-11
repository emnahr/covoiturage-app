import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Demande de navigation interne au tableau de bord (ex. depuis une notification).
class DashboardNavigationRequest {
  const DashboardNavigationRequest({
    required this.destination,
    this.reservationsTab = 0,
    this.reservationId,
  });

  final String destination;

  /// 0 = Passager, 1 = Conducteur (uniquement pour « reservations »).
  final int reservationsTab;
  final String? reservationId;
}

class DashboardNavigator extends Notifier<DashboardNavigationRequest?> {
  @override
  DashboardNavigationRequest? build() => null;

  void go(
    String destination, {
    int reservationsTab = 0,
    String? reservationId,
  }) {
    state = DashboardNavigationRequest(
      destination: destination,
      reservationsTab: reservationsTab,
      reservationId: reservationId,
    );
  }
}

final dashboardNavigatorProvider =
    NotifierProvider<DashboardNavigator, DashboardNavigationRequest?>(
      DashboardNavigator.new,
    );
