import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/service_locator.dart';
import '../../usecases/toy_usecases.dart';

class AddToyScreen extends StatefulWidget {
  const AddToyScreen({super.key});
  @override
  State<AddToyScreen> createState() => _AddToyScreenState();
}

class _AddToyScreenState extends State<AddToyScreen> {
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _price = TextEditingController();
  final _stock = TextEditingController(text: '1');
  List<File> _images = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  // Get use case from service locator
  final AddToyUseCase _addToyUseCase = ServiceLocator().addToyUseCase;
  
  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      // Max 4 images total
      final maxToSelect = 4 - _images.length;
      
      if (maxToSelect <= 0) {
        _showError('Maximum 4 images allowed. Remove some to add more.');
        return;
      }
      
      final imgs = await ImagePicker().pickMultiImage(imageQuality: 75);
      if (imgs.isNotEmpty) {
        final newImages = imgs.map((e) => File(e.path)).toList();
        
        // Check total won't exceed 4
        if (_images.length + newImages.length > 4) {
          _showError('Total images cannot exceed 4. You can add ${maxToSelect} more.');
          return;
        }
        
        setState(() => _images.addAll(newImages));
      }
    } catch (e) {
      _showError('Failed to pick images: $e');
    }
  }
  
  /// Remove image at index
  void _removeImage(int index) {
    setState(() => _images.removeAt(index));
  }
  
  Future<void> _saveToy() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    final result = await _addToyUseCase.execute(
      name: _name.text.trim(),
      description: _desc.text.trim(),
      price: _price.text.trim(),
      stock: _stock.text.trim(),
      imageFiles: _images.isEmpty ? null : _images,
    );
    
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      
      result.fold(
        (toyId) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Toy added successfully')),
          );
          Navigator.pop(context);
        },
        (error) {
          _showError(error.message);
        },
      );
    }
  }
  
  void _showError(String message) {
    setState(() {
      _errorMessage = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Toy')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image picker (multiple) - Max 4 images
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with count
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Images (${_images.length}/4)',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (_images.length < 4)
                      ElevatedButton.icon(
                        onPressed: _isLoading ? null : _pickImages,
                        icon: const Icon(Icons.add_photo_alternate),
                        label: const Text('Add Images'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Display images with remove buttons
                if (_images.isEmpty)
                  GestureDetector(
                    onTap: _isLoading ? null : _pickImages,
                    child: Container(
                      height: 160,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.grey.shade400,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
                            SizedBox(height: 8),
                            Text(
                              'Tap or use "Add Images" button\nto upload (max 4)',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      // Calculate columns for image grid
                      int crossAxisCount = 2; // Default
                      if (constraints.maxWidth > 800) {
                        crossAxisCount = 4; // Large screens
                      } else if (constraints.maxWidth > 600) {
                        crossAxisCount = 3; // Tablets
                      }
                      
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          childAspectRatio: 1,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: _images.length,
                        itemBuilder: (context, index) {
                      return Stack(
                        children: [
                          // Image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              _images[index],
                              fit: BoxFit.cover,
                            ),
                          ),
                          
                          // Remove button (top-right)
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => _removeImage(index),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.all(6),
                                child: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                          
                          // Image number (bottom-left)
                          Positioned(
                            bottom: 4,
                            left: 4,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Input fields
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _desc,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _price,
              decoration: const InputDecoration(
                labelText: 'Rent Price (₹)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _stock,
              decoration: const InputDecoration(
                labelText: 'Stock',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              enabled: !_isLoading,
            ),
            
            // Error message
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            
            const SizedBox(height: 20),
            
            // Save button
            ElevatedButton(
              onPressed: _isLoading ? null : _saveToy,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
