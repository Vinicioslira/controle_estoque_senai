
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/material.dart';

class EstoqueService extends ChangeNotifier {
  static final EstoqueService instancia = EstoqueService();

  final List<MaterialEstoque> materiais = [];

  bool carregado = false;

  // Carregar materiais da API
  Future<void> carregarMateriais() async {
    if (carregado) return;

    try {
      final resposta = await http.get(
        Uri.parse(ApiConfig.materiais),
      );

      if (resposta.statusCode == 200) {
        final List<dynamic> lista = jsonDecode(resposta.body);

        materiais.clear();

        for (final item in lista) {
          materiais.add(
            MaterialEstoque.fromJson(
              Map<String, dynamic>.from(item),
            ),
          );
        }

        carregado = true;
        notifyListeners();
      } else {
        throw Exception(
          'Erro ao carregar materiais: ${resposta.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('Erro ao conectar com a API: $e');
      rethrow;
    }
  }

  // Cadastrar material na API
  Future<void> cadastrarMaterial({
    required String nome,
    required int quantidade,
    required int quantidadeMinima,
  }) async {
    final resposta = await http.post(
      Uri.parse(ApiConfig.materiais),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nome': nome,
        'quantidade': quantidade,
        'quantidadeMinima': quantidadeMinima,
      }),
    );

    if (resposta.statusCode == 200 ||
        resposta.statusCode == 201) {
      final material = MaterialEstoque.fromJson(
        jsonDecode(resposta.body),
      );

      materiais.add(material);
      notifyListeners();
    } else {
      throw Exception(
        'Erro ao cadastrar material: ${resposta.statusCode}',
      );
    }
  }

  // Editar material na API
  Future<bool> editarMaterial({
    required String id,
    required String nome,
    required int quantidadeMinima,
  }) async {
    final material = buscarMaterial(id);

    if (material == null ||
        nome.trim().isEmpty ||
        quantidadeMinima < 0) {
      return false;
    }

    final resposta = await http.put(
      Uri.parse('${ApiConfig.materiais}/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nome': nome.trim(),
        'quantidade': material.quantidade,
        'quantidadeMinima': quantidadeMinima,
      }),
    );

    if (resposta.statusCode == 200) {
      final atualizado = MaterialEstoque.fromJson(
        jsonDecode(resposta.body),
      );

      final indice = materiais.indexWhere((m) => m.id == id);
      materiais[indice] = atualizado;

      notifyListeners();
      return true;
    }

    return false;
  }

  // Excluir material da API
  Future<bool> excluirMaterial(String id) async {
    final resposta = await http.delete(
      Uri.parse('${ApiConfig.materiais}/$id'),
    );

    if (resposta.statusCode == 200 ||
        resposta.statusCode == 204) {
      materiais.removeWhere((m) => m.id == id);
      notifyListeners();
      return true;
    }

    return false;
  }

  // Registrar entrada pela API
  Future<bool> registrarEntrada(
    String id,
    int quantidade, {
    required String funcionario,
  }) async {
    return registrarMovimentacao(
      id,
      quantidade,
      'ENTRADA',
      funcionario,
    );
  }

  // Registrar saída pela API
  Future<bool> registrarSaida(
    String id,
    int quantidade, {
    required String funcionario,
  }) async {
    return registrarMovimentacao(
      id,
      quantidade,
      'SAIDA',
      funcionario,
    );
  }

  // Enviar movimentação para o backend
  Future<bool> registrarMovimentacao(
    String id,
    int quantidade,
    String tipo,
    String funcionario,
  ) async {
    if (quantidade <= 0) return false;

    try {
      final resposta = await http.post(
        Uri.parse(ApiConfig.movimentacoes),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'materialId': int.parse(id),
          'tipo': tipo,
          'quantidade': quantidade,
          'funcionario': funcionario,
          'data': DateTime.now().toIso8601String(),
        }),
      );

      if (resposta.statusCode == 200 ||
          resposta.statusCode == 201) {
        await recarregarMateriais();
        return true;
      }

      debugPrint(
        'Erro ao registrar movimentação: ${resposta.statusCode} '
        '${resposta.body}',
      );

      return false;
    } catch (e) {
      debugPrint('Erro na movimentação: $e');
      return false;
    }
  }

  // Recarregar materiais da API
  Future<void> recarregarMateriais() async {
    try {
      final resposta = await http.get(
        Uri.parse(ApiConfig.materiais),
      );

      if (resposta.statusCode == 200) {
        final List<dynamic> lista = jsonDecode(resposta.body);

        materiais.clear();

        for (final item in lista) {
          materiais.add(
            MaterialEstoque.fromJson(
              Map<String, dynamic>.from(item),
            ),
          );
        }

        carregado = true;
        notifyListeners();
      } else {
        throw Exception('Erro ao recarregar materiais.');
      }
    } catch (e) {
      debugPrint('Erro ao atualizar estoque: $e');
      rethrow;
    }
  }

  // Carregar histórico de movimentações da API
  Future<List<Map<String, dynamic>>> carregarMovimentacoes() async {
    final resposta = await http.get(
      Uri.parse(ApiConfig.movimentacoes),
    );

    if (resposta.statusCode == 200) {
      final List<dynamic> lista = jsonDecode(resposta.body);

      return lista.map((item) {
        final movimentacao = Map<String, dynamic>.from(item);

        final data = DateTime.tryParse(
          movimentacao['data'].toString(),
        );

        final dataFormatada = data == null
            ? ''
            : '${data.day.toString().padLeft(2, '0')}/'
              '${data.month.toString().padLeft(2, '0')}/'
              '${data.year} '
              '${data.hour.toString().padLeft(2, '0')}:'
              '${data.minute.toString().padLeft(2, '0')}';

        return {
          ...movimentacao,
          'tipo': movimentacao['tipo'] == 'ENTRADA'
              ? 'Entrada'
              : 'Saída',
          'data': dataFormatada,
          'dataISO': data?.toIso8601String() ?? '',
        };
      }).toList();
    }

    throw Exception(
      'Erro ao carregar movimentações: ${resposta.statusCode}',
    );
  }

  // Buscar material
  MaterialEstoque? buscarMaterial(String id) {
    for (final material in materiais) {
      if (material.id == id) {
        return material;
      }
    }

    return null;
  }

  // Indicadores
  int get totalMateriais => materiais.length;

  int get materiaisComEstoqueBaixo =>
      materiais.where((m) => m.estoqueBaixo).length;

  int get materiaisSemEstoque =>
      materiais.where((m) => m.semEstoque).length;
}
