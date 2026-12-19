// lib/pages/home.dart
import 'package:flutter/material.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        // Centered title with two texts side‑by‑side aligned by baseline
        title: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            // 1. Mengatur perataan vertikal berdasarkan garis bawah teks
            crossAxisAlignment: CrossAxisAlignment.baseline,
            // 2. Wajib ditentukan jika menggunakan CrossAxisAlignment.baseline
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'AdminWisata',
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'TICKET SCANNER',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  color: Colors.white70,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
        backgroundColor: const Color(0xFFFE7B00),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.confirmation_number_rounded,
              size: 80,
              color: const Color(0xFFFE7B00),
            ),
            const SizedBox(height: 16),
            Text(
              'Welcome!',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            // Description with Nunito font
            Text(
              'Scan tiket atau ketik kode tiket manual untuk verifikasi tiket customer.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontFamily: 'Nunito', // apply Nunito
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 48),
            // Scan / Verify button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/verify');
                },
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Scan / Ketik Tiket Customer'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Settings button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/settings');
                },
                icon: const Icon(Icons.settings),
                label: const Text('Pengaturan Aplikasi'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
