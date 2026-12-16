
class Movimentacao {
  final int id;
  final String descricao;
  final double valor;
  final String tipo;
  final String categoria;

  Movimentacao(this.id, this.descricao, this.valor, this.tipo, this.categoria);
}

class GerenciadorFinanceiro {
  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

  List<Movimentacao> get movimentacoes =>
      List.unmodifiable(_movimentacoes);

  void cadastrar({
    required String descricao,
    required double valor,
    required String tipo,
    required String categoria,
  }) {
    if (descricao.trim().isEmpty || categoria.trim().isEmpty) {
      throw Exception('Descrição e categoria não podem ficar vazias.');
    }

    if (!valor.isFinite || valor <= 0) {
      throw Exception('O valor precisa ser positivo e válido.');
    }

    _movimentacoes.add(
      Movimentacao(
        _proximoId,
        descricao.trim(),
        valor,
        tipo,
        categoria.trim(),
      ),
    );

    _proximoId++;
  }

  bool remover(int id) {
    final indice = _movimentacoes.indexWhere((item) => item.id == id);

    if (indice == -1) {
      return false;
    }

    _movimentacoes.removeAt(indice);
    return true;
  }

  List<Movimentacao> filtrar({String? tipo, String? categoria}) {
    return _movimentacoes.where((item) {
      final tipoCorresponde =
          tipo == null || item.tipo.toLowerCase() == tipo.toLowerCase();
      final categoriaCorresponde = categoria == null ||
          item.categoria.toLowerCase() == categoria.toLowerCase();

      return tipoCorresponde && categoriaCorresponde;
    }).toList();
  }

  double get totalReceitas => _movimentacoes
      .where((item) => item.tipo.toLowerCase() == 'receita')
      .fold(0.0, (total, item) => total + item.valor);

  double get totalDespesas => _movimentacoes
      .where((item) => item.tipo.toLowerCase() == 'despesa')
      .fold(0.0, (total, item) => total + item.valor);

  double get saldo => totalReceitas - totalDespesas;

  Map<String, double> get gastosPorCategoria {
    final totais = <String, double>{};

    for (final item in _movimentacoes) {
      if (item.tipo.toLowerCase() == 'despesa') {
        totais[item.categoria] =
            (totais[item.categoria] ?? 0) + item.valor;
      }
    }

    return totais;
  }

  Future<void> simularCarregamentoResumo() async {
    await Future.delayed(const Duration(seconds: 1));
  }
}