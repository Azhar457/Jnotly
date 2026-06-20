import 'package:flutter/foundation.dart';
// import '../../core/services/ad_service.dart';
import '../../core/services/voucher_service.dart';

/// Provider for managing ad state across the app.
///
/// Tracks:
/// - Ad-free status (voucher redeemed)
/// - Event creation counter (for interstitial trigger)
/// - Catatan save counter (for interstitial trigger)
class AdProvider extends ChangeNotifier {
  bool _isAdFree = false;
  int _eventCreateCount = 0;
  int _catatanSaveCount = 0;
  String? _redeemedCode;

  bool get isAdFree => _isAdFree;
  bool get shouldShowAds => !_isAdFree && !kIsWeb;
  int get eventCreateCount => _eventCreateCount;
  int get catatanSaveCount => _catatanSaveCount;
  String? get redeemedCode => _redeemedCode;

  /// Initialize — check cached ad-free status.
  Future<void> initialize() async {
    _isAdFree = await VoucherService.instance.isAdFree();
    _redeemedCode = await VoucherService.instance.getRedeemedCode();
    // if (!kIsWeb) {
    //   AdService.instance.preloadInterstitial();
    // }
    notifyListeners();
  }

  /// Called when a new event is created.
  /// Shows interstitial ad on every 3rd event creation.
  void onEventCreated() {
    if (_isAdFree) return;
    _eventCreateCount++;
    if (_eventCreateCount % 3 == 0) {
      // AdService.instance.showInterstitial();
    }
    notifyListeners();
  }

  /// Called when a catatan is saved.
  /// Shows interstitial ad on every 3rd catatan save.
  void onCatatanSaved() {
    if (_isAdFree) return;
    _catatanSaveCount++;
    if (_catatanSaveCount % 3 == 0) {
      // AdService.instance.showInterstitial();
    }
    notifyListeners();
  }

  /// Redeem a voucher code.
  Future<VoucherResult> redeemVoucher(String code) async {
    final result = await VoucherService.instance.redeemVoucher(code);
    if (result.success) {
      _isAdFree = true;
      _redeemedCode = code;
      notifyListeners();
    }
    return result;
  }

  /// Reset ad-free status (for testing only).
  Future<void> resetAdFree() async {
    await VoucherService.instance.resetAdFreeStatus();
    _isAdFree = false;
    _redeemedCode = null;
    notifyListeners();
  }
}
