import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/routes/app_routes.dart';
import '../../domain/entities/expense_entity.dart';
import '../bloc/expenses_bloc.dart';
import '../bloc/expenses_event.dart';
import '../bloc/expenses_state.dart';

class MyExpensesScreen extends StatelessWidget {
  const MyExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ExpensesBloc>()..add(const FetchMyExpensesEvent()),
      child: const _MyExpensesView(),
    );
  }
}

class _MyExpensesView extends StatefulWidget {
  const _MyExpensesView();

  @override
  State<_MyExpensesView> createState() => _MyExpensesViewState();
}

class _MyExpensesViewState extends State<_MyExpensesView> {
  String _selectedFilter = 'ALL'; // 'ALL', 'APPROVED', 'PENDING', 'REJECTED'

  IconData _getCategoryIcon(String category) {
    final cat = category.toLowerCase();
    if (cat.contains('petrol') || cat.contains('fuel')) {
      return Icons.local_gas_station_rounded;
    } else if (cat.contains('food') || cat.contains('tea') || cat.contains('refreshment')) {
      return Icons.restaurant_rounded;
    } else if (cat.contains('tool')) {
      return Icons.handyman_rounded;
    } else if (cat.contains('material') || cat.contains('hardware') || cat.contains('parts')) {
      return Icons.inventory_2_rounded;
    } else if (cat.contains('courier')) {
      return Icons.local_shipping_rounded;
    } else if (cat.contains('recharge')) {
      return Icons.phone_android_rounded;
    }
    return Icons.receipt_long_rounded;
  }

  void _showReceiptDialog(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF0F172A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Expense Receipt / Bill',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white70),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 400),
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.broken_image_rounded, color: Colors.white38, size: 48),
                      SizedBox(height: 8),
                      Text('Receipt image could not be loaded', style: TextStyle(color: Colors.white54)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final appBarBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final textMuted = isDark ? Colors.white60 : const Color(0xFF64748B);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarBg,
        elevation: isDark ? 0 : 0.5,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 20),
          onPressed: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go(AppRoutes.home),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Expenses',
              style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Technician Claims & Reimbursements',
              style: TextStyle(color: textMuted, fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF38BDF8)),
            tooltip: 'Refresh',
            onPressed: () => context.read<ExpensesBloc>().add(const FetchMyExpensesEvent()),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFF10B981), size: 26),
            tooltip: 'Claim New Expense',
            onPressed: () async {
              await context.push(AppRoutes.claimExpense);
              if (context.mounted) {
                context.read<ExpensesBloc>().add(const FetchMyExpensesEvent());
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push(AppRoutes.claimExpense);
          if (context.mounted) {
            context.read<ExpensesBloc>().add(const FetchMyExpensesEvent());
          }
        },
        backgroundColor: const Color(0xFF10B981),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded, size: 22),
        label: const Text('Claim Expense', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: BlocBuilder<ExpensesBloc, ExpensesState>(
        builder: (context, state) {
          if (state is ExpensesLoading) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8)));
          }

          if (state is ExpensesError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 48),
                    const SizedBox(height: 12),
                    Text(state.message, style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<ExpensesBloc>().add(const FetchMyExpensesEvent()),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8)),
                      child: const Text('Retry', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            );
          }

          List<ExpenseEntity> list = [];
          double totalAmount = 0;
          double approvedAmount = 0;
          double pendingAmount = 0;

          if (state is ExpensesLoaded) {
            list = state.expenses;
            totalAmount = state.totalAmount;
            approvedAmount = state.approvedAmount;
            pendingAmount = state.pendingAmount;
          }

          final filteredList = list.where((item) {
            if (_selectedFilter == 'APPROVED') return item.isApproved;
            if (_selectedFilter == 'PENDING') return item.isPending;
            if (_selectedFilter == 'REJECTED') return item.isRejected;
            return true;
          }).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 1. KPI Cards Row
              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      'TOTAL CLAIMED',
                      currencyFormatter.format(totalAmount),
                      '${list.length} claims',
                      const Color(0xFF0EA5E9),
                      Icons.receipt_rounded,
                      isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildKpiCard(
                      'APPROVED',
                      currencyFormatter.format(approvedAmount),
                      'Paid / Approved',
                      const Color(0xFF10B981),
                      Icons.check_circle_rounded,
                      isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildKpiCard(
                      'PENDING',
                      currencyFormatter.format(pendingAmount),
                      'In Review',
                      const Color(0xFFF59E0B),
                      Icons.pending_actions_rounded,
                      isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 2. Filter Pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _filterChip('ALL', 'All Claims (${list.length})', isDark),
                    const SizedBox(width: 8),
                    _filterChip('PENDING', 'Pending (${list.where((e) => e.isPending).length})', isDark),
                    const SizedBox(width: 8),
                    _filterChip('APPROVED', 'Approved (${list.where((e) => e.isApproved).length})', isDark),
                    const SizedBox(width: 8),
                    _filterChip('REJECTED', 'Rejected (${list.where((e) => e.isRejected).length})', isDark),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 3. Expense History List
              if (filteredList.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
                    boxShadow: isDark
                        ? null
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 54, color: isDark ? Colors.white24 : const Color(0xFF94A3B8)),
                      const SizedBox(height: 12),
                      Text(
                        'No Expense Claims Found',
                        style: TextStyle(color: isDark ? Colors.white : const Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'You haven\'t submitted any claims under this filter.',
                        style: TextStyle(color: isDark ? Colors.white54 : const Color(0xFF64748B), fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton.icon(
                        onPressed: () async {
                          await context.push(AppRoutes.claimExpense);
                          if (context.mounted) {
                            context.read<ExpensesBloc>().add(const FetchMyExpensesEvent());
                          }
                        },
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Claim New Expense'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...filteredList.map((item) {
                  final isApp = item.isApproved;
                  final isPend = item.isPending;
                  final statusCol = isApp
                      ? const Color(0xFF10B981)
                      : (isPend ? const Color(0xFFF59E0B) : const Color(0xFFEF4444));

                  final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
                  final cardBorder = isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE2E8F0);
                  final itemTitle = isDark ? Colors.white : const Color(0xFF0F172A);
                  final itemSub = isDark ? Colors.white60 : const Color(0xFF64748B);
                  final notesBg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
                  final notesText = isDark ? Colors.white70 : const Color(0xFF334155);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: cardBorder),
                      boxShadow: isDark
                          ? null
                          : [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: statusCol.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _getCategoryIcon(item.category),
                                color: statusCol,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.category,
                                          style: TextStyle(
                                            color: itemTitle,
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Text(
                                        currencyFormatter.format(item.amount),
                                        style: TextStyle(
                                          color: itemTitle,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        '${item.date}${item.time.isNotEmpty ? " • ${item.time}" : ""}',
                                        style: TextStyle(color: itemSub, fontSize: 11.5),
                                      ),
                                      if (item.paymentMode.isNotEmpty || item.fundSource.isNotEmpty) ...[
                                        const SizedBox(width: 8),
                                        Builder(
                                          builder: (context) {
                                            String badgeLabel = item.paymentMode;
                                            final fs = item.fundSource.toLowerCase();
                                            if (fs.contains('branch 1') || fs.contains('soolagiri')) {
                                              badgeLabel = 'Branch 1 Soolagiri';
                                            } else if (fs.contains('branch 2') || fs.contains('palacode')) {
                                              badgeLabel = 'Branch 2 Palacode';
                                            } else if (item.paymentMode.toLowerCase().contains('petty')) {
                                              // Fallback if fundSource is empty but paymentMode says petty cash
                                              badgeLabel = 'Petty Cash';
                                            }

                                            return Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                badgeLabel,
                                                style: TextStyle(
                                                  color: isDark ? Colors.white70 : const Color(0xFF475569),
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        if (item.notes.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: notesBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.notes,
                              style: TextStyle(color: notesText, fontSize: 12),
                            ),
                          ),
                        ],

                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (item.jobCode.isNotEmpty)
                              Row(
                                children: [
                                  const Icon(Icons.work_outline_rounded, size: 13, color: Color(0xFF38BDF8)),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Job: ${item.jobCode}',
                                    style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              )
                            else
                              const SizedBox.shrink(),

                            Row(
                              children: [
                                if (item.receiptPhoto.isNotEmpty) ...[
                                  InkWell(
                                    onTap: () => _showReceiptDialog(context, item.receiptPhoto),
                                    borderRadius: BorderRadius.circular(6),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF38BDF8).withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.3)),
                                      ),
                                      child: const Row(
                                        children: [
                                          Icon(Icons.receipt_rounded, size: 12, color: Color(0xFF38BDF8)),
                                          SizedBox(width: 4),
                                          Text('View Bill', style: TextStyle(color: Color(0xFF38BDF8), fontSize: 10.5, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],

                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: statusCol.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: statusCol.withValues(alpha: 0.3)),
                                  ),
                                  child: Text(
                                    item.status.toUpperCase(),
                                    style: TextStyle(
                                      color: statusCol,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              const SizedBox(height: 70), // space for FAB
            ],
          );
        },
      ),
    );
  }

  Widget _buildKpiCard(String label, String amount, String sub, Color col, IconData icon, bool isDark) {
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final cardBorder = isDark ? col.withValues(alpha: 0.2) : const Color(0xFFE2E8F0);
    final labelText = isDark ? Colors.white54 : const Color(0xFF64748B);
    final subText = isDark ? Colors.white38 : const Color(0xFF94A3B8);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cardBorder),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: TextStyle(color: labelText, fontSize: 9.5, fontWeight: FontWeight.bold)),
              Icon(icon, color: col, size: 14),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            amount,
            style: TextStyle(color: col, fontSize: 15, fontWeight: FontWeight.w900),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(sub, style: TextStyle(color: subText, fontSize: 9)),
        ],
      ),
    );
  }

  Widget _filterChip(String key, String label, bool isDark) {
    final isSelected = _selectedFilter == key;
    final unselectedBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final unselectedBorder = isDark ? Colors.white12 : const Color(0xFFCBD5E1);
    final unselectedText = isDark ? Colors.white70 : const Color(0xFF475569);

    return InkWell(
      onTap: () => setState(() => _selectedFilter = key),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF38BDF8) : unselectedBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF38BDF8) : unselectedBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF0F172A) : unselectedText,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
