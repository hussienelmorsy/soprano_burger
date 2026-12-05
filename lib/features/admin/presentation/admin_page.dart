import 'package:flutter/material.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../home/domain/models/menu_item.dart';
import '../../home/domain/models/offer.dart';
import '../../home/presentation/widgets/menu_item_image.dart';
import '../data/admin_api_client.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  static const routeName = '/admin';

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final _client = AdminApiClient();
  final _emailController = TextEditingController(
    text: 'owner@sopranoburger.com',
  );
  final _passwordController = TextEditingController();
  List<MenuItem> _products = [];
  List<Offer> _offers = [];
  bool _loading = false;
  String? _message;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    await _run(() async {
      await _client.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      await _load();
    }, success: 'Welcome back, owner.');
  }

  Future<void> _load() async {
    final products = await _client.fetchProducts();
    final offers = await _client.fetchOffers();
    setState(() {
      _products = products;
      _offers = offers;
    });
  }

  Future<void> _run(Future<void> Function() task, {String? success}) async {
    setState(() {
      _loading = true;
      _message = null;
    });

    try {
      await task();
      setState(() {
        _message = success;
      });
    } catch (error) {
      setState(() {
        _message = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        title: const Text('Soprano Owner Panel'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.storefront_rounded, color: Colors.white),
            label: const Text(
              'View Site',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppBreakpoints.pagePadding(context)),
          child: MaxWidth(
            maxWidth: 1100,
            child: _client.isLoggedIn
                ? _buildDashboard(context)
                : _buildLogin(context),
          ),
        ),
      ),
    );
  }

  Widget _buildLogin(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Owner Login',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'Manage products, offers, and what appears on the site.',
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Owner email'),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                onSubmitted: (_) => _login(),
              ),
              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: _loading ? null : _login,
                icon: const Icon(Icons.admin_panel_settings_rounded),
                label: Text(_loading ? 'Signing in...' : 'Sign in'),
              ),
              if (_message != null) ...[
                const SizedBox(height: 14),
                Text(
                  _message!,
                  style: const TextStyle(color: AppColors.tomato),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Products and Offers',
                style: Theme.of(
                  context,
                ).textTheme.displayMedium?.copyWith(fontSize: 34),
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Refresh',
              onPressed: _loading
                  ? null
                  : () => _run(_load, success: 'Updated.'),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        if (_message != null) ...[
          const SizedBox(height: 12),
          _StatusMessage(message: _message!),
        ],
        const SizedBox(height: 20),
        _ProductsPanel(
          products: _products,
          onAdd: _addProduct,
          onEdit: _editProduct,
          onDelete: _deleteProduct,
        ),
        const SizedBox(height: 22),
        _OffersPanel(
          offers: _offers,
          products: _products,
          onAdd: _addOffer,
          onEdit: _editOffer,
          onDelete: _deleteOffer,
        ),
      ],
    );
  }

  Future<void> _addProduct() async {
    final payload = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const _ProductEditorDialog(),
    );

    if (payload == null) {
      return;
    }

    await _run(() async {
      await _client.createProduct(payload);
      await _load();
    }, success: 'Product added.');
  }

  Future<void> _editProduct(MenuItem product) async {
    final payload = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _ProductEditorDialog(product: product),
    );

    if (payload == null) {
      return;
    }

    await _run(() async {
      await _client.updateProduct(product.id, payload);
      await _load();
    }, success: 'Product updated.');
  }

  Future<void> _deleteProduct(MenuItem product) async {
    final confirmed = await _confirm('Delete ${product.name}?');

    if (!confirmed) {
      return;
    }

    await _run(() async {
      await _client.deleteProduct(product.id);
      await _load();
    }, success: 'Product deleted.');
  }

  Future<void> _addOffer() async {
    if (_products.isEmpty) {
      setState(() {
        _message = 'Add at least one product before creating an offer.';
      });
      return;
    }

    final payload = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _OfferEditorDialog(products: _products),
    );

    if (payload == null) {
      return;
    }

    await _run(() async {
      await _client.createOffer(payload);
      await _load();
    }, success: 'Offer added.');
  }

  Future<void> _editOffer(Offer offer) async {
    final payload = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _OfferEditorDialog(offer: offer, products: _products),
    );

    if (payload == null) {
      return;
    }

    await _run(() async {
      await _client.updateOffer(offer.id, payload);
      await _load();
    }, success: 'Offer updated.');
  }

  Future<void> _deleteOffer(Offer offer) async {
    final confirmed = await _confirm('Delete ${offer.title}?');

    if (!confirmed) {
      return;
    }

    await _run(() async {
      await _client.deleteOffer(offer.id);
      await _load();
    }, success: 'Offer deleted.');
  }

  Future<bool> _confirm(String title) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: const Text('This action cannot be undone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }
}

class _ProductsPanel extends StatelessWidget {
  const _ProductsPanel({
    required this.products,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final List<MenuItem> products;
  final VoidCallback onAdd;
  final ValueChanged<MenuItem> onEdit;
  final ValueChanged<MenuItem> onDelete;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PanelHeader(
            title: 'Products',
            actionLabel: 'Add Product',
            onAction: onAdd,
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Image')),
                DataColumn(label: Text('Name')),
                DataColumn(label: Text('Category')),
                DataColumn(label: Text('Price')),
                DataColumn(label: Text('Flags')),
                DataColumn(label: Text('Active')),
                DataColumn(label: Text('Actions')),
              ],
              rows: [
                for (final product in products)
                  DataRow(
                    cells: [
                      DataCell(
                        SizedBox(
                          width: 54,
                          height: 42,
                          child: MenuItemImage(
                            item: product,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                      DataCell(Text(product.name)),
                      DataCell(Text(product.category.label)),
                      DataCell(Text('EGP ${product.price}')),
                      DataCell(Text(_flags(product))),
                      DataCell(
                        Icon(
                          product.isActive ? Icons.check_circle : Icons.cancel,
                        ),
                      ),
                      DataCell(
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Edit',
                              onPressed: () => onEdit(product),
                              icon: const Icon(Icons.edit_rounded),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              onPressed: () => onDelete(product),
                              icon: const Icon(Icons.delete_outline_rounded),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _flags(MenuItem product) {
    final flags = [
      if (product.isHotOffer) 'Hot',
      if (product.isTopSelling) 'Top',
    ];
    return flags.isEmpty ? '-' : flags.join(', ');
  }
}

class _OffersPanel extends StatelessWidget {
  const _OffersPanel({
    required this.offers,
    required this.products,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Offer> offers;
  final List<MenuItem> products;
  final VoidCallback onAdd;
  final ValueChanged<Offer> onEdit;
  final ValueChanged<Offer> onDelete;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PanelHeader(
            title: 'Offers',
            actionLabel: 'Add Offer',
            onAction: onAdd,
          ),
          const SizedBox(height: 10),
          if (products.isEmpty)
            const Text('Add a product before creating offers.')
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Title')),
                  DataColumn(label: Text('Headline')),
                  DataColumn(label: Text('Product')),
                  DataColumn(label: Text('Price')),
                  DataColumn(label: Text('Active')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: [
                  for (final offer in offers)
                    DataRow(
                      cells: [
                        DataCell(Text(offer.title)),
                        DataCell(Text(offer.headline)),
                        DataCell(Text(offer.product.name)),
                        DataCell(Text('EGP ${offer.price}')),
                        DataCell(
                          Icon(
                            offer.isActive ? Icons.check_circle : Icons.cancel,
                          ),
                        ),
                        DataCell(
                          Row(
                            children: [
                              IconButton(
                                tooltip: 'Edit',
                                onPressed: () => onEdit(offer),
                                icon: const Icon(Icons.edit_rounded),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                onPressed: () => onDelete(offer),
                                icon: const Icon(Icons.delete_outline_rounded),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ProductEditorDialog extends StatefulWidget {
  const _ProductEditorDialog({this.product});

  final MenuItem? product;

  @override
  State<_ProductEditorDialog> createState() => _ProductEditorDialogState();
}

class _ProductEditorDialogState extends State<_ProductEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name ?? '');
  late final _description = TextEditingController(
    text: widget.product?.description ?? '',
  );
  late final _price = TextEditingController(
    text: '${widget.product?.price ?? 0}',
  );
  late final _badge = TextEditingController(
    text: widget.product?.badge ?? 'New',
  );
  late final _color = TextEditingController(
    text: (widget.product?.accentColorValue ?? 0xFFFF7600)
        .toRadixString(16)
        .padLeft(8, '0')
        .toUpperCase(),
  );
  late final _imageUrl = TextEditingController(
    text: widget.product?.imageUrl ?? '',
  );
  late final _sortOrder = TextEditingController(
    text: '${widget.product?.sortOrder ?? 999}',
  );
  late MenuCategory _category = widget.product?.category ?? MenuCategory.beef;
  late bool _hot = widget.product?.isHotOffer ?? false;
  late bool _top = widget.product?.isTopSelling ?? false;
  late bool _active = widget.product?.isActive ?? true;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    _badge.dispose();
    _color.dispose();
    _imageUrl.dispose();
    _sortOrder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.product == null ? 'Add Product' : 'Edit Product'),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _requiredField(_name, 'Name'),
                _requiredField(_description, 'Description', maxLines: 3),
                _requiredNumberField(_price, 'Price'),
                _requiredField(_badge, 'Badge'),
                TextFormField(
                  controller: _color,
                  decoration: const InputDecoration(
                    labelText: 'Accent color hex',
                  ),
                ),
                TextFormField(
                  controller: _imageUrl,
                  decoration: const InputDecoration(
                    labelText: 'Image asset path or URL (optional)',
                  ),
                ),
                _requiredNumberField(_sortOrder, 'Sort order'),
                DropdownButtonFormField<MenuCategory>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final category in MenuCategory.values)
                      DropdownMenuItem(
                        value: category,
                        child: Text(category.label),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _category = value);
                    }
                  },
                ),
                SwitchListTile(
                  value: _hot,
                  onChanged: (value) => setState(() => _hot = value),
                  title: const Text('Hot offer product'),
                ),
                SwitchListTile(
                  value: _top,
                  onChanged: (value) => setState(() => _top = value),
                  title: const Text('Top selling'),
                ),
                SwitchListTile(
                  value: _active,
                  onChanged: (value) => setState(() => _active = value),
                  title: const Text('Visible on site'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }

  Widget _requiredField(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label),
      validator: (value) =>
          (value == null || value.trim().isEmpty) ? 'Required' : null,
    );
  }

  Widget _requiredNumberField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label),
      validator: (value) =>
          int.tryParse(value ?? '') == null ? 'Enter a number' : null,
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop({
      'name': _name.text.trim(),
      'description': _description.text.trim(),
      'price': int.parse(_price.text.trim()),
      'category': _category.wireName,
      'badge': _badge.text.trim(),
      'accentColorValue':
          int.tryParse(_color.text.replaceAll('#', ''), radix: 16) ??
          0xFFFF7600,
      'imageUrl': _imageUrl.text.trim(),
      'sortOrder': int.parse(_sortOrder.text.trim()),
      'isHotOffer': _hot,
      'isTopSelling': _top,
      'isActive': _active,
    });
  }
}

class _OfferEditorDialog extends StatefulWidget {
  const _OfferEditorDialog({required this.products, this.offer});

  final List<MenuItem> products;
  final Offer? offer;

  @override
  State<_OfferEditorDialog> createState() => _OfferEditorDialogState();
}

class _OfferEditorDialogState extends State<_OfferEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.offer?.title ?? '');
  late final _headline = TextEditingController(
    text: widget.offer?.headline ?? '',
  );
  late final _price = TextEditingController(
    text: '${widget.offer?.price ?? 0}',
  );
  late final _sortOrder = TextEditingController(
    text: '${widget.offer?.sortOrder ?? 999}',
  );
  late String _productId = widget.offer?.productId ?? widget.products.first.id;
  late bool _active = widget.offer?.isActive ?? true;

  @override
  void dispose() {
    _title.dispose();
    _headline.dispose();
    _price.dispose();
    _sortOrder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.offer == null ? 'Add Offer' : 'Edit Offer'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _requiredField(_title, 'Title'),
              _requiredField(_headline, 'Banner headline'),
              _requiredNumberField(_price, 'Offer price'),
              _requiredNumberField(_sortOrder, 'Sort order'),
              DropdownButtonFormField<String>(
                initialValue: _productId,
                decoration: const InputDecoration(labelText: 'Product'),
                items: [
                  for (final product in widget.products)
                    DropdownMenuItem(
                      value: product.id,
                      child: Text(product.name),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _productId = value);
                  }
                },
              ),
              SwitchListTile(
                value: _active,
                onChanged: (value) => setState(() => _active = value),
                title: const Text('Visible on site'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }

  Widget _requiredField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      validator: (value) =>
          (value == null || value.trim().isEmpty) ? 'Required' : null,
    );
  }

  Widget _requiredNumberField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label),
      validator: (value) =>
          int.tryParse(value ?? '') == null ? 'Enter a number' : null,
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop({
      'title': _title.text.trim(),
      'headline': _headline.text.trim(),
      'price': int.parse(_price.text.trim()),
      'sortOrder': int.parse(_sortOrder.text.trim()),
      'productId': _productId,
      'isActive': _active,
    });
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(padding: const EdgeInsets.all(22), child: child),
    );
  }
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        ElevatedButton.icon(
          onPressed: onAction,
          icon: const Icon(Icons.add_rounded),
          label: Text(actionLabel),
        ),
      ],
    );
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
