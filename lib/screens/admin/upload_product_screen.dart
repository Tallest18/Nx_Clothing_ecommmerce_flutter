import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/product_model.dart';
import '../../providers/app_providers.dart';

class UploadProductScreen extends ConsumerStatefulWidget {
  final ProductModel? existing;
  const UploadProductScreen({super.key, this.existing});

  @override
  ConsumerState<UploadProductScreen> createState() =>
      _UploadProductScreenState();
}

class _UploadProductScreenState extends ConsumerState<UploadProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _origPriceCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _ratingCtrl = TextEditingController();
  final _reviewCtrl = TextEditingController();

  String _selectedCategory = 'Women';
  final List<String> _selectedColors = [];
  final List<String> _selectedSizes = [];
  final List<File> _newImages = [];
  List<String> _existingImageUrls = [];
  bool _loading = false;

  final _categories = ['Women', 'Men', 'Teens', 'Kids', 'Baby'];
  final _allColors = [
    'red', 'blue', 'green', 'black', 'white', 'purple',
    'yellow', 'orange', 'grey', 'pink', 'lightblue',
  ];
  final _allSizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL', 'X', 'XX'];

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final p = widget.existing!;
      _nameCtrl.text = p.name;
      _descCtrl.text = p.description;
      _priceCtrl.text = p.price.toString();
      _origPriceCtrl.text = p.originalPrice.toString();
      _brandCtrl.text = p.brand;
      _ratingCtrl.text = p.rating.toString();
      _reviewCtrl.text = p.reviewCount.toString();
      _selectedCategory = p.category;
      _selectedColors.addAll(p.colors);
      _selectedSizes.addAll(p.sizes);
      _existingImageUrls = List.from(p.imageUrls);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _origPriceCtrl.dispose();
    _brandCtrl.dispose();
    _ratingCtrl.dispose();
    _reviewCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage();
    if (picked.isNotEmpty) {
      setState(() => _newImages.addAll(picked.map((x) => File(x.path))));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedColors.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select at least one color')));
      return;
    }
    if (_selectedSizes.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select at least one size')));
      return;
    }

    setState(() => _loading = true);
    try {
      final user = ref.read(currentUserProvider)!;
      final productService = ref.read(productServiceProvider);

      // Upload new images
      final uploadedUrls = <String>[];
      for (final img in _newImages) {
        final url = await productService.uploadProductImage(img);
        uploadedUrls.add(url);
      }

      final allImageUrls = [..._existingImageUrls, ...uploadedUrls];

      final product = ProductModel(
        id: widget.existing?.id ?? '',
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        price: double.parse(_priceCtrl.text),
        originalPrice: double.tryParse(_origPriceCtrl.text) ??
            double.parse(_priceCtrl.text),
        category: _selectedCategory,
        brand: _brandCtrl.text.trim(),
        imageUrls: allImageUrls,
        colors: _selectedColors,
        sizes: _selectedSizes,
        rating: double.tryParse(_ratingCtrl.text) ?? 0,
        reviewCount: int.tryParse(_reviewCtrl.text) ?? 0,
        vendorId: user.uid,
        createdAt: widget.existing?.createdAt ?? DateTime.now(),
      );

      if (widget.existing != null) {
        await productService.updateProduct(widget.existing!.id, product.toMap());
      } else {
        await productService.addProduct(product);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(widget.existing != null
              ? 'Product updated!'
              : 'Product uploaded!')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing != null ? 'Edit Product' : 'Upload Product'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Images ──────────────────────────────────────────────────
              const Text('Product Images',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ..._existingImageUrls.map((url) => Stack(
                          children: [
                            Container(
                              margin: const EdgeInsets.only(right: 8),
                              width: 100,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: DecorationImage(
                                    image: NetworkImage(url),
                                    fit: BoxFit.cover),
                              ),
                            ),
                            Positioned(
                              top: 0,
                              right: 8,
                              child: GestureDetector(
                                onTap: () => setState(
                                    () => _existingImageUrls.remove(url)),
                                child: const CircleAvatar(
                                  radius: 10,
                                  backgroundColor: Colors.red,
                                  child: Icon(Icons.close,
                                      size: 12, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        )),
                    ..._newImages.map((f) => Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 100,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            image: DecorationImage(
                                image: FileImage(f), fit: BoxFit.cover),
                          ),
                        )),
                    GestureDetector(
                      onTap: _pickImages,
                      child: Container(
                        width: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined,
                                color: Colors.grey),
                            Text('Add Image',
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 11)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ─── Basic Fields ─────────────────────────────────────────────
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Product Name'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _brandCtrl,
                decoration: const InputDecoration(labelText: 'Brand'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Price', prefixText: '\$'),
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          v!.isEmpty || double.tryParse(v) == null
                              ? 'Enter valid price'
                              : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _origPriceCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Original Price', prefixText: '\$'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _ratingCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Rating (0-5)'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _reviewCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Review Count'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ─── Category ─────────────────────────────────────────────────
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(labelText: 'Category'),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategory = v!),
              ),
              const SizedBox(height: 16),

              // ─── Colors ───────────────────────────────────────────────────
              const Text('Colors',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _allColors.map((c) {
                  final selected = _selectedColors.contains(c);
                  return FilterChip(
                    label: Text(c),
                    selected: selected,
                    onSelected: (v) => setState(() =>
                        v ? _selectedColors.add(c) : _selectedColors.remove(c)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // ─── Sizes ────────────────────────────────────────────────────
              const Text('Sizes',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _allSizes.map((s) {
                  final selected = _selectedSizes.contains(s);
                  return FilterChip(
                    label: Text(s),
                    selected: selected,
                    onSelected: (v) => setState(() =>
                        v ? _selectedSizes.add(s) : _selectedSizes.remove(s)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : Text(widget.existing != null
                          ? 'Update Product'
                          : 'Upload Product'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
