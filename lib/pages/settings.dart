// lib/pages/settings.dart
import 'package:flutter/material.dart';
import '../services/api.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  final ApiService _apiService = ApiService();
  final TextEditingController _apiKeyController = TextEditingController();
  bool _isTesting = false;
  bool? _isApiValid; 
  bool _isSaving = false;

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  // Test API key
  Future<void> _testApiKey() async {
    setState(() {
      _isTesting = true;
      _isApiValid = null;
    });
    final isValid = await _apiService.ping();
    setState(() {
      _isTesting = false;
      _isApiValid = isValid;
    });
  }

  // Save new API key
  Future<void> _saveApiKey() async {
    final newKey = _apiKeyController.text.trim();
    if (newKey.isEmpty) {
      _showToast('Masukkan API Key terlebih dahulu.', isError: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Save the key to secure storage
      await _apiService.saveApiKey(newKey);

      // Immediately test the new key (optional)
      final isValid = await _apiService.ping();
      if (isValid) {
        _showToast('API Key berhasil disimpan dan valid.');
        _apiKeyController.clear();
        setState(() => _isApiValid = true);
      } else {
        _showToast(
          'API Key tersimpan, tetapi tidak valid. Periksa kembali.',
          isError: true,
        );
        setState(() => _isApiValid = false);
      }
    } catch (e) {
      _showToast('Gagal menyimpan API Key: $e', isError: true);
    } finally {
      setState(() => _isSaving = false);
    }
  }

  void _showToast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan', style: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: const Color(0xFFFE7B00),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section: Test Validitas API Key
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tes Validitas API Key',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontFamily: 'PlusJakartaSans',
                        fontWeight: FontWeight.bold,
                        fontSize: 16
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Periksa apakah API Key yang tersimpan masih aktif dan dapat digunakan.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontFamily: 'Nunito',
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _isTesting ? null : _testApiKey,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFE7B00),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: _isTesting
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text('Memeriksa...'),
                                ],
                              )
                            : const Text('Test API Key'),
                      ),
                    ),
                    if (_isApiValid != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _isApiValid!
                              ? Colors.green.shade50
                              : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _isApiValid! ? Colors.green : Colors.red,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _isApiValid! ? Icons.check_circle : Icons.cancel,
                              color: _isApiValid! ? Colors.green : Colors.red,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _isApiValid!
                                    ? 'API Key anda valid.'
                                    : 'API Key anda tidak valid, silahkan kontak admin untuk mendapatkan API Key.',
                                style: TextStyle(
                                  fontFamily: 'Nunito',
                                  fontWeight: FontWeight.w500,
                                  color: _isApiValid!
                                      ? Colors.green.shade900
                                      : Colors.red.shade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Section: Masukkan API Key
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Masukkan API Key',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontFamily: 'PlusJakartaSans',
                        fontWeight: FontWeight.bold,
                        fontSize: 16
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Simpan API Key baru ke perangkat ini. Key akan digunakan untuk semua permintaan ke server.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontFamily: 'Nunito',
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _apiKeyController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'API Key',
                        hintText: 'Masukkan API Key anda',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(Icons.clear, color: Colors.grey[400]),
                          onPressed: () => _apiKeyController.clear(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _isSaving ? null : _saveApiKey,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFE7B00),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: _isSaving
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text('Menyimpan...'),
                                ],
                              )
                            : const Text('Simpan API Key'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
