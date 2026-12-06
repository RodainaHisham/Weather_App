import 'package:go_router/go_router.dart';
import 'package:riverpod_4/loc_2.dart';
import 'package:riverpod_4/loc_3.dart';
import 'package:riverpod_4/screens/weather_screen.dart';

import 'loc_0.dart';
import 'loc_1.dart';

final router = GoRouter(
  initialLocation: "/weather",
  routes: [
    GoRoute(path: "/base_page", builder: (context, state) => const Loc0()),
    GoRoute(path: "/provider", builder: (context, state) => const Loc1()),
    GoRoute(path: "/notifier", builder: (context, state) => const Loc2()),
    GoRoute(path: "/future_provider", builder: (context, state) => const Loc3()),
    GoRoute(path: "/weather", builder: (context, state) => const WeatherScreen()),

  ],
);
