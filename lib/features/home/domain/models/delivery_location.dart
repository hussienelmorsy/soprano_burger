class DeliveryLocation {
  const DeliveryLocation({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.addressLine,
    this.street = '',
    this.area = '',
    this.city = '',
  });

  final double latitude;
  final double longitude;
  final double accuracy;
  final String addressLine;
  final String street;
  final String area;
  final String city;

  String get mapUrl => 'https://www.google.com/maps?q=$latitude,$longitude';

  String get shortLabel {
    final parts = [
      street,
      area,
      city,
    ].map((part) => part.trim()).where((part) => part.isNotEmpty).toList();

    if (parts.isNotEmpty) {
      return parts.take(2).join(', ');
    }

    if (addressLine.trim().isNotEmpty) {
      return addressLine;
    }

    return '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
  }

  factory DeliveryLocation.fromJson(Map<String, dynamic> json) {
    return DeliveryLocation(
      latitude: _readDouble(json['latitude']),
      longitude: _readDouble(json['longitude']),
      accuracy: _readDouble(json['accuracy']),
      addressLine: json['addressLine'] as String? ?? '',
      street: json['street'] as String? ?? '',
      area: json['area'] as String? ?? '',
      city: json['city'] as String? ?? '',
    );
  }

  static double _readDouble(Object? value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
