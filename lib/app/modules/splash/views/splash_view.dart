import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../../../routes/app_pages.dart';
import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      body: SizedBox.expand(
        child: Lottie.asset(
          isDark
              ? 'assets/lottie/splash_dark.json'
              : 'assets/lottie/splash_light.json',
          width: 200,
          height: 200,
          fit: BoxFit.cover,
          repeat: false,
          onLoaded: (composition) {
            final controller = AnimationController(
              duration: composition.duration,
              vsync: const _StatelessTickerProvider(),
            );

            controller.forward();

            controller.addStatusListener((status) {
              if (status == AnimationStatus.completed) {
                Get.offAllNamed(Routes.HOME);
              }
            });
            controller.forward();
          },
        ),
      ),
    );
  }
}

class _StatelessTickerProvider extends TickerProvider {
  const _StatelessTickerProvider();

  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);
}
