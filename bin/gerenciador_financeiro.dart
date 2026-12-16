import 'dart:io';
import 'package:gerenciador_financeiro/gerenciador_financeiro.dart';

Future<void> main() async {
  final gerenciador = GerenciadorFinanceiro();
  var continuar = true;

  print('================================');
  print('    MEU GERENCIADOR FINANCEIRO');
  print(' Bem-vinda! Organize suas contas.');
  print('================================');

  while (continuar) {
    print('\n1 - Cadastrar movimentação');
    print('2 - Consultar movimentações');
    print('3 - Filtrar movimentações');
    print('4 - Remover movimentação');
    print('5 - Resumo financeiro');
    print('0 - Sair');
    stdout.write('Escolha uma opção: ');

    final opcao = stdin.readLineSync();

    switch (opcao) {
      case '1':
        cadastrar(gerenciador);
        break;
      case '2':
        mostrar(gerenciador.movimentacoes);
        break;
      case '3':
        filtrar(gerenciador);
        break;
      case '4':
        remover(gerenciador);
        break;
      case '5':
        await resumo(gerenciador);
        break;
      case '0':
        continuar = false;
        print('Até logo!');
        break;
      default:
        print('Opção inválida. Tente novamente.');
    }
  }
}

void cadastrar(GerenciadorFinanceiro gerenciador) {
  try {
    stdout.write('Descrição: ');
    final descricao = stdin.readLineSync() ?? '';

    stdout.write('Valor em reais: ');
    final entrada =
        (stdin.readLineSync() ?? '').trim().replaceAll(',', '.');
    final valor = double.tryParse(entrada);

    if (valor == null) {
      throw FormatException('Digite um valor numérico.');
    }

    stdout.write('Tipo (R para receita ou D para despesa): ');
    final escolha = (stdin.readLineSync() ?? '').trim().toLowerCase();

    String tipo;
    if (escolha == 'r') {
      tipo = 'Receita';
    } else if (escolha == 'd') {
      tipo = 'Despesa';
    } else {
      throw FormatException('Escolha R ou D.');
    }

    stdout.write('Categoria: ');
    final categoria = stdin.readLineSync() ?? '';

    gerenciador.cadastrar(
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );

    print('Movimentação cadastrada!');
  } catch (erro) {
    print('Não foi possível cadastrar: $erro');
  }
}

void mostrar(List<Movimentacao> lista) {
  if (lista.isEmpty) {
    print('Nenhuma movimentação encontrada.');
    return;
  }

  print('\n--- MOVIMENTAÇÕES ---');
  for (final item in lista) {
    print(
      'ID: ${item.id} | ${item.tipo} | ${item.descricao} | '
      '${moeda(item.valor)} | Categoria: ${item.categoria}',
    );
  }
}

void filtrar(GerenciadorFinanceiro gerenciador) {
  print('\n1 - Por tipo');
  print('2 - Por categoria');
  stdout.write('Escolha: ');
  final escolha = stdin.readLineSync();

  if (escolha == '1') {
    stdout.write('R para receita ou D para despesa: ');
    final tipo = (stdin.readLineSync() ?? '').trim().toLowerCase();

    if (tipo != 'r' && tipo != 'd') {
      print('Tipo inválido.');
      return;
    }

    mostrar(
      gerenciador.filtrar(tipo: tipo == 'r' ? 'Receita' : 'Despesa'),
    );
  } else if (escolha == '2') {
    stdout.write('Categoria: ');
    final categoria = (stdin.readLineSync() ?? '').trim();
    mostrar(gerenciador.filtrar(categoria: categoria));
  } else {
    print('Opção inválida.');
  }
}

void remover(GerenciadorFinanceiro gerenciador) {
  stdout.write('ID da movimentação: ');
  final id = int.tryParse((stdin.readLineSync() ?? '').trim());

  if (id == null) {
    print('ID inválido.');
    return;
  }

  if (gerenciador.remover(id)) {
    print('Movimentação removida.');
  } else {
    print('ID não encontrado.');
  }
}

Future<void> resumo(GerenciadorFinanceiro gerenciador) async {
  print('Carregando resumo financeiro...');
  await gerenciador.simularCarregamentoResumo();

  print('\n--- RESUMO FINANCEIRO ---');
  print('Receitas: ${moeda(gerenciador.totalReceitas)}');
  print('Despesas: ${moeda(gerenciador.totalDespesas)}');
  print('Saldo: ${moeda(gerenciador.saldo)}');

  print('\nGastos por categoria');
  final gastos = gerenciador.gastosPorCategoria;

  if (gastos.isEmpty) {
    print('Nenhuma despesa cadastrada.');
  } else {
    for (final item in gastos.entries) {
      print('${item.key}: ${moeda(item.value)}');
    }
  }
}

String moeda(double valor) {
  return 'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
}