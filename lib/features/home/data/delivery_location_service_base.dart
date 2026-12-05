import '../domain/models/delivery_location.dart';

abstract class DeliveryLocationService {
  Future<DeliveryLocation> detect();
}

class DeliveryLocationException implements Exception {
  const DeliveryLocationException(this.message);

  final String message;

  @override
  String toString() => message;
}
