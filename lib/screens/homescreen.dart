import 'package:flutter/material.dart';
import 'package:salla/services/createa_ccount_page.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Salla',
            style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
          ),
          Text("Welcome to Salla App For your online store"),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreateaCcountPage(),
                ),
              );
            },
            child: const Text('Lests Get Started'),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreateaCcountPage(),
                ),
              );
            },
            child: Text(
              'I already have an account',
              style: TextStyle(
                decoration: TextDecoration.underline,
                color: Colors.blue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
