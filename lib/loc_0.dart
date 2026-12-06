import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_4/test.dart';

class Loc0 extends StatefulWidget {
  const Loc0({super.key});

  @override
  State<Loc0> createState() => _Loc0State();
}

class _Loc0State extends State<Loc0> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            Text("BasePage"),
            Text("${Test.counter}"),
            ElevatedButton(
              onPressed: () {
                context.push("/provider");
              },
              child: Text("go"),
            ),
          ],
        ),
      ),
    );
  }
}
