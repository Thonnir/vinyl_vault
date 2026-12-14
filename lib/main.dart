import 'package:flutter/material.dart';

void main() {
  runApp(const VinylVaultApp());
}

class VinylVaultApp extends StatelessWidget {
  const VinylVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vinyl Vault',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD4B483),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF181714),
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Vinyl Vault'),
          backgroundColor: Colors.transparent,
        ),
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.album_outlined, size: 72, color: Color(0xFFD4B483)),
              SizedBox(height: 16),
              Text(
                'Zbierka je zatiaľ prázdna.',
                style: TextStyle(fontSize: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
