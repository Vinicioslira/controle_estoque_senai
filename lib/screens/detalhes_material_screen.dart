
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/material.dart';

class DetalhesMaterialScreen extends StatelessWidget {
  final MaterialEstoque material;

  const DetalhesMaterialScreen({
    super.key,
    required this.material,
  });

  static const Color vermelho = Color(0xFFE30613);
  static const Color fundo = Color(0xFFF5F5F5);

  Future<List<Map<String, dynamic>>> carregarHistorico() async {
    final prefs = await SharedPreferences.getInstance();

    final dados = prefs.getString('historico_movimentacoes');

    if (dados == null) {
      return [];
    }

    final List<dynamic> lista = jsonDecode(dados);

    return lista
        .map((item) => Map<String, dynamic>.from(item))
        .where((movimentacao) {
      if (movimentacao['materialId'] != null) {
        return movimentacao['materialId'] == material.id;
      }

      return movimentacao['material'] == material.nome;
    }).toList();
  }

  Color get corSituacao {
    if (material.semEstoque) {
      return Colors.red;
    } else if (material.estoqueBaixo) {
      return Colors.orange;
    }

    return Colors.green;
  }

  String get textoSituacao {
    if (material.semEstoque) {
      return 'Sem estoque';
    } else if (material.estoqueBaixo) {
      return 'Estoque baixo';
    }

    return 'Estoque normal';
  }

  IconData get iconeSituacao {
    if (material.semEstoque) {
      return Icons.cancel;
    } else if (material.estoqueBaixo) {
      return Icons.warning_amber;
    }

    return Icons.check_circle;
  }

  Widget construirIndicador({
    required String titulo,
    required String quantidade,
    required IconData icone,
    required Color cor,
  }) {
    return Expanded(
      child: Card(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Icon(
                icone,
                color: cor,
                size: 32,
              ),
              const SizedBox(height: 12),
              Text(
                quantidade,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      appBar: AppBar(
        title: const Text(
          'Detalhes do Material',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: vermelho,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: vermelho.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.inventory_2,
                        color: vermelho,
                        size: 35,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'MATERIAL CADASTRADO',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            material.nome,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'Informações do estoque',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                construirIndicador(
                  titulo: 'Quantidade atual',
                  quantidade: '${material.quantidade}',
                  icone: Icons.inventory,
                  cor: vermelho,
                ),
                construirIndicador(
                  titulo: 'Quantidade mínima',
                  quantidade: '${material.quantidadeMinima}',
                  icone: Icons.flag,
                  cor: Colors.orange,
                ),
              ],
            ),

            const SizedBox(height: 10),

            Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Icon(
                  iconeSituacao,
                  color: corSituacao,
                  size: 35,
                ),
                title: const Text(
                  'Situação atual',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    textoSituacao,
                    style: TextStyle(
                      color: corSituacao,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            const Text(
              'Histórico de movimentações',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: carregarHistorico(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: vermelho,
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Center(
                      child: Text(
                        'Erro ao carregar o histórico.',
                      ),
                    );
                  }

                  final movimentacoes = snapshot.data ?? [];

                  if (movimentacoes.isEmpty) {
                    return Card(
                      color: Colors.white,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.history,
                                size: 45,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Nenhuma movimentação registrada.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: movimentacoes.length,
                    itemBuilder: (context, index) {
                      final movimentacao = movimentacoes[index];
                      final entrada =
                          movimentacao['tipo'] == 'Entrada';

                      return Card(
                        color: Colors.white,
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: CircleAvatar(
                            backgroundColor: entrada
                                ? Colors.green.withValues(alpha: 0.12)
                                : Colors.red.withValues(alpha: 0.12),
                            child: Icon(
                              entrada
                                  ? Icons.arrow_downward
                                  : Icons.arrow_upward,
                              color: entrada
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                          title: Text(
                            '${movimentacao['tipo']} - '
                            '${movimentacao['quantidade']} unidades',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'Funcionário: '
                              '${movimentacao['funcionario']}\n'
                              'Data: ${movimentacao['data']}',
                            ),
                          ),
                        ),
                      );
                    },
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
