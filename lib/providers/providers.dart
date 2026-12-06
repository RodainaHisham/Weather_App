import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/weather.dart';
import '../repo/weather_repo.dart';
import '../models/city.dart';

final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
    ),
  );
});

final weatherRepoProvider = Provider<WeatherRepo>((ref) {
  return WeatherRepo(ref.watch(dioProvider));
});

final weatherProvider = FutureProvider<Weather>(
  retry: (retryCount, error) => null, // no automatic retry: show the error right away
      (ref) {
    final city = ref.watch(selectedCityProvider);
    final repo = ref.watch(weatherRepoProvider);
    return repo.getWeather(city.latitude, city.longitude);
  },
);

class CityNotifier extends Notifier<City> {
  @override
  City build() => cities.first; // Cairo

  void selectCity(City city) {
    state = city;
  }
}

final selectedCityProvider =
NotifierProvider<CityNotifier, City>(CityNotifier.new);