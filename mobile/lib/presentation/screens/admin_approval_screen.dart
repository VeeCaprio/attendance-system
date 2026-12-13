import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:attendance_mobile/data/models/leave_request_model.dart';
import 'package:attendance_mobile/data/models/permission_request_model.dart';
import 'package:attendance_mobile/providers/admin_provider.dart';
import 'package:attendance_mobile/presentation/widgets/app_widgets.dart';

const _statusFilters = <String, String>{
  'all': 'Semua',
  'pending': 'Menunggu',
  'approved': 'Disetujui',
  'rejected': 'Ditolak',
};

class AdminApprovalScreen extends StatefulWidget {
  final int initialTab;

  const AdminApprovalScreen({super.key, this.initialTab = 0});

  @override
  State<AdminApprovalScreen> createState() => _AdminApprovalScreenState();
}

class _AdminApprovalScreenState extends State<AdminApprovalScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AdminProvider>().loadPendingRequests();
    });
  }

  Future<void> _refresh() =>
      context.read<AdminProvider>().loadPendingRequests();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab.clamp(0, 1),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Persetujuan'),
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
        body: Consumer<AdminProvider>(
          builder: (context, admin, child) {
            return TabBarView(
              children: [
                _requestTab(
                  admin: admin,
                  filter: admin.leaveFilter,
                  onFilter: (value) => admin.loadLeaveRequests(status: value),
                  isLoading: admin.isLoadingLeave,
                  error: admin.leaveError,
                  isEmpty: admin.leaveRequests.isEmpty,
                  onRetry: admin.loadLeaveRequests,
                  emptyTitle: _emptyTitle('cuti', admin.leaveFilter),
                  emptyMessage: _emptyMessage('cuti', admin.leaveFilter),
                  children: admin.leaveRequests
                      .map((leave) => _leaveCard(admin, leave))
                      .toList(),
                ),
                _requestTab(
                  admin: admin,
                  filter: admin.permissionFilter,
                  onFilter: (value) =>
                      admin.loadPermissionRequests(status: value),
                  isLoading: admin.isLoadingPermission,
                  error: admin.permissionError,
                  isEmpty: admin.permissionRequests.isEmpty,
                  onRetry: admin.loadPermissionRequests,
                  emptyTitle: _emptyTitle('izin/sakit', admin.permissionFilter),
                  emptyMessage:
                      _emptyMessage('izin/sakit', admin.permissionFilter),
                  children: admin.permissionRequests
                      .map((permission) => _permissionCard(admin, permission))
                      .toList(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _emptyTitle(String kind, String filter) {
    switch (filter) {
      case 'pending':
        return 'Tidak ada pengajuan menunggu';
      case 'approved':
        return 'Belum ada pengajuan disetujui';
      case 'rejected':
        return 'Belum ada pengajuan ditolak';
      default:
        return 'Belum ada pengajuan $kind';
    }
  }

  String _emptyMessage(String kind, String filter) {
    switch (filter) {
      case 'pending':
        return 'Semua pengajuan $kind sudah diproses. Pengajuan baru akan muncul di sini.';
      case 'approved':
        return 'Riwayat pengajuan $kind yang disetujui akan tampil di sini.';
      case 'rejected':
        return 'Riwayat pengajuan $kind yang ditolak akan tampil di sini.';
      default:
        return 'Pengajuan $kind dari karyawan akan tampil di sini.';
    }
  }

  Widget _requestTab({
    required AdminProvider admin,
    required String filter,
    required ValueChanged<String> onFilter,
    required bool isLoading,
    required String? error,
    required bool isEmpty,
    required Future<void> Function() onRetry,
    required String emptyTitle,
    required String emptyMessage,
    required List<Widget> children,
  }) {
    return RefreshIndicator(
      onRefresh: onRetry,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _statusFilterBar(filter, onFilter),
          const SizedBox(height: 12),
          if (isLoading && isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 50),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (error != null && isEmpty)
            AppCard(
              child: ErrorState(message: error, onRetry: onRetry),
            )
          else if (isEmpty)
            AppCard(
              child: EmptyState(
                icon: filter == 'pending'
                    ? Icons.task_alt_rounded
                    : Icons.history_toggle_off_rounded,
                title: emptyTitle,
                message: emptyMessage,
              ),
            )
          else ...[
            _infoBanner(filter),
            const SizedBox(height: 14),
            ...children,
          ],
        ],
      ),
    );
  }

  Widget _statusFilterBar(String selected, ValueChanged<String> onChanged) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _statusFilters.entries.map((entry) {
          final color = _statusColor(entry.key);
          final isSelected = selected == entry.key;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => onChanged(entry.key),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withOpacity(0.12)
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color:
                        isSelected ? color.withOpacity(0.55) : AppColors.border,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _statusIcon(entry.key),
                      size: 13,
                      color: isSelected ? color : AppColors.textMuted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? color : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _infoBanner(String filter) {
    final isPending = filter == 'pending';
    final color = isPending ? AppColors.primary : AppColors.textMuted;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isPending
            ? AppColors.primary.withOpacity(0.06)
            : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isPending ? Colors.transparent : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isPending ? Icons.info_outline_rounded : Icons.history_rounded,
            size: 17,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isPending
                  ? 'Setujui atau tolak pengajuan karyawan. Keputusan langsung tersimpan.'
                  : 'Menampilkan riwayat pengajuan ${_statusFilters[filter]!.toLowerCase()}. Hanya pengajuan menunggu yang dapat diproses.',
              style: TextStyle(
                fontSize: 11,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: isPending
                    ? AppColors.primary.withOpacity(0.85)
                    : AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _leaveCard(AdminProvider admin, LeaveRequestModel leave) {
    final dateFormat = DateFormat('dd MMM yyyy', 'id_ID');
    final processing = admin.isProcessing('leave', leave.id);
    final isPending = leave.status == 'pending';

    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InitialsAvatar(
                name: leave.employeeName ?? 'Karyawan',
                radius: 21,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      leave.employeeName ?? 'Karyawan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      leave.employeeDivision ?? 'Tanpa divisi',
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              StatusPill(
                label: _statusLabel(leave.status),
                color: _statusColor(leave.status),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.event_note_rounded,
                      size: 15,
                      color: Color(0xFF7C3AED),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${dateFormat.format(leave.startDate)} - ${dateFormat.format(leave.endDate)}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  leave.reason,
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.45,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Diajukan ${Formatters.dateTime(leave.createdAt)}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                ),
                if (!isPending && leave.updatedAt != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Diproses ${Formatters.dateTime(leave.updatedAt)}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (isPending)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: processing
                        ? null
                        : () => _confirmReview(
                              admin: admin,
                              type: 'leave',
                              id: leave.id,
                              approve: false,
                              summary:
                                  'Tolak cuti ${leave.employeeName ?? 'karyawan'} '
                                  '(${dateFormat.format(leave.startDate)} - ${dateFormat.format(leave.endDate)})?',
                            ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.red,
                      side: const BorderSide(color: AppColors.red),
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 17),
                    label: const Text('Tolak'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: processing
                        ? null
                        : () => _confirmReview(
                              admin: admin,
                              type: 'leave',
                              id: leave.id,
                              approve: true,
                              summary:
                                  'Setujui cuti ${leave.employeeName ?? 'karyawan'} '
                                  '(${dateFormat.format(leave.startDate)} - ${dateFormat.format(leave.endDate)})?',
                            ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green,
                      minimumSize: const Size(0, 44),
                    ),
                    icon: processing
                        ? const SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_rounded, size: 17),
                    label: const Text('Setujui'),
                  ),
                ),
              ],
            )
          else
            _decisionRow(leave.status, leave.updatedAt),
        ],
      ),
    );
  }

  Widget _permissionCard(
    AdminProvider admin,
    PermissionRequestModel permission,
  ) {
    final isSick = permission.type == 'sakit';
    final typeColor = isSick ? AppColors.red : AppColors.primary;
    final processing = admin.isProcessing('permission', permission.id);
    final isPending = permission.status == 'pending';

    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InitialsAvatar(
                name: permission.employeeName ?? 'Karyawan',
                radius: 21,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      permission.employeeName ?? 'Karyawan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      permission.employeeDivision ?? 'Tanpa divisi',
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              StatusPill(
                label: _statusLabel(permission.status),
                color: _statusColor(permission.status),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isSick
                          ? Icons.medical_services_rounded
                          : Icons.badge_rounded,
                      size: 15,
                      color: typeColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isSick ? 'Sakit' : 'Izin',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: typeColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      Formatters.dateFromDateTime(
                        permission.date,
                        pattern: 'dd MMM yyyy',
                      ),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  permission.reason,
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.45,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Diajukan ${Formatters.dateTime(permission.createdAt)}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                ),
                if (!isPending && permission.updatedAt != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Diproses ${Formatters.dateTime(permission.updatedAt)}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (isPending)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: processing
                        ? null
                        : () => _confirmReview(
                              admin: admin,
                              type: 'permission',
                              id: permission.id,
                              approve: false,
                              summary:
                                  'Tolak pengajuan ${isSick ? 'sakit' : 'izin'} ${permission.employeeName ?? 'karyawan'}?',
                            ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.red,
                      side: const BorderSide(color: AppColors.red),
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 17),
                    label: const Text('Tolak'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: processing
                        ? null
                        : () => _confirmReview(
                              admin: admin,
                              type: 'permission',
                              id: permission.id,
                              approve: true,
                              summary:
                                  'Setujui pengajuan ${isSick ? 'sakit' : 'izin'} ${permission.employeeName ?? 'karyawan'}?',
                            ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green,
                      minimumSize: const Size(0, 44),
                    ),
                    icon: processing
                        ? const SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_rounded, size: 17),
                    label: const Text('Setujui'),
                  ),
                ),
              ],
            )
          else
            _decisionRow(permission.status, permission.updatedAt),
        ],
      ),
    );
  }

  Widget _decisionRow(String status, String? updatedAt) {
    final color = _statusColor(status);
    final approved = status == 'approved';
    final label = approved ? 'Disetujui admin' : 'Ditolak admin';
    final text = updatedAt == null
        ? label
        : '$label • ${Formatters.dateTime(updatedAt)}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            approved ? Icons.verified_rounded : Icons.cancel_rounded,
            size: 17,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11,
                height: 1.35,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReview({
    required AdminProvider admin,
    required String type,
    required int id,
    required bool approve,
    required String summary,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(approve ? 'Setujui pengajuan?' : 'Tolak pengajuan?'),
        content: Text(summary),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: approve ? AppColors.green : AppColors.red,
            ),
            child: Text(approve ? 'Setujui' : 'Tolak'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final success = type == 'leave'
        ? await admin.reviewLeaveRequest(
            id,
            approve ? 'approved' : 'rejected',
          )
        : await admin.reviewPermissionRequest(
            id,
            approve ? 'approved' : 'rejected',
          );

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approve
                ? 'Pengajuan berhasil disetujui.'
                : 'Pengajuan berhasil ditolak.',
          ),
          backgroundColor: approve ? AppColors.green : AppColors.red,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(admin.actionError ?? 'Gagal memproses pengajuan.'),
          backgroundColor: AppColors.red,
        ),
      );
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

  IconData _statusIcon(String status) {
    switch (status) {
      case 'approved':
        return Icons.check_circle_outline_rounded;
      case 'rejected':
        return Icons.cancel_outlined;
      case 'pending':
        return Icons.hourglass_top_rounded;
      default:
        return Icons.apps_rounded;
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
