import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../bloc/theme/theme_bloc.dart';
import '../bloc/theme/theme_event.dart';
import '../bloc/theme/theme_state.dart';
import '../helper/ad_helper.dart';
import '../helper/global.dart';
import '../helper/pref.dart';
import '../model/home_type.dart';
import '../widget/home_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    Pref.showOnboarding = false;
  }

  @override
  Widget build(BuildContext context) {
    //initializing device size
    mediaQuery = MediaQuery.sizeOf(context);

    //sample api call
    // APIs.getAnswer('hii');

    return Scaffold(
      //app bar
      appBar: AppBar(
        title: const Text(appName),

        //
        actions: [
          BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, themeState) {
              return IconButton(
                  padding: EdgeInsets.only(right: 10.w),
                  onPressed: () {
                    context.read<ThemeBloc>().add(const ThemeToggled());
                  },
                  icon: Icon(
                      themeState.isDarkMode
                          ? Icons.brightness_2_rounded
                          : Icons.brightness_5_rounded,
                      size: 26));
            },
          )
        ],
      ),

      //ad
      bottomNavigationBar: AdHelper.nativeBannerAd(),

      //body
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
        children: HomeType.values
            .map((homeType) => HomeCard(homeType: homeType))
            .toList(),
      ),
    );
  }
}
