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
      final imgs = await ImagePicker().pickMultiImage(imageQuality: 75);
      if (imgs.isNotEmpty) {
        setState(() => _images = imgs.map((e) => File(e.path)).toList());
      }
    } catch (e) {
      _showError('Failed to pick images: $e');
    }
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
            // Image picker (multiple)
            GestureDetector(
              onTap: _isLoading ? null : _pickImages,
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _images.isEmpty
                    ? const Center(child: Text('Tap to upload images (multiple)'))
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _images.length,
                        itemBuilder: (context, i) {
                          return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(_images[i], height: 160, fit: BoxFit.cover),
                            ),
                          );
                        },
                      ),
              ),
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
