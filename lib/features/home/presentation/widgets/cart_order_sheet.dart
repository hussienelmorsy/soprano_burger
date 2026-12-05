import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/models/cart_line.dart';
import '../../domain/models/delivery_location.dart';
import '../../domain/models/order_draft.dart';
import 'menu_item_image.dart';

class CartOrderSheet extends StatefulWidget {
  const CartOrderSheet({
    required this.initialLines,
    required this.initialLocation,
    required this.onDetectLocation,
    required this.onCartChanged,
    required this.onSubmitOrder,
    required this.onBrowseMenu,
    super.key,
  });

  final List<CartLine> initialLines;
  final DeliveryLocation? initialLocation;
  final Future<DeliveryLocation?> Function() onDetectLocation;
  final ValueChanged<List<CartLine>> onCartChanged;
  final Future<void> Function(OrderDraft draft) onSubmitOrder;
  final VoidCallback onBrowseMenu;

  @override
  State<CartOrderSheet> createState() => _CartOrderSheetState();
}

class _CartOrderSheetState extends State<CartOrderSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  late List<CartLine> _lines = List.of(widget.initialLines);
  late DeliveryLocation? _location = widget.initialLocation;
  bool _locating = false;
  bool _submitting = false;

  int get _total {
    return _lines.fold(0, (sum, line) => sum + line.total);
  }

  @override
  void initState() {
    super.initState();
    if (_location != null) {
      _address.text = _location!.addressLine.isNotEmpty
          ? _location!.addressLine
          : _location!.shortLabel;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: bottomInset),
        child: FractionallySizedBox(
          heightFactor: 0.92,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.line,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Cart Details',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_lines.isEmpty)
                    _EmptyCart(onBrowseMenu: widget.onBrowseMenu)
                  else ...[
                    for (final line in _lines) ...[
                      _CartLineTile(
                        line: line,
                        onQuantityChanged: (quantity) {
                          _setQuantity(line.item.id, quantity);
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 12),
                    _TotalBar(total: _total),
                    const SizedBox(height: 22),
                    _OrderForm(
                      formKey: _formKey,
                      name: _name,
                      phone: _phone,
                      address: _address,
                      notes: _notes,
                      location: _location,
                      locating: _locating,
                      onDetectLocation: _detectLocation,
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: _submitting ? null : _submit,
                      icon: const Icon(Icons.chat_rounded),
                      label: Text(
                        _submitting
                            ? 'Preparing order...'
                            : 'Send Order to WhatsApp',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _detectLocation() async {
    setState(() {
      _locating = true;
    });

    try {
      final location = await widget.onDetectLocation();
      if (location == null || !mounted) {
        return;
      }

      setState(() {
        _location = location;
        _address.text = location.addressLine.isNotEmpty
            ? location.addressLine
            : location.shortLabel;
      });
    } finally {
      if (mounted) {
        setState(() {
          _locating = false;
        });
      }
    }
  }

  void _setQuantity(String productId, int quantity) {
    setState(() {
      if (quantity <= 0) {
        _lines = _lines.where((line) => line.item.id != productId).toList();
      } else {
        _lines = [
          for (final line in _lines)
            if (line.item.id == productId)
              line.copyWith(quantity: quantity)
            else
              line,
        ];
      }
    });
    widget.onCartChanged(_lines);
  }

  Future<void> _submit() async {
    if (_lines.isEmpty || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      await widget.onSubmitOrder(
        OrderDraft(
          customerName: _name.text.trim(),
          customerPhone: _phone.text.trim(),
          address: _address.text.trim(),
          notes: _notes.text.trim(),
          lines: List.of(_lines),
          location: _location,
        ),
      );

      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({required this.line, required this.onQuantityChanged});

  final CartLine line;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    final textDirection = _isArabic(line.item.name)
        ? TextDirection.rtl
        : TextDirection.ltr;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            SizedBox(
              width: 72,
              height: 64,
              child: MenuItemImage(
                item: line.item,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Directionality(
                textDirection: textDirection,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'EGP ${line.item.price} x ${line.quantity}',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            _QuantityStepper(
              quantity: line.quantity,
              onChanged: onQuantityChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.quantity, required this.onChanged});

  final int quantity;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: quantity == 1 ? 'Remove' : 'Decrease',
            onPressed: () => onChanged(quantity - 1),
            icon: Icon(
              quantity == 1
                  ? Icons.delete_outline_rounded
                  : Icons.remove_rounded,
            ),
          ),
          SizedBox(
            width: 26,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          IconButton(
            tooltip: 'Increase',
            onPressed: () => onChanged(quantity + 1),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}

class _TotalBar extends StatelessWidget {
  const _TotalBar({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            const Text(
              'Subtotal',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Spacer(),
            Text(
              'EGP $total',
              style: const TextStyle(
                color: AppColors.golden,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderForm extends StatelessWidget {
  const _OrderForm({
    required this.formKey,
    required this.name,
    required this.phone,
    required this.address,
    required this.notes,
    required this.location,
    required this.locating,
    required this.onDetectLocation,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController name;
  final TextEditingController phone;
  final TextEditingController address;
  final TextEditingController notes;
  final DeliveryLocation? location;
  final bool locating;
  final VoidCallback onDetectLocation;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Delivery Details',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: name,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Customer name',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            validator: _required,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: phone,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Customer phone',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
            validator: _phoneValidator,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: address,
            maxLines: 2,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              labelText: 'Street, building, floor, apartment',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
            validator: _required,
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: locating ? null : onDetectLocation,
            icon: Icon(
              locating ? Icons.hourglass_top_rounded : Icons.my_location,
            ),
            label: Text(
              locating ? 'Detecting exact location...' : 'Use exact location',
            ),
          ),
          if (location != null) ...[
            const SizedBox(height: 8),
            Text(
              '${location!.shortLabel} • GPS +/- ${location!.accuracy.toStringAsFixed(0)}m',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.leafy,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextFormField(
            controller: notes,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Order notes (optional)',
              prefixIcon: Icon(Icons.edit_note_rounded),
            ),
          ),
        ],
      ),
    );
  }

  static String? _required(String? value) {
    return value == null || value.trim().isEmpty ? 'Required' : null;
  }

  static String? _phoneValidator(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Required';
    }

    final digits = text.replaceAll(RegExp(r'[^0-9+]'), '');
    return digits.length < 10 ? 'Enter a valid phone number' : null;
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart({required this.onBrowseMenu});

  final VoidCallback onBrowseMenu;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Icon(
              Icons.shopping_basket_outlined,
              color: AppColors.orange,
              size: 42,
            ),
            const SizedBox(height: 10),
            const Text(
              'Your cart is empty',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: onBrowseMenu,
              icon: const Icon(Icons.restaurant_menu_rounded),
              label: const Text('Browse Menu'),
            ),
          ],
        ),
      ),
    );
  }
}

bool _isArabic(String value) {
  return RegExp(r'[\u0600-\u06FF]').hasMatch(value);
}
