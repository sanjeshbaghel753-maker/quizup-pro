import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'reward_service.dart';

class AdService {
  /// =========================
  /// INTERSTITIAL AD
  /// =========================
  static InterstitialAd? _interstitialAd;

  static void loadInterstitial() {
    InterstitialAd.load(
      adUnitId: "YOUR_INTERSTITIAL_AD_ID",
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
        },
      ),
    );
  }

  static void showInterstitial() {
    if (_interstitialAd != null) {
      _interstitialAd!.show();
      _interstitialAd = null;
      loadInterstitial();
    }
  }

  /// =========================
  /// REWARDED AD (POINT SYSTEM)
  /// =========================
  static RewardedAd? _rewardedAd;

  static void loadRewardedAd() {
    RewardedAd.load(
      adUnitId: "YOUR_REWARDED_AD_ID",
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
        },
        onAdFailedToLoad: (error) {
          _rewardedAd = null;
        },
      ),
    );
  }

  static void showRewardedAd() {
    if (_rewardedAd != null) {
      _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          /// 🔥 Give reward points to user
          RewardService().addRewardPoints(10);
        },
      );

      _rewardedAd = null;
      loadRewardedAd();
    }
  }
}