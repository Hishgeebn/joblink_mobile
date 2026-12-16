import 'package:flutter/material.dart';

import 'config.dart';

void main() {
  runApp(const JobLinkApp());
}

class JobLinkApp extends StatelessWidget {
  const JobLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JobLink',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('JobLink')),
      body: const Center(child: Text('API: $apiUrl')),
    );
  }
}
