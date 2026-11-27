
import 'package:flutter/material.dart';

import '../services/estoque_service.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class MovimentacoesScreen extends StatefulWidget {
  const MovimentacoesScreen({
    super.key,
    this.funcionario = 'Funcionário',
  });

  final String funcionario;

  @override
  State<MovimentacoesScreen> createState() =>
      _MovimentacoesScreenState();
}

class _MovimentacoesScreenState extends State<MovimentacoesScreen> {
  static const Color vermelho = Color(0xFFE30613);

  final EstoqueService service = EstoqueService.instancia;

  final quantidadeController = TextEditingController();
  final pesquisaController = TextEditingController();

  String tipoMovimentacao = 'Entrada';
  String? materialSelecionado;

  String filtroHistorico = 'Todas';
  String pesquisaHistorico = '';

  DateTime? dataInicial;
  DateTime? dataFinal;

  List<Map<String, dynamic>> historico = [];
  bool carregandoHistorico = true;

  bool registrando = false;

  @override
  void initState() {
    super.initState();
    carregarHistorico();
  }

  // Carregar histórico diretamente da API
  Future<void> carregarHistorico() async {
    try {
      final lista = await service.carregarMovimentacoes();

      if (!mounted) return;

      setState(() {
        historico = lista;
        carregandoHistorico = false;
      });
    } catch (e) {
      debugPrint('Erro ao carregar histórico: $e');

      if (!mounted) return;

      setState(() {
        carregandoHistorico = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Erro ao carregar histórico de movimentações.',
          ),
        ),
      );
    }
  }

  // Registrar movimentação no backend
  Future<void> registrarMovimentacao() async {
    if (registrando) return;

    final quantidade = int.tryParse(quantidadeController.text);

    if (materialSelecionado == null ||
        quantidade == null ||
        quantidade <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Selecione um material e informe a quantidade.',
          ),
        ),
      );
      return;
    }

    final material = service.buscarMaterial(materialSelecionado!);

    if (material == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Material não encontrado no estoque.'),
        ),
      );
      return;
    }

    setState(() {
      registrando = true;
    });

    bool sucesso = false;

    try {
      if (tipoMovimentacao == 'Entrada') {
        sucesso = await service.registrarEntrada(
          material.id,
          quantidade,
          funcionario: widget.funcionario,
        );
      } else {
        sucesso = await service.registrarSaida(
          material.id,
          quantidade,
          funcionario: widget.funcionario,
        );
      }

      if (!mounted) return;

      if (!sucesso) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível realizar a movimentação. '
              'Verifique o saldo.',
            ),
          ),
        );
        return;
      }

      setState(() {
        materialSelecionado = null;
        quantidadeController.clear();
      });

      await carregarHistorico();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Movimentação registrada com sucesso!',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      debugPrint('Erro ao registrar movimentação: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro ao registrar movimentação.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          registrando = false;
        });
      }
    }
  }

  // Indicador de resumo
  Widget indicadorResumo(
    String titulo,
    int valor,
    IconData icone,
    Color cor,
  ) {
    return Card(
      color: Colors.white,
      child: SizedBox(
        width: 145,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icone, color: cor, size: 28),
              const SizedBox(height: 10),
              Text(
                titulo,
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 5),
              Text(
                valor.toString(),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: cor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Histórico filtrado
  List<Map<String, dynamic>> get historicoFiltrado {
    return historico.where((movimentacao) {
      final tipo = movimentacao['tipo'].toString();

      final correspondeTipo = filtroHistorico == 'Todas' ||
          tipo == filtroHistorico;

      final material =
          movimentacao['material'].toString().toLowerCase();

      final funcionario =
          movimentacao['funcionario'].toString().toLowerCase();

      final data = movimentacao['data'].toString().toLowerCase();

      final tipoTexto = tipo.toLowerCase();

      final pesquisa = pesquisaHistorico.toLowerCase();

      final correspondePesquisa =
          material.contains(pesquisa) ||
          funcionario.contains(pesquisa) ||
          data.contains(pesquisa) ||
          tipoTexto.contains(pesquisa);

      return correspondeTipo && correspondePesquisa;
    }).toList();
  }

  // Total de entradas
  int get totalEntradas {
    return historico
        .where((m) => m['tipo'] == 'Entrada')
        .fold<int>(
          0,
          (total, m) =>
              total +
              (int.tryParse(m['quantidade'].toString()) ?? 0),
        );
  }

  // Total de saídas
  int get totalSaidas {
    return historico
        .where((m) => m['tipo'] == 'Saída')
        .fold<int>(
          0,
          (total, m) =>
              total +
              (int.tryParse(m['quantidade'].toString()) ?? 0),
        );
  }

  int get totalMovimentacoes => historico.length;

  // Movimentações dentro do período selecionado
  List<Map<String, dynamic>> get movimentacoesPeriodo {
    return historico.where((movimentacao) {
      final dataTexto = movimentacao['dataISO'];

      if (dataTexto == null) return false;

      final data = DateTime.tryParse(dataTexto.toString());

      if (data == null) return false;

      if (dataInicial != null) {
        final inicio = DateTime(
          dataInicial!.year,
          dataInicial!.month,
          dataInicial!.day,
        );

        if (data.isBefore(inicio)) return false;
      }

      if (dataFinal != null) {
        final fim = DateTime(
          dataFinal!.year,
          dataFinal!.month,
          dataFinal!.day,
          23,
          59,
          59,
        );

        if (data.isAfter(fim)) return false;
      }

      return true;
    }).toList();
  }

  int get entradasPeriodo {
    return movimentacoesPeriodo
        .where((m) => m['tipo'] == 'Entrada')
        .fold<int>(
          0,
          (total, m) =>
              total +
              (int.tryParse(m['quantidade'].toString()) ?? 0),
        );
  }

  int get saidasPeriodo {
    return movimentacoesPeriodo
        .where((m) => m['tipo'] == 'Saída')
        .fold<int>(
          0,
          (total, m) =>
              total +
              (int.tryParse(m['quantidade'].toString()) ?? 0),
        );
  }

  int get quantidadeMovimentacoesPeriodo =>
      movimentacoesPeriodo.length;

  // Selecionar datas
  Future<void> selecionarData(bool inicial) async {
    final hoje = DateTime.now();

    final dataSelecionada = await showDatePicker(
      context: context,
      initialDate: inicial
          ? dataInicial ?? hoje
          : dataFinal ?? dataInicial ?? hoje,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: inicial
          ? 'Selecione a data inicial'
          : 'Selecione a data final',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
    );

    if (dataSelecionada == null || !mounted) return;

    setState(() {
      if (inicial) {
        dataInicial = dataSelecionada;

        if (dataFinal != null &&
            dataFinal!.isBefore(dataInicial!)) {
          dataFinal = null;
        }
      } else {
        dataFinal = dataSelecionada;
      }
    });
  }

  // Gerar relatório PDF
  Future<void> gerarRelatorioPDF() async {
    if (dataInicial == null || dataFinal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Selecione a data inicial e a data final.',
          ),
        ),
      );
      return;
    }

    final movimentacoes = movimentacoesPeriodo;
    final pdf = pw.Document();

    final periodo =
        '${dataInicial!.day.toString().padLeft(2, '0')}/'
        '${dataInicial!.month.toString().padLeft(2, '0')}/'
        '${dataInicial!.year} até '
        '${dataFinal!.day.toString().padLeft(2, '0')}/'
        '${dataFinal!.month.toString().padLeft(2, '0')}/'
        '${dataFinal!.year}';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'SENAI - RELATÓRIO DE ESTOQUE',
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.Text('Período: $periodo'),
          pw.SizedBox(height: 15),
          pw.Text('Total de entradas: $entradasPeriodo'),
          pw.Text('Total de saídas: $saidasPeriodo'),
          pw.Text(
            'Movimentações realizadas: '
            '$quantidadeMovimentacoesPeriodo',
          ),
          pw.SizedBox(height: 20),
          pw.Text(
            'Histórico de movimentações',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 10),
          if (movimentacoes.isEmpty)
            pw.Text(
              'Nenhuma movimentação encontrada no período.',
            )
          else
            pw.TableHelper.fromTextArray(
              headers: [
                'Tipo',
                'Material',
                'Quantidade',
                'Funcionário',
                'Data',
              ],
              data: movimentacoes.map((m) {
                return [
                  m['tipo'].toString(),
                  m['material'].toString(),
                  m['quantidade'].toString(),
                  m['funcionario'].toString(),
                  m['data'].toString(),
                ];
              }).toList(),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.grey300,
              ),
              cellStyle: const pw.TextStyle(fontSize: 9),
            ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  // Filtro do histórico
  Widget filtroBotao(String filtro) {
    final selecionado = filtroHistorico == filtro;

    return ChoiceChip(
      label: Text(filtro),
      selected: selecionado,
      selectedColor: vermelho,
      labelStyle: TextStyle(
        color: selecionado ? Colors.white : Colors.black,
        fontWeight: FontWeight.bold,
      ),
      onSelected: (valor) {
        setState(() {
          filtroHistorico = filtro;
        });
      },
    );
  }

  @override
  void dispose() {
    quantidadeController.dispose();
    pesquisaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: service,
      builder: (context, child) {
        final materiais = service.materiais;

        final materialAtual = materiais.any(
          (material) => material.id == materialSelecionado,
        );

        final movimentacoesExibidas = historicoFiltrado;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            title: const Text('MOVIMENTAÇÕES'),
            centerTitle: true,
            backgroundColor: vermelho,
            foregroundColor: Colors.white,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Registrar movimentação',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Tipo de movimentação',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  initialValue: tipoMovimentacao,
                  decoration: const InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Entrada',
                      child: Text('Entrada de material'),
                    ),
                    DropdownMenuItem(
                      value: 'Saída',
                      child: Text('Saída de material'),
                    ),
                  ],
                  onChanged: (valor) {
                    if (valor != null) {
                      setState(() {
                        tipoMovimentacao = valor;
                      });
                    }
                  },
                ),

                const SizedBox(height: 18),

                const Text(
                  'Nome do material',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  initialValue:
                      materialAtual ? materialSelecionado : null,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    hintText: 'Selecione um material',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(),
                  ),
                  items: materiais.map((material) {
                    return DropdownMenuItem<String>(
                      value: material.id,
                      child: Text(
                        '${material.nome} (${material.quantidade} un.)',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (valor) {
                    setState(() {
                      materialSelecionado = valor;
                    });
                  },
                ),

                if (materiais.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Cadastre materiais na tela Estoque primeiro.',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),

                const SizedBox(height: 18),

                const Text(
                  'Quantidade',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                TextField(
                  controller: quantidadeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: 'Digite a quantidade',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: registrando
                        ? null
                        : registrarMovimentacao,
                    icon: registrando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check),
                    label: Text(
                      registrando
                          ? 'REGISTRANDO...'
                          : 'CONFIRMAR MOVIMENTAÇÃO',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: vermelho,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                const Text(
                  'Resumo das movimentações',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    indicadorResumo(
                      'Total de entradas',
                      totalEntradas,
                      Icons.add_circle,
                      Colors.green,
                    ),
                    indicadorResumo(
                      'Total de saídas',
                      totalSaidas,
                      Icons.remove_circle,
                      vermelho,
                    ),
                    indicadorResumo(
                      'Movimentações',
                      totalMovimentacoes,
                      Icons.swap_horiz,
                      Colors.blue,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                const Text(
                  'Relatório por período',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => selecionarData(true),
                      icon: const Icon(Icons.calendar_month),
                      label: Text(
                        dataInicial == null
                            ? 'Data inicial'
                            : '${dataInicial!.day.toString().padLeft(2, '0')}/'
                              '${dataInicial!.month.toString().padLeft(2, '0')}/'
                              '${dataInicial!.year}',
                      ),
                    ),

                    OutlinedButton.icon(
                      onPressed: () => selecionarData(false),
                      icon: const Icon(Icons.calendar_month),
                      label: Text(
                        dataFinal == null
                            ? 'Data final'
                            : '${dataFinal!.day.toString().padLeft(2, '0')}/'
                              '${dataFinal!.month.toString().padLeft(2, '0')}/'
                              '${dataFinal!.year}',
                      ),
                    ),

                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          dataInicial = null;
                          dataFinal = null;
                        });
                      },
                      icon: const Icon(Icons.clear),
                      label: const Text('Limpar datas'),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                if (dataInicial != null || dataFinal != null) ...[
                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      indicadorResumo(
                        'Entradas no período',
                        entradasPeriodo,
                        Icons.add_circle,
                        Colors.green,
                      ),
                      indicadorResumo(
                        'Saídas no período',
                        saidasPeriodo,
                        Icons.remove_circle,
                        vermelho,
                      ),
                      indicadorResumo(
                        'Operações no período',
                        quantidadeMovimentacoesPeriodo,
                        Icons.swap_horiz,
                        Colors.blue,
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed:
                        dataInicial != null && dataFinal != null
                            ? gerarRelatorioPDF
                            : null,
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text(
                      'EXPORTAR RELATÓRIO EM PDF',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: vermelho,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          Colors.grey.shade300,
                      disabledForegroundColor:
                          Colors.grey.shade600,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Histórico de movimentações',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: pesquisaController,
                  onChanged: (valor) {
                    setState(() {
                      pesquisaHistorico = valor;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Pesquisar movimentação...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: pesquisaHistorico.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              pesquisaController.clear();
                              setState(() {
                                pesquisaHistorico = '';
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

                Wrap(
                  spacing: 8,
                  children: [
                    filtroBotao('Todas'),
                    filtroBotao('Entrada'),
                    filtroBotao('Saída'),
                  ],
                ),

                const SizedBox(height: 16),

                if (carregandoHistorico)
                  const Center(
                    child: CircularProgressIndicator(),
                  )
                else if (movimentacoesExibidas.isEmpty)
                  Card(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          historico.isEmpty
                              ? 'Nenhuma movimentação registrada.'
                              : 'Nenhuma movimentação encontrada.',
                        ),
                      ),
                    ),
                  )
                else
                  ...movimentacoesExibidas.map((movimentacao) {
                    final entrada =
                        movimentacao['tipo'] == 'Entrada';

                    return Card(
                      color: Colors.white,
                      child: ListTile(
                        leading: Icon(
                          entrada
                              ? Icons.add_circle
                              : Icons.remove_circle,
                          color: entrada ? Colors.green : vermelho,
                        ),
                        title: Text(
                          '${movimentacao['tipo']} - '
                          '${movimentacao['material']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          'Quantidade: ${movimentacao['quantidade']}\n'
                          'Funcionário: ${movimentacao['funcionario']}\n'
                          'Data: ${movimentacao['data']}',
                        ),
                        isThreeLine: true,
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

