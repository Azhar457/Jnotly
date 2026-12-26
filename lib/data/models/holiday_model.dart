class HolidayModel {
  final DateTime date;
  final String name;
  final bool isCutiBersama;

  const HolidayModel({
    required this.date,
    required this.name,
    required this.isCutiBersama,
  });

  factory HolidayModel.fromDayoffApi(Map<String, dynamic> json) {
    final raw = (json['tanggal'] ?? '').toString(); // e.g. 2024-04-8
    final parts = raw.split('-');
    final date = parts.length == 3
        ? DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]))
        : DateTime.now();
    return HolidayModel(
      date: DateTime(date.year, date.month, date.day),
      name: (json['keterangan'] ?? '').toString().trim(),
      isCutiBersama: json['is_cuti'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'tanggal': '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
        'keterangan': name,
        'is_cuti': isCutiBersama,
      };

  factory HolidayModel.fromCache(Map<String, dynamic> json) {
    final raw = (json['tanggal'] ?? '').toString();
    final parts = raw.split('-');
    final date = parts.length == 3
        ? DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]))
        : DateTime.now();
    return HolidayModel(
      date: DateTime(date.year, date.month, date.day),
      name: (json['keterangan'] ?? '').toString().trim(),
      isCutiBersama: json['is_cuti'] == true,
    );
  }
}
