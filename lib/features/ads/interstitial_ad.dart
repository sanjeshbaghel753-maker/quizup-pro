import 'package:google_mobile_ads/google_mobile_ads.dart';

InterstitialAd? _interstitialAd;

void loadAd() {
  InterstitialAd.load(
    adUnitId: 'ca-app-pub-3940256099942544/1033173712', // TEST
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

void showAdIfNeeded() {
  if (_interstitialAd != null) {
    _interstitialAd!.show();
    _interstitialAd = null;
    loadAd(); // next ad preload
  }
}