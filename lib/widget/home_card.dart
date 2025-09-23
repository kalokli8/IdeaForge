import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../model/home_type.dart';

class HomeCard extends StatelessWidget {
  final HomeType homeType;

  const HomeCard({super.key, required this.homeType});

  @override
  Widget build(BuildContext context) {
    Animate.restartOnHotReload = true;

    return Card(
        color: Colors.blue.withValues(alpha: 0.2),
        elevation: 0,
        margin: EdgeInsets.only(bottom: 20.h),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20.r))),
        child: InkWell(
          borderRadius: BorderRadius.all(Radius.circular(20.r)),
          //for ads
          // onTap: () => AdHelper.showInterstitialAd(homeType.onTap),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: homeType.onTap),
          ),
          child: homeType.leftAlign
              ? Row(
                  children: [
                    //lottie
                    Container(
                      width: 0.35.sw,
                      padding: homeType.padding,
                      child: Lottie.asset('assets/lottie/${homeType.lottie}'),
                    ),

                    const Spacer(),

                    //title
                    Text(
                      homeType.title,
                      style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1,
                          color: Theme.of(context).textTheme.bodyLarge?.color),
                    ),

                    const Spacer(flex: 2),
                  ],
                )
              : Row(
                  children: [
                    const Spacer(flex: 2),

                    //title
                    Text(
                      homeType.title,
                      style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1,
                          color: Theme.of(context).textTheme.bodyLarge?.color),
                    ),

                    const Spacer(),

                    //lottie
                    Container(
                      width: 0.35.sw,
                      padding: homeType.padding,
                      child: Lottie.asset('assets/lottie/${homeType.lottie}'),
                    ),
                  ],
                ),
        )).animate().fade(duration: 1.seconds, curve: Curves.easeIn);
  }
}
