import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:attendance_mobile/data/models/leave_request_model.dart';
import 'package:attendance_mobile/providers/request_provider.dart';
import 'package:attendance_mobile/presentation/routes/app_routes.dart';
import 'package:attendance_mobile/presentation/widgets/app_widgets.dart';

class LeaveRequestScreen extends StatefulWidget {
  const LeaveRequestScreen({super.key});

  @override
  State<LeaveRequestScreen> createState() => _LeaveRequestScreenState();
}

class _LeaveRequestScreenState extends State<LeaveRequestScreen> {
  final _reasonController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RequestProvider>().loadLeaveRequests();
    });
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(picked)) {
            _endDate = picked;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _submit() async {
    if (_startDate == null || _endDate == null) {
      _showMessage('Pilih tanggal cuti terlebih dahulu.');
      return;
    }
    if (_endDate!.isBefore(_startDate!)) {
      _showMessage('Tanggal selesai tidak boleh sebelum tanggal mulai.');
      return;
    }
    if (_reasonController.text.trim().isEmpty) {
      _showMessage('Alasan wajib diisi.');
      return;
    }
    final request = context.read<RequestProvider>();
    final success = await request.submitLeaveRequest(
      startDate: _startDate!,
      endDate: _endDate!,
      reason: _reasonController.text,
    );
    if (!mounted) return;
    if (success) {
      _showMessage('Pengajuan cuti berhasil dikirim.', success: true);
      _reasonController.clear();
      setState(() {
        _startDate = null;
        _endDate = null;
      });
    } else {
      _showMessage(
        request.submitLeaveError ?? 'Gagal mengirim pengajuan cuti.',
        error: true,
      );
    }
  }

  void _showMessage(String message,
      {bool success = false, bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error
            ? AppColors.red
            : success
                ? AppColors.green
                : AppColors.navy,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengajuan Cuti'),
        actions: [
          IconButton(
            tooltip: 'Pusat pengajuan',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.requests),
            icon: const Icon(Icons.fact_check_outlined),
          ),
        ],
      ),
      body: Consumer<RequestProvider>(
        builder: (context, request, child) {
          return RefreshIndicator(
            onRefresh: request.loadLeaveRequests,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const _IntroCard(
                  icon: Icons.event_note_rounded,
                  title: 'Ajukan Cuti',
                  message:
                      'Isi tanggal dan alasan cuti. Pengajuan akan ditinjau oleh admin.',
                  color: Color(0xFF7C3AED),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Periode Cuti',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _dateField(
                              label: 'Tanggal Mulai',
                              value: _startDate,
                              icon: Icons.flight_takeoff_rounded,
                              onTap: () => _selectDate(true),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _dateField(
                              label: 'Tanggal Selesai',
                              value: _endDate,
                              icon: Icons.flight_land_rounded,
                              onTap: () => _selectDate(false),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Alasan Cuti',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _reasonController,
                        maxLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Contoh: keperluan keluarga di luar kota.',
                          prefixIcon: Padding(
                            padding: EdgeInsets.only(bottom: 58),
                            child: Icon(Icons.notes_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: request.isSubmittingLeave ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7C3AED),
                            minimumSize: const Size(0, 52),
                          ),
                          icon: request.isSubmittingLeave
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.send_rounded, size: 19),
                          label: const Text('Kirim Pengajuan'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SectionTitle(
                  title: 'Riwayat Cuti',
                  actionLabel: 'Lihat semua',
                  onAction: () =>
                      Navigator.of(context).pushNamed(AppRoutes.requests),
                ),
                if (request.isLoadingLeave && request.leaveRequests.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (request.leaveError != null &&
                    request.leaveRequests.isEmpty)
                  AppCard(
                    child: ErrorState(
                      message: request.leaveError!,
                      onRetry: request.loadLeaveRequests,
                    ),
                  )
                else if (request.leaveRequests.isEmpty)
                  const AppCard(
                    child: EmptyState(
                      icon: Icons.event_busy_rounded,
                      title: 'Belum ada pengajuan',
                      message: 'Pengajuan cuti Anda akan tampil di sini.',
                    ),
                  )
                else ...[
                  ...request.leaveRequests
                      .take(3)
                      .map((leave) => _leaveItem(leave)),
                  if (request.leaveRequests.length > 3)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            Navigator.of(context).pushNamed(AppRoutes.requests),
                        icon: const Icon(Icons.fact_check_outlined, size: 18),
                        label: const Text('Lihat Semua Pengajuan'),
                      ),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _dateField({
    required String label,
    required DateTime? value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: value != null ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: AppColors.primary),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value != null
                  ? DateFormat('dd MMM yyyy', 'id_ID').format(value)
                  : 'Pilih tanggal',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color:
                    value != null ? AppColors.textPrimary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _leaveItem(LeaveRequestModel leave) {
    final dateFormat = DateFormat('dd MMM yyyy', 'id_ID');
    final color = _statusColor(leave.status);
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context)
          .pushNamed('${AppRoutes.leaveDetail}/${leave.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withOpacity(0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.event_note_rounded,
                  size: 20,
                  color: Color(0xFF7C3AED),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${dateFormat.format(leave.startDate)} - ${dateFormat.format(leave.endDate)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Diajukan ${Formatters.dateTime(leave.createdAt, pattern: 'dd MMM yyyy')}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              StatusPill(label: _statusLabel(leave.status), color: color),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            leave.reason,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              height: 1.4,
              color: AppColors.textMuted,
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

class _IntroCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Color color;

  const _IntroCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, color.withOpacity(0.75)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.4,
                    color: Colors.white.withOpacity(0.78),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
