import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  AdService._();
  static final AdService instance = AdService._();

  bool _initialized = false;
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;

  static const _interstitialId = 'ca-app-pub-3940256099942544/1033173712';
  static const _rewardedId = 'ca-app-pub-3940256099942544/5224354917';

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    await MobileAds.instance.initialize();
    _initialized = true;
  }

  void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: _interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (_) => _interstitial = null,
      ),
    );
  }

  void _loadRewarded() {
    RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewarded = ad,
        onAdFailedToLoad: (_) => _rewarded = null,
      ),
    );
  }

  Future<void> showInterstitial({required bool adsRemoved}) async {
    if (adsRemoved || kIsWeb) return;
    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return;
    }
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) {
        ad.dispose();
        _interstitial = null;
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (_, __) {
        ad.dispose();
        _interstitial = null;
        _loadInterstitial();
      },
    );
    await ad.show();
  }

  Future<bool> showRewarded({required bool adsRemoved}) async {
    if (adsRemoved || kIsWeb) return false;
    final ad = _rewarded;
    if (ad == null) {
      _loadRewarded();
      return false;
    }
    var rewarded = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) {
        ad.dispose();
        _rewarded = null;
        _loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (_, __) {
        ad.dispose();
        _rewarded = null;
        _loadRewarded();
      },
    );
    await ad.show(onUserEarnedReward: (_, __) => rewarded = true);
    return rewarded;
  }

  void dispose() {
    _interstitial?.dispose();
    _rewarded?.dispose();
  }
}
