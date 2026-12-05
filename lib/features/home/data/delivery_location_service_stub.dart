import 'delivery_location_service_base.dart';
import '../domain/models/delivery_location.dart';

DeliveryLocationService createDeliveryLocationService() {
  return const UnsupportedDeliveryLocationService();
}

class UnsupportedDeliveryLocationService implements DeliveryLocationService {
  const UnsupportedDeliveryLocationService();

  @override
  Future<DeliveryLocation> detect() {
    throw const DeliveryLocationException(
      'Location detection is available in the browser preview. Enter the address manually.',
    );
  }
}
