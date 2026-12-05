import 'cart_line.dart';
import 'delivery_location.dart';

class OrderDraft {
  const OrderDraft({
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.notes,
    required this.lines,
    this.location,
  });

  final String customerName;
  final String customerPhone;
  final String address;
  final String notes;
  final List<CartLine> lines;
  final DeliveryLocation? location;

  int get total {
    return lines.fold(0, (sum, line) => sum + line.total);
  }
}
