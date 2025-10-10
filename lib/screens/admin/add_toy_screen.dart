import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/result.dart';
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
  File? _image;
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

  Future<void> _pickImage() async {
    try {
      final img = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 75);
      if (img != null) setState(() => _image = File(img.path));
    } catch (e) {
      _showError('Failed to pick image: $e');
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
      imageFile: _image,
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
            // Image picker
            GestureDetector(
              onTap: _isLoading ? null : _pickImage,
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _image == null
                    ? const Center(child: Text('Tap to upload image'))
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(_image!, height: 160, fit: BoxFit.cover),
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
