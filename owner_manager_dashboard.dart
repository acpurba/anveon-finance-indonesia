// lib/features/dashboard/presentation/pages/owner_manager_dashboard.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/user_role.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../presentation/bloc/dashboard_bloc.dart';
import '../../presentation/bloc/dashboard_state.dart';

class OwnerManagerDashboard extends StatefulWidget {
  const OwnerManagerDashboard({Key? key}) : super(key: key);

  @override
  State<OwnerManagerDashboard> createState() => _OwnerManagerDashboardState();
}

class _OwnerManagerDashboardState extends State<OwnerManagerDashboard> {
  @override
  void initState() {
    super.initState();
    // Fetch dashboard data
    context.read<DashboardBloc>().add(const DashboardDataRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Analitik'),
        elevation: 0,
        actions: [
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is AuthAuthenticated) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: GestureDetector(
                    onTap: () => context.push('/profile'),
                    child: Tooltip(
                      message: state.user.fullName,
                      child: CircleAvatar(
                        backgroundColor: Colors.blue.shade300,
                        child: Text(
                          state.user.fullName.substring(0, 1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DashboardError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context
                          .read<DashboardBloc>()
                          .add(const DashboardDataRequested());
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          if (state is DashboardLoaded) {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary Cards
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryCard(
                            title: 'Transaksi Hari Ini',
                            value: 'Rp ${state.summary.dailyTransaction}',
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _SummaryCard(
                            title: 'Total Anggota',
                            value: '${state.summary.totalMembers}',
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryCard(
                            title: 'Pinjaman Aktif',
                            value: 'Rp ${state.summary.activeLoan}',
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _SummaryCard(
                            title: 'Cabang',
                            value: '${state.summary.branchCount}',
                            color: Colors.purple,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Branch Performance
                    const Text(
                      'Performa Cabang',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _BranchPerformanceList(
                      branches: state.summary.branchPerformance,
                    ),

                    const SizedBox(height: 32),

                    // Recent Transactions
                    const Text(
                      'Transaksi Terbaru',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _RecentTransactionsList(
                      transactions: state.summary.recentTransactions,
                    ),
                  ],
                ),
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: color.withOpacity(0.1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BranchPerformanceList extends StatelessWidget {
  final List<BranchPerformance> branches;

  const _BranchPerformanceList({required this.branches});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: branches.length,
      itemBuilder: (context, index) {
        final branch = branches[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(branch.branchName),
            subtitle: Text(
              'Anggota: ${branch.memberCount} | Pinjaman: Rp ${branch.totalLoan}',
            ),
            trailing: Chip(
              label: Text('${branch.performanceScore}%'),
              backgroundColor: Colors.blue.shade100,
            ),
          ),
        );
      },
    );
  }
}

class _RecentTransactionsList extends StatelessWidget {
  final List<RecentTransaction> transactions;

  const _RecentTransactionsList({required this.transactions});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final transaction = transactions[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Icon(
              transaction.type == 'income'
                  ? Icons.arrow_downward
                  : Icons.arrow_upward,
              color: transaction.type == 'income' ? Colors.green : Colors.red,
            ),
            title: Text(transaction.description),
            subtitle: Text(transaction.date),
            trailing: Text(
              'Rp ${transaction.amount}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: transaction.type == 'income' ? Colors.green : Colors.red,
              ),
            ),
          ),
        );
      },
    );
  }
}

// Dummy classes untuk contoh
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
