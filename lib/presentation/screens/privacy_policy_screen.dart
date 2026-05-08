import 'package:flutter/material.dart';

/// Privacy Policy screen — static offline content.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: cs.onSurface), onPressed: () => Navigator.pop(context)),
        title: Text('Kebijakan Privasi', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _section(cs, 'Kebijakan Privasi JNOTLY',
                'Terakhir diperbarui: April 2026\n\nJNOTLY (Just Note Daily) menghormati privasi pengguna. Kebijakan ini menjelaskan bagaimana kami menangani data Anda.'),
            _section(cs, '1. Data yang Dikumpulkan',
                'JNOTLY TIDAK mengumpulkan data apapun. Semua data Anda disimpan secara lokal (offline) di perangkat Anda menggunakan database lokal (Hive). Tidak ada data yang dikirim ke server manapun.'),
            _section(cs, '2. Penyimpanan Data',
                '• Semua catatan, acara, dan pengaturan disimpan di penyimpanan internal perangkat Anda.\n• Data tidak pernah dikirim melalui internet.\n• Data hanya bisa diakses oleh aplikasi JNOTLY di perangkat Anda.'),
            _section(cs, '3. Izin yang Diperlukan',
                '• Notifikasi: Untuk mengirim pengingat acara lokal.\n• Penyimpanan: Untuk fitur ekspor data dan backup (opsional).\n• Tidak ada izin lokasi, kamera, mikrofon, atau kontak.'),
            _section(cs, '4. Layanan Pihak Ketiga & Cloud',
                'Aplikasi ini menggunakan layanan pihak ketiga dengan batasan keamanan ketat:\n• Google AdMob: Untuk menampilkan iklan. AdMob mungkin mengumpulkan data interaksi dasar anonim untuk keperluan analytics sesuai kebijakan privasi Google.\n• Firebase/Cloud: Informasi voucher tervalidasi menggunakan sinkronisasi cloud, tetapi kami TIDAK pernah menyimpan sinkronisasi username/email ke log awan/cloud manapun di JNOTLY.'),
            _section(cs, '5. Keamanan Data',
                'Data Anda aman karena hanya tersimpan di perangkat lokal. Kami menyarankan untuk menggunakan fitur Backup secara berkala untuk mencegah kehilangan data.'),
            _section(cs, '6. Hak Pengguna',
                'Anda memiliki kontrol penuh atas data Anda:\n• Ekspor: Unduh data dalam format JSON atau CSV.\n• Backup & Restore: Cadangkan dan pulihkan data kapan saja.\n• Hapus: Hapus semua data melalui menu Pengaturan.'),
            _section(cs, '7. Perubahan Kebijakan',
                'Jika ada perubahan pada kebijakan privasi ini, kami akan memperbarui halaman ini. Kami menyarankan untuk memeriksa halaman ini secara berkala.'),
            _section(cs, '8. Kontak',
                'Jika Anda memiliki pertanyaan tentang kebijakan privasi ini, silakan hubungi tim pengembang melalui menu Bantuan & FAQ di aplikasi.'),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _section(ColorScheme cs, String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface)),
          const SizedBox(height: 8),
          Text(content, style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant, height: 1.6)),
        ],
      ),
    );
  }
}
