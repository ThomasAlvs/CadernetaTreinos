import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

// MODELOS SIMPLES
class Exercicio {
  String nome;
  int carga;
  int repeticoes;
  int series;

  Exercicio(this.nome, {this.carga = 0, this.repeticoes = 0, this.series = 0});
}

class Treino {
  String nome;
  List<Exercicio> exercicios;

  Treino(this.nome, {this.exercicios = const []});
}

// APP (Stateful para controlar tema)
class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  bool isDarkTheme = true;

  ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.deepPurple[700],
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.deepPurple[800],
          foregroundColor: Colors.white,
          elevation: 4,
          titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurpleAccent,
            foregroundColor: Colors.white,
            textStyle: TextStyle(fontWeight: FontWeight.bold),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.deepPurple[900],
          labelStyle: TextStyle(color: Colors.deepPurple[200]),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.deepPurpleAccent),
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.deepPurpleAccent, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        textTheme: TextTheme(
          bodyMedium: TextStyle(color: Colors.grey[300]),
          titleMedium: TextStyle(color: Colors.white),
        ),
        listTileTheme: ListTileThemeData(
          textColor: Colors.grey[200],
          iconColor: Colors.deepPurpleAccent,
          tileColor: Colors.deepPurple[900],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      );

  ThemeData get lightTheme => ThemeData(
        brightness: Brightness.light,
        primaryColor: Colors.deepPurple[400],
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.deepPurple[400],
          foregroundColor: Colors.white,
          elevation: 4,
          titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            textStyle: TextStyle(fontWeight: FontWeight.bold),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.deepPurple[50],
          labelStyle: TextStyle(color: Colors.deepPurple[700]),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.deepPurple),
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.deepPurple, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        textTheme: TextTheme(
          bodyMedium: TextStyle(color: Colors.grey[800]),
          titleMedium: TextStyle(color: Colors.black87),
        ),
        listTileTheme: ListTileThemeData(
          textColor: Colors.grey[900],
          iconColor: Colors.deepPurple,
          tileColor: Colors.deepPurple[100],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caderneta de Treinos',
      theme: isDarkTheme ? darkTheme : lightTheme,
      home: TelaPrincipal(
        isDarkTheme: isDarkTheme,
        onThemeChanged: (val) {
          setState(() {
            isDarkTheme = val;
          });
        },
      ),
    );
  }
}

// TELA PRINCIPAL - LISTA DE TREINOS COM ANIMAÇÃO E TOGGLE DE TEMA
class TelaPrincipal extends StatefulWidget {
  final bool isDarkTheme;
  final ValueChanged<bool> onThemeChanged;

  const TelaPrincipal({
    required this.isDarkTheme,
    required this.onThemeChanged,
    super.key,
  });

  @override
  _TelaPrincipalState createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  final List<Treino> treinos = [];
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();

  void adicionarTreino(String nome) {
    final treino = Treino(nome, exercicios: []);
    treinos.add(treino);
    _listKey.currentState?.insertItem(treinos.length - 1);
    _controller.clear();
  }

  void navegarParaExercicios(Treino treino) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            TelaExercicios(treino: treino),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const beginOffset = Offset(0.0, 1.0);
          const endOffset = Offset.zero;
          final tweenOffset = Tween(begin: beginOffset, end: endOffset)
              .chain(CurveTween(curve: Curves.easeInOut));
          final tweenOpacity = Tween(begin: 0.0, end: 1.0);

          return SlideTransition(
            position: animation.drive(tweenOffset),
            child: FadeTransition(
              opacity: animation.drive(tweenOpacity),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Widget _buildItem(BuildContext context, int index, Animation<double> animation) {
    final treino = treinos[index];
    return SizeTransition(
      sizeFactor: animation,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0),
        child: ListTile(
          title: Text(treino.nome),
          trailing: Icon(Icons.arrow_forward_ios),
          onTap: () => navegarParaExercicios(treino),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Treinos'),
        actions: [
          Row(
            children: [
              Icon(
                widget.isDarkTheme ? Icons.dark_mode : Icons.light_mode,
              ),
              Switch(
                value: widget.isDarkTheme,
                onChanged: widget.onThemeChanged,
                activeColor: Colors.deepPurpleAccent,
              ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              style: TextStyle(color: widget.isDarkTheme ? Colors.grey[200] : Colors.grey[900]),
              decoration: const InputDecoration(
                labelText: 'Nome do Treino (A, B, etc)',
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                if (_controller.text.isNotEmpty) {
                  setState(() {
                    adicionarTreino(_controller.text);
                  });
                }
              },
              child: const Text('Adicionar Treino'),
            ),
            const Divider(color: Colors.deepPurpleAccent),
            Expanded(
              child: AnimatedList(
                key: _listKey,
                initialItemCount: treinos.length,
                itemBuilder: _buildItem,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// TELA DE EXERCÍCIOS DE UM TREINO COM ANIMAÇÃO (sem alterações, só adaptando cores)
class TelaExercicios extends StatefulWidget {
  final Treino treino;

  const TelaExercicios({required this.treino, super.key});

  @override
  _TelaExerciciosState createState() => _TelaExerciciosState();
}

class _TelaExerciciosState extends State<TelaExercicios> {
  final TextEditingController _nomeExController = TextEditingController();
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  late List<Exercicio> exercicios;

  Map<int, bool> destaqueMap = {};

  @override
  void initState() {
    super.initState();
    exercicios = widget.treino.exercicios;
  }

  void adicionarExercicio(String nome) {
    final ex = Exercicio(nome);
    exercicios.add(ex);
    _listKey.currentState?.insertItem(exercicios.length - 1);
    _nomeExController.clear();
  }

  void atualizarProgresso(Exercicio ex, int carga, int reps, int series) {
    final index = exercicios.indexOf(ex);
    setState(() {
      ex.carga = carga;
      ex.repeticoes = reps;
      ex.series = series;

      destaqueMap[index] = true;
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      setState(() {
        destaqueMap[index] = false;
      });
    });
  }

  Widget _buildItem(
      BuildContext context, int index, Animation<double> animation) {
    final ex = exercicios[index];
    final destaque = destaqueMap[index] ?? false;
    final theme = Theme.of(context);

    return SizeTransition(
      sizeFactor: animation,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          decoration: BoxDecoration(
            color: destaque
                ? theme.colorScheme.secondary.withOpacity(0.6)
                : theme.listTileTheme.tileColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: ListTile(
            title: Text(ex.nome),
            subtitle: Text(
                'Séries: ${ex.series} | Carga: ${ex.carga} kg | Reps: ${ex.repeticoes}'),
            onTap: () => _mostrarDialogoProgresso(ex),
          ),
        ),
      ),
    );
  }

  void _mostrarDialogoProgresso(Exercicio ex) {
    final cargaController = TextEditingController(text: ex.carga.toString());
    final repsController = TextEditingController(text: ex.repeticoes.toString());
    final seriesController = TextEditingController(text: ex.series.toString());
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: theme.listTileTheme.tileColor,
        title: Text('Registrar Progresso', style: theme.textTheme.titleMedium),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: seriesController,
              keyboardType: TextInputType.number,
              style: theme.textTheme.bodyMedium,
              decoration: InputDecoration(
                labelText: 'Séries',
                labelStyle: TextStyle(color: theme.primaryColor),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: theme.primaryColor),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: theme.primaryColor, width: 2),
                ),
              ),
            ),
            TextField(
              controller: cargaController,
              keyboardType: TextInputType.number,
              style: theme.textTheme.bodyMedium,
              decoration: InputDecoration(
                labelText: 'Carga (kg)',
                labelStyle: TextStyle(color: theme.primaryColor),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: theme.primaryColor),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: theme.primaryColor, width: 2),
                ),
              ),
            ),
            TextField(
              controller: repsController,
              keyboardType: TextInputType.number,
              style: theme.textTheme.bodyMedium,
              decoration: InputDecoration(
                labelText: 'Repetições',
                labelStyle: TextStyle(color: theme.primaryColor),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: theme.primaryColor),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: theme.primaryColor, width: 2),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              final series = int.tryParse(seriesController.text) ?? 0;
              final carga = int.tryParse(cargaController.text) ?? 0;
              final reps = int.tryParse(repsController.text) ?? 0;
              atualizarProgresso(ex, carga, reps, series);
              Navigator.pop(context);
            },
            child: Text('Salvar', style: TextStyle(color: theme.primaryColor)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Treino ${widget.treino.nome}')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nomeExController,
              style: Theme.of(context).textTheme.bodyMedium,
              decoration: const InputDecoration(
                labelText: 'Nome do Exercício',
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                if (_nomeExController.text.isNotEmpty) {
                  setState(() {
                    adicionarExercicio(_nomeExController.text);
                  });
                }
              },
              child: const Text('Adicionar Exercício'),
            ),
            const Divider(color: Colors.deepPurpleAccent),
            Expanded(
              child: AnimatedList(
                key: _listKey,
                initialItemCount: exercicios.length,
                itemBuilder: _buildItem,
              ),
            ),
          ],
        ),
      ),
    );
  }
}