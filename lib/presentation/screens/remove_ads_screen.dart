import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/ad_provider.dart';

/// Screen for redeeming a voucher code to remove ads.
class RemoveAdsScreen extends StatefulWidget {
  const RemoveAdsScreen({super.key});

  @override
  State<RemoveAdsScreen> createState() => _RemoveAdsScreenState();
}

class _RemoveAdsScreenState extends State<RemoveAdsScreen> {
  final _codeController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _redeemCode() async {
    if (_codeController.text.trim().isEmpty) return;
    setState(() => _isLoading = true);

    final adProvider = context.read<AdProvider>();
    final result = await adProvider.redeemVoucher(_codeController.text);

    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: result.success ? const Color(0xFF10B981) : null,
        ),
      );
      if (result.success) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final adProvider = context.watch<AdProvider>();

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: cs.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Hapus Iklan',
          style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: adProvider.isAdFree
                    ? const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)])
                    : LinearGradient(colors: [cs.surfaceContainerLowest, cs.surfaceContainerLow]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(
                    adProvider.isAdFree ? Icons.verified : Icons.workspace_premium,
                    size: 48,
                    color: adProvider.isAdFree ? Colors.white : cs.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    adProvider.isAdFree ? 'JNOTLY Pro' : 'JNOTLY Free',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: adProvider.isAdFree ? Colors.white : cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    adProvider.isAdFree
                        ? 'Iklan telah dihapus selamanya ✨'
                        : 'Masukkan kode voucher untuk menghapus semua iklan',
                    style: TextStyle(
                      fontSize: 13,
                      color: adProvider.isAdFree ? Colors.white.withAlpha(200) : cs.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (adProvider.isAdFree && adProvider.redeemedCode != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(40),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Kode: ${adProvider.redeemedCode}',
                        style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Voucher input (only if not ad-free)
            if (!adProvider.isAdFree) ...[
              Text(
                'Kode Voucher',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: cs.onSurface),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _codeController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  hintText: 'Contoh: JNOTLY-PRO-XXXX',
                  prefixIcon: Icon(Icons.confirmation_number_outlined),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _redeemCode,
                  child: _isLoading
                      ? SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: cs.onPrimary,
                          ),
                        )
                      : const Text(
                          'Tukarkan Voucher',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                ),
              ),
              const SizedBox(height: 32),

              // Info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cs.primary.withAlpha(15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: cs.primary, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'Cara mendapatkan voucher',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• Hubungi developer melalui email\n• Dapatkan dari promo resmi JNOTLY\n• Kode bersifat sekali pakai (lifetime)',
                      style: TextStyle(fontSize: 12, color: cs.primary, height: 1.6),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
