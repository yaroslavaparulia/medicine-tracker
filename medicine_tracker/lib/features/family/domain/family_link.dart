/// Зв’язок між літньою людиною та родичем за одноразовим кодом.
class FamilyLink {
  const FamilyLink({
    required this.code,
    required this.patientName,
    required this.createdAt,
    this.caregiverName,
  });

  final String code;
  final String patientName;
  final DateTime createdAt;
  final String? caregiverName;

  bool get isLinked =>
      caregiverName != null && caregiverName!.trim().isNotEmpty;

  bool matchesCode(String value) => code == value.trim();

  FamilyLink withCaregiver(String name) => FamilyLink(
    code: code,
    patientName: patientName,
    createdAt: createdAt,
    caregiverName: name,
  );

  FamilyLink withoutCaregiver() =>
      FamilyLink(code: code, patientName: patientName, createdAt: createdAt);

  Map<String, dynamic> toJson() => {
    'code': code,
    'patientName': patientName,
    'createdAt': createdAt.toIso8601String(),
    'caregiverName': caregiverName,
  };

  factory FamilyLink.fromJson(Map<String, dynamic> json) {
    return FamilyLink(
      code: json['code'] as String? ?? '',
      patientName: json['patientName'] as String? ?? 'Пацієнт',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      caregiverName: json['caregiverName'] as String?,
    );
  }
}
