
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/principal_screen.dart';
import 'services/estoque_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ControleEstoqueApp());
}

class ControleEstoqueApp extends StatelessWidget {
  const ControleEstoqueApp({super.key});

  static const vermelho = Color(0xFFE30613);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Controle de Estoque SENAI',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: vermelho),
        fontFamily: 'Arial',
      ),
      home: const LoginScreen(),
    );
  }
}

// ======================================================
// FUNÇÕES DE ARMAZENAMENTO DOS FUNCIONÁRIOS
// ======================================================

const String chaveUsuarios = 'usuarios_cadastrados';

Future<List<Map<String, dynamic>>> carregarUsuariosSalvos() async {
  final prefs = await SharedPreferences.getInstance();
  final dados = prefs.getString(chaveUsuarios);

  if (dados == null) {
    return [];
  }

  try {
    final lista = jsonDecode(dados);

    if (lista is List) {
      return lista
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
  } catch (_) {
    return [];
  }

  return [];
}

// ======================================================
// TELA DE LOGIN
// ======================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usuarioController = TextEditingController();
  final senhaController = TextEditingController();

  bool mostrarSenha = false;
  bool carregando = false;

  // Controle da conexão com o backend
  bool verificandoApi = true;
  bool apiDisponivel = false;

  @override
  void initState() {
    super.initState();
    verificarConexao();
  }

  // ======================================================
  // VERIFICAR CONEXÃO COM A API
  // ======================================================

  Future<void> verificarConexao() async {
    if (!mounted) return;

    setState(() {
      verificandoApi = true;
    });

    try {
      await EstoqueService.instancia.carregarMateriais();

      if (!mounted) return;

      setState(() {
        apiDisponivel = true;
        verificandoApi = false;
      });
    } catch (e) {
      debugPrint('Erro ao conectar com a API: $e');

      if (!mounted) return;

      setState(() {
        apiDisponivel = false;
        verificandoApi = false;
      });
    }
  }

  void mensagem(String texto, {bool erro = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: erro ? Colors.red : Colors.green,
      ),
    );
  }

  // ======================================================
  // ENTRAR NO SISTEMA
  // ======================================================

  Future<void> entrar() async {
    final usuario = usuarioController.text.trim().toLowerCase();
    final senha = senhaController.text;

    if (usuario.isEmpty || senha.isEmpty) {
      mensagem('Preencha todos os campos.', erro: true);
      return;
    }

    if (!apiDisponivel) {
      mensagem(
        'Servidor indisponível. Tente novamente a conexão.',
        erro: true,
      );
      return;
    }

    setState(() {
      carregando = true;
    });

    try {
      final usuarios = await carregarUsuariosSalvos();

      Map<String, dynamic>? encontrado;

      for (final item in usuarios) {
        final usuarioSalvo =
            item['usuario']?.toString().toLowerCase() ?? '';

        final senhaSalva = item['senha']?.toString() ?? '';

        if (usuarioSalvo == usuario && senhaSalva == senha) {
          encontrado = item;
          break;
        }
      }

      if (!mounted) return;

      setState(() {
        carregando = false;
      });

      if (encontrado == null) {
        mensagem('Usuário ou senha incorretos.', erro: true);
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PrincipalScreen(
            funcionario: encontrado!['nome'].toString(),
          ),
        ),
      );
    } catch (e) {
      debugPrint('Erro no login: $e');

      if (!mounted) return;

      setState(() {
        carregando = false;
      });

      mensagem('Não foi possível realizar o login.', erro: true);
    }
  }

  // ======================================================
  // CADASTRAR FUNCIONÁRIO
  // ======================================================

  Future<void> cadastrarUsuario() async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const CadastroFuncionarioScreen(),
      ),
    );

    if (!mounted) return;

    if (resultado == true) {
      mensagem('Funcionário cadastrado com sucesso!');
    }
  }

  @override
  void dispose() {
    usuarioController.dispose();
    senhaController.dispose();
    super.dispose();
  }

  // ======================================================
  // CONSTRUÇÃO DA TELA
  // ======================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 430),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // CABEÇALHO
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 30,
                    horizontal: 20,
                  ),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE30613),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 230,
                        height: 145,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Image.asset(
                          'assets/logo_senai.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'CONTROLE DE ESTOQUE',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'SENAI',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 4,
                        ),
                      ),
                    ],
                  ),
                ),

                // FORMULÁRIO
                Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // AVISO DE CONEXÃO
                      if (verificandoApi || !apiDisponivel)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 20),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: verificandoApi
                                ? Colors.orange.shade50
                                : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: verificandoApi
                                  ? Colors.orange
                                  : Colors.red,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    verificandoApi
                                        ? Icons.sync
                                        : Icons.cloud_off,
                                    color: verificandoApi
                                        ? Colors.orange.shade900
                                        : Colors.red.shade900,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      verificandoApi
                                          ? 'Verificando conexão com o servidor...'
                                          : 'Servidor indisponível. Verifique se o backend está ligado.',
                                      style: TextStyle(
                                        color: verificandoApi
                                            ? Colors.orange.shade900
                                            : Colors.red.shade900,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (!verificandoApi)
                                TextButton.icon(
                                  onPressed: verificarConexao,
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Tentar novamente'),
                                ),
                            ],
                          ),
                        ),

                      const Text(
                        'Bem-vindo!',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF202020),
                        ),
                      ),
                      const SizedBox(height: 7),
                      const Text(
                        'Entre com seus dados para acessar o sistema.',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 28),

                      const Text(
                        'Usuário',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),

                      TextField(
                        controller: usuarioController,
                        decoration: InputDecoration(
                          hintText: 'Digite seu usuário',
                          prefixIcon: const Icon(Icons.person_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFE30613),
                              width: 2,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Senha',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),

                      TextField(
                        controller: senhaController,
                        obscureText: !mostrarSenha,
                        onSubmitted: (_) => entrar(),
                        decoration: InputDecoration(
                          hintText: 'Digite sua senha',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              mostrarSenha
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() {
                                mostrarSenha = !mostrarSenha;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFE30613),
                              width: 2,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: carregando ? null : entrar,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE30613),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: carregando
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  'ENTRAR NO SISTEMA',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: cadastrarUsuario,
                          icon: const Icon(Icons.person_add_alt_1),
                          label: const Text('CADASTRAR FUNCIONÁRIO'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFE30613),
                            side: const BorderSide(
                              color: Color(0xFFE30613),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      const Center(
                        child: Text(
                          'SISTEMA DE CONTROLE DE MATERIAIS',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.black45,
                            fontSize: 10,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================
// TELA DE CADASTRO DE FUNCIONÁRIO
// ======================================================

class CadastroFuncionarioScreen extends StatefulWidget {
  const CadastroFuncionarioScreen({super.key});

  @override
  State<CadastroFuncionarioScreen> createState() =>
      _CadastroFuncionarioScreenState();
}

class _CadastroFuncionarioScreenState
    extends State<CadastroFuncionarioScreen> {
  final formKey = GlobalKey<FormState>();

  final nomeController = TextEditingController();
  final usuarioController = TextEditingController();
  final senhaController = TextEditingController();
  final confirmarSenhaController = TextEditingController();

  bool mostrarSenha = false;
  bool salvando = false;

  void mensagem(String texto, {bool erro = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: erro ? Colors.red : Colors.green,
      ),
    );
  }

  Future<void> salvarCadastro() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      salvando = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final usuarios = await carregarUsuariosSalvos();

      final novoUsuario = usuarioController.text.trim().toLowerCase();

      final usuarioExiste = usuarios.any(
        (item) =>
            (item['usuario']?.toString().toLowerCase() ?? '') ==
            novoUsuario,
      );

      if (!mounted) return;

      if (usuarioExiste) {
        setState(() {
          salvando = false;
        });

        mensagem(
          'Esse nome de usuário já está cadastrado.',
          erro: true,
        );
        return;
      }

      usuarios.add({
        'nome': nomeController.text.trim(),
        'usuario': novoUsuario,
        'senha': senhaController.text,
      });

      await prefs.setString(
        chaveUsuarios,
        jsonEncode(usuarios),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Erro ao salvar cadastro: $e');

      if (!mounted) return;

      setState(() {
        salvando = false;
      });

      mensagem(
        'Não foi possível salvar o cadastro.',
        erro: true,
      );
    }
  }

  @override
  void dispose() {
    nomeController.dispose();
    usuarioController.dispose();
    senhaController.dispose();
    confirmarSenhaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE30613),
        foregroundColor: Colors.white,
        title: const Text(
          'Cadastro de funcionário',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 480),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.person_add_alt_1,
                    color: Color(0xFFE30613),
                    size: 55,
                  ),
                  const SizedBox(height: 12),

                  const Text(
                    'CADASTRAR FUNCIONÁRIO',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF202020),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Preencha os dados para criar o acesso ao sistema.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),

                  const SizedBox(height: 28),

                  TextFormField(
                    controller: nomeController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nome completo',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (valor) {
                      if (valor == null || valor.trim().isEmpty) {
                        return 'Informe seu nome';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 14),

                  TextFormField(
                    controller: usuarioController,
                    decoration: const InputDecoration(
                      labelText: 'Nome de usuário',
                      prefixIcon: Icon(Icons.account_circle_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (valor) {
                      if (valor == null || valor.trim().length < 3) {
                        return 'Use pelo menos 3 caracteres';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 14),

                  TextFormField(
                    controller: senhaController,
                    obscureText: !mostrarSenha,
                    decoration: InputDecoration(
                      labelText: 'Senha',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          mostrarSenha
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() {
                            mostrarSenha = !mostrarSenha;
                          });
                        },
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (valor) {
                      if (valor == null || valor.length < 4) {
                        return 'A senha deve ter pelo menos 4 caracteres';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 14),

                  TextFormField(
                    controller: confirmarSenhaController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Confirmar senha',
                      prefixIcon: Icon(Icons.lock_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (valor) {
                      if (valor != senhaController.text) {
                        return 'As senhas não coincidem';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 28),

                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: salvando ? null : salvarCadastro,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE30613),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: salvando
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              'CADASTRAR FUNCIONÁRIO',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: salvando
                          ? null
                          : () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFE30613),
                        side: const BorderSide(
                          color: Color(0xFFE30613),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('VOLTAR AO LOGIN'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
