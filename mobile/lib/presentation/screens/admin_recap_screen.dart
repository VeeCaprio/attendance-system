import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/data/models/monthly_recap_model.dart';
import 'package:attendance_mobile/providers/admin_provider.dart';
import 'package:attendance_mobile/presentation/widgets/app_widgets.dart';

class AdminRecapScreen extends StatefulWidget {
  const AdminRecapScreen({super.key});

  @override
  State<AdminRecapScreen> createState() => _AdminRecapScreenState();
}

class _AdminRecapScreenState extends State<AdminRecapScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _load();
    });
  }

  Future<void> _load() async {
    await context.read<AdminProvider>().loadRecap(
          month: _selectedMonth.month,
          year: _selectedMonth.year,
        );
  }

  void _moveMonth(int delta) {
    final next = DateTime(_selectedMonth.year, _selectedMonth.month + delta);
    final now = DateTime.now();
    final current = DateTime(now.year, now.month);
    if (next.isAfter(current)) return;
    setState(() => _selectedMonth = next);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text('Rekap Bulanan'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Consumer<AdminProvider>(
        builder: (context, admin, child) {
          final recap = admin.recap;
          if (admin.isLoadingRecap && recap.month.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (admin.recapError != null && recap.month.isEmpty) {
            return ErrorState(message: admin.recapError!, onRetry: _load);
          }

          return RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _monthSelector(),
                const SizedBox(height: 14),
                if (admin.isLoadingRecap)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (recap.employees.isEmpty)
                  const AppCard(
                    child: EmptyState(
                      icon: Icons.insights_rounded,
                      title: 'Rekap belum tersedia',
                      message:
                          'Belum ada karyawan aktif atau data absensi pada bulan ini.',
                    ),
                  )
                else ...[
                  _summaryGrid(recap),
                  const SizedBox(height: 10),
                  Text(
                    'Hari kerja dihitung Senin-Jumat tanpa hari libur. '
                    'Alpha = hari kerja yang tidak tercakup absensi, cuti, atau izin disetujui.',
                    style: TextStyle(
                      fontSize: 10.5,
                      height: 1.4,
                      color: AppColors.textMuted.withOpacity(0.95),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SectionTitle(
                    title: 'Rekap per Karyawan',
                    actionLabel: '${recap.totalEmployees} orang',
                  ),
                  ...recap.employees.map(_employeeCard),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _monthSelector() {
    final label = DateFormat('MMMM yyyy', 'id_ID').format(_selectedMonth);
    final now = DateTime.now();
    final isCurrentMonth = _selectedMonth.year == now.year &&
        _selectedMonth.month == now.month;

    return AppCard(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Bulan sebelumnya',
            onPressed: () => _moveMonth(-1),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.chipFill,
            ),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: Column(
              children: [
               Text(
                  'Periode Rekap',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style:TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Bulan berikutnya',
            onPressed: isCurrentMonth ? null : () => _moveMonth(1),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.chipFill,
            ),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }

  Widget _summaryGrid(MonthlyRecap recap) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.45,
      children: [
        StatCard(
          label: 'Hari Kerja',
          value: '${recap.workingDays}',
          icon: Icons.calendar_month_rounded,
          color: AppColors.primary,
        ),
        StatCard(
          label: 'Hadir',
          value: '${recap.totalPresent}',
          icon: Icons.how_to_reg_rounded,
          color: AppColors.green,
        ),
        StatCard(
          label: 'Terlambat',
          value: '${recap.totalLate}',
          icon: Icons.schedule_rounded,
          color: AppColors.amber,
        ),
        StatCard(
          label: 'Alpha',
          value: '${recap.totalAbsent}',
          icon: Icons.person_off_outlined,
          color: AppColors.red,
        ),
      ],
    );
  }

  Widget _employeeCard(MonthlyRecapEmployee employee) {
    final rate = employee.attendanceRate.clamp(0.0, 100.0);
    final rateColor = rate >= 90
        ? AppColors.green
        : rate >= 75
            ? AppColors.amber
            : AppColors.red;
    final subtitle = [
      if (employee.division != null && employee.division!.isNotEmpty)
        employee.division!,
      if (employee.shift != null && employee.shift!.isNotEmpty)
        employee.shift!,
    ].join(' • ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: AppCard(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InitialsAvatar(name: employee.name, radius: 20),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        employee.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle.isEmpty ? employee.email : subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusPill(
                  label: '${rate.toStringAsFixed(0)}%',
                  color: rateColor,
                  icon: Icons.insights_rounded,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: rate / 100,
                minHeight: 7,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(rateColor),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                _metricChip('Hadir ${employee.present}', AppColors.green),
                _metricChip('Telat ${employee.late}', AppColors.amber),
                _metricChip(
                  'Cuti/Izin ${employee.leave + employee.permission}',
                  AppColors.accent,
                ),
                _metricChip('Alpha ${employee.absent}', AppColors.red),
                _metricChip(
                  'Kerja ${employee.workHours.toStringAsFixed(1)} jam',
                  AppColors.primary,
                ),
              ],
            ),
            if (employee.lateMinutes > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Total keterlambatan ${employee.lateMinutes} menit',
                style:TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.amber,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _metricChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
