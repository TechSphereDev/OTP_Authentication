import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class AddProduct extends StatefulWidget {
  const AddProduct({super.key});

  @override
  State<AddProduct> createState() => _AddProductsState();
}

class _AddProductsState extends State<AddProduct> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();

  // Category related variables
  String? _selectedCategory;
  final TextEditingController _newCategoryController = TextEditingController();
  bool _isAddingNewCategory = false;

  bool _isLoading = false;
  int _descriptionLength = 0;
  final int _maxDescriptionLength = 5000;

  @override
  void initState() {
    super.initState();
    _descriptionController.addListener(_updateDescriptionLength);
  }

  @override
  void dispose() {
    _descriptionController.removeListener(_updateDescriptionLength);
    _descriptionController.dispose();
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _brandController.dispose();
    _newCategoryController.dispose();
    super.dispose();
  }

  void _updateDescriptionLength() {
    setState(() {
      _descriptionLength = _descriptionController.text.length;
    });
  }

  // Method to add a new category to Firebase
  Future<void> _addNewCategory(String categoryName) async {
    if (categoryName.trim().isEmpty) return;

    try {
      // Check if category already exists
      final QuerySnapshot existingCategory = await FirebaseFirestore.instance
          .collection('categories')
          .where('name', isEqualTo: categoryName.trim())
          .limit(1)
          .get();

      if (existingCategory.docs.isEmpty) {
        // Add new category to Firestore
        await FirebaseFirestore.instance.collection('categories').add({
          'name': categoryName.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Category '$categoryName' added successfully!"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Category already exists!"),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      print("Error adding category: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error adding category: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _saveProductData() async {
    if (_nameController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill in Product Name, Description and Price"),
        ),
      );
      return;
    }

    if (_selectedCategory == null || _selectedCategory!.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please select a category")));
      return;
    }

    // Validate description length
    if (_descriptionController.text.length > _maxDescriptionLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Description cannot exceed $_maxDescriptionLength characters",
          ),
        ),
      );
      return;
    }

    // Validate price is a number
    double? price = double.tryParse(_priceController.text);
    if (price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid price")),
      );
      return;
    }

    // Validate stock is a number if provided
    int? stock = _stockController.text.isEmpty
        ? 0
        : int.tryParse(_stockController.text);
    if (_stockController.text.isNotEmpty && stock == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid stock number")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Prepare product data
      Map<String, dynamic> productData = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'price': price,
        'category': _selectedCategory,
        'stock': stock ?? 0,
        'brand': _brandController.text.trim().isEmpty
            ? "Generic"
            : _brandController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      };

      print("Saving product to Firestore: $productData");

      // Save product data to Firestore
      final docRef = await FirebaseFirestore.instance
          .collection('products')
          .add(productData);

      print("Product saved successfully with ID: ${docRef.id}");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Product added successfully!"),
          backgroundColor: Colors.green,
        ),
      );

      // Clear all fields
      _nameController.clear();
      _descriptionController.clear();
      _priceController.clear();
      _stockController.clear();
      _brandController.clear();
      setState(() {
        _descriptionLength = 0;
        _selectedCategory = null;
        _isAddingNewCategory = false;
        _newCategoryController.clear();
      });

      // Optional: Navigate back
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          Navigator.pop(context, true);
        }
      });
    } catch (e) {
      print("Error saving product: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Product')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Product Name',
                  hintText: 'Enter product name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.shopping_bag),
                ),
              ),
              const SizedBox(height: 15),

              TextField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Product Description',
                  hintText: 'Enter product description',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.description),
                  suffixText: '$_descriptionLength/$_maxDescriptionLength',
                  counterText: '',
                ),
                maxLines: 5,
                maxLength: _maxDescriptionLength,
                buildCounter:
                    (
                      BuildContext context, {
                      int? currentLength,
                      int? maxLength,
                      bool? isFocused,
                    }) {
                      return null;
                    },
              ),
              const SizedBox(height: 15),

              TextField(
                controller: _priceController,
                decoration: InputDecoration(
                  labelText: 'Price',
                  hintText: 'Enter price (e.g., 29.99)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.currency_rupee),
                  suffixText: '₹',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 15),

              // Category Dropdown with Firebase Stream
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('categories')
                    .orderBy('name')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 16,
                      ),
                      child: const Row(
                        children: [
                          SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 12),
                          Text('Loading categories...'),
                        ],
                      ),
                    );
                  }

                  // Get categories list from Firestore
                  List<String> categories = [];
                  if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                    categories = snapshot.data!.docs
                        .map((doc) => doc['name'] as String)
                        .toList();
                  }

                  // Add "Add New Category" option at the end
                  categories.add('+ Add New Category');

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<String>(
                        value:
                            _selectedCategory != null &&
                                categories.contains(_selectedCategory)
                            ? _selectedCategory
                            : null,
                        decoration: InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          prefixIcon: const Icon(Icons.category),
                        ),
                        items: categories.map((String category) {
                          return DropdownMenuItem<String>(
                            value: category,
                            child: Text(
                              category,
                              style: TextStyle(
                                color: category == '+ Add New Category'
                                    ? Colors.blue
                                    : Colors.black,
                                fontWeight: category == '+ Add New Category'
                                    ? FontWeight.w500
                                    : FontWeight.normal,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue == '+ Add New Category') {
                            // Show dialog to add new category
                            setState(() {
                              _isAddingNewCategory = true;
                            });
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  title: const Text('Add New Category'),
                                  content: TextField(
                                    controller: _newCategoryController,
                                    decoration: const InputDecoration(
                                      hintText: 'Enter category name',
                                      border: OutlineInputBorder(),
                                    ),
                                    autofocus: true,
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        setState(() {
                                          _isAddingNewCategory = false;
                                          _newCategoryController.clear();
                                        });
                                      },
                                      child: const Text('Cancel'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () async {
                                        if (_newCategoryController.text
                                            .trim()
                                            .isNotEmpty) {
                                          await _addNewCategory(
                                            _newCategoryController.text,
                                          );
                                          Navigator.pop(context);
                                          setState(() {
                                            _isAddingNewCategory = false;
                                            _newCategoryController.clear();
                                          });
                                        }
                                      },
                                      child: const Text('Add'),
                                    ),
                                  ],
                                );
                              },
                            );
                          } else {
                            setState(() {
                              _selectedCategory = newValue;
                            });
                          }
                        },
                        validator: (value) {
                          if (value == null ||
                              value.isEmpty ||
                              value == '+ Add New Category') {
                            return 'Please select a category';
                          }
                          return null;
                        },
                      ),
                      if (_selectedCategory != null &&
                          _selectedCategory != '+ Add New Category')
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0, left: 12),
                          child: Text(
                            'Selected: $_selectedCategory',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 15),

              TextField(
                controller: _stockController,
                decoration: InputDecoration(
                  labelText: 'Stock Quantity',
                  hintText: 'Enter available stock',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.inventory),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 15),

              TextField(
                controller: _brandController,
                decoration: InputDecoration(
                  labelText: 'Brand',
                  hintText: 'Enter brand name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.branding_watermark),
                ),
              ),
              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: _isLoading ? null : _saveProductData,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Product to Firestore'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
