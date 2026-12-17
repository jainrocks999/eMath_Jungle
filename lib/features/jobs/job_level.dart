import '../../core/services/child_profile_service.dart';

/// How big the numbers are. Set by the child's age, so the same job suits a
/// four-year-old and an eight-year-old.
enum JobLevel {
  /// Up to 4 years.
  cub,

  /// 5 and 6 years, or age unknown.
  scout,

  /// 7 years and up.
  ranger;

  static JobLevel forAge(int? age) {
    if (age == null) return scout;
    if (age <= 4) return cub;
    return age <= 6 ? scout : ranger;
  }

  static JobLevel get current =>
      forAge(ChildProfileService.instance.activeAge);

  T pick<T>({required T cub, required T scout, required T ranger}) =>
      switch (this) {
        JobLevel.cub => cub,
        JobLevel.scout => scout,
        JobLevel.ranger => ranger,
      };
}
