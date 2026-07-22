import 'package:equatable/equatable.dart';

/// One row of the autocomplete dropdown (from search.json).
class CitySuggestionModel extends Equatable {
  final String name;
  final String region;
  final String country;

  const CitySuggestionModel({
    required this.name,
    required this.region,
    required this.country,
  });

  factory CitySuggestionModel.fromMap(Map<String, dynamic> json) =>
      CitySuggestionModel(
        name: json['name']?.toString() ?? '',
        region: json['region']?.toString() ?? '',
        country: json['country']?.toString() ?? '',
      );

  // what we show in the dropdown row
  String get display =>
      [name, if (region.isNotEmpty) region, country].join(', ');

  @override
  List<Object?> get props => [name, region, country];
}
