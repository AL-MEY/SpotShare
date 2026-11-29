import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot_editor/data/models/address_suggestion_dto.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';

extension AddressSuggestionDtoMapper on AddressSuggestionDto {
  AddressSuggestion toEntity() => AddressSuggestion(
    label: label,
    position: GeoPosition(latitude: latitude, longitude: longitude),
    confidence: confidence,
  );
}
