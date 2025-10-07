import 'package:get/get.dart';
import 'package:health/health.dart';

class HomeController extends GetxController {
  final Health _health = Health();

  RxInt steps = 0.obs;
  RxDouble calories = 0.0.obs;
  RxBool isConnected = false.obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  Future<void> connectGoogleFit() async {
    isLoading.value = true;

    final types = [HealthDataType.STEPS, HealthDataType.ACTIVE_ENERGY_BURNED];

    bool granted = await _health.requestAuthorization(types);

    if (granted) {
      print("Permission granted");
      isConnected.value = true;
      await fetchStepsAndCalories();
    } else {
      print("Permission not granted");
      isConnected.value = false;
    }

    isLoading.value = false;
  }

  Future<void> fetchStepsAndCalories() async {
    if (!isConnected.value) return;

    isLoading.value = true;

    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));

    try {
      final totalSteps = await _health.getTotalStepsInInterval(yesterday, now);
      steps.value = totalSteps ?? 0;

      // Get calories burned
      final caloriesData = await _health.getHealthDataFromTypes(
        startTime: yesterday,
        endTime: now,
        types: [HealthDataType.ACTIVE_ENERGY_BURNED],
        recordingMethodsToFilter: [
          RecordingMethod.manual,
          RecordingMethod.unknown,
        ],
      );

      // double totalCalories = 0;
      // for (var c in caloriesData) {
      //   totalCalories += c.value?.toDouble() ?? 0.0;
      // }
      double totalCalories = 0.0;
      for (var dataPoint in caloriesData) {
        final val = dataPoint.value;
        double numericValue = 0.0;

        try {
          if (val != null) {
            final json = val.toJson();
            if (json.containsKey('value')) {
              final v = json['value'];
              if (v is num) {
                numericValue = v.toDouble();
              } else if (v is String) {
                numericValue = double.tryParse(v) ?? 0.0;
              }
            }
          }
        } catch (e) {
          numericValue = 0.0;
        }

        totalCalories += numericValue;
      }

      calories.value = totalCalories;
    } catch (e) {
      steps.value = 0;
      calories.value = 0.0;
      print("Error fetching data: $e");
    }

    isLoading.value = false;
  }
}
