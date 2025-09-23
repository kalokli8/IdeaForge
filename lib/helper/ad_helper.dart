import 'package:easy_audience_network/easy_audience_network.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// import 'my_dialog.dart'; // Commented out for BLoC migration

class AdHelper {
  static void init() {
    EasyAudienceNetwork.init(
      testMode:
          true, // for testing purpose but comment it before making the app live
    );
  }

  static void showInterstitialAd(VoidCallback onComplete) {
    //show loading
    // MyDialog.showLoadingDialog(); // Commented out for BLoC migration

    final interstitialAd = InterstitialAd(InterstitialAd.testPlacementId);

    interstitialAd.listener = InterstitialAdListener(onLoaded: () {
      //hide loading
      Get.back();
      onComplete();

      interstitialAd.show();
    }, onDismissed: () {
      interstitialAd.destroy();
    }, onError: (index, error) {
      //hide loading
      Get.back();
      onComplete();
    });

    interstitialAd.load();
  }

  static Widget nativeAd() {
    return SafeArea(
      child: NativeAd(
        placementId: NativeAd.testPlacementId,
        adType: NativeAdType.NATIVE_AD,
        keepExpandedWhileLoading: false,
        expandAnimationDuraion: 1000,
        listener: NativeAdListener(
          onError: (code, message) {},
          onLoaded: () {},
          onClicked: () {},
          onLoggingImpression: () {},
          onMediaDownloaded: () {},
        ),
      ),
    );
  }

  static Widget nativeBannerAd() {
    return SafeArea(
      child: NativeAd(
        placementId: NativeAd.testPlacementId,
        adType: NativeAdType.NATIVE_BANNER_AD,
        bannerAdSize: NativeBannerAdSize.HEIGHT_100,
        keepExpandedWhileLoading: false,
        height: 100,
        expandAnimationDuraion: 1000,
        listener: NativeAdListener(
          onError: (code, message) {},
          onLoaded: () {},
          onClicked: () {},
          onLoggingImpression: () {},
          onMediaDownloaded: () {},
        ),
      ),
    );
  }
}
