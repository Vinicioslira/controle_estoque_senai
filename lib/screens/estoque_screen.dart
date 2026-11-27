
import 'package:flutter/material.dart';

import '../services/estoque_service.dart';
import '../models/material.dart';
import 'detalhes_material_screen.dart';

class EstoqueScreen extends StatefulWidget {
  const EstoqueScreen({super.key});

  @override
  State<EstoqueScreen> createState() => _EstoqueScreenState();
}

class _EstoqueScreenState extends State<EstoqueScreen> {
  static const Color vermelho = Color(0xFFE30613);

  final EstoqueService service = EstoqueService.instancia;

  final nomeController = TextEditingController();
  final quantidadeController = TextEditingController();
  final minimoController = TextEditingController();
  final pesquisaController = TextEditingController();

  String pesquisa = '';

  late Future<Map<String, int>> resumoFuture;

  @override
  void initState() {
    super.initState();
    resumoFuture = carregarResumoMovimentacoes();
    service.addListener(atualizarResumo);
  }

  // Agora o resumo é carregado diretamente da API Spring Boot.
  Future<Map<String, int>> carregarResumoMovimentacoes() async {
    final lista = await service.carregarMovimentacoes();

    int entradas = 0;
    int saidas = 0;

    for (final item in lista) {
      final quantidade =
          int.tryParse(item['quantidade']?.toString() ?? '') ?? 0;

      if (item['tipo'] == 'Entrada') {
        entradas += quantidade;
      } else if (item['tipo'] == 'Saída') {
        saidas += quantidade;
      }
    }

    return {
      'entradas': entradas,
      'saidas': saidas,
    };
  }

  void atualizarResumo() {
    if (!mounted) return;

    setState(() {
      resumoFuture = carregarResumoMovimentacoes();
    });
  }

  void mostrarMensagem(String mensagem, {bool erro = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: erro ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    service.removeListener(atualizarResumo);

    nomeController.dispose();
    quantidadeController.dispose();
    minimoController.dispose();
    pesquisaController.dispose();

    super.dispose();
  }

  void confirmarExclusao(MaterialEstoque material) {
    showDialog(
      context: context,
      builder: (contexto) {
        return AlertDialog(
          title: const Text('Excluir material'),
          content: Text(
            'Tem certeza que deseja excluir "${material.nome}" do estoque?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(contexto);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                try {
                  final sucesso =
                      await service.excluirMaterial(material.id);

                  if (!mounted || !contexto.mounted) return;

                  if (sucesso) {
                    Navigator.pop(contexto);
                    mostrarMensagem('Material excluído com sucesso!');
                  } else {
                    mostrarMensagem(
                      'Não foi possível excluir o material.',
                      erro: true,
                    );
                  }
                } catch (e) {
                  if (!mounted || !contexto.mounted) return;

                  mostrarMensagem(
                    'Erro ao excluir. Verifique a conexão com o servidor.',
                    erro: true,
                  );
                }
              },
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
  }

  void editarMaterial(MaterialEstoque material) {
    nomeController.text = material.nome;
    minimoController.text = material.quantidadeMinima.toString();

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (contexto) {
        return AlertDialog(
          title: const Text('Editar material'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nomeController,
                  decoration: const InputDecoration(
                    labelText: 'Nome do material',
                    border: OutlineInputBorder(),
                  ),
                  validator: (valor) {
                    if (valor == null || valor.trim().isEmpty) {
                      return 'Informe o nome do material';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: minimoController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Quantidade mínima',
                    border: OutlineInputBorder(),
                  ),
                  validator: (valor) {
                    final numero = int.tryParse(valor ?? '');

                    if (numero == null || numero < 0) {
                      return 'Informe uma quantidade válida';
                    }

                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(contexto);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                try {
                  final sucesso = await service.editarMaterial(
                    id: material.id,
                    nome: nomeController.text.trim(),
                    quantidadeMinima:
                        int.parse(minimoController.text),
                  );

                  if (!mounted || !contexto.mounted) return;

                  if (sucesso) {
                    Navigator.pop(contexto);
                    mostrarMensagem(
                      'Material atualizado com sucesso!',
                    );
                  } else {
                    mostrarMensagem(
                      'Não foi possível atualizar o material.',
                      erro: true,
                    );
                  }
                } catch (e) {
                  if (!mounted || !contexto.mounted) return;

                  mostrarMensagem(
                    'Erro ao atualizar. Verifique a conexão com o servidor.',
                    erro: true,
                  );
                }
              },
              child: const Text('Salvar alterações'),
            ),
          ],
        );
      },
    );
  }

  Future<void> cadastrarMaterial() async {
    final formKey = GlobalKey<FormState>();

    final resultado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        bool cadastrando = false;

        return StatefulBuilder(
          builder: (contexto, atualizarDialogo) {
            return AlertDialog(
              title: const Text('Cadastrar material'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nomeController,
                        decoration: const InputDecoration(
                          labelText: 'Nome do material',
                          hintText: 'Ex.: Papel A4',
                        ),
                        validator: (valor) {
                          if (valor == null || valor.trim().isEmpty) {
                            return 'Informe o nome do material';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: quantidadeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Quantidade inicial',
                        ),
                        validator: (valor) {
                          final numero = int.tryParse(valor ?? '');

                          if (numero == null || numero < 0) {
                            return 'Informe uma quantidade válida';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: minimoController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Quantidade mínima',
                        ),
                        validator: (valor) {
                          final numero = int.tryParse(valor ?? '');

                          if (numero == null || numero < 0) {
                            return 'Informe um mínimo válido';
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: cadastrando
                      ? null
                      : () {
                          Navigator.pop(dialogContext, false);
                        },
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: vermelho,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: cadastrando
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          atualizarDialogo(() {
                            cadastrando = true;
                          });

                          try {
                            await service.cadastrarMaterial(
                              nome: nomeController.text.trim(),
                              quantidade:
                                  int.parse(quantidadeController.text),
                              quantidadeMinima:
                                  int.parse(minimoController.text),
                            );

                            if (!dialogContext.mounted) return;

                            Navigator.pop(dialogContext, true);
                          } catch (e) {
                            if (!mounted || !dialogContext.mounted) return;

                           atualizarDialogo(() {
                          cadastrando = false;
                           });
                             ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Erro ao cadastrar. Verifique se o servidor está ligado.',
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  child: cadastrando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Cadastrar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted) return;

    if (resultado == true) {
      nomeController.clear();
      quantidadeController.clear();
      minimoController.clear();

      mostrarMensagem('Material cadastrado com sucesso!');
    }
  }

  Color corStatus(MaterialEstoque material) {
    if (material.semEstoque) {
      return Colors.red;
    } else if (material.estoqueBaixo) {
      return Colors.orange;
    }

    return Colors.green;
  }

  String textoStatus(MaterialEstoque material) {
    if (material.semEstoque) {
      return 'Sem estoque';
    } else if (material.estoqueBaixo) {
      return 'Estoque baixo';
    }

    return 'Estoque normal';
  }

  Widget graficoMovimentacoes() {
    return FutureBuilder<Map<String, int>>(
      future: resumoFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(
                    Icons.cloud_off,
                    color: Colors.red,
                    size: 35,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Não foi possível carregar as movimentações.',
                    textAlign: TextAlign.center,
                  ),
                  TextButton.icon(
                    onPressed: atualizarResumo,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
          );
        }

        final entradas = snapshot.data?['entradas'] ?? 0;
        final saidas = snapshot.data?['saidas'] ?? 0;

        final maiorValor = entradas > saidas ? entradas : saidas;

        return Card(
          color: Colors.white,
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Entradas x Saídas',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Atualizar gráfico',
                      onPressed: atualizarResumo,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Quantidade total de materiais movimentados',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 24),
                _barraMovimentacao(
                  titulo: 'Entradas',
                  quantidade: entradas,
                  cor: Colors.green,
                  maiorValor: maiorValor,
                ),
                const SizedBox(height: 22),
                _barraMovimentacao(
                  titulo: 'Saídas',
                  quantidade: saidas,
                  cor: vermelho,
                  maiorValor: maiorValor,
                ),
                const SizedBox(height: 18),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total movimentado',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${entradas + saidas} unidades',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _barraMovimentacao({
    required String titulo,
    required int quantidade,
    required Color cor,
    required int maiorValor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              titulo,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$quantidade unidades',
              style: TextStyle(
                color: cor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: maiorValor == 0 ? 0 : quantidade / maiorValor,
            minHeight: 15,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(cor),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: service,
      builder: (context, child) {
        final materiais = service.materiais.where((material) {
          return material.nome.toLowerCase().contains(
                pesquisa.toLowerCase(),
              );
        }).toList();

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            backgroundColor: vermelho,
            foregroundColor: Colors.white,
            title: const Text(
              'CONTROLE DE ESTOQUE SENAI',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Painel do Estoque',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    IndicadorEstoque(
                      titulo: 'Total de materiais',
                      quantidade: '${service.totalMateriais}',
                      icone: Icons.inventory_2,
                    ),
                    IndicadorEstoque(
                      titulo: 'Estoque baixo',
                      quantidade:
                          '${service.materiaisComEstoqueBaixo}',
                      icone: Icons.warning_amber,
                    ),
                    IndicadorEstoque(
                      titulo: 'Sem estoque',
                      quantidade: '${service.materiaisSemEstoque}',
                      icone: Icons.remove_shopping_cart,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Resumo das movimentações',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                graficoMovimentacoes(),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Materiais cadastrados',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: cadastrarMaterial,
                      icon: const Icon(Icons.add),
                      label: const Text('Adicionar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: vermelho,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: pesquisaController,
                  onChanged: (valor) {
                    setState(() {
                      pesquisa = valor;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Pesquisar material...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: pesquisa.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              pesquisaController.clear();
                              setState(() {
                                pesquisa = '';
                              });
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (materiais.isEmpty)
                  Card(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          service.materiais.isEmpty
                              ? 'Nenhum material cadastrado.'
                              : 'Nenhum material encontrado.',
                        ),
                      ),
                    ),
                  )
                else
                  ...materiais.map((material) {
                    return Card(
                      color: Colors.white,
                      child: ListTile(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  DetalhesMaterialScreen(
                                material: material,
                              ),
                            ),
                          );
                        },
                        leading: const Icon(
                          Icons.inventory_2,
                          color: vermelho,
                        ),
                        title: Text(
                          material.nome,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          textoStatus(material),
                          style: TextStyle(
                            color: corStatus(material),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${material.quantidade} un.',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.blue,
                              ),
                              tooltip: 'Editar material',
                              onPressed: () {
                                editarMaterial(material);
                              },
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              tooltip: 'Excluir material',
                              onPressed: () {
                                confirmarExclusao(material);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }
}

class IndicadorEstoque extends StatelessWidget {
  final String titulo;
  final String quantidade;
  final IconData icone;

  const IndicadorEstoque({
    super.key,
    required this.titulo,
    required this.quantidade,
    required this.icone,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 175,
      child: Card(
        color: Colors.white,
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icone,
                color: const Color(0xFFE30613),
                size: 30,
              ),
              const SizedBox(height: 12),
              Text(
                quantidade,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(titulo),
            ],
          ),
        ),
      ),
    );
  }
}
