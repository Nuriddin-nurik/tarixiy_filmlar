import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/series_model.dart';
import '../../../data/models/subscription_models.dart';
import '../../../data/providers/api_provider.dart';
import '../../series/controllers/series_detail_controller.dart';
import 'purchase_sheet.dart';

Future<void> showUnlockSheet(SeriesModel series) => showUnlockSheetFor(series.id!);

Future<void> showUnlockSheetFor(int seriesId) async {
  final SeriesPurchaseOptionsModel options;
  try {
    options = await ApiProvider().getSeriesOptions(seriesId);
  } catch (_) {
    appSnack('Xato'.tr, "Internetni tekshirib, qayta urinib ko'ring".tr);
    return;
  }
  await showUnlockOptions(options);
}

Future<void> showUnlockOptions(SeriesPurchaseOptionsModel options) async {
  if (options.hasAccess) {
    if (Get.isRegistered<SeriesDetailController>()) {
      final detail = Get.find<SeriesDetailController>();
      if (detail.series.id == options.seriesId) await detail.fetchDetails(silent: true);
    }
    appSnack('Tayyor'.tr, 'Bu serial sizga ochiq'.tr);
    return;
  }
  final total = options.plans.length + (options.hasOwnPrice ? 1 : 0);
  if (total == 0) {
    await Get.toNamed(Routes.SUBSCRIPTION);
    return;
  }
  if (total == 1) {
    if (options.hasOwnPrice) {
      await buySeries(options);
    } else {
      await buyPlan(options.plans.first);
    }
    return;
  }
  await Get.bottomSheet(
    _UnlockOptionsSheet(options: options),
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20.r))),
  );
}

Future<void> buySeries(SeriesPurchaseOptionsModel options) => showPurchaseSheet(
      seriesId: options.seriesId,
      title: options.title,
      monthlyPrice: options.monthlyPrice,
      quarterlyPrice: options.quarterlyPrice,
    );

Future<void> buyPlan(SubscriptionPlanModel plan) => showPurchaseSheet(
      planId: plan.id,
      title: plan.name,
      monthlyPrice: plan.monthlyPrice,
      quarterlyPrice: plan.quarterlyPrice,
    );

String planReach(SubscriptionPlanModel plan) => plan.allSeries
    ? 'Hamma seriallar'.tr
    : '@n ta serial kiradi'.trParams({'n': '${plan.seriesCount}'});

class _UnlockOptionsSheet extends StatelessWidget {
  const _UnlockOptionsSheet({required this.options});

  final SeriesPurchaseOptionsModel options;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 16.h),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2.r)),
                ),
              ),
              SizedBox(height: 14.h),
              Text('Serialni qanday ochasiz?'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 17.sp, fontWeight: FontWeight.w700)),
              SizedBox(height: 4.h),
              Text(options.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13.sp)),
              SizedBox(height: 16.h),
              if (options.hasOwnPrice)
                _OptionTile(
                  icon: Icons.movie_outlined,
                  accent: AppColors.greenLight,
                  title: 'Faqat shu serial'.tr,
                  subtitle: "Shu serialning barcha qismlari".tr,
                  monthly: options.monthlyPrice,
                  quarterly: options.quarterlyPrice,
                  onTap: () {
                    Get.back();
                    buySeries(options);
                  },
                ),
              for (final plan in options.plans)
                _OptionTile(
                  icon: Icons.workspace_premium_rounded,
                  accent: AppColors.gold,
                  title: plan.name,
                  subtitle: planReach(plan),
                  monthly: plan.monthlyPrice,
                  quarterly: plan.quarterlyPrice,
                  onTap: () {
                    Get.back();
                    buyPlan(plan);
                  },
                  onDetails: () {
                    Get.back();
                    Get.toNamed(Routes.SUBSCRIPTION, arguments: {'planId': plan.id});
                  },
                ),
              SizedBox(height: 4.h),
              Text(
                "To'lov Pixy orqali amalga oshiriladi. Narxga 4% komissiya qo'shiladi.".tr,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 11.sp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.monthly,
    this.quarterly,
    this.onDetails,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final int? monthly;
  final int? quarterly;
  final VoidCallback onTap;
  final VoidCallback? onDetails;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Material(
        color: accent.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
          side: BorderSide(color: accent.withValues(alpha: 0.4)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(14.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(color: accent.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10.r)),
                  child: Icon(icon, color: accent, size: 20.sp),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.white, fontSize: 15.sp, fontWeight: FontWeight.w700)),
                      SizedBox(height: 2.h),
                      Text(subtitle, style: TextStyle(color: AppColors.textSecondary, fontSize: 12.sp)),
                      SizedBox(height: 8.h),
                      if (monthly != null) _price('1 oylik'.tr, monthly!),
                      if (quarterly != null) _price('3 oylik'.tr, quarterly!),
                      if (onDetails != null)
                        GestureDetector(
                          onTap: onDetails,
                          child: Padding(
                            padding: EdgeInsets.only(top: 6.h),
                            child: Text("Seriallarni ko'rish ›".tr,
                                style: TextStyle(color: accent, fontSize: 12.sp, fontWeight: FontWeight.w600)),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Icon(Icons.chevron_right_rounded, color: Colors.white54, size: 22.sp),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _price(String label, int value) => Padding(
        padding: EdgeInsets.only(bottom: 2.h),
        child: Row(
          children: [
            Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12.sp)),
            const Spacer(),
            Text(formatSom(value), style: TextStyle(color: AppColors.gold, fontSize: 13.sp, fontWeight: FontWeight.w700)),
          ],
        ),
      );
}
