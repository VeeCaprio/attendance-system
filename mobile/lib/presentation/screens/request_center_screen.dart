import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:attendance_mobile/data/models/leave_request_model.dart';
import 'package:attendance_mobile/data/models/permission_request_model.dart';
import 'package:attendance_mobile/providers/request_provider.dart';
import 'package:attendance_mobile/presentation/routes/app_routes.dart';
import 'package:attendance_mobile/presentation/widgets/app_widgets.dart';

const _statusFilters = <String, String>{
  'all': 'Semua',
  'pending': 'Menunggu',
  'approved': 'Disetujui',
  'rejected': 'Ditolak',
};

class RequestCenterScreen extends StatefulWidget {
  final int initialTab;

  const RequestCenterScreen({super.key, this.initialTab = 0});

  @override
  State<RequestCenterScreen> createState() => _RequestCenterScreenState();
}

class _RequestCenterScreenState extends State<RequestCenterScreen> {
  String _leaveFilter = 'all';
  String _permissionFilter = 'all';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RequestProvider>().loadRequests();
    });
  }

  Future<void> _refresh() => context.read<RequestProvider>().loadRequests();

  Future<void> _openForm(String route) async {
    await Navigator.of(context).pushNamed(route);
    if (!mounted) return;
    await context.read<RequestProvider>().loadRequests();
  }

  Future<void> _openDetail(String route) async {
    await Navigator.of(context).pushNamed(route);
    if (!mounted) return;
    await context.read<RequestProvider>().loadRequests();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab.clamp(0, 1),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pengajuan Saya'),
          actions: [
            IconButton(
              tooltip: 'Muat ulang',
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Cuti'),
              Tab(text: 'Izin/Sakit'),
            ],
          ),
        ),
        body: Consumer<RequestProvider>(
          builder: (context, request, child) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                  child: _summaryCard(request),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _leaveTab(request),
                      _permissionTab(request),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _summaryCard(RequestProvider request) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.fact_check_outlined,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan Pengajuan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Cuti, izin, dan sakit dalam satu tempat.',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${request.totalRequestCount}',
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _metric(
                  'Menunggu',
                  request.pendingRequestCount,
                  AppColors.amber,
                ),
              ),
              _metricDivider(),
              Expanded(
                child: _metric(
                  'Disetujui',
                  request.approvedRequestCount,
                  AppColors.green,
                ),
              ),
              _metricDivider(),
              Expanded(
                child: _metric(
                  'Ditolak',
                  request.rejectedRequestCount,
                  AppColors.red,
                ),
              ),
            ],
          ),
          if (request.pendingRequestCount > 0) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.amber.withOpacity(0.09),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.hourglass_top_rounded,
                    size: 15,
                    color: AppColors.amber,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${request.pendingRequestCount} pengajuan menunggu persetujuan admin.',
                      style: const TextStyle(
                        fontSize: 10.5,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _metric(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          '$value',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: color,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _metricDivider() {
    return Container(
      width: 1,
      height: 32,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: AppColors.border,
    );
  }

  Widget _leaveTab(RequestProvider request) {
    final items = _filterLeave(request.leaveRequests, _leaveFilter);
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _openForm(AppRoutes.leave),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                minimumSize: const Size(0, 50),
              ),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Buat Pengajuan Cuti'),
            ),
          ),
          const SizedBox(height: 14),
          _filterBar(
            request.leaveRequests.map((e) => e.status).toList(),
            _leaveFilter,
            (value) => setState(() => _leaveFilter = value),
          ),
          const SizedBox(height: 14),
          if (request.isLoadingLeave && request.leaveRequests.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 34),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (request.leaveError != null && request.leaveRequests.isEmpty)
            AppCard(
              child: ErrorState(
                message: request.leaveError!,
                onRetry: request.loadLeaveRequests,
              ),
            )
          else if (items.isEmpty)
            AppCard(
              child: EmptyState(
                icon: Icons.event_busy_rounded,
                title: _emptyTitle(_leaveFilter),
                message: _leaveFilter == 'all'
                    ? 'Pengajuan cuti yang Anda kirim akan tampil di sini.'
                    : 'Tidak ada pengajuan cuti dengan status ini.',
              ),
            )
          else
            ...items.map((leave) => _leaveCard(leave)),
        ],
      ),
    );
  }

  Widget _permissionTab(RequestProvider request) {
    final items = _filterPermission(
      request.permissionRequests,
      _permissionFilter,
    );
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _openForm(AppRoutes.permission),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                minimumSize: const Size(0, 50),
              ),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Buat Pengajuan Izin/Sakit'),
            ),
          ),
          const SizedBox(height: 14),
          _filterBar(
            request.permissionRequests.map((e) => e.status).toList(),
            _permissionFilter,
            (value) => setState(() => _permissionFilter = value),
          ),
          const SizedBox(height: 14),
          if (request.isLoadingPermission && request.permissionRequests.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 34),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (request.permissionError != null &&
              request.permissionRequests.isEmpty)
            AppCard(
              child: ErrorState(
                message: request.permissionError!,
                onRetry: request.loadPermissionRequests,
              ),
            )
          else if (items.isEmpty)
            AppCard(
              child: EmptyState(
                icon: Icons.medical_information_outlined,
                title: _emptyTitle(_permissionFilter),
                message: _permissionFilter == 'all'
                    ? 'Pengajuan izin atau sakit yang Anda kirim akan tampil di sini.'
                    : 'Tidak ada pengajuan izin/sakit dengan status ini.',
              ),
            )
          else
            ...items.map((permission) => _permissionCard(permission)),
        ],
      ),
    );
  }

  Widget _filterBar(
    List<String> statuses,
    String selected,
    ValueChanged<String> onChanged,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _statusFilters.entries.map((entry) {
          final count = entry.key == 'all'
              ? statuses.length
              : statuses.where((status) => status == entry.key).length;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _filterChip(
              label: entry.value,
              count: count,
              selected: selected == entry.key,
              onTap: () => onChanged(entry.key),
              color: _statusColor(entry.key),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required int count,
    required bool selected,
    required VoidCallback onTap,
    required Color color,
  }) {
    final activeColor = label == 'Semua' ? AppColors.primary : color;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withOpacity(0.12)
              : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? activeColor.withOpacity(0.55) : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: selected ? activeColor : AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? activeColor.withOpacity(0.16)
                    : AppColors.border.withOpacity(0.55),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: selected ? activeColor : AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<LeaveRequestModel> _filterLeave(
    List<LeaveRequestModel> items,
    String filter,
  ) {
    if (filter == 'all') return items;
    return items.where((item) => item.status == filter).toList();
  }

  List<PermissionRequestModel> _filterPermission(
    List<PermissionRequestModel> items,
    String filter,
  ) {
    if (filter == 'all') return items;
    return items.where((item) => item.status == filter).toList();
  }

  Widget _leaveCard(LeaveRequestModel leave) {
    final dateFormat = DateFormat('dd MMM yyyy', 'id_ID');
    final color = _statusColor(leave.status);
    final period = leave.startDate.year == leave.endDate.year &&
            leave.startDate.month == leave.endDate.month &&
            leave.startDate.day == leave.endDate.day
        ? dateFormat.format(leave.startDate)
        : '${dateFormat.format(leave.startDate)} - '
            '${dateFormat.format(leave.endDate)}';

    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      onTap: () => _openDetail('${AppRoutes.leaveDetail}/${leave.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _typeIcon(
                Icons.event_note_rounded,
                const Color(0xFF7C3AED),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cuti',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      period,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              StatusPill(label: _statusLabel(leave.status), color: color),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            leave.reason,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              height: 1.45,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 13,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  leave.status == 'pending'
                      ? 'Diajukan ${Formatters.dateTime(leave.createdAt)}'
                      : 'Diproses ${Formatters.dateTime(leave.updatedAt)}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 19,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _permissionCard(PermissionRequestModel permission) {
    final isSick = permission.type == 'sakit';
    final typeColor = isSick ? AppColors.red : AppColors.primary;
    final color = _statusColor(permission.status);

    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      onTap: () => _openDetail(
        '${AppRoutes.permissionDetail}/${permission.id}',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _typeIcon(
                isSick ? Icons.medical_services_rounded : Icons.badge_rounded,
                typeColor,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isSick ? 'Sakit' : 'Izin',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Formatters.dateFromDateTime(
                        permission.date,
                        pattern: 'EEEE, dd MMM yyyy',
                      ),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              StatusPill(
                label: _statusLabel(permission.status),
                color: color,
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            permission.reason,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              height: 1.45,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 13,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  permission.status == 'pending'
                      ? 'Diajukan ${Formatters.dateTime(permission.createdAt)}'
                      : 'Diproses ${Formatters.dateTime(permission.updatedAt)}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 19,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _typeIcon(IconData icon, Color color) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }

  String _emptyTitle(String filter) {
    switch (filter) {
      case 'pending':
        return 'Tidak ada yang menunggu';
      case 'approved':
        return 'Belum ada yang disetujui';
      case 'rejected':
        return 'Tidak ada yang ditolak';
      default:
        return 'Belum ada pengajuan';
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return AppColors.green;
      case 'rejected':
        return AppColors.red;
      case 'pending':
        return AppColors.amber;
      default:
        return AppColors.primary;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'approved':
        return 'Disetujui';
      case 'rejected':
        return 'Ditolak';
      default:
        return 'Menunggu';
    }
  }
}
