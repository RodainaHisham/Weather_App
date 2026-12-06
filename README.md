<<<<<<< HEAD
# Flutter Course – Section 8: State Management with Riverpod

This project goes with **Section 8** of the Flutter course. It teaches the basics of **state management** using [Riverpod](https://riverpod.dev) (`flutter_riverpod` 3.x).

The project has **4 small pages (lessons)**. Each one adds a single new idea. Read this README while you open the files in `lib/`, and run each page yourself.

| # | Page file | Route | Idea you learn |
|---|-----------|-------|----------------|
| 0 | `lib/loc_0.dart` | `/base_page` | The problem: global variables don't update the UI |
| 1 | `lib/loc_1.dart` | `/provider` | `Provider`: share a **read-only** value |
| 2 | `lib/loc_2.dart` | `/notifier` | `Notifier` + `NotifierProvider`: state that **changes** |
| 3 | `lib/loc_3.dart` | `/future_provider` | `FutureProvider`: **async** data (loading / data / error) |

---

## Table of Contents

1. [What is "State"?](#1-what-is-state)
2. [Why do we need State Management?](#2-why-do-we-need-state-management)
3. [Project Setup](#3-project-setup)
4. [Project Structure](#4-project-structure)
5. [Lesson 0 – The Problem (`loc_0.dart`)](#lesson-0--the-problem-loc_0dart)
6. [Lesson 1 – Provider (`loc_1.dart`)](#lesson-1--provider-loc_1dart)
7. [Lesson 2 – Notifier & NotifierProvider (`loc_2.dart`)](#lesson-2--notifier--notifierprovider-loc_2dart)
8. [Lesson 3 – FutureProvider (`loc_3.dart`)](#lesson-3--futureprovider-loc_3dart)
9. [`ref.watch` vs `ref.read`](#refwatch-vs-refread)
10. [Cheat Sheet](#cheat-sheet)
11. [Exercises](#exercises)
12. [Common Mistakes](#common-mistakes)
13. [Learn More](#learn-more)

---

## 1. What is "State"?

**State** is any data that can change while the app is running and that the UI depends on.

Examples:
- The number in a counter app
- Whether the user is logged in
- Items in a shopping cart
- Weather data loaded from the internet

> **UI = f(state)**
> The screen is just a *function* of the state. When the state changes, the UI should be rebuilt to show the new value.

## 2. Why do we need State Management?

With `setState()` in a `StatefulWidget`, the state lives **inside one widget**. That works for small things. Problems start when:

- **Many screens** need the same data (e.g. the user's name on the home page and the profile page).
- You pass data through many constructors just to reach a deep child widget ("prop drilling").
- Your business logic gets mixed with UI code.

**Riverpod** solves this. It keeps state **outside the widgets** in objects called **providers**. Any widget can **listen** to a provider and rebuilds automatically when the value changes.

```mermaid
flowchart LR
    P["Provider<br/>(holds the state)"] -- "ref.watch()" --> W1[Widget A]
    P -- "ref.watch()" --> W2[Widget B]
    W3[Button] -- "ref.read().notifier<br/>change state" --> P
```

---

## 3. Project Setup

### Dependencies (`pubspec.yaml`)

```yaml
dependencies:
  flutter_riverpod: ^3.5.0   # state management
  go_router: ^18.1.5         # navigation between the lesson pages
```

To add Riverpod to **your own** project:

```bash
flutter pub add flutter_riverpod
```

### Run this project

```bash
git clone https://github.com/Atef-Mousa/flutter-course-section-8.git
cd flutter-course-section-8
flutter pub get
flutter run
```

### Switching between lessons

The page that opens first is set by `initialLocation` in `lib/router.dart`:

```dart
final router = GoRouter(
  initialLocation: "/future_provider",   // 👈 change this to see another lesson
  routes: [
    GoRoute(path: "/base_page",       builder: (context, state) => const Loc0()),
    GoRoute(path: "/provider",        builder: (context, state) => const Loc1()),
    GoRoute(path: "/notifier",        builder: (context, state) => const Loc2()),
    GoRoute(path: "/future_provider", builder: (context, state) => const Loc3()),
  ],
);
```

Change it to `"/base_page"`, `"/provider"`, `"/notifier"` or `"/future_provider"`, then do a **hot restart**.

---

## 4. Project Structure

```
lib/
├── main.dart      → App entry point, wraps the app in ProviderScope
├── router.dart    → GoRouter config (one route per lesson)
├── test.dart      → A plain class with a static (global) variable – used in Lesson 0
├── loc_0.dart     → Lesson 0: the problem without state management
├── loc_1.dart     → Lesson 1: Provider
├── loc_2.dart     → Lesson 2: Notifier + NotifierProvider
└── loc_3.dart     → Lesson 3: FutureProvider
```

### Step 0: `ProviderScope` (in `main.dart`)

```dart
void main() {
  runApp(const ProviderScope(child: MyApp()));
}
```

**`ProviderScope` is required.** It's the container that **stores the state of all providers**. Put it once, at the very top of the app. If you forget it, you get the error:
`Bad state: No ProviderScope found`.

---

## Lesson 0 – The Problem (`loc_0.dart`)

```dart
// test.dart
class Test {
  static int counter = 0;
}
```

```dart
// loc_0.dart
Text("${Test.counter}"),
```

Here we try to share data using a **static global variable**. Anyone can read `Test.counter` from anywhere. Sounds easy, but:

❌ If some code changes `Test.counter = 5;`, **the screen does NOT update**. Flutter has no idea that the variable changed, so nothing gets rebuilt.

❌ Anyone can change it from anywhere. That makes bugs hard to trace.

✅ **We need something that holds the value AND tells the widgets when it changes.** That's what a **provider** does.

---

## Lesson 1 – Provider (`loc_1.dart`)

### 1) Create the provider (outside any class, as a global `final`)

```dart
final counterProvider = Provider<int>((ref) {
  return 10;
});
```

- `Provider<int>` → this provider exposes a value of type `int`.
- The function `(ref) { ... }` **creates** the value. It runs the first time someone reads the provider.
- `Provider` is **read-only**: widgets can read its value but **cannot change it**.

> 💡 Declaring providers as global variables is safe. The provider is only a *description* ("how to create the value"). The actual value is stored inside `ProviderScope`.

### 2) Read it in a widget using `ConsumerWidget`

```dart
class Loc1 extends ConsumerWidget {          // 👈 instead of StatelessWidget
  const Loc1({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {   // 👈 extra parameter: ref
    final counter = ref.watch(counterProvider);          // 👈 read + listen
    return Scaffold(
      body: Center(child: Column(children: [
        Text("${counter * 5} value ")                    // shows: 50 value
      ])),
    );
  }
}
```

| Normal Flutter | Riverpod |
|----------------|----------|
| `StatelessWidget` | `ConsumerWidget` |
| `StatefulWidget` + `State` | `ConsumerStatefulWidget` + `ConsumerState` |
| `build(BuildContext context)` | `build(BuildContext context, WidgetRef ref)` |

**`ref`** is your "remote control" for talking to providers.

**When to use `Provider`:** values that never change, or **objects/services** such as a repository, an API client, or a config. You'll see this again in Lesson 3 (`weatherRepoProvider`).

---

## Lesson 2 – Notifier & NotifierProvider (`loc_2.dart`)

`Provider` can't change its value. To get **state that changes** (like a counter), use a **`Notifier`**.

### 1) Create the Notifier class: the "brain" that holds the logic

```dart
class CounterNotifier extends Notifier<int> {   // <int> = type of the state
  @override
  int build() {
    return 0;                                   // 👈 initial state
  }

  void addValue() {
    state = state + 1;                          // 👈 assign a NEW value to `state`
  }

  void subValue() {
    state = state - 1;
  }

  void multValue(int value) {
    state = state * value;
  }
}
```

- `build()` returns the **initial** state.
- `state` is a built-in property that holds the current value.
- **Each time you assign `state = ...`, every widget that watches this provider rebuilds automatically.** No `setState()` needed. 🎉
- All the logic (add, subtract, multiply) lives **here**, not in the UI.

### 2) Expose it with `NotifierProvider`

```dart
final counterProvider = NotifierProvider<CounterNotifier, int>(
  () => CounterNotifier(),
);
//                       ^ the Notifier class  ^ the state type
```

### 3) Use it in the UI

```dart
class Loc2 extends ConsumerWidget {
  const Loc2({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counter = ref.watch(counterProvider);        // 👈 the VALUE (int) – rebuilds on change
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            Text("$counter "),
            ElevatedButton(
              onPressed: () {
                final counterChange = ref.read(counterProvider.notifier); // 👈 the NOTIFIER object
                counterChange.addValue();                                 // call a method
              },
              child: Text("Add"),
            ),
          ],
        ),
      ),
    );
  }
}
```

### Key point: `counterProvider` vs `counterProvider.notifier`

| Expression | What you get | Use it for |
|------------|--------------|------------|
| `ref.watch(counterProvider)` | the **state** (`int`) | Showing the value in the UI |
| `ref.read(counterProvider.notifier)` | the **`CounterNotifier` object** | Calling methods: `addValue()`, `subValue()`, ... |

### The flow

```mermaid
sequenceDiagram
    participant U as User
    participant B as Button
    participant N as CounterNotifier
    participant T as Text widget
    U->>B: tap "Add"
    B->>N: ref.read(counterProvider.notifier).addValue()
    N->>N: state = state + 1
    N-->>T: notify listeners
    T->>T: rebuild → shows new number
```

---

## Lesson 3 – FutureProvider (`loc_3.dart`)

Real apps load data from **APIs or databases**, and that takes time. `FutureProvider` handles **asynchronous** data and gives you the **loading**, **data** and **error** states for free.

### 1) The model and the repository

```dart
class Weather {
  final double temp;
  const Weather(this.temp);
}

class WeatherRepo {
  Future<Weather> getWeather() async {
    await Future.delayed(Duration(seconds: 2));   // pretend we're calling an API
    return Weather(23);
  }
}
```

### 2) Provide the repository with a normal `Provider`

```dart
final weatherRepoProvider = Provider<WeatherRepo>((ref) {
  return WeatherRepo();
});
```

This is the **"provider for a service/object"** use case from Lesson 1.

### 3) The `FutureProvider`: providers can depend on other providers

```dart
final weatherProvider = FutureProvider<Weather>((ref) {
  final weatherRepo = ref.watch(weatherRepoProvider);   // 👈 provider uses another provider
  return weatherRepo.getWeather();                      // returns a Future<Weather>
});
```

```mermaid
flowchart LR
    R[weatherRepoProvider<br/>Provider&lt;WeatherRepo&gt;] --> F[weatherProvider<br/>FutureProvider&lt;Weather&gt;] --> UI[Loc3 widget]
```

### 4) Use it in the UI with `.when()`

```dart
final weather = ref.watch(weatherProvider);   // type: AsyncValue<Weather>

weather.when(
  loading: () => CircularProgressIndicator(),               // ⏳ while waiting (2 sec)
  data:    (weather) => Text("the weather is ${weather.temp}"), // ✅ success
  error:   (err, _) => Text("error $err"),                  // ❌ something failed
);
```

Watching a `FutureProvider` gives you an **`AsyncValue<T>`** instead of `T`. It's always in **one of three states**:

| State | When | What we show |
|-------|------|--------------|
| `loading` | The Future hasn't finished yet | A spinner |
| `data` | The Future finished successfully | The weather temperature |
| `error` | The Future threw an exception | The error message |

Compare this with `FutureBuilder`. You don't have to check `snapshot.hasData` / `snapshot.hasError` yourself, and **the result is cached**: other screens that watch `weatherProvider` won't call the API again.

---

## `ref.watch` vs `ref.read`

This is the **most important rule** in Riverpod:

| | `ref.watch(provider)` | `ref.read(provider)` |
|---|---|---|
| What it does | Gets the value **and listens** for changes | Gets the value **once**, does not listen |
| Widget rebuilds when value changes? | ✅ Yes | ❌ No |
| Where to use it | Inside `build()` | Inside **callbacks**: `onPressed`, `onTap`, `initState`, ... |
| Example in this project | `ref.watch(counterProvider)` in `Loc2.build` | `ref.read(counterProvider.notifier)` in `onPressed` |

> 🧠 Rule of thumb: **watch to show, read to do.**

There is also a commented-out `ConsumerState` example at the bottom of `loc_1.dart`. It calls `ref.watch` inside `initState`. **That's a mistake**: `initState` runs only once, so there's nothing to "watch". Use `ref.read` there instead.

---

## Cheat Sheet

```dart
// 1. Wrap the app
runApp(const ProviderScope(child: MyApp()));

// 2. Read-only value / service
final nameProvider = Provider<String>((ref) => "Ali");

// 3. Changeable state
class CounterNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void increment() => state++;
}
final counterProvider = NotifierProvider<CounterNotifier, int>(CounterNotifier.new);

// 4. Async data
final userProvider = FutureProvider<User>((ref) async {
  return ref.watch(apiProvider).fetchUser();
});

// 5. Widget
class MyPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(counterProvider);                       // show
    return ElevatedButton(
      onPressed: () => ref.read(counterProvider.notifier).increment(), // do
      child: Text('$count'),
    );
  }
}
```

| Provider type | State changes? | Use it for |
|---------------|----------------|------------|
| `Provider` | ❌ No | Constants, services, repositories |
| `NotifierProvider` | ✅ Yes (sync) | Counters, forms, cart, todo list, settings |
| `FutureProvider` | Loads once (async) | Fetching data from an API or database |

---

## Exercises

Try these yourself to check your understanding:

1. **Lesson 2: use the unused methods.** `CounterNotifier` already has `subValue()` and `multValue(int value)`, but the UI only has an **Add** button. Add a **Subtract** button and a **"× 2"** button.
2. **Lesson 2: share state between pages.** Create a new page that also does `ref.watch(counterProvider)` (import it from `loc_2.dart`). Navigate between the two pages and confirm that both show **the same number**.
3. **Lesson 2: add a reset.** Add a `reset()` method to `CounterNotifier` that sets the state back to `0`.
4. **Lesson 3: test the error state.** In `WeatherRepo.getWeather()`, add `throw Exception("No internet");` before the `return` and watch the UI show the `error` branch.
5. **Lesson 3: refresh.** Add a button that calls `ref.invalidate(weatherProvider);` and see the loading spinner appear again.
6. **Lesson 1: providers depending on providers.** Create `doubleCounterProvider` that does `ref.watch(counterProvider) * 2` and display it.
7. **Lesson 0: prove the problem.** Add a button in `Loc0` that does `Test.counter++` and notice that the text **does not change**. Then explain why.

---

## Common Mistakes

| Mistake | Result | Fix |
|---------|--------|-----|
| Forgetting `ProviderScope` in `main()` | `No ProviderScope found` error | Wrap `MyApp` with `ProviderScope` |
| Using `StatelessWidget` | No `ref` available | Use `ConsumerWidget` |
| `ref.read` inside `build()` to show a value | UI doesn't update | Use `ref.watch` in `build()` |
| `ref.watch` inside `onPressed` | Unnecessary listening, bad practice | Use `ref.read` in callbacks |
| `ref.read(counterProvider).addValue()` | Error: `int` has no method `addValue` | Use `counterProvider.notifier` |
| Changing state inside a Notifier without assigning `state = ...` | UI doesn't rebuild | Always **assign a new value** to `state` |
| Two providers with the same name imported in one file | Name conflict | `loc_1.dart` and `loc_2.dart` both declare `counterProvider`. Don't import both in the same file, or rename one |

---

## Learn More

- 📘 Official Riverpod docs: https://riverpod.dev
- 📦 `flutter_riverpod` on pub.dev: https://pub.dev/packages/flutter_riverpod
- 🧭 `go_router` on pub.dev: https://pub.dev/packages/go_router

---

Happy coding! 🚀 If something isn't clear, open the lesson file, change a value, hot-reload, and watch what happens. That's the best way to learn.
=======
# Weather_App
>>>>>>> 736d9e05a022006959f26d6e07ef5f345c657d28
