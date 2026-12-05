import 'delivery_location_service_base.dart';
import 'delivery_location_service_stub.dart'
    if (dart.library.html) 'delivery_location_service_web.dart'
    as platform;

export 'delivery_location_service_base.dart';

DeliveryLocationService createDeliveryLocationService() {
  return platform.createDeliveryLocationService();
}
