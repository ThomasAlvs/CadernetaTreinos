import 'package:flutter/material.dart';
import '../models/treino.dart';
import '../models/exercicio.dart';

class TelaExercicios extends StatefulWidget {
  final Treino treino;

  const TelaExercicios({super.key, required this.treino});

  @override
  State<TelaExercicios> createState() => _TelaExerciciosState();
}

class _TelaExerciciosState extends State<TelaExercicios> {
  final TextEditingController _controller = TextEditingController();

  void _addExercicio() {
    if (_controller.text.trim().isEmpty) return;
    setState(() {
      widget.treino.exercicios.add(Exercicio(nome: _controller.text.trim()));
    });
    _controller.clear();
  }

  void _editarExercicio(Exercicio exercicio) {
    final TextEditingController carga = TextEditingController(text: exercicio.carga.toString());
    final TextEditingController reps = TextEditingController(text: exercicio.repeticoes.toString());

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(exercicio.nome, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: carga,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Carga (kg)"),
            ),
            TextField(
              controller: reps,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Repetições"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  exercicio.carga = double.tryParse(carga.text) ?? 0;
                  exercicio.repeticoes = int.tryParse(reps.text) ?? 0;
                });
                Navigator.pop(context);
              },
              child: const Text("Salvar"),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.treino.nome)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: "Nome do exercício",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _addExercicio,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: widget.treino.exercicios.length,
                itemBuilder: (_, index) {
                  final ex = widget.treino.exercicios[index];
                  return Card(
                    color: Theme.of(context).cardColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      title: Text(ex.nome),
                      subtitle: Text("Carga: ${ex.carga} kg | Reps: ${ex.repeticoes}"),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _editarExercicio(ex),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
