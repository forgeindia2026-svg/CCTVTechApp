import 'package:flutter/material.dart';
import '../../../../core/theme/sk_colors.dart';
import '../../../../core/theme/sk_radius.dart';
import '../../../../core/theme/sk_spacing.dart';
import '../../../../core/widgets/sk_glass_card.dart';

class ThisMonthEarningsCard extends StatelessWidget {
  final int completedJobs;
  final double earningsAmount;

  const ThisMonthEarningsCard({
    super.key,
    required this.completedJobs,
    this.earningsAmount = 28500.0,
  });

  @override
  Widget build(BuildContext context) {
    final double baseSalary = 18000.0;
    final double jobIncentives = completedJobs > 0 ? (completedJobs * 200.0) : 10500.0;
    final double totalEarnings = baseSalary + jobIncentives;

    return SkGlassCard(
      padding: SkSpacing.paddingMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: SkColors.success.withValues(alpha: 0.15),
                      borderRadius: SkRadius.borderSm,
                    ),
                    child: const Icon(
                      Icons.currency_rupee_rounded,
                      color: SkColors.success,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: SkSpacing.xs),
                  Text(
                    "This Month's Earnings",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: SkColors.primary.withValues(alpha: 0.15),
                  borderRadius: SkRadius.borderSm,
                  border: Border.all(color: SkColors.primary.withValues(alpha: 0.3)),
                ),
                child: const Text(
                  'Oct 2026',
                  style: TextStyle(
                    color: SkColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.md),

          // Total Earnings Amount
          Container(
            padding: SkSpacing.paddingMd,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  SkColors.primary.withValues(alpha: 0.12),
                  SkColors.success.withValues(alpha: 0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: SkRadius.borderMd,
              border: Border.all(color: SkColors.outlineVariant),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOTAL PAYOUT (EST.)',
                      style: TextStyle(
                        color: SkColors.secondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${totalEarnings.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: SkColors.success.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: SkColors.success.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.check_circle_rounded, color: SkColors.success, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'On Track',
                        style: TextStyle(
                          color: SkColors.success,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: SkSpacing.sm),

          // 3 Metric Breakdown Boxes
          Row(
            children: [
              Expanded(
                child: _buildBreakdownBox(
                  context,
                  label: 'Base Salary',
                  value: '₹${baseSalary.toStringAsFixed(0)}',
                  icon: Icons.account_balance_wallet_outlined,
                  color: SkColors.primary,
                ),
              ),
              const SizedBox(width: SkSpacing.xs),
              Expanded(
                child: _buildBreakdownBox(
                  context,
                  label: 'Job Incentives',
                  value: '₹${jobIncentives.toStringAsFixed(0)}',
                  icon: Icons.trending_up_rounded,
                  color: SkColors.tertiary,
                ),
              ),
              const SizedBox(width: SkSpacing.xs),
              Expanded(
                child: _buildBreakdownBox(
                  context,
                  label: 'Jobs Paid',
                  value: '$completedJobs Jobs',
                  icon: Icons.verified_outlined,
                  color: SkColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: SkSpacing.sm),

          // Payout Details Link
          InkWell(
            borderRadius: SkRadius.borderSm,
            onTap: () => _showEarningsBreakdown(context, totalEarnings, baseSalary, jobIncentives),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Payout Cycle: 1st - 31st • Disburses on Nov 05',
                    style: TextStyle(color: SkColors.secondary, fontSize: 11),
                  ),
                  Row(
                    children: [
                      Text(
                        'View Payslip',
                        style: TextStyle(
                          color: SkColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: SkColors.primary, size: 16),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownBox(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: SkColors.surfaceVariant.withValues(alpha: 0.5),
        borderRadius: SkRadius.borderSm,
        border: Border.all(color: SkColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(color: SkColors.secondary, fontSize: 10),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showEarningsBreakdown(
    BuildContext context,
    double total,
    double base,
    double incentives,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFF1E2638),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'October 2026 Earnings Slip',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white70),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            const Divider(color: Colors.white12),
            const SizedBox(height: 8),
            _payslipRow('Technician Name', 'GOPINATH.M'),
            _payslipRow('Bank Account', 'HDFC Bank **** 4819'),
            _payslipRow('Standard Base Allowance', '₹${base.toStringAsFixed(0)}'),
            _payslipRow('Completed Installations ($completedJobs Jobs)', '₹${incentives.toStringAsFixed(0)}'),
            _payslipRow('Field Travel / Fuel Allowance', '₹2,500'),
            _payslipRow('Professional Tax / Deductions', '- ₹200', isDeduction: true),
            const Divider(color: Colors.white24, height: 24),
            _payslipRow('Net Estimated Payout', '₹${(total + 2300).toStringAsFixed(0)}', isTotal: true),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Payslip downloaded successfully (PDF)'),
                      backgroundColor: SkColors.success,
                    ),
                  );
                },
                icon: const Icon(Icons.download_rounded, color: Colors.white),
                label: const Text('Download Payslip PDF', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: SkColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  static Widget _payslipRow(String title, String value, {bool isTotal = false, bool isDeduction = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: isTotal ? Colors.white : SkColors.secondary,
              fontSize: isTotal ? 14 : 13,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isDeduction
                  ? SkColors.error
                  : isTotal
                      ? SkColors.success
                      : Colors.white,
              fontSize: isTotal ? 16 : 13,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
