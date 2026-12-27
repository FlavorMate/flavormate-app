import 'package:dart_mappable/dart_mappable.dart';
import 'package:flavormate/core/extensions/e_string.dart';
import 'package:material_ui/material_ui.dart';

part 'unit_dto.mapper.dart';

@immutable
@MappableClass()
class UnitRefDto with UnitRefDtoMappable {
  final String id;
  final String description;

  const UnitRefDto({required this.id, required this.description});

  /// The weight of one unit in grams. Volumes count as water, so 1 ml is 1 g.
  static const _grams = <String, double>{
    // fluids
    'teaspoon': 4.92892,
    'level teaspoon': 4.92892,
    'heaped teaspoon': 7.39338,
    'tablespoon': 14.7868,
    'smooth tablespoon': 14.7868,
    'heaped tablespoon': 22.1802,
    'cup': 236.588,
    'pint': 473.176,
    'quart': 946.353,
    'gallon': 3785.41,
    'milliliter': 1,
    'centiliter': 10,
    'deciliter': 100,
    'liter': 1000,
    // weights
    'milligram': 0.001,
    'gram': 1,
    'kilogram': 1000,
    'ounce': 28.3495,
    'pound': 453.592,
  };

  /// The weight of one unit in grams, or null if it can't be converted.
  double? get grams => _grams[description];

  bool get isConvertable => grams != null;
}

@immutable
@MappableClass()
class UnitLocalizedDto with UnitLocalizedDtoMappable {
  final String id;
  final UnitRefDto unitRef;
  final String labelSg;
  final String? labelSgAbrv;
  final String? labelPl;
  final String? labelPlAbrv;

  const UnitLocalizedDto({
    required this.id,
    required this.unitRef,
    required this.labelSg,
    required this.labelSgAbrv,
    required this.labelPl,
    required this.labelPlAbrv,
  });

  String? getLabel(double? amount) {
    if (amount != 1.0) {
      if (labelPlAbrv.isNotBlank) {
        return labelPlAbrv;
      } else if (labelPl.isNotBlank) {
        return labelPl;
      }
    }

    return labelSgAbrv.isNotBlank ? labelSgAbrv : labelSg;
  }
}
