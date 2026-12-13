import 'package:flutter/material.dart';
import 'package:attendance_mobile/core/network/api_exception.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:attendance_mobile/data/models/leave_request_model.dart';
import 'package:attendance_mobile/data/repositories/leave_request_repository.dart';
import 'package:attendance_mobile/presentation/routes/app_routes.dart';
import 'package:attendance_mobile/presentation/widgets/app_widgets.dart';

class LeaveRequestDetailScreen extends StatefulWidget {
  final int leaveRequestId;
  const LeaveRequestDetailScreen({super.key, required this.leaveRequestId});

  @override
  State<LeaveRequestDetailScreen> createState() =>
      _LeaveRequestDetailScreenState();
}

class _LeaveRequestDetailScreenState extends State<LeaveRequestDetailScreen> {
  final LeaveRequestRepository _repository = LeaveRequestRepository();
  LeaveRequestModel? _leaveRequest;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }
    try {
      final leave =
          await _repository.getLeaveRequestDetail(widget.leaveRequestId);
      if (mounted) {
        setState(() {
          _leaveRequest = leave;
          _isLoading = false;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e is ApiException ? e.message : e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _refresh() => _loadDetail(showLoading: false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pengajuan Cuti'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _isLoading ? null : _loadDetail,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: _isLoading
            ? const _LoadingBody()
            : _error != null
                ? _ScrollableState(
                    child: ErrorState(message: _error!, onRetry: _loadDetail),
                  )
                : _leaveRequest == null
                    ? const _ScrollableState(
                        child: EmptyState(
                          icon: Icons.event_busy_rounded,
                          title: 'Data tidak ditemukan',
                          message:
                              'Pengajuan cuti yang Anda cari tidak tersedia.',
                        ),
                      )
                    : _detailBody(_leaveRequest!),
      ),
    );
  }

  Widget _detailBody(LeaveRequestModel leave) {
    final color = _statusColor(leave.status);
    final days = leave.endDate.difference(leave.startDate).inDays + 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF4C1D95), Color(0xFF7C3AED)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.event_note_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Pengajuan Cuti',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  StatusPill(label: _statusLabel(leave.status), color: color),
                ],
              ),
              const SizedBox(height: 18),
              _rangeBox(
                'Periode Cuti',
                '${Formatters.dateFromDateTime(leave.startDate, pattern: 'dd MMM yyyy')} - ${Formatters.dateFromDateTime(leave.endDate, pattern: 'dd MMM yyyy')}',
                '$days hari',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _statusBanner(leave.status),
        const SizedBox(height: 18),
        const SectionTitle(title: 'Rincian Pengajuan'),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              InfoRow(
                icon: Icons.flight_takeoff_rounded,
                label: 'Tanggal Mulai',
                value: Formatters.dateFromDateTime(
                  leave.startDate,
                  pattern: 'dd MMMM yyyy',
                ),
              ),
              const Divider(height: 1),
              InfoRow(
                icon: Icons.flight_land_rounded,
                label: 'Tanggal Selesai',
                value: Formatters.dateFromDateTime(
                  leave.endDate,
                  pattern: 'dd MMMM yyyy',
                ),
              ),
              const Divider(height: 1),
              InfoRow(
                icon: Icons.date_range_rounded,
                label: 'Durasi',
                value: '$days hari',
              ),
              const Divider(height: 1),
              InfoRow(
                icon: Icons.info_outline_rounded,
                label: 'Status',
                value: _statusLabel(leave.status),
                iconColor: color,
              ),
              const Divider(height: 1),
              InfoRow(
                icon: Icons.schedule_rounded,
                label: 'Diajukan Pada',
                value: Formatters.dateTime(leave.createdAt),
              ),
              if (leave.status != 'pending' && leave.updatedAt != null) ...[
                const Divider(height: 1),
                InfoRow(
                  icon: Icons.fact_check_outlined,
                  label: 'Diproses Pada',
                  value: Formatters.dateTime(leave.updatedAt),
                  iconColor: color,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionTitle(title: 'Alasan Cuti'),
        AppCard(
          child: Text(
            leave.reason,
            style: const TextStyle(
              fontSize: 13,
              height: 1.6,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.requests),
            icon: const Icon(Icons.fact_check_outlined, size: 18),
            label: const Text('Buka Pusat Pengajuan'),
          ),
        ),
      ],
    );
  }

  Widget _statusBanner(String status) {
    final Color color;
    final IconData icon;
    final String title;
    final String message;

    switch (status) {
      case 'approved':
        color = AppColors.green;
        icon = Icons.check_circle_rounded;
        title = 'Pengajuan Disetujui';
        message = 'Admin telah menyetujui pengajuan cuti ini.';
        break;
      case 'rejected':
        color = AppColors.red;
        icon = Icons.cancel_rounded;
        title = 'Pengajuan Ditolak';
        message =
            'Admin menolak pengajuan ini. Hubungi admin untuk informasi lebih lanjut.';
        break;
      default:
        color = AppColors.amber;
        icon = Icons.hourglass_top_rounded;
        title = 'Menunggu Persetujuan';
        message =
            'Pengajuan sudah masuk ke admin. Status akan berubah setelah ditinjau.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.45,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rangeBox(String label, String value, String trailing) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.65),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  trailing,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return AppColors.green;
      case 'rejected':
        return AppColors.red;
      default:
        return AppColors.amber;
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

class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(
          height: 320,
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
    );
  }
}

class _ScrollableState extends StatelessWidget {
  final Widget child;

  const _ScrollableState({required this.child});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [child],
    );
  }
}
