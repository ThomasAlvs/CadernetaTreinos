import 'package:flutter/material.dart';

class DetailsPage extends StatelessWidget {
  const DetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Faça sua escolha'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              child: const Text('Opção A'),
              onPressed: () {
                // Ao voltar, envie o valor 'Opção A'
                Navigator.pop(context, 'Você escolheu a Opção A');
              },
            ),
            ElevatedButton(
              child: const Text('Opção B'),
              onPressed: () {
                // Ao voltar, envie o valor 'Opção B'
                Navigator.pop(context, 'Você escolheu a Opção B');
              },
            ),
          ],
        ),
      ),
    );
  }
}
