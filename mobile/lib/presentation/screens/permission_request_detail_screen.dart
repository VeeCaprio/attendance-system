import 'package:flutter/material.dart';
import 'package:attendance_mobile/core/network/api_exception.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:attendance_mobile/data/models/permission_request_model.dart';
import 'package:attendance_mobile/data/repositories/permission_request_repository.dart';
import 'package:attendance_mobile/presentation/routes/app_routes.dart';
import 'package:attendance_mobile/presentation/widgets/app_widgets.dart';

class PermissionRequestDetailScreen extends StatefulWidget {
  final int permissionRequestId;
  const PermissionRequestDetailScreen(
      {super.key, required this.permissionRequestId});

  @override
  State<PermissionRequestDetailScreen> createState() =>
      _PermissionRequestDetailScreenState();
}

class _PermissionRequestDetailScreenState
    extends State<PermissionRequestDetailScreen> {
  final PermissionRequestRepository _repository = PermissionRequestRepository();
  PermissionRequestModel? _permissionRequest;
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
      final permission = await _repository
          .getPermissionRequestDetail(widget.permissionRequestId);
      if (mounted) {
        setState(() {
          _permissionRequest = permission;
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
        title: const Text('Detail Pengajuan Izin'),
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
                : _permissionRequest == null
                    ? const _ScrollableState(
                        child: EmptyState(
                          icon: Icons.event_busy_rounded,
                          title: 'Data tidak ditemukan',
                          message:
                              'Pengajuan izin yang Anda cari tidak tersedia.',
                        ),
                      )
                    : _detailBody(_permissionRequest!),
      ),
    );
  }

  Widget _detailBody(PermissionRequestModel permission) {
    final color = _statusColor(permission.status);
    final isSick = permission.type == 'sakit';
    final typeColor = isSick ? AppColors.red : AppColors.primary;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isSick
                  ? const [Color(0xFF7F1D1D), Color(0xFFDC2626)]
                  : const [Color(0xFF0E7490), Color(0xFF06B6D4)],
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
                    child: Icon(
                      isSick
                          ? Icons.medical_services_rounded
                          : Icons.badge_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isSick ? 'Pengajuan Sakit' : 'Pengajuan Izin',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  StatusPill(
                    label: _statusLabel(permission.status),
                    color: color,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.10)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: Colors.white.withOpacity(0.75),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        Formatters.dateFromDateTime(
                          permission.date,
                          pattern: 'EEEE, dd MMMM yyyy',
                        ),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withOpacity(0.90),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _statusBanner(permission.status, isSick),
        const SizedBox(height: 18),
        const SectionTitle(title: 'Rincian Pengajuan'),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              InfoRow(
                icon: isSick
                    ? Icons.medical_services_outlined
                    : Icons.badge_outlined,
                label: 'Jenis Pengajuan',
                value: isSick ? 'Sakit' : 'Izin',
                iconColor: typeColor,
              ),
              const Divider(height: 1),
              InfoRow(
                icon: Icons.calendar_today_rounded,
                label: 'Tanggal',
                value: Formatters.dateFromDateTime(
                  permission.date,
                  pattern: 'dd MMMM yyyy',
                ),
              ),
              const Divider(height: 1),
              InfoRow(
                icon: Icons.info_outline_rounded,
                label: 'Status',
                value: _statusLabel(permission.status),
                iconColor: color,
              ),
              const Divider(height: 1),
              InfoRow(
                icon: Icons.schedule_rounded,
                label: 'Diajukan Pada',
                value: Formatters.dateTime(permission.createdAt),
              ),
              if (permission.status != 'pending' &&
                  permission.updatedAt != null) ...[
                const Divider(height: 1),
                InfoRow(
                  icon: Icons.fact_check_outlined,
                  label: 'Diproses Pada',
                  value: Formatters.dateTime(permission.updatedAt),
                  iconColor: color,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionTitle(title: 'Alasan'),
        AppCard(
          child: Text(
            permission.reason,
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
                Navigator.of(context).pushNamed(AppRoutes.requestsPermission),
            icon: const Icon(Icons.fact_check_outlined, size: 18),
            label: const Text('Buka Pusat Pengajuan'),
          ),
        ),
      ],
    );
  }

  Widget _statusBanner(String status, bool isSick) {
    final Color color;
    final IconData icon;
    final String title;
    final String message;

    switch (status) {
      case 'approved':
        color = AppColors.green;
        icon = Icons.check_circle_rounded;
        title = 'Pengajuan Disetujui';
        message = isSick
            ? 'Admin telah menyetujui pengajuan sakit ini.'
            : 'Admin telah menyetujui pengajuan izin ini.';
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
