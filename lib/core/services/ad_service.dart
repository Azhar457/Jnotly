import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Centralized ad management service.
///
/// Uses Google test ad unit IDs by default.
/// Replace with your real IDs before production release.
class AdService {
  AdService._();
  static final AdService instance = AdService._();

  // ══════════════════════════════════════════════════════════════
  // Test Ad Unit IDs — replace with real ones for production
  // ══════════════════════════════════════════════════════════════
  // Android test IDs from: https://developers.google.com/admob/android/test-ads
  static const String _testBannerAdUnitId =
      'ca-app-pub-5415784029143954/2241331784';
  static const String _testInterstitialAdUnitId =
      'ca-app-pub-5415784029143954/5671655349';

  // static const String _realBannerAdUnitId = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  // static const String _realInterstitialAdUnitId = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';

  String get bannerAdUnitId => _testBannerAdUnitId;
  String get interstitialAdUnitId => _testInterstitialAdUnitId;

  InterstitialAd? _interstitialAd;
  bool _isInterstitialReady = false;

  bool get _isSupportedPlatform => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Initialize Mobile Ads SDK.
  Future<void> initialize() async {
    if (!_isSupportedPlatform) return; // Ads only supported on Android/iOS
    await MobileAds.instance.initialize();
    debugPrint('[AdService] MobileAds initialized');
  }

  // ══════════════════════════════════════════════════════════════
  // Banner Ad
  // ══════════════════════════════════════════════════════════════

  /// Create a new banner ad. Caller is responsible for disposal.
  BannerAd createBannerAd({
    AdSize size = AdSize.banner,
    required void Function(Ad) onAdLoaded,
    required void Function(Ad, LoadAdError) onAdFailedToLoad,
  }) {
    return BannerAd(
      adUnitId: bannerAdUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: onAdFailedToLoad,
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  // Interstitial Ad
  // ══════════════════════════════════════════════════════════════

  /// Preload an interstitial ad so it's ready when needed.
  void preloadInterstitial() {
    if (!_isSupportedPlatform) return;
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialReady = true;
          debugPrint('[AdService] Interstitial loaded');
        },
        onAdFailedToLoad: (error) {
          _isInterstitialReady = false;
          debugPrint('[AdService] Interstitial failed: $error');
        },
      ),
    );
  }

  /// Show the preloaded interstitial ad.
  /// Returns true if the ad was shown, false if not ready.
  bool showInterstitial({VoidCallback? onAdDismissed}) {
    if (!_isSupportedPlatform) {
      onAdDismissed?.call();
      return false;
    }
    
    if (!_isInterstitialReady || _interstitialAd == null) {
      debugPrint('[AdService] Interstitial not ready');
      preloadInterstitial(); // Try to load for next time
      return false;
    }

    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _isInterstitialReady = false;
        onAdDismissed?.call();
        preloadInterstitial(); // Reload for next trigger
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _isInterstitialReady = false;
        preloadInterstitial();
      },
    );

    _interstitialAd!.show();
    _interstitialAd = null;
    return true;
  }

  /// Dispose resources.
  void dispose() {
    _interstitialAd?.dispose();
  }
}
