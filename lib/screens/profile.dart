import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _imageFile;
  Uint8List? _webImage;
  final ImagePicker _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nomorController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _namaController.text = prefs.getString('nama') ?? '';
      _emailController.text = prefs.getString('email') ?? '';
      _nomorController.text = prefs.getString('nomor') ?? '';
      _alamatController.text = prefs.getString('alamat') ?? '';

      if (kIsWeb) {
        // Untuk web, load dari base64 string
        final fotoBase64 = prefs.getString('fotoBase64');
        if (fotoBase64 != null && fotoBase64.isNotEmpty) {
          try {
            _webImage = base64Decode(fotoBase64);
            _imageFile = null; // Clear mobile image
          } catch (e) {
            debugPrint("Error loading web image: $e");
            _webImage = null;
          }
        } else {
          _webImage = null;
        }
      } else {
        // Untuk mobile, load file path
        final fotoPath = prefs.getString('fotoPath');
        if (fotoPath != null && fotoPath.isNotEmpty && File(fotoPath).existsSync()) {
          _imageFile = File(fotoPath);
          _webImage = null; // Clear web image
        } else {
          _imageFile = null;
        }
      }
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        if (kIsWeb) {
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            _webImage = bytes;
            _imageFile = null; // Clear mobile image
          });
        } else {
          setState(() {
            _imageFile = File(pickedFile.path);
            _webImage = null; // Clear web image
          });
        }
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error mengambil gambar: $e')),
        );
      }
    }
  }

  void _showImagePickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Pilih Foto Profil',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              if (!kIsWeb || _isCameraSupported())
                ListTile(
                  leading: const Icon(Icons.camera, color: Color(0xFFDA79FA)),
                  title: const Text('Ambil Foto'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Color(0xFFDA79FA)),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              if (_hasImage())
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text('Hapus Foto'),
                  onTap: () {
                    Navigator.pop(context);
                    _removeImage();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _removeImage() {
    setState(() {
      _imageFile = null;
      _webImage = null;
    });
  }

  bool _isCameraSupported() {
    return true;
  }

  void _simpanData() async {
    if (_formKey.currentState!.validate()) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('nama', _namaController.text);
      await prefs.setString('email', _emailController.text);
      await prefs.setString('nomor', _nomorController.text);
      await prefs.setString('alamat', _alamatController.text);

      // Simpan foto
      if (kIsWeb && _webImage != null) {
        final base64String = base64Encode(_webImage!);
        await prefs.setString('fotoBase64', base64String);
        await prefs.remove('fotoPath'); // Hapus data mobile jika ada
      } else if (!kIsWeb && _imageFile != null) {
        await prefs.setString('fotoPath', _imageFile!.path);
        await prefs.remove('fotoBase64'); // Hapus data web jika ada
      } else {
        // Jika tidak ada foto, hapus semua data foto
        await prefs.remove('fotoPath');
        await prefs.remove('fotoBase64');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data berhasil disimpan'),
            backgroundColor: Colors.green,
          ),
        );

        // Kembali ke halaman sebelumnya dan beri sinyal untuk refresh
        Navigator.pop(context, true);
      }
    }
  }

  ImageProvider _getImageProvider() {
    if (kIsWeb) {
      if (_webImage != null) {
        return MemoryImage(_webImage!);
      }
    } else {
      if (_imageFile != null) {
        return FileImage(_imageFile!);
      }
    }
    // Gunakan path yang sama dengan HomeScreen
    return const AssetImage("images/default_profile.png");
  }

  bool _hasImage() {
    return kIsWeb ? _webImage != null : _imageFile != null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFDA79FA),
        title: const Text(
          'Profil',
          style: TextStyle(
            fontSize: 24,
            fontFamily: 'Poppins',
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFDA79FA), Color(0xFF7F1994)],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () => _showImagePickerOptions(context),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: CircleAvatar(
                                radius: 60,
                                backgroundImage: _getImageProvider(),
                                child: !_hasImage()
                                    ? const Icon(
                                  Icons.camera_alt,
                                  size: 40,
                                  color: Colors.white,
                                )
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Tap untuk mengubah foto',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 30),
                          _buildTextField(_namaController, 'Nama'),
                          const SizedBox(height: 15),
                          _buildTextField(
                            _nomorController,
                            'Nomor Telepon',
                            type: TextInputType.phone,
                          ),
                          const SizedBox(height: 15),
                          _buildTextField(
                            _emailController,
                            'Email',
                            type: TextInputType.emailAddress,
                            isEmail: true,
                          ),
                          const SizedBox(height: 15),
                          _buildTextField(_alamatController, 'Alamat'),
                          const SizedBox(height: 40),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _simpanData,
                              icon: const Icon(Icons.save, color: Colors.white),
                              label: const Text(
                                'Simpan',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontFamily: 'Poppins',
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.purple,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: const BoxDecoration(
          color: Color(0xFF7F1994),
          border: Border(top: BorderSide(color: Colors.white12)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              Icons.home,
              'Home',
              isActive: false,
              onTap: () {
                Navigator.pushReplacementNamed(context, '/home');
              },
            ),
            _buildNavItem(
              Icons.person,
              'Profile',
              isActive: true,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller,
      String label, {
        TextInputType type = TextInputType.text,
        bool isEmail = false,
      }) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.white, width: 2),
        ),
        errorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.red, width: 2),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return '$label wajib diisi';
        if (isEmail) {
          final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$');
          if (!emailRegex.hasMatch(value)) return 'Format email tidak valid';
        }
        return null;
      },
    );
  }

  Widget _buildNavItem(
      IconData icon,
      String label, {
        bool isActive = false,
        VoidCallback? onTap,
      }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              color: Colors.white,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }
}