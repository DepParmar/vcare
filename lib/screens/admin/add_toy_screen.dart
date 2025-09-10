import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/firestore_service.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Toy')),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
        GestureDetector(
          onTap: () async {
            final img = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 75);
            if (img != null) setState(() => _image = File(img.path));
          },
          child: _image==null ? Container(height:160,color:Colors.grey.shade200,child: const Center(child: Text('Tap to upload image'))) : Image.file(_image!,height:160,fit:BoxFit.cover),
        ),
        const SizedBox(height:12),
        TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
        TextField(controller: _desc, decoration: const InputDecoration(labelText: 'Description'), maxLines: 3),
        TextField(controller: _price, decoration: const InputDecoration(labelText: 'Rent Price (₹)'), keyboardType: TextInputType.number),
        TextField(controller: _stock, decoration: const InputDecoration(labelText: 'Stock'), keyboardType: TextInputType.number),
        const SizedBox(height:12),
        ElevatedButton(onPressed: () async {
          await FirestoreService().addToy(name: _name.text.trim(), description: _desc.text.trim(), price: int.tryParse(_price.text.trim()) ?? 0, stock: int.tryParse(_stock.text.trim()) ?? 1, imageUrl: '');
          if (mounted) Navigator.pop(context);
        }, child: const Text('Save'))
      ])),
    );
  }
}
