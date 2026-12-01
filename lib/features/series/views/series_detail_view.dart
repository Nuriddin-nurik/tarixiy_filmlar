import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/release_date.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/series_details_model.dart';
import '../../../data/models/subscription_models.dart';
import '../../subscription/widgets/purchase_sheet.dart';
import '../../subscription/widgets/unlock_sheet.dart';
import '../controllers/comments_controller.dart';
import '../controllers/series_detail_controller.dart';
import '../widgets/comments_sheet.dart';

class SeriesDetailView extends GetView<SeriesDetailController> {
  const SeriesDetailView({super.key});

  static const _font = AppFonts.jakarta;
  static const _green = AppColors.seriesGreen;

  void _openPlayer({int? episodeId}) {
    Get.toNamed(Routes.PLAYER, arguments: {
      'seriesId': controller.series.id,
      'episodeId': episodeId,
      'title': controller.series.title,
    });
  }

  void _showUpcomingSheet(EpisodePartModel part) {
    Get.bottomSheet(
      SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 16.h),
          child: Obx(() {
            final on = controller.remindedEpisodes.contains(part.episodeId);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36.w,
                    height: 4.h,
                    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2.r)),
                  ),
                ),
                SizedBox(height: 16.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AppNetworkImage(part.thumbnail),
                        Container(color: Colors.black.withValues(alpha: 0.45)),
                        Positioned(
                          left: 12.w,
                          top: 12.h,
                          child: _ReleaseBadge(at: part.publishAt!),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 14.h),
                Text(
                  part.title ?? '@n-qism'.trParams({'n': '${part.episodeNumber}'}),
                  style: _t(16, FontWeight.w700, Colors.white),
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Icon(Icons.schedule_rounded, color: AppColors.seriesGold, size: 16.sp),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(formatReleaseDate(part.publishAt!),
                          style: _t(13, FontWeight.w600, AppColors.seriesGold)),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(formatReleaseLeft(part.publishAt!), style: _t(12, FontWeight.w400, AppColors.textSecondary)),
                SizedBox(height: 18.h),
                _ReminderPill(active: on, onTap: () => controller.toggleEpisodeReminder(part), expanded: true),
                SizedBox(height: 8.h),
                Text(
                  on
                      ? 'Qism chiqishi bilan bildirishnoma olasiz'.tr
                      : 'Bosing — qism chiqqanda sizga bildirishnoma yuboramiz'.tr,
                  textAlign: TextAlign.center,
                  style: _t(11, FontWeight.w400, AppColors.textSecondary),
                ),
              ],
            );
          }),
        ),
      ),
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20.r))),
    );
  }

  TextStyle _t(double size, FontWeight w, Color c, {double? height, double? spacing}) => TextStyle(
        fontFamily: _font,
        fontSize: size.sp,
        fontWeight: w,
        color: c,
        height: height,
        letterSpacing: spacing,
      );

  @override
  Widget build(BuildContext context) {
    final series = controller.series;
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.seriesBg,
      body: Obx(() {
        final details = controller.details.value;
        final parts = details?.releasedParts ?? const <EpisodePartModel>[];
        final upcoming = details?.upcomingParts ?? const <EpisodePartModel>[];
        final hasAccess = details?.hasAccess ?? false;
        final tgUrl = details?.telegramFreeUrl ?? series.telegramFreeUrl;
        final tgCount = details?.telegramFreeCount ?? series.telegramFreeCount ?? 0;
        final firstPaid = parts.firstWhereOrNull((p) => !p.free)?.episodeNumber;

        return Stack(
          children: [
            ListView(
              padding: EdgeInsets.only(bottom: 32.h),
              children: [
                _Hero(imagePath: series.imagePath),
                Transform.translate(
                  offset: Offset(0, -56.h),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          (series.title ?? '').toUpperCase(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppFonts.cinzel,
                            color: AppColors.seriesGold,
                            fontSize: 26.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.65,
                            height: 32.5 / 26,
                            shadows: [
                              Shadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 15, offset: const Offset(0, 10))
                            ],
                          ),
                        ),
                        SizedBox(height: 8.h),
                        if (details != null)
                          Text(
                            '@s fasl (@n qism)'.trParams({'s': '${details.seasonCount}', 'n': '${parts.length}'}),
                            textAlign: TextAlign.center,
                            style: _t(12, FontWeight.w500, Colors.white.withValues(alpha: 0.6), height: 16 / 12, spacing: 0.3),
                          ),
                        SizedBox(height: 12.h),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8.w,
                          runSpacing: 8.h,
                          children: series.genreNames.map(_chip).toList(),
                        ),
                        SizedBox(height: 16.h),

                        if (series.isComingSoon)
                          _RemindButton(active: controller.reminded.value, onTap: controller.toggleReminder)
                        else
                          _WatchButton(
                            enabled: parts.isNotEmpty,
                            label: 'Tomosha qilish'.tr,
                            onTap: () => _openPlayer(episodeId: controller.resumeEpisodeId),
                          ),
                        if (!series.isComingSoon && upcoming.isNotEmpty) ...[
                          SizedBox(height: 12.h),
                          _NextEpisodeCard(
                            part: upcoming.first,
                            reminded: controller.remindedEpisodes.contains(upcoming.first.episodeId),
                            onRemind: () => controller.toggleEpisodeReminder(upcoming.first),
                            onTap: () => _showUpcomingSheet(upcoming.first),
                          ),
                        ],
                        SizedBox(height: 12.h),

                        Row(
                          children: [
                            Expanded(
                              child: _StatButton(
                                icon: 'like',
                                label: formatCount(controller.likeCount.value),
                                active: controller.liked.value,
                                onTap: controller.toggleLike,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: _StatButton(
                                icon: 'eye',
                                label: formatCount(details?.viewCount ?? series.viewCount ?? 0),
                              ),
                            ),
                          ],
                        ),

                        if (tgUrl != null) ...[
                          SizedBox(height: 16.h),
                          _TelegramBanner(count: tgCount, onTap: () => _openTelegram(tgUrl)),
                        ],

                        if (details != null && !hasAccess && parts.isNotEmpty && !series.isComingSoon) ...[
                          SizedBox(height: 12.h),
                          _paidCard(firstPaid, parts.length),
                        ],
                      ],
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
                  child: _CommentsPreview(controller: controller.comments),
                ),
                SectionHeader(title: 'Qismlar'.tr),
                SizedBox(height: 12.h),
                if (series.isComingSoon)
                  Padding(
                    padding: EdgeInsets.all(24.w),
                    child: Text("Qismlar serial efirga chiqqanda ochiladi".tr,
                        textAlign: TextAlign.center, style: _t(13, FontWeight.w400, AppColors.textSecondary)),
                  )
                else if (controller.isLoading.value)
                  Padding(
                    padding: EdgeInsets.all(24.w),
                    child: const Center(child: CircularProgressIndicator(color: _green)),
                  )
                else if (parts.isEmpty && upcoming.isEmpty)
                  Padding(
                    padding: EdgeInsets.all(24.w),
                    child: Text("Hozircha qismlar yo'q".tr,
                        textAlign: TextAlign.center, style: _t(13, FontWeight.w400, AppColors.textSecondary)),
                  )
                else ...[
                  if (tgUrl != null && parts.isNotEmpty)
                    _TelegramEpisodeTile(
                      count: tgCount,
                      firstEpisode: parts.map((p) => p.episodeNumber ?? 0).reduce((a, b) => a < b ? a : b),
                      onTap: () => _openTelegram(tgUrl),
                    ),
                  ...parts.map((p) => _EpisodeTile(
                        part: p,
                        onTap: () => !p.hasAccess && !p.free
                            ? _unlock()
                            : _openPlayer(episodeId: p.episodeId),
                      )),
                  ...upcoming.map((p) => _UpcomingEpisodeTile(
                        part: p,
                        reminded: controller.remindedEpisodes.contains(p.episodeId),
                        onRemind: () => controller.toggleEpisodeReminder(p),
                        onTap: () => _showUpcomingSheet(p),
                      )),
                ],
              ],
            ),

            Positioned(
              top: top + 8.h,
              left: 16.w,
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: Material(
                    color: Colors.black.withValues(alpha: 0.4),
                    child: InkWell(
                      onTap: Get.back,
                      child: SizedBox(
                        width: 40.w,
                        height: 40.w,
                        child: Center(child: AppIcon('arrow_back', size: 16.w)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _chip(String text) => Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          borderRadius: BorderRadius.circular(6.r),
        ),
        child: Text(text, style: _t(12, FontWeight.w600, Colors.white.withValues(alpha: 0.8), height: 16 / 12)),
      );

  Future<void> _unlock() async {
    final opts = controller.options.value;
    if (opts != null) {
      await showUnlockOptions(opts);
    } else {
      await showUnlockSheet(controller.series);
    }
  }

  Future<void> _openTelegram(String url) async {
    final uri = Uri.tryParse(url.startsWith('http') ? url : 'https://$url');
    if (uri == null || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      appSnack('Xato'.tr, "Havolani ochib bo'lmadi".tr);
    }
  }

  Widget _paidCard(int? firstPaid, int partCount) {
    final series = controller.series;
    final opts = controller.options.value;
    final plans = opts?.plans ?? const <SubscriptionPlanModel>[];
    final monthlyPrice = opts != null ? opts.monthlyPrice : series.monthlyPrice;
    final quarterlyPrice = opts != null ? opts.quarterlyPrice : series.quarterlyPrice;
    final seriesMonths = quarterlyPrice != null ? 3 : 1;
    final seriesPrice = quarterlyPrice ?? monthlyPrice;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFF131716),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("PULLIK BO'LIMLAR".tr,
                        style: _t(9, FontWeight.w700, AppColors.gold, height: 13.5 / 9, spacing: 0.9)),
                    Text("Barcha qismlarga to'liq kirish".tr,
                        style: _t(12, FontWeight.w700, Colors.white, height: 16 / 12)),
                  ],
                ),
              ),
              if (firstPaid != null)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text('@n-qismdan boshlab'.trParams({'n': '$firstPaid'}),
                      style: _t(10, FontWeight.w400, Colors.white.withValues(alpha: 0.5), height: 1.5)),
                ),
            ],
          ),
          SizedBox(height: 10.h),
          for (var i = 0; i < plans.length; i++) ...[
            _PriceOption(
              highlighted: i == 0,
              title: plans[i].name,
              tag: plans[i].monthlyPrice != null ? '1 oy cheksiz'.tr : '3 oy cheksiz'.tr,
              subtitle: planReach(plans[i]),
              price: plans[i].monthlyPrice ?? plans[i].quarterlyPrice,
              per: plans[i].monthlyPrice != null ? 'oyiga'.tr : '3 oyga'.tr,
              badge: i == 0 && !plans[i].allSeries && plans[i].seriesCount > 1
                  ? '@n ta serial'.trParams({'n': '${plans[i].seriesCount}'}).toUpperCase()
                  : (i == 0 && plans[i].allSeries ? 'ENG FOYDALI'.tr : null),
              onTap: () => buyPlan(plans[i]),
            ),
            SizedBox(height: 8.h),
          ],
          if (seriesPrice != null)
            _PriceOption(
              highlighted: plans.isEmpty,
              title: "Shu serial (to'liq)".tr,
              subtitle: '@n ta qism • @m oy'.trParams({'n': '$partCount', 'm': '$seriesMonths'}),
              price: seriesPrice,
              per: seriesMonths == 3 ? '3 oyga'.tr : 'oyiga'.tr,
              onTap: () => showPurchaseSheet(
                seriesId: series.id,
                title: series.title ?? '',
                monthlyPrice: monthlyPrice,
                quarterlyPrice: quarterlyPrice,
              ),
            ),
          if (plans.isEmpty && seriesPrice == null)
            _PriceOption(
              highlighted: true,
              title: 'Premium tariflar'.tr,
              subtitle: "Tariflarni ko'rish".tr,
              onTap: () => Get.toNamed(Routes.SUBSCRIPTION),
            ),
          SizedBox(height: 14.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon('shield', size: 9.w),
              SizedBox(width: 6.w),
              Text("Pixy orqali xavfsiz to'lov".tr,
                  style: _t(10, FontWeight.w400, Colors.white.withValues(alpha: 0.4), height: 1.5)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.imagePath});
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 456.h,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppNetworkImage(imagePath, fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black.withValues(alpha: 0.6), Colors.transparent, AppColors.seriesBg],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 160.h,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.6, 1],
                  colors: [
                    AppColors.seriesBg.withValues(alpha: 0),
                    AppColors.seriesBg.withValues(alpha: 0.8),
                    AppColors.seriesBg,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RemindButton extends StatelessWidget {
  const _RemindButton({required this.active, required this.onTap});
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const gold = AppColors.gold;
    final style = TextStyle(fontFamily: AppFonts.jakarta, fontSize: 14.sp, fontWeight: FontWeight.w700, height: 20 / 14);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          alignment: Alignment.center,
          child: Text(
            'TEZ KUNDA'.tr,
            style: TextStyle(
              fontFamily: AppFonts.jakarta,
              fontSize: 12.sp,
              fontWeight: FontWeight.w800,
              color: gold,
              letterSpacing: 2,
            ),
          ),
        ),
        SizedBox(height: 6.h),
        SizedBox(
          height: 48.h,
          child: Material(
            color: active ? Colors.transparent : gold,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
              side: active ? const BorderSide(color: gold, width: 1.5) : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(active ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
                      color: active ? gold : Colors.black, size: 20.sp),
                  SizedBox(width: 8.w),
                  Text(
                    active ? 'Eslatma yoqilgan'.tr : 'Chiqqanda xabar berish'.tr,
                    style: style.copyWith(color: active ? gold : Colors.black),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          active
              ? "Serial efirga chiqishi bilan bildirishnoma olasiz".tr
              : "Bosing — serial chiqqanda sizga bildirishnoma yuboramiz".tr,
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: AppFonts.jakarta, fontSize: 11.sp, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _WatchButton extends StatelessWidget {
  const _WatchButton({required this.enabled, required this.label, required this.onTap});
  final bool enabled;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const green = AppColors.seriesGreen;
    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: enabled ? [BoxShadow(color: green.withValues(alpha: 0.35), blurRadius: 20, offset: const Offset(0, 4))] : null,
      ),
      child: Material(
        color: enabled ? green : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon('play', size: 14.w),
              SizedBox(width: 10.w),
              Text(label,
                  style: TextStyle(
                    fontFamily: AppFonts.jakarta,
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    height: 20 / 14,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatButton extends StatelessWidget {
  const _StatButton({required this.icon, required this.label, this.onTap, this.active = false});
  final String icon;
  final String label;
  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.seriesGreen : Colors.white.withValues(alpha: 0.8);
    return Material(
      color: active ? AppColors.seriesGreen.withValues(alpha: 0.12) : Colors.white.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: active ? AppColors.seriesGreen.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.1)),
        borderRadius: BorderRadius.circular(12.r),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 40.h,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(icon, size: 12.w, color: color),
              SizedBox(width: 8.w),
              Text(label,
                  style: TextStyle(
                    fontFamily: AppFonts.jakarta,
                    color: color,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    height: 16 / 12,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceOption extends StatelessWidget {
  const _PriceOption({
    required this.highlighted,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.tag,
    this.price,
    this.per,
    this.badge,
  });

  final bool highlighted;
  final String title;
  final String subtitle;
  final String? tag;
  final int? price;
  final String? per;
  final String? badge;
  final VoidCallback onTap;

  static String _digits(int n) {
    final d = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i > 0 && (d.length - i) % 3 == 0) b.write(' ');
      b.write(d[i]);
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    const green = AppColors.seriesGreen;
    TextStyle t(double s, FontWeight w, Color c, [double? h]) =>
        TextStyle(fontFamily: AppFonts.jakarta, fontSize: s.sp, fontWeight: w, color: c, height: h);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.white.withValues(alpha: highlighted ? 0.04 : 0.02),
          shape: RoundedRectangleBorder(
            side: BorderSide(color: highlighted ? green.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.05)),
            borderRadius: BorderRadius.circular(8.r),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(10.w),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t(12, highlighted ? FontWeight.w700 : FontWeight.w600,
                                      Colors.white.withValues(alpha: highlighted ? 1 : 0.9), 16 / 12)),
                            ),
                            if (tag != null) ...[
                              SizedBox(width: 6.w),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 4.w),
                                decoration: BoxDecoration(
                                  color: green.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                                child: Text(tag!, style: t(9, FontWeight.w500, green, 13.5 / 9)),
                              ),
                            ],
                          ],
                        ),
                        SizedBox(height: 2.h),
                        Text(subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t(10, FontWeight.w400, Colors.white.withValues(alpha: 0.5), 1.5)),
                      ],
                    ),
                  ),
                  if (price != null)
                    Container(
                      padding: EdgeInsets.only(left: 8.w),
                      decoration: BoxDecoration(
                        border: Border(left: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(_digits(price!), style: t(14, FontWeight.w800, Colors.white, 17.5 / 14)),
                              SizedBox(width: 3.w),
                              Text("so'm".tr, style: t(9, FontWeight.w400, Colors.white.withValues(alpha: 0.6), 1.5)),
                            ],
                          ),
                          if (per != null)
                            Text(per!, style: t(9, FontWeight.w400, Colors.white.withValues(alpha: 0.4), 1.5)),
                        ],
                      ),
                    )
                  else
                    Icon(Icons.chevron_right, color: Colors.white.withValues(alpha: 0.4), size: 18.sp),
                ],
              ),
            ),
          ),
        ),
        if (badge != null)
          Positioned(
            right: 10.w,
            top: -9.h,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
              decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(4.r)),
              child: Text(badge!,
                  style: TextStyle(
                      fontFamily: AppFonts.jakarta,
                      fontSize: 8.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.8,
                      height: 1.5)),
            ),
          ),
      ],
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile({required this.part, required this.onTap});
  final EpisodePartModel part;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locked = !part.hasAccess && !part.free;
    final progress = part.durationSeconds > 0 ? part.watchedSeconds / part.durationSeconds : 0.0;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: SizedBox(
                width: 120.w,
                height: 68.h,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppNetworkImage(part.thumbnail),
                    Center(
                      child: Icon(
                        locked ? Icons.lock_outline : Icons.play_circle_fill,
                        color: Colors.white.withValues(alpha: 0.9),
                        size: 26.sp,
                      ),
                    ),
                    if (progress > 0)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: LinearProgressIndicator(
                          value: progress.clamp(0.0, 1.0),
                          minHeight: 3,
                          backgroundColor: Colors.white24,
                          color: AppColors.gold,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    part.title ?? '@n-qism'.trParams({'n': '${part.episodeNumber}'}),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontFamily: AppFonts.jakarta, color: Colors.white, fontSize: 13.sp, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    [
                      if (part.seasonNumber != null) '@s-fasl'.trParams({'s': '${part.seasonNumber}'}),
                      if (part.durationSeconds > 0) formatDuration(part.durationSeconds),
                      if (part.free && !part.hasAccess) 'Bepul'.tr,
                    ].join(' • '),
                    style: TextStyle(
                      fontFamily: AppFonts.jakarta,
                      color: part.free && !part.hasAccess ? AppColors.seriesGreen : AppColors.textSecondary,
                      fontSize: 11.sp,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReleaseBadge extends StatelessWidget {
  const _ReleaseBadge({required this.at});
  final DateTime at;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4.r)),
      child: Text(
        formatReleaseShort(at),
        style: TextStyle(fontFamily: AppFonts.jakarta, color: Colors.black, fontSize: 11.sp, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ReminderPill extends StatelessWidget {
  const _ReminderPill({required this.active, required this.onTap, this.expanded = false});
  final bool active;
  final VoidCallback onTap;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    const gold = AppColors.seriesGold;
    return SizedBox(
      height: expanded ? 48.h : 36.h,
      child: Material(
        color: active ? Colors.transparent : Colors.white,
        shape: StadiumBorder(side: active ? const BorderSide(color: gold, width: 1.5) : BorderSide.none),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: Row(
              mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(active ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
                    color: active ? gold : Colors.black, size: expanded ? 20.sp : 16.sp),
                SizedBox(width: 6.w),
                Text(
                  active ? 'Eslatma yoqilgan'.tr : 'Eslatish'.tr,
                  style: TextStyle(
                    fontFamily: AppFonts.jakarta,
                    color: active ? gold : Colors.black,
                    fontSize: expanded ? 14.sp : 12.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NextEpisodeCard extends StatelessWidget {
  const _NextEpisodeCard({required this.part, required this.reminded, required this.onRemind, required this.onTap});
  final EpisodePartModel part;
  final bool reminded;
  final VoidCallback onRemind;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(12.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(12.w),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _ReleaseBadge(at: part.publishAt!),
                        SizedBox(width: 8.w),
                        Flexible(
                          child: Text(
                            'Keyingi qism'.tr,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontFamily: AppFonts.jakarta, color: AppColors.seriesGold, fontSize: 11.sp, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      part.title ?? '@n-qism'.trParams({'n': '${part.episodeNumber}'}),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontFamily: AppFonts.jakarta, color: Colors.white, fontSize: 13.sp, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10.w),
              _ReminderPill(active: reminded, onTap: onRemind),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingEpisodeTile extends StatelessWidget {
  const _UpcomingEpisodeTile({required this.part, required this.reminded, required this.onRemind, required this.onTap});
  final EpisodePartModel part;
  final bool reminded;
  final VoidCallback onRemind;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: SizedBox(
                width: 120.w,
                height: 68.h,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppNetworkImage(part.thumbnail),
                    Container(color: Colors.black.withValues(alpha: 0.55)),
                    Center(child: Icon(Icons.schedule_rounded, color: Colors.white.withValues(alpha: 0.9), size: 26.sp)),
                  ],
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    part.title ?? '@n-qism'.trParams({'n': '${part.episodeNumber}'}),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontFamily: AppFonts.jakarta, color: Colors.white70, fontSize: 13.sp, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${'Tez kunda'.tr} • ${formatReleaseShort(part.publishAt!)}',
                    style: TextStyle(fontFamily: AppFonts.jakarta, color: AppColors.seriesGold, fontSize: 11.sp),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onRemind,
              icon: Icon(
                reminded ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
                color: reminded ? AppColors.seriesGold : Colors.white70,
                size: 22.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TelegramEpisodeTile extends StatelessWidget {
  const _TelegramEpisodeTile({required this.count, required this.firstEpisode, required this.onTap});
  final int count;
  final int firstEpisode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF229ED9);
    final lastFree = count > 0 ? count : firstEpisode - 1;
    final title = count > 0 ? '@n ta qism bepul'.trParams({'n': '$count'}) : 'Bepul qismlar'.tr;
    final range = lastFree > 1 ? '1–@n-qismlar'.trParams({'n': '$lastFree'}) : null;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        child: Row(
          children: [
            Container(
              width: 120.w,
              height: 68.h,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.r),
                gradient: const LinearGradient(
                  colors: [Color(0xFF2AABEE), blue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Transform.rotate(
                angle: -0.6,
                child: Icon(Icons.send_rounded, color: Colors.white, size: 26.sp),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontFamily: AppFonts.jakarta, color: Colors.white, fontSize: 13.sp, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    [if (range != null) range, "Telegram kanalida".tr].join(' • '),
                    style: TextStyle(fontFamily: AppFonts.jakarta, color: blue, fontSize: 11.sp, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: blue, size: 22.sp),
          ],
        ),
      ),
    );
  }
}

class _TelegramBanner extends StatefulWidget {
  const _TelegramBanner({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;

  @override
  State<_TelegramBanner> createState() => _TelegramBannerState();
}

class _TelegramBannerState extends State<_TelegramBanner> with SingleTickerProviderStateMixin {
  static const _blue = Color(0xFF229ED9);
  static const _blueLight = Color(0xFF2AABEE);

  late final AnimationController _glow =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat(reverse: true);

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  TextStyle _style(double size, FontWeight w, Color c) =>
      TextStyle(fontFamily: AppFonts.jakarta, fontSize: size.sp, fontWeight: w, color: c, height: 1.3);

  @override
  Widget build(BuildContext context) {
    final title = widget.count > 0
        ? "@n ta qism Telegram'da BEPUL".trParams({'n': '${widget.count}'})
        : "Bepul qismlar Telegram'da".tr;
    return AnimatedBuilder(
      animation: _glow,
      builder: (_, child) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14.r),
          boxShadow: [
            BoxShadow(
              color: _blue.withValues(alpha: 0.25 + 0.3 * _glow.value),
              blurRadius: 12 + 14 * _glow.value,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: child,
      ),
      child: Material(
        borderRadius: BorderRadius.circular(14.r),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [_blueLight, _blue], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: InkWell(
            onTap: widget.onTap,
            child: Padding(
              padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
              child: Row(
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                    child: Transform.rotate(
                      angle: -0.6,
                      child: Icon(Icons.send_rounded, color: Colors.white, size: 20.w),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: _style(14, FontWeight.w800, Colors.white)),
                        SizedBox(height: 2.h),
                        Text(
                          "Kanalga o'ting va bepul tomosha qiling".tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _style(11, FontWeight.w500, Colors.white.withValues(alpha: 0.85)),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20.r)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("O'tish".tr, style: _style(12, FontWeight.w700, _blue)),
                        SizedBox(width: 2.w),
                        Icon(Icons.arrow_forward_rounded, color: _blue, size: 14.w),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CommentsPreview extends StatelessWidget {
  const _CommentsPreview({required this.controller});
  final CommentsController controller;

  TextStyle _style(double size, FontWeight w, Color c) =>
      TextStyle(fontFamily: AppFonts.jakarta, fontSize: size.sp, fontWeight: w, color: c);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF131716),
      borderRadius: BorderRadius.circular(12.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showCommentsSheet(controller),
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Obx(() {
            final latest = controller.items.isNotEmpty ? controller.items.first : null;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.chat_bubble_outline_rounded, color: AppColors.gold, size: 16.sp),
                    SizedBox(width: 8.w),
                    Text('Izohlar'.tr, style: _style(14, FontWeight.w700, Colors.white)),
                    SizedBox(width: 6.w),
                    Text('${controller.total.value}', style: _style(13, FontWeight.w500, AppColors.textSecondary)),
                    const Spacer(),
                    if (latest != null) ...[
                      Text('Barchasi'.tr, style: _style(12, FontWeight.w600, AppColors.seriesGreen)),
                      Icon(Icons.chevron_right_rounded, color: AppColors.seriesGreen, size: 18.sp),
                    ],
                  ],
                ),
                SizedBox(height: 12.h),
                if (latest != null) ...[
                  CommentTile(comment: latest, maxLines: 2),
                  SizedBox(height: 12.h),
                ],
                GestureDetector(
                  onTap: () => showCommentsSheet(controller, focusInput: true),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            latest == null
                                ? "Birinchi bo'lib fikr bildiring...".tr
                                : 'Fikringizni yozing...'.tr,
                            style: _style(13, FontWeight.w400, AppColors.textSecondary),
                          ),
                        ),
                        Icon(Icons.send_rounded, color: AppColors.seriesGreen, size: 18.sp),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

