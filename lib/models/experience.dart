import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Experience portofolio yang disinkronkan dengan API Django REST Framework
/// (/api/v1/experience/).
///
/// Tanggal disimpan sebagai String berformat `yyyy-MM-dd` karena DateField
/// di DRF menolak string DateTime lengkap (yang dihasilkan DateTime.toJson).
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    this.id,
    required this.title,
    required this.description,
    this.category = 'internship',
    this.categoryDisplay = '',
    this.thumbnail,
    required this.startedAt,
    this.endedAt,
    required this.role,
    this.isFeatured = false,
    this.displayOrder = 0,
    this.isOngoing = false,
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  /// UUID dibuat oleh server, jadi tidak ikut dikirim saat POST.
  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String description;

  /// Salah satu: internship, volunteer, committee, organization.
  @JsonKey(defaultValue: 'internship')
  final String category;

  /// Nama kategori untuk ditampilkan. Dihitung server (read-only).
  @JsonKey(includeToJson: false, defaultValue: '')
  final String categoryDisplay;

  /// URL gambar (opsional, boleh null).
  final String? thumbnail;

  /// Format yyyy-MM-dd.
  final String startedAt;

  /// Null berarti masih berlangsung.
  final String? endedAt;
  final String role;

  @JsonKey(defaultValue: false)
  final bool isFeatured;

  @JsonKey(defaultValue: 0)
  final int displayOrder;

  /// Dihitung server (read-only).
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isOngoing;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
