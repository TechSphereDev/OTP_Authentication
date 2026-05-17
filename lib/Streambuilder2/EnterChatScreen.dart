import 'package:authh/Streambuilder2/danishchat.dart';
import 'package:flutter/material.dart';

class Enterchatscreen extends StatefulWidget {
  const Enterchatscreen({super.key});

  @override
  State<Enterchatscreen> createState() => _EnterchatscreenState();
}

class _EnterchatscreenState extends State<Enterchatscreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserChatt()),
              );
            },
            child: Text('Login As Ali'),
          ),
          ElevatedButton(
            onPressed: () {
              // Navigator.push(
              //   context,
              //   MaterialPageRoute(builder: (_) => const UserChat()),
              // );
            },
            child: Text('Login As User Chat'),
          ),
        ],
      ),
    );
  }
}
