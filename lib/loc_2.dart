import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CounterNotifier extends Notifier<int> {
  @override
  int build() {
    return 0;
  }
  void addValue() {
    state = state + 1;
  }
  void subValue(){
    state =state -1 ;
  }

  void multValue(int value){
    state = state*value ;
  }
}

final counterProvider = NotifierProvider<CounterNotifier, int>(
  () => CounterNotifier(),
);

class Loc2 extends ConsumerWidget {
  const Loc2({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counter = ref.watch(counterProvider);
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            Text("$counter "),
            ElevatedButton(
              onPressed: () {
                final counterChange = ref.read(counterProvider.notifier);
                counterChange.addValue();
              },
              child: Text("Add"),
            ),
          ],
        ),
      ),
    );
  }
}
