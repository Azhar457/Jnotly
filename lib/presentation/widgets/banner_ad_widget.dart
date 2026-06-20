// import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
// import 'package:provider/provider.dart';
// import '../providers/ad_provider.dart';
// import '../../core/services/ad_service.dart';

/// A banner ad widget that only renders when ads should be shown.
///
/// Automatically handles loading, error states, and ad-free status.
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  // bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() {
    // if (kIsWeb) return;

    // final adProvider = context.read<AdProvider>();
    // if (adProvider.isAdFree) return;

    // _bannerAd = AdService.instance.createBannerAd(
    //   onAdLoaded: (ad) {
    //     if (mounted) setState(() => _isAdLoaded = true);
    //   },
    //   onAdFailedToLoad: (ad, error) {
    //     ad.dispose();
    //     debugPrint('[BannerAdWidget] Failed to load: $error');
    //   },
    // )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // final adProvider = context.watch<AdProvider>();

    // Don't show if ad-free or on web
    // if (adProvider.isAdFree || kIsWeb || !_isAdLoaded || _bannerAd == null) {
    //   return const SizedBox.shrink();
    // }

    // return Container(
    //   width: double.infinity,
    //   height: _bannerAd!.size.height.toDouble(),
    //   alignment: Alignment.center,
    //   child: AdWidget(ad: _bannerAd!),
    // );
    
    return const SizedBox.shrink();
  }
}
