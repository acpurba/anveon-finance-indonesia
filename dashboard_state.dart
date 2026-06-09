// lib/features/dashboard/presentation/bloc/dashboard_state.dart

import 'package:equatable/equatable.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  final DashboardSummary summary;

  const DashboardLoaded(this.summary);

  @override
  List<Object?> get props => [summary];
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}

class DashboardSummary {
  final String dailyTransaction;
  final int totalMembers;
  final String activeLoan;
  final int branchCount;
  final List<BranchPerformance> branchPerformance;
  final List<RecentTransaction> recentTransactions;

  DashboardSummary({
    required this.dailyTransaction,
    required this.totalMembers,
    required this.activeLoan,
    required this.branchCount,
    required this.branchPerformance,
    required this.recentTransactions,
  });
}

class BranchPerformance {
  final String branchName;
  final int memberCount;
  final String totalLoan;
  final int performanceScore;

  BranchPerformance({
    required this.branchName,
    required this.memberCount,
    required this.totalLoan,
    required this.performanceScore,
  });
}

class RecentTransaction {
  final String description;
  final String date;
  final String amount;
  final String type;

  RecentTransaction({
    required this.description,
    required this.date,
    required this.amount,
    required this.type,
  });
}
