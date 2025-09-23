import 'package:flutter/material.dart';

import '../helper/global.dart';
import '../helper/pref.dart';
import '../widget/custom_loading.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    //wait for some time on splash & then move to next screen
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => Pref.showOnboarding
                ? const OnboardingScreen()
                : const HomeScreen(),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    //initializing device size
    mediaQuery = MediaQuery.sizeOf(context);

    return Scaffold(
      //body
      body: SafeArea(
        child: SizedBox(
          width: double.maxFinite,
          child: Column(
            children: [
              //for adding some space
              const Spacer(flex: 2),

              //logo
              Card(
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(20))),
                child: Padding(
                  padding: EdgeInsets.all(mediaQuery.width * .05),
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: mediaQuery.width * .4,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              //for adding some space
              const Spacer(),

              //lottie loading
              const CustomLoading(),

              //for adding some space
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
