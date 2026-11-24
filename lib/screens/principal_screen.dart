
import 'package:flutter/material.dart';

import 'estoque_screen.dart';
import 'movimentacoes_screen.dart';

class PrincipalScreen extends StatefulWidget {
  const PrincipalScreen({
    super.key,
    required this.funcionario,
  });

  final String funcionario;

  @override
  State<PrincipalScreen> createState() => _PrincipalScreenState();
}

class _PrincipalScreenState extends State<PrincipalScreen> {
  int paginaSelecionada = 0;

  void sairDoAplicativo() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sair do aplicativo'),
          content: const Text(
            'Deseja realmente sair e voltar para a tela de login?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE30613),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/',
                  (route) => false,
                );
              },
              child: const Text('Sair'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: paginaSelecionada,
        children: [
          const EstoqueScreen(),
          MovimentacoesScreen(
            funcionario: widget.funcionario,
          ),
          _construirPerfil(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: paginaSelecionada,
        onTap: (indice) {
          setState(() {
            paginaSelecionada = indice;
          });
        },
        selectedItemColor: const Color(0xFFE30613),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2),
            label: 'Estoque',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_horiz),
            label: 'Movimentações',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  Widget _construirPerfil() {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Perfil do Funcionário'),
        centerTitle: true,
        backgroundColor: const Color(0xFFE30613),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 55,
                backgroundColor: Color(0xFFE30613),
                child: Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 65,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Funcionário conectado',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                widget.funcionario,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 35),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: sairDoAplicativo,
                  icon: const Icon(Icons.logout),
                  label: const Text('Sair do aplicativo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE30613),
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
