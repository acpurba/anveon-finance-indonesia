// lib/features/dashboard/presentation/bloc/dashboard_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc() : super(const DashboardInitial()) {
    on<DashboardDataRequested>(_onDataRequested);
    on<DashboardRefreshed>(_onRefreshed);
  }

  Future<void> _onDataRequested(
    DashboardDataRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(const DashboardLoading());

    try {
      // Simulasi delay API call
      await Future.delayed(const Duration(seconds: 2));

      // TODO: Panggil repository/usecase untuk fetch data dari API
      final summary = DashboardSummary(
        dailyTransaction: '15.000.000',
        totalMembers: 256,
        activeLoan: '250.000.000',
        branchCount: 5,
        branchPerformance: [
          BranchPerformance(
            branchName: 'Cabang Pusat',
            memberCount: 120,
            totalLoan: '100.000.000',
            performanceScore: 95,
          ),
          BranchPerformance(
            branchName: 'Cabang Barat',
            memberCount: 85,
            totalLoan: '80.000.000',
            performanceScore: 88,
          ),
          BranchPerformance(
            branchName: 'Cabang Timur',
            memberCount: 51,
            totalLoan: '70.000.000',
            performanceScore: 82,
          ),
        ],
        recentTransactions: [
          RecentTransaction(
            description: 'Setoran Member #001',
            date: '12:45',
            amount: '500.000',
            type: 'income',
          ),
          RecentTransaction(
            description: 'Penarikan Member #042',
            date: '11:30',
            amount: '1.000.000',
            type: 'outcome',
          ),
          RecentTransaction(
            description: 'Bunga Pinjaman',
            date: '10:15',
            amount: '250.000',
            type: 'income',
          ),
        ],
      );

      emit(DashboardLoaded(summary));
    } catch (e) {
      emit(DashboardError('Gagal memuat data: ${e.toString()}'));
    }
  }

  Future<void> _onRefreshed(
    DashboardRefreshed event,
    Emitter<DashboardState> emit,
  ) async {
    add(const DashboardDataRequested());
  }
}
