import 'package:boozin/app/config/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../config/app_assets.dart';
import '../../../widget/health_card.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme
        .of(context)
        .brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : Colors.white,
          title: const Text(AppString.hiLabel, style: TextStyle(
            fontSize: 34,
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
          ),),
          centerTitle: false),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!controller.isConnected.value) {
          return Center(
            child: Card(
              margin: EdgeInsets.all(28),
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: InkWell(
                onTap: controller.connectGoogleFit,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.link),
                      const SizedBox(width: 6),
                      const Text(AppString.connectToGoogleFit),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.fetchStepsAndCalories,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              HealthCard(
                title: "Steps:",
                value: controller.steps.toDouble(),
                color: isDark ? Colors.white : Colors.black,
                lightIconAsset: AppAssets.stepsLight,
                darkIconAsset: AppAssets.stepsDark,
                goal: 15000,
              ),
              const SizedBox(height: 16),
              HealthCard(
                title: "Calories Burned:",
                value: controller.calories.toDouble(),
                lightIconAsset: AppAssets.caloriesLight,
                darkIconAsset: AppAssets.caloriesDark,
                goal: 1000,
                color: isDark ? Colors.white : Colors.black,
              ),
            ],
          ),
        );
      }),
    );
  }
}
