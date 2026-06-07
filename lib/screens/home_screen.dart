import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import '../models/report.dart';
import '../database/database_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  File? _photoFile;
  Position? _currentPosition;
  bool _isLoading = false;

  Future<void> _takePictureAndGetLocation() async {
    setState(() => _isLoading = true);

    final picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      _photoFile = File(photo.path);

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnackBar('Layanan lokasi tidak aktif', isError: true);
        setState(() => _isLoading = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showSnackBar('Izin lokasi ditolak', isError: true);
          setState(() => _isLoading = false);
          return;
        }
      }

      try {
        Position position = await Geolocator.getCurrentPosition();
        setState(() => _currentPosition = position);
        _showSnackBar('Lokasi berhasil direkam', isError: false);
      } catch (e) {
        _showSnackBar('Gagal ambil lokasi: $e', isError: true);
      }
    } else {
      _showSnackBar('Foto dibatalkan', isError: false);
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveReport() async {
    if (!_formKey.currentState!.validate()) return;
    if (_photoFile == null) {
      _showSnackBar('Ambil foto terlebih dahulu!', isError: true);
      return;
    }
    if (_currentPosition == null) {
      _showSnackBar('Lokasi belum didapatkan!', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    final report = Report(
      title: _titleController.text,
      description: _descController.text,
      latitude: _currentPosition!.latitude,
      longitude: _currentPosition!.longitude,
      photoPath: _photoFile!.path,
      createdAt: DateTime.now(),
    );

    try {
      await DatabaseHelper().insertReport(report);
      _showSnackBar('Laporan berhasil disimpan', isError: false);
      _titleController.clear();
      _descController.clear();
      setState(() {
        _photoFile = null;
        _currentPosition = null;
      });
    } catch (e) {
      _showSnackBar('Gagal menyimpan: $e', isError: true);
    }
    setState(() => _isLoading = false);
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Buat Laporan Baru'), centerTitle: true),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Judul
              Text(
                'Judul Laporan',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(hintText: 'Masukkan judul laporan'),
                validator: (v) =>
                    v!.isEmpty ? 'Judul tidak boleh kosong' : null,
              ),
              SizedBox(height: 20),

              // Deskripsi
              Text(
                'Deskripsi Kejadian',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: 8),
              TextFormField(
                controller: _descController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Ceritakan kejadian secara detail...',
                ),
                validator: (v) =>
                    v!.isEmpty ? 'Deskripsi tidak boleh kosong' : null,
              ),
              SizedBox(height: 24),

              // Tombol Kamera + GPS
              Center(
                child: Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _takePictureAndGetLocation,
                      icon: Icon(Icons.camera_alt),
                      label: Text('Ambil Foto & Rekam Lokasi'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, 50),
                      ),
                    ),
                    SizedBox(height: 16),
                    if (_photoFile != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.file(
                          _photoFile!,
                          height: 140,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '✓ Foto siap',
                        style: TextStyle(color: Colors.green.shade600),
                      ),
                    ],
                    if (_currentPosition != null) ...[
                      SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade200,
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.location_on,
                              color: Color(0xFF0A3D62),
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text(
                              '${_currentPosition!.latitude.toStringAsFixed(6)}, ${_currentPosition!.longitude.toStringAsFixed(6)}',
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 32),

              // Tombol Simpan
              ElevatedButton(
                onPressed: _isLoading ? null : _saveReport,
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                ),
                child: _isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text('SIMPAN LAPORAN'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
