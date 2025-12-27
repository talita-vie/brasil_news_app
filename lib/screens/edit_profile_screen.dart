import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/db_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final data = await DBService().getProfile();
    setState(() {
      _nameController.text = data['name'];
      _emailController.text = data['email'];
      _phoneController.text = data['phone'];
      if (data['photoPath'] != null && data['photoPath'].toString().isNotEmpty) {
        if (!data['photoPath'].toString().startsWith('http')) {
           _imageFile = File(data['photoPath']);
        }
      }
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() { _imageFile = File(pickedFile.path); });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
    }
  }

  void _showPickerOptions() {
    showModalBottomSheet(context: context, builder: (bc) => SafeArea(child: Wrap(children: <Widget>[ListTile(leading: const Icon(Icons.photo_library), title: const Text('Galeria'), onTap: () { _pickImage(ImageSource.gallery); Navigator.of(context).pop(); }), ListTile(leading: const Icon(Icons.photo_camera), title: const Text('Câmera'), onTap: () { _pickImage(ImageSource.camera); Navigator.of(context).pop(); })])));
  }

  void _save() async {
    await DBService().saveProfile(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      photoPath: _imageFile?.path, // Salva o caminho da foto no celular
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Perfil atualizado!')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Editar Perfil"), centerTitle: true, actions: [IconButton(icon: const Icon(Icons.check), onPressed: _save)]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(radius: 60, backgroundColor: Colors.grey[200], backgroundImage: _imageFile != null ? FileImage(_imageFile!) as ImageProvider : const NetworkImage('https://i.pravatar.cc/150?img=12')),
                  Positioned(bottom: 0, right: 0, child: GestureDetector(onTap: _showPickerOptions, child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Theme.of(context).primaryColor, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)), child: const Icon(Icons.camera_alt, color: Colors.white, size: 20)))),
                ],
              ),
            ),
            const SizedBox(height: 30),
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: "Nome Completo", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))),
            const SizedBox(height: 20),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: "E-mail", border: OutlineInputBorder(), prefixIcon: Icon(Icons.email))),
            const SizedBox(height: 20),
            TextField(controller: _phoneController, decoration: const InputDecoration(labelText: "Telefone", border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone))),
            const SizedBox(height: 30),
            SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: _save, style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, foregroundColor: Colors.white), child: const Text("SALVAR ALTERAÇÕES"))),
          ],
        ),
      ),
    );
  }
}