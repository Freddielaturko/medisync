class Medication {
  final String id;
  final String name;
  final String dosage;
  final String frequency;
  final List<String> times;
  final bool isActive;
  final DateTime createdAt;

  Medication({
    required this.id,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.times,
    this.isActive = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'dosage': dosage,
    'frequency': frequency,
    'times': times,
    'isActive': isActive,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Medication.fromMap(Map<String, dynamic> map) => Medication(
    id: map['id'],
    name: map['name'],
    dosage: map['dosage'],
    frequency: map['frequency'],
    times: List<String>.from(map['times']),
    isActive: map['isActive'],
    createdAt: DateTime.parse(map['createdAt']),
  );
}