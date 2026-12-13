import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:attendance_mobile/core/theme/app_theme.dart';
import 'package:attendance_mobile/core/utils/formatters.dart';
import 'package:attendance_mobile/data/models/announcement_model.dart';
import 'package:attendance_mobile/providers/request_provider.dart';
import 'package:attendance_mobile/presentation/routes/app_routes.dart';
import 'package:attendance_mobile/presentation/widgets/app_widgets.dart';

class AnnouncementScreen extends StatefulWidget {
  const AnnouncementScreen({super.key});

  @override
  State<AnnouncementScreen> createState() => _AnnouncementScreenState();
}

class _AnnouncementScreenState extends State<AnnouncementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RequestProvider>().loadAnnouncements();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengumuman'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () =>
                context.read<RequestProvider>().loadAnnouncements(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Consumer<RequestProvider>(
        builder: (context, request, child) {
          if (request.isLoading && request.announcements.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (request.error != null && request.announcements.isEmpty) {
            return ErrorState(
              message: request.error!,
              onRetry: request.loadAnnouncements,
            );
          }
          if (request.announcements.isEmpty) {
            return const EmptyState(
              icon: Icons.campaign_outlined,
              title: 'Belum ada pengumuman',
              message:
                  'Informasi terbaru dari perusahaan akan tampil di halaman ini.',
            );
          }

          return RefreshIndicator(
            onRefresh: request.loadAnnouncements,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SectionTitle(title: 'Informasi Terbaru'),
                ...request.announcements
                    .map((announcement) => _announcementItem(announcement)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _announcementItem(AnnouncementModel announcement) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.of(context).pushNamed(
        '${AppRoutes.announcementDetailRoute}/${announcement.id}',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.amber.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.campaign_rounded,
                  size: 21,
                  color: AppColors.amber,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  announcement.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.3,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            announcement.content,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 13,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 5),
              Text(
                Formatters.dateTime(announcement.createdAt),
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
