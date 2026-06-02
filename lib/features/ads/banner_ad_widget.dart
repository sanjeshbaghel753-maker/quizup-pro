import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isAdLoaded = false; // ✅ 1. Ad status track karne ke liye boolean

  @override
  void initState() {
    super.initState();

    _bannerAd = BannerAd(
      size: AdSize.banner,
      adUnitId: 'ca-app-pub-3940256099942544/6300978111', // ✅ TEST ID
      listener: BannerAdListener(
        // ✅ 2. Jab ad load ho jaye, tab UI ko refresh karo
        onAdLoaded: (ad) {
          setState(() {
            _isAdLoaded = true; 
          });
        },
        // ✅ 3. Agar ad load fail ho jaye, to memory bachane ke liye dispose karo
        onAdFailedToLoad: (ad, error) {
          debugPrint('BannerAd failed to load: $error');
          ad.dispose(); 
        },
      ),
      request: const AdRequest(),
    )..load();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ 4. Ab check karega ki ad load hua hai ya nahi. 
    // Jab tak ad puri tarah load na ho, SizedBox (khali jagah) dikhayega.
    if (_bannerAd == null || !_isAdLoaded) {
      return const SizedBox(); 
    }

    return Container(
      alignment: Alignment.center,
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }
}