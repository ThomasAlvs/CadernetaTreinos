import 'package:flutter/material.dart';
import 'details_page.dart'; // Importe a segunda tela

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tela Principal (Home)')),
      body: Center(
        child: ElevatedButton(
          child: const Text('Ir para Detalhes e Aguardar Resposta'),
          onPressed: () async {
            // 1. Transforme o callback em async
            // 2. Use 'await' para esperar o resultado do Navigator.push
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const DetailsPage()),
            );

            // 3. Verifique e use o resultado!
            if (result != null && context.mounted) {
              ScaffoldMessenger.of(context)
                ..removeCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text('$result')));
            }
          },
        ),
      ),
    );
  }
}
