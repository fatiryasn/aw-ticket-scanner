// lib/pages/ticket_detail.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api.dart';

class TicketDetail extends StatefulWidget {
  final Map<String, dynamic>? ticketData;
  final String? errorMessage;

  const TicketDetail({super.key, this.ticketData}) : errorMessage = null;

  TicketDetail.error({super.key, required this.errorMessage})
    : ticketData = null;

  @override
  State<TicketDetail> createState() => _TicketDetailState();
}

class _TicketDetailState extends State<TicketDetail> {
  final ApiService _apiService = ApiService();
  bool _isCheckingIn = false;
  bool _showFullDetail = false;

  //format date
  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '—';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('d MMM yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  //format date time
  String _formatDateTime(String? dateTimeStr) {
    if (dateTimeStr == null || dateTimeStr.isEmpty) return '—';
    try {
      String cleanStr = dateTimeStr;
      
      if (!cleanStr.endsWith('Z') && !cleanStr.contains('+')) {
        cleanStr = cleanStr.replaceAll(' ', 'T') + 'Z';
      }

      final parsed = DateTime.parse(cleanStr);
      
      final wib = parsed.toUtc().add(const Duration(hours: 7));
      
      return DateFormat('d MMM yyyy, HH:mm').format(wib);
    } catch (e) {
      return dateTimeStr;
    }
  }

  //destination name
  String get _destinationName {
    final dest = widget.ticketData?['destination'];
    if (dest != null && dest is Map) {
      return dest['name'] ?? '—';
    }
    return '—';
  }

  //get cottage name
  String get _cottageName {
    final cottage = widget.ticketData?['cottage'];
    if (cottage != null && cottage is Map) {
      return cottage['name'] ?? '';
    }
    return '';
  }

  //format destination
  String get _destinationDisplay {
    final dest = _destinationName;
    final cottage = _cottageName;
    if (cottage.isNotEmpty) {
      return '$dest ($cottage)';
    }
    return dest;
  }

  //get destination detail
  String? get _detailPerjalanan =>
      widget.ticketData?['customer_destination_detail']?.toString();

  //format price display
  String get _priceDisplay {
    final ticketPrice = widget.ticketData?['ticket_price'];
    final cottagePrice = widget.ticketData?['cottage']?['price'];
    //if empty
    bool hasTicketPrice =
        ticketPrice != null && ticketPrice is num && ticketPrice > 0;
    bool hasCottagePrice =
        cottagePrice != null && cottagePrice is num && cottagePrice > 0;
    if (!hasTicketPrice && !hasCottagePrice) return '';
    //build display
    List<String> parts = [];
    if (hasTicketPrice)
      parts.add('Rp ${NumberFormat('#,###').format(ticketPrice)}');
    if (hasCottagePrice)
      parts.add('Cottage: Rp ${NumberFormat('#,###').format(cottagePrice)}');
    return parts.join(' | ');
  }

  //check in ticket
  Future<void> _checkIn() async {
    final id = widget.ticketData?['id'];
    if (id == null) {
      _showError('ID tiket tidak valid.');
      return;
    }
    if (_isCheckingIn) return;
    setState(() => _isCheckingIn = true);

    try {
      final success = await _apiService.checkIn(id);
      if (success) {
        widget.ticketData!['ticket_status'] = 'checked_in';
        widget.ticketData!['checked_in_at'] = DateTime.now()
            .toUtc()
            .toIso8601String();
        _showSuccess('Check‑in berhasil!');
        setState(() {});
      } else {
        _showError(
          'Check‑in gagal. Pastikan tiket valid dan pembayaran sudah lunas.',
        );
      }
    } catch (e) {
      _showError('Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => _isCheckingIn = false);
    }
  }

  //show check in result
  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    //error state
    if (widget.errorMessage != null) {
      return _buildErrorScreen();
    }

    final ticketStatus = widget.ticketData?['ticket_status'] ?? '';
    final paymentStatus = widget.ticketData?['payment_status'] ?? '';
    final canCheckIn = ticketStatus == 'active' && paymentStatus == 'paid';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tiket'),
        backgroundColor: const Color(0xFFFE7B00),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //ticket code
              Card(
                elevation: 0,
                color: const Color(0xFFFE7B00).withOpacity(0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 20,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Kode Tiket',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        widget.ticketData?['code'] ?? '—',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFE7B00),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              //details card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Pemesan: "Nama (No telp)"
                      _infoRow(
                        'Pemesan',
                        '${widget.ticketData?['customer_name'] ?? '—'} (${widget.ticketData?['customer_phone'] ?? '—'})',
                      ),
                      // Destinasi + Cottage
                      _infoRow('Destinasi', _destinationDisplay),
                      // Tanggal Kunjungan & Pulang (formatted)
                      _infoRow(
                        'Tanggal Kunjungan',
                        _formatDate(widget.ticketData?['visit_date']),
                      ),
                      _infoRow(
                        'Tanggal Pulang',
                        _formatDate(widget.ticketData?['departure_date']),
                      ),
                      // Harga Tiket (if any)
                      if (_priceDisplay.isNotEmpty)
                        _infoRow('Harga Tiket', _priceDisplay),
                      // Detail Perjalanan (if available)
                      if (_detailPerjalanan != null &&
                          _detailPerjalanan!.isNotEmpty)
                        _buildDetailPerjalanan(),
                      const Divider(height: 24),
                      // Status badges
                      Row(
                        children: [
                          Expanded(
                            child: _statusBadge(
                              label: 'Pembayaran',
                              status: paymentStatus,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _statusBadge(
                              label: 'Tiket',
                              status: ticketStatus,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Check‑in button or status message
              if (canCheckIn)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isCheckingIn ? null : _checkIn,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isCheckingIn
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Check‑In Sekarang',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    ticketStatus == 'checked_in'
                        ? 'Tiket sudah di check‑in pada ${_formatDateTime(widget.ticketData?['checked_in_at'])}'
                        : 'Tidak dapat check‑in (pastikan tiket aktif dan pembayaran lunas)',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailPerjalanan() {
    final text = _detailPerjalanan!;
    final isLong = text.length > 300;
    final displayText = _showFullDetail
        ? text
        : (isLong ? text.substring(0, 300) : text);
    final label = _showFullDetail
        ? 'lihat lebih sedikit'
        : 'lihat selengkapnya';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detail Perjalanan',
            style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => setState(() => _showFullDetail = !_showFullDetail),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: displayText,
                    style: const TextStyle(color: Colors.black87, height: 1.4),
                  ),
                  if (isLong)
                    TextSpan(
                      text: ' ($label)',
                      style: const TextStyle(
                        color: Color(0xFFFE7B00),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tiket'),
        backgroundColor: const Color(0xFFFE7B00),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Gagal Verifikasi',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontFamily: 'PlusJakartaSans',
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.errorMessage!,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.grey[700]),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFE7B00),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 32,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Kembali ke Verifikasi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge({required String label, required String status}) {
    Color color;
    Color bgColor;
    switch (status) {
      case 'paid':
        color = Colors.green;
        bgColor = Colors.green.shade50;
        break;
      case 'pending':
        color = Colors.blue;
        bgColor = Colors.blue.shade50;
        break;
      case 'failed':
        color = Colors.red;
        bgColor = Colors.red.shade50;
        break;
      case 'refunded':
        color = Colors.grey;
        bgColor = Colors.grey.shade50;
        break;
      case 'checked_in':
        color = Colors.green;
        bgColor = Colors.green.shade50;
        break;
      case 'cancelled':
        color = Colors.red;
        bgColor = Colors.red.shade50;
        break;
      case 'expired':
        color = Colors.grey;
        bgColor = Colors.grey.shade50;
        break;
      default:
        color = Colors.blue;
        bgColor = Colors.blue.shade50;
    }
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(
            status.toUpperCase(),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
