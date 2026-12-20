import 'package:equatable/equatable.dart';

import '../../../core/l10n/tr.dart';

/// The categories' labels, in the app's language.
Map<String, String> get categoryLabels => trMap(_categoryLabels);

const _categoryLabels = {
  'web_mobile_software': 'Веб, мобайл, програм хангамж',
  'it_networking': 'IT ба сүлжээ',
  'data_science': 'Дата шинжилгээ',
  'design_creative': 'Дизайн ба бүтээлч',
  'writing': 'Бичвэр',
  'translation': 'Орчуулга',
  'sales_marketing': 'Борлуулалт ба маркетинг',
  'admin_support': 'Захиргааны туслах',
  'customer_service': 'Харилцагчийн үйлчилгээ',
  'accounting_consulting': 'Нягтлан бодох ба зөвлөх',
  'engineering_architecture': 'Инженер ба архитектур',
  'legal': 'Хууль эрх зүй',
  'other': 'Бусад',
};

Map<String, String> get experienceLabels => trMap(_experienceLabels);

const _experienceLabels = {
  'entry': 'Анхан шат',
  'intermediate': 'Дунд шат',
  'expert': 'Ахисан шат',
};

/// Cities offered as chips; "Зайнаас" is the remote location type instead.
/// These are the API's values (Mongolian): show them with [tr].
const cityChips = ['Улаанбаатар', 'Дархан', 'Эрдэнэт'];
const remoteChip = 'Зайнаас';

/// The salary slider's range, in ₮ a month.
const salaryCeiling = 10000000.0;

/// What the filter sheet picks, as the jobs API's query parameters.
class JobFilters extends Equatable {
  const JobFilters({
    this.categories = const {},
    this.salaryMin,
    this.salaryMax,
    this.place,
    this.workload,
    this.experience = const {},
  });

  final Set<String> categories;
  final double? salaryMin;
  final double? salaryMax;

  /// A city from [cityChips], or [remoteChip].
  final String? place;
  final String? workload;
  final Set<String> experience;

  bool get isEmpty => this == const JobFilters();

  Map<String, dynamic> toQuery() => {
    if (categories.isNotEmpty) 'category': categories.toList(),
    if (salaryMin != null && salaryMin! > 0) 'salary_min': salaryMin!.round(),
    if (salaryMax != null && salaryMax! < salaryCeiling)
      'salary_max': salaryMax!.round(),
    if (place == remoteChip)
      'location_type': 'remote'
    else if (place != null)
      'location': place,
    if (workload != null) 'workload': workload,
    if (experience.isNotEmpty) 'experience_level': experience.toList(),
  };

  JobFilters copyWith({
    Set<String>? categories,
    double? salaryMin,
    double? salaryMax,
    String? Function()? place,
    String? Function()? workload,
    Set<String>? experience,
  }) => JobFilters(
    categories: categories ?? this.categories,
    salaryMin: salaryMin ?? this.salaryMin,
    salaryMax: salaryMax ?? this.salaryMax,
    place: place == null ? this.place : place(),
    workload: workload == null ? this.workload : workload(),
    experience: experience ?? this.experience,
  );

  @override
  List<Object?> get props => [
    categories,
    salaryMin,
    salaryMax,
    place,
    workload,
    experience,
  ];
}
