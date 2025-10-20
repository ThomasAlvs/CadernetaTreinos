import 'package:flutter/material.dart';
import '../models/treino.dart';

class TreinoCard extends StatelessWidget {
  final Treino treino;
  final VoidCallback onTap;

  const TreinoCard({super.key, required this.treino, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: const Icon(Icons.list_alt),
        title: Text(treino.nome),
        subtitle: Text("${treino.exercicios.length} exercícios"),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}