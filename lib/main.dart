import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// MODELS
class Exercicio {
  String nome;
  int series;
  int repeticoes;
  int peso;

  Exercicio({
    required this.nome,
    this.series = 3,
    this.repeticoes = 10,
    this.peso = 0,
  });

  Map<String, dynamic> toJson() => {
        'nome': nome,
        'series': series,
        'repeticoes': repeticoes,
        'peso': peso,
      };

  factory Exercicio.fromJson(Map<String, dynamic> json) => Exercicio(
        nome: json['nome'] ?? '',
        series: json['series'] ?? 3,
        repeticoes: json['repeticoes'] ?? 10,
        peso: json['peso'] ?? 0,
      );
}

class Treino {
  String nome;
  List<Exercicio> exercicios;

  Treino({required this.nome, required this.exercicios});

  Map<String, dynamic> toJson() => {
        'nome': nome,
        'exercicios': exercicios.map((e) => e.toJson()).toList(),
      };

  factory Treino.fromJson(Map<String, dynamic> json) => Treino(
        nome: json['nome'] ?? '',
        exercicios: (json['exercicios'] as List<dynamic>?)
                ?.map((e) => Exercicio.fromJson(e))
                .toList() ??
            [],
      );
}

/// APP
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppDeTreino());
}

class AppDeTreino extends StatelessWidget {
  const AppDeTreino({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caderneta de Treinos',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      home: const TelaPrincipal(),
    );
  }
}

/// TELA PRINCIPAL: Lista de treinos
class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  List<Treino> _treinos = [];
  final TextEditingController _controllerNomeTreino = TextEditingController();
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _salvarDados() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString =
        jsonEncode({'treinos': _treinos.map((t) => t.toJson()).toList()});
    await prefs.setString('treinos_data', jsonString);
  }

  Future<void> _carregarDados() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('treinos_data');
    if (jsonString != null) {
      final jsonMap = jsonDecode(jsonString);
      final lista = (jsonMap['treinos'] as List)
          .map((e) => Treino.fromJson(e))
          .toList();
      setState(() {
        _treinos = lista;
        _carregando = false;
      });
    } else {
      setState(() {
        _carregando = false;
      });
    }
  }

  void _adicionarTreino() {
    final nome = _controllerNomeTreino.text.trim();
    if (nome.isEmpty) return;

    setState(() {
      _treinos.add(Treino(nome: nome, exercicios: []));
      _controllerNomeTreino.clear();
    });
    _salvarDados();
  }

  void _removerTreino(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Remover treino'),
        content: const Text('Deseja realmente remover este treino?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _treinos.removeAt(index);
              });
              _salvarDados();
              Navigator.pop(context);
            },
            child: const Text('Remover'),
          ),
        ],
      ),
    );
  }

  Future<void> _atualizarTreino(int index, Treino treinoAtualizado) async {
    setState(() {
      _treinos[index] = treinoAtualizado;
    });
    await _salvarDados();
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Meus Treinos'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _controllerNomeTreino,
                      decoration:
                          const InputDecoration(labelText: 'Nome do Treino'),
                      onSubmitted: (_) => _adicionarTreino(),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _adicionarTreino,
                        child: const Text('Adicionar Treino'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _treinos.isEmpty
                  ? const Center(child: Text('Nenhum treino adicionado'))
                  : ListView.builder(
                      itemCount: _treinos.length,
                      itemBuilder: (context, index) {
                        final treino = _treinos[index];
                        return Card(
                          child: ListTile(
                            title: Text(treino.nome),
                            subtitle: Text(
                                '${treino.exercicios.length} exercícios'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () => _removerTreino(index),
                                ),
                                const Icon(Icons.chevron_right),
                              ],
                            ),
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TelaDetalhesTreino(
                                    treino: treino,
                                    indiceTreino: index,
                                    aoSalvarTreino: _atualizarTreino,
                                  ),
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

/// TELA DE DETALHES: Exercícios
class TelaDetalhesTreino extends StatefulWidget {
  final Treino treino;
  final int indiceTreino;
  final Future<void> Function(int, Treino) aoSalvarTreino;

  const TelaDetalhesTreino({
    super.key,
    required this.treino,
    required this.indiceTreino,
    required this.aoSalvarTreino,
  });

  @override
  State<TelaDetalhesTreino> createState() => _TelaDetalhesTreinoState();
}

class _TelaDetalhesTreinoState extends State<TelaDetalhesTreino> {
  late Treino _treinoLocal;
  final TextEditingController _controllerNomeExercicio =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _treinoLocal = Treino(
      nome: widget.treino.nome,
      exercicios: widget.treino.exercicios
          .map((e) => Exercicio(
              nome: e.nome,
              series: e.series,
              repeticoes: e.repeticoes,
              peso: e.peso))
          .toList(),
    );
  }

  Future<void> _salvarLocal() async {
    await widget.aoSalvarTreino(widget.indiceTreino, _treinoLocal);
  }

  void _adicionarExercicio() {
    final nome = _controllerNomeExercicio.text.trim();
    if (nome.isEmpty) return;

    setState(() {
      _treinoLocal.exercicios
          .add(Exercicio(nome: nome, series: 3, repeticoes: 10, peso: 0));
      _controllerNomeExercicio.clear();
    });
    _salvarLocal();
  }

  void _removerExercicio(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Remover exercício'),
        content: const Text('Deseja realmente remover este exercício?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
              onPressed: () {
                setState(() {
                  _treinoLocal.exercicios.removeAt(index);
                });
                _salvarLocal();
                Navigator.pop(context);
              },
              child: const Text('Remover')),
        ],
      ),
    );
  }

  void _editarExercicio(int index) {
    final ex = _treinoLocal.exercicios[index];
    final nomeCtrl = TextEditingController(text: ex.nome);
    final seriesCtrl = TextEditingController(text: ex.series.toString());
    final repsCtrl = TextEditingController(text: ex.repeticoes.toString());
    final pesoCtrl = TextEditingController(text: ex.peso.toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Editar Exercício'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nomeCtrl, decoration: const InputDecoration(labelText: 'Nome')),
              TextField(controller: seriesCtrl, decoration: const InputDecoration(labelText: 'Séries'), keyboardType: TextInputType.number),
              TextField(controller: repsCtrl, decoration: const InputDecoration(labelText: 'Repetições'), keyboardType: TextInputType.number),
              TextField(controller: pesoCtrl, decoration: const InputDecoration(labelText: 'Peso (kg)'), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                ex.nome = nomeCtrl.text.trim().isEmpty ? ex.nome : nomeCtrl.text.trim();
                ex.series = int.tryParse(seriesCtrl.text) ?? ex.series;
                ex.repeticoes = int.tryParse(repsCtrl.text) ?? ex.repeticoes;
                ex.peso = int.tryParse(pesoCtrl.text) ?? ex.peso;
              });
              _salvarLocal();
              Navigator.pop(context);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  void _editarNomeTreino() {
    final ctrl = TextEditingController(text: _treinoLocal.nome);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Editar nome do treino'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Nome')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
              onPressed: () {
                setState(() {
                  _treinoLocal.nome = ctrl.text.trim().isEmpty ? _treinoLocal.nome : ctrl.text.trim();
                });
                _salvarLocal();
                Navigator.pop(context);
              },
              child: const Text('Salvar')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_treinoLocal.nome),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: _editarNomeTreino),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(children: [
                TextField(
                  controller: _controllerNomeExercicio,
                  decoration: const InputDecoration(labelText: 'Nome do Exercício'),
                  onSubmitted: (_) => _adicionarExercicio(),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _adicionarExercicio,
                    child: const Text('Adicionar Exercício'),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _treinoLocal.exercicios.isEmpty
                ? const Center(child: Text('Nenhum exercício adicionado'))
                : ListView.builder(
                    itemCount: _treinoLocal.exercicios.length,
                    itemBuilder: (context, index) {
                      final ex = _treinoLocal.exercicios[index];
                      return Card(
                        child: ListTile(
                          title: Text(ex.nome),
                          subtitle: Text('${ex.series}×${ex.repeticoes} · ${ex.peso}kg'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _editarExercicio(index)),
                              IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _removerExercicio(index)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ]),
      ),
    );
  }
}
