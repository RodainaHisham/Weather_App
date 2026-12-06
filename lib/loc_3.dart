import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Weather {
  final double temp;

  const Weather(this.temp);
}

class WeatherRepo {
  Future<Weather> getWeather() async {
    await Future.delayed(Duration(seconds: 2));
    return Weather(23);
  }
}

final weatherRepoProvider = Provider<WeatherRepo>((ref) {
  return WeatherRepo();
});

final weatherProvider = FutureProvider<Weather>((ref) {
  final weatherRepo = ref.watch(weatherRepoProvider);
  return weatherRepo.getWeather();
});

class Loc3 extends ConsumerWidget {
  const Loc3({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = ref.watch(weatherProvider);
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            weather.when(
              data: (weather) => Text("the weather is ${weather.temp}"),
              error: (err, _) => Text("error $err"),
              loading: () => CircularProgressIndicator(),
            ),
          ],
        ),
      ),
    );
  }
}
