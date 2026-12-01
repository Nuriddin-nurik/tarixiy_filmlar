class SubscriptionPlanModel {
  final int id;
  final String name;
  final String? description;
  final int? monthlyPrice;
  final int? quarterlyPrice;
  final bool allSeries;
  final int seriesCount;
  final List<int> seriesIds;
  final List<String> covers;

  SubscriptionPlanModel({
    required this.id,
    required this.name,
    this.description,
    this.monthlyPrice,
    this.quarterlyPrice,
    this.allSeries = false,
    this.seriesCount = 0,
    this.seriesIds = const [],
    this.covers = const [],
  });

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) {
    final description = (json['description'] as String?)?.trim();
    return SubscriptionPlanModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] ?? '',
      description: description == null || description.isEmpty ? null : description,
      monthlyPrice: (json['monthlyPrice'] as num?)?.toInt(),
      quarterlyPrice: (json['quarterlyPrice'] as num?)?.toInt(),
      allSeries: json['allSeries'] == true,
      seriesCount: (json['seriesCount'] as num?)?.toInt() ?? 0,
      seriesIds: (json['seriesIds'] as List?)?.map((e) => (e as num).toInt()).toList() ?? const [],
      covers: (json['covers'] as List?)?.whereType<String>().toList() ?? const [],
    );
  }

  int? priceFor(int months) => months == 3 ? quarterlyPrice : monthlyPrice;

  int? get monthlyEquivalent {
    final m = monthlyPrice;
    final q = quarterlyPrice;
    if (m != null && q != null) return (q / 3).round() < m ? (q / 3).round() : m;
    return m ?? (q != null ? (q / 3).round() : null);
  }
}

class PlanAccessModel {
  final int planId;
  final String name;
  final bool allSeries;
  final DateTime? endDate;
  final int daysLeft;

  PlanAccessModel({required this.planId, required this.name, this.allSeries = false, this.endDate, this.daysLeft = 0});

  factory PlanAccessModel.fromJson(Map<String, dynamic> json) {
    return PlanAccessModel(
      planId: (json['planId'] as num).toInt(),
      name: (json['name'] as String?)?.trim() ?? '',
      allSeries: json['allSeries'] == true,
      endDate: json['endDate'] != null ? DateTime.tryParse(json['endDate']) : null,
      daysLeft: (json['daysLeft'] as num?)?.toInt() ?? 0,
    );
  }
}

class SeriesPurchaseOptionsModel {
  final int seriesId;
  final String title;
  final String? imagePath;
  final int? monthlyPrice;
  final int? quarterlyPrice;
  final bool hasAccess;
  final List<SubscriptionPlanModel> plans;

  SeriesPurchaseOptionsModel({
    required this.seriesId,
    required this.title,
    this.imagePath,
    this.monthlyPrice,
    this.quarterlyPrice,
    this.hasAccess = false,
    this.plans = const [],
  });

  factory SeriesPurchaseOptionsModel.fromJson(Map<String, dynamic> json) {
    return SeriesPurchaseOptionsModel(
      seriesId: (json['seriesId'] as num).toInt(),
      title: (json['title'] as String?)?.trim() ?? '',
      imagePath: json['imagePath'],
      monthlyPrice: (json['monthlyPrice'] as num?)?.toInt(),
      quarterlyPrice: (json['quarterlyPrice'] as num?)?.toInt(),
      hasAccess: json['hasAccess'] == true,
      plans: (json['plans'] as List?)
              ?.map((e) => SubscriptionPlanModel.fromJson(e as Map<String, dynamic>))
              .where((p) => p.monthlyPrice != null || p.quarterlyPrice != null)
              .toList() ??
          const [],
    );
  }

  bool get hasOwnPrice => monthlyPrice != null || quarterlyPrice != null;
}

class PaymentOrderModel {
  final int? orderId;
  final int durationMonths;
  final int originalAmountInSom;
  final int discountInSom;
  final String? promoCode;
  final int baseAmountInSom;
  final int commissionInSom;
  final int amountInSom;
  final String? payUrl;

  PaymentOrderModel({
    this.orderId,
    required this.durationMonths,
    this.originalAmountInSom = 0,
    this.discountInSom = 0,
    this.promoCode,
    required this.baseAmountInSom,
    required this.commissionInSom,
    required this.amountInSom,
    this.payUrl,
  });

  factory PaymentOrderModel.fromJson(Map<String, dynamic> json) {
    int n(String k) => (json[k] as num?)?.toInt() ?? 0;
    return PaymentOrderModel(
      orderId: (json['orderId'] as num?)?.toInt(),
      durationMonths: n('durationMonths'),
      originalAmountInSom: n('originalAmountInSom'),
      discountInSom: n('discountInSom'),
      promoCode: json['promoCode'],
      baseAmountInSom: n('baseAmountInSom'),
      commissionInSom: n('commissionInSom'),
      amountInSom: n('amountInSom'),
      payUrl: json['payUrl'],
    );
  }
}

class MySubscriptionModel {
  final bool active;
  final DateTime? endDate;
  final int daysLeft;
  final List<SeriesAccessModel> series;
  final List<PlanAccessModel> plans;

  MySubscriptionModel({
    required this.active,
    this.endDate,
    this.daysLeft = 0,
    this.series = const [],
    this.plans = const [],
  });

  factory MySubscriptionModel.fromJson(Map<String, dynamic> json) {
    return MySubscriptionModel(
      active: json['active'] ?? false,
      endDate: json['endDate'] != null ? DateTime.tryParse(json['endDate']) : null,
      daysLeft: (json['daysLeft'] as num?)?.toInt() ?? 0,
      series: json['series'] != null
          ? (json['series'] as List).map((e) => SeriesAccessModel.fromJson(e)).toList()
          : const [],
      plans: json['plans'] != null
          ? (json['plans'] as List).map((e) => PlanAccessModel.fromJson(e)).toList()
          : const [],
    );
  }

  bool get hasAnything => active || series.isNotEmpty;

  PlanAccessModel? planAccess(int planId) => plans.where((p) => p.planId == planId).firstOrNull;
}

class SeriesAccessModel {
  final int seriesId;
  final String title;
  final String? imagePath;
  final DateTime? endDate;
  final int daysLeft;

  SeriesAccessModel({required this.seriesId, required this.title, this.imagePath, this.endDate, this.daysLeft = 0});

  factory SeriesAccessModel.fromJson(Map<String, dynamic> json) {
    return SeriesAccessModel(
      seriesId: (json['seriesId'] as num).toInt(),
      title: (json['title'] as String?)?.trim() ?? '',
      imagePath: json['imagePath'],
      endDate: json['endDate'] != null ? DateTime.tryParse(json['endDate']) : null,
      daysLeft: (json['daysLeft'] as num?)?.toInt() ?? 0,
    );
  }
}
