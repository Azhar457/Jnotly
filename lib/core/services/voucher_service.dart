import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Voucher validation service.
///
/// Architecture:
/// - Checks locally first (SharedPreferences) for cached ad-free status.
/// - Validates voucher codes against a cloud endpoint (Firebase REST API).
/// - Falls back to local-only mode when cloud is unavailable.
///
/// Cloud setup (Firebase Firestore REST API — free tier):
/// The voucher collection structure in Firestore:
///   vouchers/{code} → { isUsed: bool, usedBy: string, usedAt: string }
class VoucherService {
  VoucherService._();
  static final VoucherService instance = VoucherService._();

  static const String _adFreeKey = 'jnotly_ad_free';
  static const String _voucherCodeKey = 'jnotly_voucher_code';

  // ══════════════════════════════════════════════════════════════
  // Format: https://firestore.googleapis.com/v1/projects/{PROJECT_ID}/databases/(default)/documents/vouchers
  // ══════════════════════════════════════════════════════════════
  static const String _firestoreBaseUrl =
      'https://firestore.googleapis.com/v1/projects/jnotly-app/databases/(default)/documents/vouchers';

  /// Check if user has ad-free status (cached locally).
  Future<bool> isAdFree() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_adFreeKey) ?? false;
  }

  /// Get the redeemed voucher code.
  Future<String?> getRedeemedCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_voucherCodeKey);
  }

  /// Validate and redeem a voucher code.
  ///
  /// Returns a [VoucherResult] with success/failure info.
  Future<VoucherResult> redeemVoucher(String code) async {
    final trimmedCode = code.trim().toUpperCase();

    if (trimmedCode.isEmpty) {
      return VoucherResult(
        success: false,
        message: 'Kode voucher tidak boleh kosong',
      );
    }

    // If Firestore URL is not configured, use offline mode
    if (_firestoreBaseUrl.isEmpty) {
      return _redeemOffline(trimmedCode);
    }

    // Try cloud validation
    try {
      return await _redeemCloud(trimmedCode);
    } catch (e) {
      debugPrint('[VoucherService] Cloud validation failed: $e');
      return VoucherResult(
        success: false,
        message: 'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    }
  }

  /// Cloud-based voucher validation via Firestore REST API.
  Future<VoucherResult> _redeemCloud(String code) async {
    final url = '$_firestoreBaseUrl/$code';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 404) {
      return VoucherResult(success: false, message: 'Kode voucher tidak valid');
    }

    if (response.statusCode != 200) {
      return VoucherResult(
        success: false,
        message: 'Gagal memvalidasi voucher (${response.statusCode})',
      );
    }

    final data = jsonDecode(response.body);
    final fields = data['fields'] as Map<String, dynamic>?;

    if (fields == null) {
      return VoucherResult(success: false, message: 'Kode voucher tidak valid');
    }

    final isUsed = fields['isUsed']?['booleanValue'] ?? false;
    if (isUsed == true) {
      return VoucherResult(
        success: false,
        message: 'Kode voucher sudah digunakan',
      );
    }

    // Mark as used in Firestore
    final patchUrl =
        '$_firestoreBaseUrl/$code?updateMask.fieldPaths=isUsed&updateMask.fieldPaths=usedAt';
    await http.patch(
      Uri.parse(patchUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'fields': {
          'isUsed': {'booleanValue': true},
          'usedAt': {'stringValue': DateTime.now().toIso8601String()},
        },
      }),
    );

    // Save locally
    await _saveAdFreeStatus(code);

    return VoucherResult(
      success: true,
      message: 'Voucher berhasil! Iklan telah dihapus 🎉',
    );
  }

  /// Offline validation — accepts known test codes for development.
  Future<VoucherResult> _redeemOffline(String code) async {
    // Accept test voucher codes for development
    const testCodes = [
      'JNOTLY-TEST-PRO',
      'JNOTLY-FREE-2025',
      'JNOTLY-DEV-MODE',
    ];

    if (testCodes.contains(code)) {
      await _saveAdFreeStatus(code);
      return VoucherResult(
        success: true,
        message: 'Voucher berhasil! Iklan telah dihapus 🎉',
      );
    }

    return VoucherResult(
      success: false,
      message: 'Kode voucher tidak valid. Hubungi CS untuk mendapatkan kode.',
    );
  }

  /// Save ad-free status locally.
  Future<void> _saveAdFreeStatus(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_adFreeKey, true);
    await prefs.setString(_voucherCodeKey, code);
  }

  /// Reset ad-free status (for testing).
  Future<void> resetAdFreeStatus() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_adFreeKey);
    await prefs.remove(_voucherCodeKey);
  }
}

/// Result model for voucher redemption.
class VoucherResult {
  final bool success;
  final String message;

  VoucherResult({required this.success, required this.message});
}
