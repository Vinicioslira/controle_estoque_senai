📦 Controle de Estoque SENAI

Sistema de gerenciamento e controle de estoque desenvolvido com Flutter e Dart, como projeto acadêmico da disciplina de Dispositivos Móveis.

O objetivo da aplicação é facilitar o gerenciamento de materiais, funcionários e movimentações de estoque, oferecendo uma interface intuitiva e organizada.

🎯 Objetivo do projeto

Desenvolver uma aplicação para auxiliar no controle de estoque, permitindo cadastrar materiais, acompanhar quantidades disponíveis, registrar entradas e saídas, consultar históricos e gerar relatórios.

🛠️ Tecnologias utilizadas

Flutter: framework utilizado no desenvolvimento da aplicação.

Dart: linguagem de programação.

SharedPreferences: armazenamento local de informações.

JSON: estruturação e armazenamento dos dados.

PDF: geração de relatórios.

Git e GitHub: versionamento e publicação do projeto.

🚀 Funcionalidades

🔐 1. Login

Autenticação de funcionários.

Validação de usuário e senha.

Acesso ao sistema mediante credenciais cadastradas.

👤 2. Cadastro de funcionários

Cadastro de nome completo.

Criação de nome de usuário e senha.

Confirmação de senha.

Validação de campos obrigatórios.

Verificação de usuários duplicados.

🏠 3. Tela principal

Navegação entre as funcionalidades.

Identificação do funcionário conectado.

Acesso às principais áreas do sistema.

📦 4. Gerenciamento de estoque

Cadastro de materiais.

Edição e exclusão de materiais.

Consulta de quantidades disponíveis.

Definição de quantidade mínima.

Pesquisa de materiais.

Identificação de estoque baixo ou zerado.

Indicadores de estoque.

Gráfico de entradas e saídas.

🔄 5. Movimentações

Registro de entradas de materiais.

Registro de saídas de materiais.

Atualização automática das quantidades.

Validação para impedir saídas superiores ao estoque disponível.

Histórico de movimentações.

📊 6. Histórico e relatórios

Consulta das movimentações.

Pesquisa e filtragem de registros.

Filtro por período de datas.

Exportação de relatórios em PDF.

🔎 7. Detalhes dos materiais

Visualização individual dos materiais.

Quantidade disponível.

Quantidade mínima.

Situação atual do estoque.

Histórico de movimentações do material.

⚙️ 8. Perfil do funcionário

Identificação do funcionário conectado.

Visualização das informações do usuário.

Opção de logout.

Confirmação antes de sair da conta.

💾 Armazenamento de dados

A aplicação utiliza o pacote SharedPreferences para armazenar informações localmente no navegador, na versão Web.

Os dados armazenados incluem:

Funcionários cadastrados.

Materiais registrados.

Quantidades disponíveis.

Histórico de movimentações.

A persistência depende do armazenamento local do navegador e da utilização da mesma origem da aplicação. Os dados não são sincronizados entre diferentes dispositivos.

🎨 Identidade visual

A interface utiliza uma identidade visual inspirada no SENAI, com predominância das cores:

🔴 Vermelho.

⚪ Branco.

⚫ Preto.

O objetivo é proporcionar uma experiência visual organizada, intuitiva e funcional.

▶️ Como executar o projeto

Pré-requisitos

Flutter instalado.

Dart SDK.

Visual Studio Code ou outra IDE compatível.

Google Chrome.