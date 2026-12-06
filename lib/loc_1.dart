import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final counterProvider = Provider<int>((ref) {
  return 10;
});

class Loc1 extends ConsumerWidget {
  const Loc1({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counter = ref.watch(counterProvider);
    return Scaffold(
      body: Center(child: Column(children: [
        Text("${counter * 5} value ")
      ])),
    );
  }
}

// class _Loc1State extends ConsumerState<Loc1> {
//   @override
//   @override
//   void initState() {
//     final counter = ref.watch(counterProvider) ;
//     // TODO: implement initState
//     super.initState();
//   }
//   @override
//   Widget build(BuildContext context) {
//     final counter = ref.watch(counterProvider) ;
//     return Scaffold(
//       body: Center(
//         child: Column(
//           children: [
//             Text("provider"),
//           ],
//         ),
//       ),
//     );
//   }
// }
