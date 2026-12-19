// lib/pages/verify_ticket.dart
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/api.dart';
import 'ticket_detail.dart';

class VerifyTicket extends StatefulWidget {
  const VerifyTicket({super.key});

  @override
  State<VerifyTicket> createState() => _VerifyTicketState();
}

class _VerifyTicketState extends State<VerifyTicket> {
  int _selectedIndex = 0;
  final ApiService _apiService = ApiService();
  bool _isVerifying = false;

  //verify ticket
  Future<void> _verifyTicket(String code) async {
    if (_isVerifying) return;
    setState(() => _isVerifying = true);

    //show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final ticketData = await _apiService.getTicketByCode(code.trim());
      if (mounted) Navigator.pop(context);

      if (mounted) {
        if (ticketData != null) {
          //success
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => TicketDetail(ticketData: ticketData),
            ),
          );
        } else {
          //failed
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => TicketDetail.error(
                errorMessage: 'Tiket tidak ditemukan atau terjadi kesalahan.',
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                TicketDetail.error(errorMessage: 'Terjadi kesalahan: $e'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Tiket'),
        backgroundColor: const Color(0xFFFE7B00),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          ScanQrWidget(onCodeScanned: _verifyTicket, isActive: !_isVerifying),
          ManualEntryWidget(onVerify: _verifyTicket),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: const Color(0xFFFE7B00),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner),
            label: 'Scan QR',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.edit), label: 'Manual'),
        ],
      ),
    );
  }
}

//QR SCAN TAB
class ScanQrWidget extends StatefulWidget {
  final Function(String) onCodeScanned;
  final bool isActive;

  const ScanQrWidget({
    super.key,
    required this.onCodeScanned,
    required this.isActive,
  });

  @override
  State<ScanQrWidget> createState() => _ScanQrWidgetState();
}

class _ScanQrWidgetState extends State<ScanQrWidget> {
  MobileScannerController? _controller;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController();
  }

  @override
  void didUpdateWidget(ScanQrWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _controller?.start();
      } else {
        _controller?.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue != null) {
      setState(() => _isProcessing = true);
      _controller?.stop();

      widget.onCodeScanned(barcode!.rawValue!);

      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() => _isProcessing = false);
          if (widget.isActive) {
            _controller?.start();
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MobileScanner(
      controller: _controller!,
      onDetect: _onDetect,
      errorBuilder: (context, error, child) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Tidak dapat mengakses kamera.\nPastikan izin kamera diberikan.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        );
      },
    );
  }
}

//MANUAL ENTRY TAB
class ManualEntryWidget extends StatefulWidget {
  final Function(String) onVerify;

  const ManualEntryWidget({super.key, required this.onVerify});

  @override
  State<ManualEntryWidget> createState() => _ManualEntryWidgetState();
}

class _ManualEntryWidgetState extends State<ManualEntryWidget> {
  final TextEditingController _controller = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _controller.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan kode tiket terlebih dahulu.')),
      );
      return;
    }
    setState(() => _isSubmitting = true);
    widget.onVerify(code);
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _isSubmitting = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.confirmation_number_outlined,
            size: 80,
            color: Color(0xFFFE7B00),
          ),
          const SizedBox(height: 16),
          Text(
            'Masukkan Kode Tiket',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontFamily: 'PlusJakartaSans',
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ketik kode tiket customer secara manual untuk verifikasi.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontFamily: 'Nunito',
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              labelText: 'Kode Tiket',
              hintText: 'contoh: TKT-ABC12345',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.confirmation_number),
            ),
            textCapitalization: TextCapitalization.characters,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isSubmitting ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFE7B00),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Verifikasi Tiket',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
          ),
        ],
      ),
    );
  }
}
