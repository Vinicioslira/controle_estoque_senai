
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/material.dart';

class EstoqueService extends ChangeNotifier {
  static final EstoqueService instancia = EstoqueService();

  static const String chaveMateriais = 'materiais_estoque';

  final List<MaterialEstoque> materiais = [];

  bool carregado = false;

  // Carregar materiais salvos
  Future<void> carregarMateriais() async {
    if (carregado) return;

    final prefs = await SharedPreferences.getInstance();

    final dados = prefs.getString(chaveMateriais);

    if (dados != null) {
      final List<dynamic> lista = jsonDecode(dados);

      materiais.clear();

      for (final item in lista) {
        materiais.add(
          MaterialEstoque.fromJson(
            Map<String, dynamic>.from(item),
          ),
        );
      }
    }

    carregado = true;
    notifyListeners();
  }

  // Salvar materiais
  Future<void> salvarMateriais() async {
    final prefs = await SharedPreferences.getInstance();

    final dados = jsonEncode(
      materiais.map((material) => material.toJson()).toList(),
    );

    await prefs.setString(chaveMateriais, dados);
  }

  // Cadastrar material
  Future<void> cadastrarMaterial({
    required String nome,
    required int quantidade,
    required int quantidadeMinima,
  }) async {
    final material = MaterialEstoque(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      nome: nome,
      quantidade: quantidade,
      quantidadeMinima: quantidadeMinima,
    );

    materiais.add(material);

    await salvarMateriais();
    notifyListeners();
  }
  // Editar material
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

  material.nome = nome.trim();

  // Atualiza somente a quantidade mínima.
  // A quantidade atual permanece preservada.
  // 
  // IMPORTANTE: esta linha exige que quantidadeMinima
  // deixe de ser final no modelo MaterialEstoque.
  material.quantidadeMinima = quantidadeMinima;

  await salvarMateriais();
  notifyListeners();

  return true;
}

// Excluir material
Future<bool> excluirMaterial(String id) async {
  final material = buscarMaterial(id);

  if (material == null) {
    return false;
  }

  materiais.remove(material);

  await salvarMateriais();
  notifyListeners();

  return true;
}

  // Registrar entrada
  Future<bool> registrarEntrada(String id, int quantidade) async {
    final material = buscarMaterial(id);

    if (material == null || quantidade <= 0) {
      return false;
    }

    material.quantidade += quantidade;

    await salvarMateriais();
    notifyListeners();

    return true;
  }

  // Registrar saída
  Future<bool> registrarSaida(String id, int quantidade) async {
    final material = buscarMaterial(id);

    if (material == null ||
        quantidade <= 0 ||
        quantidade > material.quantidade) {
      return false;
    }

    material.quantidade -= quantidade;

    await salvarMateriais();
    notifyListeners();

    return true;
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
