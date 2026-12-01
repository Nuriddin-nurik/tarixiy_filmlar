import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/open_series.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/series_model.dart';
import '../../../data/models/subscription_models.dart';
import '../../../data/providers/api_provider.dart';
import '../../profile/views/purchased_folder.dart';
import 'purchase_sheet.dart';

class PlanFolder extends StatefulWidget {
  const PlanFolder({super.key, required this.plan, this.access, this.initiallyOpen = false, this.onPurchaseClosed});

  final SubscriptionPlanModel plan;
  final PlanAccessModel? access;
  final bool initiallyOpen;
  final VoidCallback? onPurchaseClosed;

  @override
  State<PlanFolder> createState() => _PlanFolderState();
}

class _PlanFolderState extends State<PlanFolder> with SingleTickerProviderStateMixin {
  static const _soft = Color(0xFFC5C6C7);
  static const _backTop = Color(0xFF2A2412);
  static const _backBottom = Color(0xFF120F07);
  static const _frontTop = Color(0xFF3A3115);
  static const _frontBottom = Color(0xFF16120A);

  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final Animation<double> _t = CurvedAnimation(parent: _c, curve: Curves.easeOutBack, reverseCurve: Curves.easeInCubic);
  late final Animation<double> _reveal = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);

  List<SeriesModel>? _series;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.initiallyOpen) {
      _c.value = 1;
      _load();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_loading || _series != null) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final list = await ApiProvider().getPlanSeries(widget.plan.id);
      if (mounted) setState(() => _series = list);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toggle() {
    if (_c.isCompleted || _c.status == AnimationStatus.forward) {
      _c.reverse();
    } else {
      _c.forward();
      _load();
    }
  }

  String _date(DateTime d) => '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  String get _countLabel => widget.plan.allSeries
      ? 'Hamma seriallar'.tr
      : '@n ta serial'.trParams({'n': '${widget.plan.seriesCount}'});

  Future<void> _buy() async {
    final plan = widget.plan;
    await showPurchaseSheet(
      planId: plan.id,
      title: plan.name,
      monthlyPrice: plan.monthlyPrice,
      quarterlyPrice: plan.quarterlyPrice,
    );
    widget.onPurchaseClosed?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _toggle,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => _folder(),
          ),
        ),
        SizeTransition(
          sizeFactor: _reveal,
          alignment: Alignment.topCenter,
          child: FadeTransition(opacity: _reveal, child: _content()),
        ),
      ],
    );
  }

  Widget _folder() {
    final t = _t.value;
    final height = 156.h;
    final tabH = 28.h;
    final frontTop = 82.h;
    final posters = widget.plan.covers.take(3).toList();
    const baseAngles = [0.16, 0.0, -0.16];
    const spreadAngles = [0.30, 0.02, -0.26];

    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: FolderBackPainter(
                tabHeight: tabH,
                tabWidth: 132.w,
                radius: 14.r,
                top: _backTop,
                bottom: _backBottom,
                stroke: AppColors.gold.withValues(alpha: 0.35 + 0.25 * t.clamp(0.0, 1.0)),
              ),
            ),
          ),
          Positioned(
            left: 14.w,
            top: 0,
            height: tabH,
            child: Row(
              children: [
                Icon(Icons.workspace_premium_rounded, size: 13.sp, color: AppColors.seriesGold),
                SizedBox(width: 6.w),
                Text(
                  _countLabel,
                  style: TextStyle(
                    fontFamily: AppFonts.cinzel,
                    color: AppColors.seriesGold,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
          for (var i = posters.length - 1; i >= 0; i--)
            _poster(
              posters[i],
              right: (22 + i * 38 + i * 14 * t).w,
              top: tabH + 12.h - 22.h * t - (i == 1 ? 4.h : 0),
              angle: baseAngles[i] + (spreadAngles[i] - baseAngles[i]) * t,
            ),
          Positioned(
            left: 0,
            right: 0,
            top: frontTop,
            bottom: 0,
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0018)
                ..rotateX(-0.42 * t),
              child: _front(t),
            ),
          ),
        ],
      ),
    );
  }

  Widget _poster(String path, {required double right, required double top, required double angle}) {
    return Positioned(
      right: right,
      top: top,
      child: Transform.rotate(
        angle: angle,
        alignment: Alignment.bottomCenter,
        child: Container(
          width: 54.w,
          height: 78.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7.r),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18), width: 1),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.55), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6.r),
            child: AppNetworkImage(path, width: 54.w, height: 78.h),
          ),
        ),
      ),
    );
  }

  Widget _front(double t) {
    final plan = widget.plan;
    final access = widget.access;
    final urgent = access != null && access.endDate != null && access.daysLeft <= 3;
    final price = plan.monthlyPrice != null
        ? '@narx / oy'.trParams({'narx': formatSom(plan.monthlyPrice!)})
        : '@narx / 3 oy'.trParams({'narx': formatSom(plan.quarterlyPrice ?? 0)});

    return Container(
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14.r),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.seriesGold.withValues(alpha: 0.6),
            AppColors.gold.withValues(alpha: 0.2),
            AppColors.gold.withValues(alpha: 0.2),
          ],
          stops: const [0, 0.3, 1],
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 16, offset: const Offset(0, -6)),
          BoxShadow(color: AppColors.gold.withValues(alpha: 0.08 + 0.08 * t.clamp(0.0, 1.0)), blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      child: Container(
        padding: EdgeInsets.fromLTRB(15.w, 11.h, 11.w, 11.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13.r),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_frontTop, _frontBottom],
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w700, height: 1.3),
                  ),
                  SizedBox(height: 4.h),
                  if (access != null)
                    Row(
                      children: [
                        Container(
                          width: 6.w,
                          height: 6.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: urgent ? AppColors.danger : AppColors.playerAccentText,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Flexible(
                          child: Text(
                            access.endDate != null
                                ? 'Faol • @kun kun qoldi'.trParams({'kun': '${access.daysLeft}'})
                                : 'Faol'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: urgent ? AppColors.danger : _soft, fontSize: 12.sp, height: 16 / 12),
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      price,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: AppColors.seriesGold, fontSize: 13.sp, fontWeight: FontWeight.w700, height: 16 / 13),
                    ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Container(
              width: 34.w,
              height: 34.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold.withValues(alpha: 0.15),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
              ),
              child: Transform.rotate(
                angle: math.pi * _reveal.value,
                child: Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 22.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content() {
    final plan = widget.plan;
    final access = widget.access;
    return Container(
      margin: EdgeInsets.only(top: 10.h),
      padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 14.h),
      decoration: BoxDecoration(
        color: const Color(0xFF12100A),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (plan.description != null) ...[
            Text(plan.description!, style: TextStyle(color: _soft, fontSize: 12.sp, height: 1.45)),
            SizedBox(height: 10.h),
          ],
          if (plan.monthlyPrice != null) _priceLine('1 oylik'.tr, plan.monthlyPrice!),
          if (plan.quarterlyPrice != null) _priceLine('3 oylik'.tr, plan.quarterlyPrice!),
          if (access?.endDate != null)
            Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Text(
                '@kun kun qoldi • @sana gacha'.trParams({'kun': '${access!.daysLeft}', 'sana': _date(access.endDate!)}),
                style: TextStyle(color: AppColors.playerAccentText, fontSize: 12.sp),
              ),
            ),
          SizedBox(height: 10.h),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.06)),
          SizedBox(height: 4.h),
          _seriesList(),
          SizedBox(height: 12.h),
          SizedBox(
            height: 46.h,
            child: ElevatedButton(
              onPressed: _buy,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.green,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
              child: Text(
                access != null ? 'Uzaytirish'.tr : 'Sotib olish'.tr,
                style: TextStyle(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceLine(String label, int price) => Padding(
        padding: EdgeInsets.symmetric(vertical: 3.h),
        child: Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.greenLight, size: 16.sp),
            SizedBox(width: 8.w),
            Expanded(child: Text(label, style: TextStyle(color: Colors.white, fontSize: 13.sp))),
            Text(formatSom(price), style: TextStyle(color: AppColors.gold, fontSize: 14.sp, fontWeight: FontWeight.w700)),
          ],
        ),
      );

  Widget _seriesList() {
    if (_loading && _series == null) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 18.h),
        child: const Center(child: CircularProgressIndicator(color: AppColors.gold, strokeWidth: 2)),
      );
    }
    if (_failed) {
      return TextButton(
        onPressed: () {
          setState(() => _failed = false);
          _load();
        },
        child: Text("Seriallarni yuklab bo'lmadi. Qayta urinish".tr, style: const TextStyle(color: AppColors.gold)),
      );
    }
    final list = _series ?? const <SeriesModel>[];
    if (list.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Text("Hozircha seriallar yo'q".tr,
            textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 12.sp)),
      );
    }
    return Material(
      color: Colors.transparent,
      child: Column(
        children: [
          for (var i = 0; i < list.length; i++) ...[
            _row(list[i], i),
            if (i != list.length - 1) Container(height: 1, color: Colors.white.withValues(alpha: 0.05)),
          ],
        ],
      ),
    );
  }

  Widget _row(SeriesModel s, int index) {
    return InkWell(
      borderRadius: BorderRadius.circular(10.r),
      onTap: () => openSeriesById(s.id!),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Row(
          children: [
            SizedBox(
              width: 22.w,
              child: Text(
                '${index + 1}'.padLeft(2, '0'),
                style: TextStyle(
                  fontFamily: AppFonts.cinzel,
                  color: AppColors.seriesGold.withValues(alpha: 0.8),
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(width: 6.w),
            ClipRRect(
              borderRadius: BorderRadius.circular(6.r),
              child: AppNetworkImage(s.imagePath, width: 38.w, height: 54.h),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                s.title ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.w500, height: 1.35),
              ),
            ),
            SizedBox(width: 8.w),
            Icon(
              s.hasAccess == true ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
              size: 16.sp,
              color: s.hasAccess == true ? AppColors.playerAccentText : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
