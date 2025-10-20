import 'package:flutter/material.dart';
import '../models/treino.dart';
import '../screens/exercicios_screen.dart';
import '../widgets/treino_card.dart';
import '../widgets/progresso_card.dart';

class HomeScreen extends StatefulWidget {
  final bool isDark;
  final VoidCallback onThemeToggle;

  const HomeScreen({
    super.key,
    required this.isDark,
    required this.onThemeToggle,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Treino> _treinos = [
    Treino(nome: 'Treino A', exercicios: []),
    Treino(nome: 'Treino B', exercicios: []),
    Treino(nome: 'Treino C', exercicios: []),
  ];

  final TextEditingController _treinoController = TextEditingController();

  void _addTreino() {
    if (_treinoController.text.trim().isEmpty) return;
    setState(() {
      _treinos.add(Treino(nome: _treinoController.text.trim(), exercicios: []));
    });
    _treinoController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Caderneta de Treinos"),
        actions: [
          IconButton(
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onThemeToggle,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Bem-vindo,", style: TextStyle(fontSize: 18)),
            const Text("Atleta", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // Próximo treino
            Card(
              color: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Próximo Treino", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    const Text("Treino A", style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.play_arrow),
                        label: const Text("Começar Agora"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text("Seu Progresso", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Expanded(child: ProgressoCard(icon: Icons.fitness_center, label: "Treinos", value: "3")),
                SizedBox(width: 8),
                Expanded(child: ProgressoCard(icon: Icons.timer, label: "Minutos", value: "0")),
                SizedBox(width: 8),
                Expanded(child: ProgressoCard(icon: Icons.local_fire_department, label: "Kcal", value: "0")),
              ],
            ),
            const SizedBox(height: 24),

            const Text("Meus Treinos", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            for (final treino in _treinos)
              TreinoCard(
                treino: treino,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TelaExercicios(treino: treino),
                    ),
                  ).then((_) => setState(() {}));
                },
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarDialogNovoTreino(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _mostrarDialogNovoTreino(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Novo Treino"),
        content: TextField(
          controller: _treinoController,
          decoration: const InputDecoration(hintText: "Nome do treino"),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _addTreino();
            },
            child: const Text("Adicionar"),
          ),
        ],
      ),
    );
  }
}
