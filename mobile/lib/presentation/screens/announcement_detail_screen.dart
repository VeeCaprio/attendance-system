import 'package:flutter/material.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:attendance_mobile/data/models/announcement_model.dart';
import 'package:attendance_mobile/data/repositories/announcement_repository.dart';
import 'package:attendance_mobile/presentation/widgets/app_widgets.dart';

class AnnouncementDetailScreen extends StatefulWidget {
  final int announcementId;
  const AnnouncementDetailScreen({super.key, required this.announcementId});

  @override
  State<AnnouncementDetailScreen> createState() =>
      _AnnouncementDetailScreenState();
}

class _AnnouncementDetailScreenState extends State<AnnouncementDetailScreen> {
  final AnnouncementRepository _repository = AnnouncementRepository();
  AnnouncementModel? _announcement;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final announcement =
          await _repository.getAnnouncementDetail(widget.announcementId);
      if (mounted) {
        setState(() {
          _announcement = announcement;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pengumuman')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? ErrorState(message: _error!, onRetry: _loadDetail)
              : _announcement == null
                  ? const EmptyState(
                      icon: Icons.campaign_outlined,
                      title: 'Data tidak ditemukan',
                      message: 'Pengumuman yang Anda cari tidak tersedia.',
                    )
                  : _detailBody(_announcement!),
    );
  }

  Widget _detailBody(AnnouncementModel announcement) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF92400E), Color(0xFFF59E0B)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.campaign_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                announcement.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                  letterSpacing: -0.4,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 14,
                    color: Colors.white.withOpacity(0.75),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    Formatters.dateTime(announcement.createdAt),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionTitle(title: 'Isi Pengumuman'),
        AppCard(
          child: Text(
            announcement.content,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.7,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
