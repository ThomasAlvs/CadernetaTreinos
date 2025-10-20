import 'exercicio.dart';

class Treino {
  String nome;
  List<Exercicio> exercicios;

  Treino({
    required this.nome,
    this.exercicios = const [],
  });
}
