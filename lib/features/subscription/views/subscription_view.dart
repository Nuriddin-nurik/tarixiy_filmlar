import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/support_card.dart';
import '../../../data/models/subscription_models.dart';
import '../../../data/providers/api_provider.dart';
import '../../profile/controllers/profile_controller.dart';
import '../widgets/plan_folder.dart';

class SubscriptionView extends StatefulWidget {
  const SubscriptionView({super.key});

  @override
  State<SubscriptionView> createState() => _SubscriptionViewState();
}

class _SubscriptionViewState extends State<SubscriptionView> {
  final _api = ApiProvider();
  late Future<List<SubscriptionPlanModel>> _plans = _api.getSubscriptionPlans();
  MySubscriptionModel? _my;
  final int? _openPlanId = Get.arguments is Map ? (Get.arguments as Map)['planId'] as int? : null;

  @override
  void initState() {
    super.initState();
    _loadMy();
  }

  Future<void> _loadMy() async {
    try {
      final my = await _api.getMySubscription();
      if (mounted) setState(() => _my = my);
    } catch (_) {
    }
  }

  Future<void> _refresh() async {
    setState(() => _plans = _api.getSubscriptionPlans());
    await Future.wait([_plans.catchError((_) => <SubscriptionPlanModel>[]), _loadMy()]);
  }

  void _afterPurchase() {
    _loadMy();
    if (Get.isRegistered<ProfileController>()) Get.find<ProfileController>().loadSubscription();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('Premium tariflar'.tr)),
      body: FutureBuilder<List<SubscriptionPlanModel>>(
        future: _plans,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: AppColors.green));
          }
          if (snap.hasError) {
            return EmptyState(
              icon: Icons.wifi_off_rounded,
              title: 'Xatolik'.tr,
              message: "Tariflarni yuklab bo'lmadi".tr,
              action: TextButton(
                onPressed: () => setState(() => _plans = _api.getSubscriptionPlans()),
                child: Text('Qayta urinish'.tr, style: const TextStyle(color: AppColors.greenLight)),
              ),
            );
          }
          final plans = (snap.data ?? const <SubscriptionPlanModel>[])
              .where((p) => p.monthlyPrice != null || p.quarterlyPrice != null)
              .toList();
          if (plans.isEmpty) {
            return EmptyState(icon: Icons.workspace_premium_outlined, title: "Hozircha tariflar yo'q".tr);
          }
          return RefreshIndicator(
            color: AppColors.green,
            onRefresh: _refresh,
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                Icon(Icons.workspace_premium_rounded, color: AppColors.gold, size: 48.sp),
                SizedBox(height: 10.h),
                Text(
                  'Premium tariflar'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.gold, fontSize: 22.sp, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 6.h),
                Text(
                  "Tarifni oching — unga kiradigan seriallarni ko'rasiz".tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13.sp),
                ),
                SizedBox(height: 24.h),
                for (final plan in plans) ...[
                  PlanFolder(
                    key: ValueKey('plan_${plan.id}_${_my?.planAccess(plan.id)?.endDate}'),
                    plan: plan,
                    access: _my?.planAccess(plan.id),
                    initiallyOpen: plan.id == _openPlanId || plans.length == 1,
                    onPurchaseClosed: _afterPurchase,
                  ),
                  SizedBox(height: 22.h),
                ],
                const SupportCard(),
                SizedBox(height: 14.h),
                Text(
                  "To'lov Pixy orqali amalga oshiriladi. Narxga 4% komissiya qo'shiladi.".tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11.sp),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
