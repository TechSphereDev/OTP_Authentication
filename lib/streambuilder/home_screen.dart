import 'package:authh/streambuilder/ali_chat.dart';
import 'package:authh/streambuilder/user_chat.dart';
import 'package:flutter/material.dart';

class HomeScreeen extends StatefulWidget {
  const HomeScreeen({super.key});

  @override
  State<HomeScreeen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreeen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AliChat()),
                );
              },
              child: Text('Login As Ali'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const UserChat()),
                );
              },
              child: Text('Login As User Chat'),
            ),
          ],
        ),
      ),
    );
  }
}
