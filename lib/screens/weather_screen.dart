import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/providers.dart';
import '../models/city.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(weatherProvider);
    final selectedCity = ref.watch(selectedCityProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => ref.invalidate(weatherProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              children: [
                for (final city in cities)
                  ElevatedButton(
                    onPressed: () {
                      ref.read(selectedCityProvider.notifier).selectCity(city);
                    },
                    child: Text(city.name),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: weatherAsync.when(
                loading: () => const CircularProgressIndicator(),
                data: (weather) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      selectedCity.name,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TemperatureIcon(temperature: weather.temperature),
                    Text(
                      '${weather.temperature} °C',
                      style: const TextStyle(fontSize: 40),
                    ),
                    Text(
                      'Wind: ${weather.windSpeed} km/h',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
                error: (error, stack) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Could not load the weather.\nPlease check your internet connection.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.red, fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(weatherProvider),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TemperatureIcon extends StatelessWidget {
  final double temperature;

  const TemperatureIcon({super.key, required this.temperature});

  @override
  Widget build(BuildContext context) {
    if (temperature >= 30) {
      return const Icon(Icons.wb_sunny, size: 64, color: Colors.orange);
    } else if (temperature >= 15) {
      return const Icon(Icons.wb_cloudy, size: 64, color: Colors.blueGrey);
    } else {
      return const Icon(Icons.ac_unit, size: 64, color: Colors.lightBlue);
    }
  }
}