import 'nutrition_facts.dart';

class Food {
  const Food({
    required this.id,
    required this.source,
    required this.name,
    required this.servingDescription,
    required this.servingGrams,
    required this.nutrition,
    required this.isUserCreated,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    this.ownerId,
    this.externalId,
    this.barcode,
    this.nameArabic,
    this.brand,
    this.licenseCode,
  });

  final String id;
  final String? ownerId;
  final String source;
  final String? externalId;
  final String? barcode;
  final String name;
  final String? nameArabic;
  final String? brand;
  final String servingDescription;
  final double servingGrams;
  final NutritionFacts nutrition;
  final bool isUserCreated;
  final String? licenseCode;
  final DateTime createdAtUtc;
  final DateTime updatedAtUtc;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'owner_id': ownerId,
      'source': source,
      'external_id': externalId,
      'barcode': barcode,
      'name': name,
      'name_ar': nameArabic,
      'brand': brand,
      'serving_description': servingDescription,
      'serving_grams': servingGrams,
      ...nutrition.toFoodColumns(),
      'is_user_created': isUserCreated ? 1 : 0,
      'license_code': licenseCode,
      'created_at_utc': createdAtUtc.toUtc().toIso8601String(),
      'updated_at_utc': updatedAtUtc.toUtc().toIso8601String(),
    };
  }

  factory Food.fromMap(Map<String, Object?> row) {
    return Food(
      id: row['id'] as String,
      ownerId: row['owner_id'] as String?,
      source: row['source'] as String,
      externalId: row['external_id'] as String?,
      barcode: row['barcode'] as String?,
      name: row['name'] as String,
      nameArabic: row['name_ar'] as String?,
      brand: row['brand'] as String?,
      servingDescription: row['serving_description'] as String,
      servingGrams: (row['serving_grams'] as num).toDouble(),
      nutrition: NutritionFacts.fromFoodRow(row),
      isUserCreated: row['is_user_created'] == 1,
      licenseCode: row['license_code'] as String?,
      createdAtUtc: DateTime.parse(row['created_at_utc'] as String).toUtc(),
      updatedAtUtc: DateTime.parse(row['updated_at_utc'] as String).toUtc(),
    );
  }
}
