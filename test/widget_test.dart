import 'package:flutter/material.dart';

// Classe modelo para um Exercício
class Exercicio {
  String nome;
  int peso;
  int repeticoes;

  Exercicio({required this.nome, this.peso = 0, this.repeticoes = 0});
}

// Classe modelo para um Treino
class Treino {
  String nome;
  List<Exercicio> exercicios;

  Treino({required this.nome, required this.exercicios});
}

void main() {
  // Garantindo que está chamando a classe AppDeTreino
  runApp(const AppDeTreino());
}

class AppDeTreino extends StatelessWidget {
  const AppDeTreino({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Opcional: remove o banner "Debug"
      title: 'App de Treinos',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 1,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        // CORREÇÃO: O correto é CardThemeData
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: const EdgeInsets.symmetric(vertical: 8.0),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          labelStyle: TextStyle(color: Colors.grey[700]),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.blue, width: 2.0),
          ),
        ),
      ),
      home: const TelaPrincipal(),
    );
  }
}

//==================================================================
// Tela Principal: Lista de Treinos
//==================================================================
class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _EstadoTelaPrincipal();
}

class _EstadoTelaPrincipal extends State<TelaPrincipal> {
  // Dados de exemplo (mock)
  final List<Treino> _treinos = [
    Treino(nome: 'Treino A - Peito e Tríceps', exercicios: [
      Exercicio(nome: 'Supino Reto', peso: 50, repeticoes: 10),
      Exercicio(nome: 'Agachamento', peso: 80, repeticoes: 12),
    ]),
    Treino(nome: 'Treino B - Costas e Bíceps', exercicios: [
      Exercicio(nome: 'Levantamento Terra', peso: 100, repeticoes: 8),
    ]),
    Treino(nome: 'Treino C - Pernas', exercicios: []),
  ];

  final TextEditingController _controladorNomeTreino = TextEditingController();

  void _adicionarTreino() {
    final String nome = _controladorNomeTreino.text.trim();
    if (nome.isNotEmpty) {
      setState(() {
        _treinos.add(Treino(nome: nome, exercicios: []));
        _controladorNomeTreino.clear();
      });
      FocusScope.of(context).unfocus();
    }
  }

  void _removerTreino(int indice) {
    setState(() {
      _treinos.removeAt(indice);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Treinos'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Usando o widget extraído
            CartaoAdicionarTreino(
              controlador: _controladorNomeTreino,
              aoAdicionar: _adicionarTreino,
            ),
            const SizedBox(height: 20),
            const Divider(),
            // Lista de treinos existentes
            Expanded(
              child: ListView.builder(
                itemCount: _treinos.length,
                itemBuilder: (context, indice) {
                  final treino = _treinos[indice];
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 8.0),
                      title: Text(
                        treino.nome,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () => _removerTreino(indice),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                TelaDetalhesTreino(treino: treino),
                          ),
                        );
                      },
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

// Widget extraído para adicionar treinos
class CartaoAdicionarTreino extends StatelessWidget {
  final TextEditingController controlador;
  final VoidCallback aoAdicionar;

  const CartaoAdicionarTreino({
    super.key,
    required this.controlador,
    required this.aoAdicionar,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: controlador,
              decoration: const InputDecoration(
                labelText: 'Nome do Treino (A, B, etc)',
              ),
              onSubmitted: (_) => aoAdicionar(), // Permite adicionar com "Enter"
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: aoAdicionar,
                child: const Text('Adicionar Treino'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//==================================================================
// Tela de Exercícios: Detalhe do Treino
//==================================================================
class TelaDetalhesTreino extends StatefulWidget {
  final Treino treino;

  const TelaDetalhesTreino({super.key, required this.treino});

  @override
  State<TelaDetalhesTreino> createState() => _EstadoTelaDetalhesTreino();
}

class _EstadoTelaDetalhesTreino extends State<TelaDetalhesTreino> {
  final TextEditingController _controladorNomeExercicio = TextEditingController();

  void _adicionarExercicio() {
    final String nome = _controladorNomeExercicio.text.trim();
    if (nome.isNotEmpty) {
      setState(() {
        widget.treino.exercicios.add(Exercicio(nome: nome));
        _controladorNomeExercicio.clear();
      });
      FocusScope.of(context).unfocus();
    }
  }

  void _removerExercicio(int indice) {
    setState(() {
      widget.treino.exercicios.removeAt(indice);
    });
  }

  // Função para mostrar o diálogo de edição
  void _exibirDialogoEditarExercicio(Exercicio exercicio) {
    // Controladores para os campos de texto do diálogo
    final TextEditingController controladorPeso =
        TextEditingController(text: exercicio.peso.toString());
    final TextEditingController controladorRepeticoes =
        TextEditingController(text: exercicio.repeticoes.toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Editar Exercício: ${exercicio.nome}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controladorPeso,
                decoration: const InputDecoration(labelText: 'Carga (kg)'),
                keyboardType: TextInputType.number, // Teclado numérico
              ),
              const SizedBox(height: 10),
              TextField(
                controller: controladorRepeticoes,
                decoration: const InputDecoration(labelText: 'Repetições'),
                keyboardType: TextInputType.number, // Teclado numérico
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Fecha o diálogo
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                // Salva as alterações
                setState(() {
                  // int.tryParse é mais seguro que int.parse
                  exercicio.peso = int.tryParse(controladorPeso.text) ?? exercicio.peso;
                  exercicio.repeticoes = int.tryParse(controladorRepeticoes.text) ?? exercicio.repeticoes;
                });
                Navigator.of(context).pop(); // Fecha o diálogo
              },
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.treino.nome),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Usando o widget extraído
            CartaoAdicionarExercicio(
              controlador: _controladorNomeExercicio,
              aoAdicionar: _adicionarExercicio,
            ),
            const SizedBox(height: 20),
            const Divider(),
            // Lista de exercícios
            Expanded(
              child: ListView.builder(
                itemCount: widget.treino.exercicios.length,
                itemBuilder: (context, indice) {
                  final exercicio = widget.treino.exercicios[indice];
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 8.0),
                      title: Text(exercicio.nome, style: const TextStyle(fontWeight: FontWeight.w500)),
                      subtitle: Text('Carga: ${exercicio.peso} kg  |  Reps: ${exercicio.repeticoes}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Botão de editar agora funciona
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                            onPressed: () {
                              _exibirDialogoEditarExercicio(exercicio); // Chama o diálogo
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () => _removerExercicio(indice),
                          ),
                        ],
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

// Widget extraído para adicionar exercícios
class CartaoAdicionarExercicio extends StatelessWidget {
  final TextEditingController controlador;
  final VoidCallback aoAdicionar;

  const CartaoAdicionarExercicio({
    super.key,
    required this.controlador,
    required this.aoAdicionar,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: controlador,
              decoration: const InputDecoration(
                labelText: 'Nome do Exercício',
              ),
              onSubmitted: (_) => aoAdicionar(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: aoAdicionar,
                child: const Text('Adicionar Exercício'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}