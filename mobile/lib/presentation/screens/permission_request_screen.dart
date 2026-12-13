import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/data/models/permission_request_model.dart';
import 'package:attendance_mobile/providers/request_provider.dart';
import 'package:attendance_mobile/presentation/routes/app_routes.dart';
import 'package:attendance_mobile/presentation/widgets/app_widgets.dart';

class PermissionRequestScreen extends StatefulWidget {
  const PermissionRequestScreen({super.key});

  @override
  State<PermissionRequestScreen> createState() =>
      _PermissionRequestScreenState();
}

class _PermissionRequestScreenState extends State<PermissionRequestScreen> {
  final _reasonController = TextEditingController();
  DateTime? _selectedDate;
  String _selectedType = 'izin';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RequestProvider>().loadPermissionRequests();
    });
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit() async {
    if (_selectedDate == null) {
      _showMessage('Pilih tanggal terlebih dahulu.');
      return;
    }
    if (_reasonController.text.trim().isEmpty) {
      _showMessage('Alasan wajib diisi.');
      return;
    }
    final request = context.read<RequestProvider>();
    final success = await request.submitPermissionRequest(
      type: _selectedType,
      date: _selectedDate!,
      reason: _reasonController.text,
    );
    if (!mounted) return;
    if (success) {
      _showMessage('Pengajuan berhasil dikirim.', success: true);
      _reasonController.clear();
      setState(() => _selectedDate = null);
    } else {
      _showMessage(
        request.submitPermissionError ?? 'Gagal mengirim pengajuan.',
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
        title: const Text('Pengajuan Izin/Sakit'),
        actions: [
          IconButton(
            tooltip: 'Pusat pengajuan',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.requestsPermission),
            icon: const Icon(Icons.fact_check_outlined),
          ),
        ],
      ),
      body: Consumer<RequestProvider>(
        builder: (context, request, child) {
          return RefreshIndicator(
            onRefresh: request.loadPermissionRequests,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const _IntroCard(),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Jenis Pengajuan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _typeCard(
                              type: 'izin',
                              label: 'Izin',
                              icon: Icons.badge_outlined,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _typeCard(
                              type: 'sakit',
                              label: 'Sakit',
                              icon: Icons.medical_services_outlined,
                              color: AppColors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Tanggal',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _selectDate,
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: _selectedDate != null
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _selectedDate != null
                                      ? DateFormat('EEEE, dd MMM yyyy', 'id_ID')
                                          .format(_selectedDate!)
                                      : 'Pilih tanggal pengajuan',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _selectedDate != null
                                        ? AppColors.textPrimary
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.textMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Alasan',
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
                          hintText:
                              'Contoh: demam dan perlu istirahat di rumah.',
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
                          onPressed:
                              request.isSubmittingPermission ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 52),
                          ),
                          icon: request.isSubmittingPermission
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
                  title: 'Riwayat Izin/Sakit',
                  actionLabel: 'Lihat semua',
                  onAction: () => Navigator.of(context)
                      .pushNamed(AppRoutes.requestsPermission),
                ),
                if (request.isLoadingPermission &&
                    request.permissionRequests.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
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
                else if (request.permissionRequests.isEmpty)
                  const AppCard(
                    child: EmptyState(
                      icon: Icons.event_busy_rounded,
                      title: 'Belum ada pengajuan',
                      message:
                          'Pengajuan izin atau sakit Anda akan tampil di sini.',
                    ),
                  )
                else ...[
                  ...request.permissionRequests
                      .take(3)
                      .map((permission) => _permissionItem(permission)),
                  if (request.permissionRequests.length > 3)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.requestsPermission),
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

  Widget _typeCard({
    required String type,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    final selected = _selectedType == type;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => setState(() => _selectedType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.08) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: selected ? color : AppColors.textMuted),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: selected ? color : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _permissionItem(PermissionRequestModel permission) {
    final color = _statusColor(permission.status);
    final typeColor =
        permission.type == 'sakit' ? AppColors.red : AppColors.primary;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context)
          .pushNamed('${AppRoutes.permissionDetail}/${permission.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  permission.type == 'sakit'
                      ? Icons.medical_services_outlined
                      : Icons.badge_outlined,
                  size: 20,
                  color: typeColor,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      permission.type == 'sakit' ? 'Sakit' : 'Izin',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat('dd MMM yyyy', 'id_ID')
                          .format(permission.date),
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
                color: color,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            permission.reason,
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
  const _IntroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0E7490), Color(0xFF06B6D4)],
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
            child: const Icon(
              Icons.medical_services_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ajukan Izin atau Sakit',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Sampaikan alasan dengan jelas agar mudah diverifikasi admin.',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.4,
                    color: Colors.white.withOpacity(0.82),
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
