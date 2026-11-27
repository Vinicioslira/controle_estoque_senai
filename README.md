# 📦 Controle de Estoque SENAI

Aplicativo de gerenciamento de estoque desenvolvido como projeto acadêmico do SENAI, utilizando Flutter, Java Spring Boot e MySQL.

## 📋 Sobre o projeto

O Controle de Estoque SENAI foi desenvolvido para facilitar o gerenciamento de materiais, permitindo registrar entradas e saídas, acompanhar quantidades disponíveis e consultar o histórico de movimentações.

O projeto utiliza uma arquitetura com aplicativo Flutter integrado a um backend Java por meio de uma API REST, com persistência dos dados em MySQL.

## 🚀 Funcionalidades

- Cadastro de funcionários e login.
- Cadastro de materiais.
- Edição e exclusão de materiais.
- Consulta de materiais em estoque.
- Registro de entradas e saídas.
- Validação de quantidade disponível.
- Bloqueio de saídas superiores ao estoque.
- Histórico de movimentações.
- Gráfico de entradas e saídas.
- Atualização do estoque integrada ao banco de dados.

## 🛠️ Tecnologias utilizadas

| Tecnologia | Aplicação |
|---|---|
| Flutter | Desenvolvimento do aplicativo |
| Dart | Linguagem do aplicativo |
| Java 21 | Desenvolvimento do backend |
| Spring Boot | API REST |
| MySQL | Banco de dados |
| Maven | Gerenciamento de dependências |

## 📁 Estrutura do projeto

```text
controle_estoque_senai/
│
├── lib/
│   ├── config/
│   ├── models/
│   ├── screens/
│   ├── services/
│   └── main.dart
│
├── controle-estoque/
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/
│   │   │   └── resources/
│   │   └── test/
│   ├── pom.xml
│   └── mvnw
│
├── pubspec.yaml
└── README.md
```

## ⚙️ Como executar o projeto

### 1. Pré-requisitos

- Flutter instalado.
- Java JDK 21.
- MySQL instalado e em execução.
- Google Chrome ou dispositivo compatível.

### 2. Configurar o banco de dados

Crie o banco de dados MySQL:

```sql
CREATE DATABASE controle_estoque_senai;
```

Dentro da pasta `controle-estoque`, crie o arquivo `application-local.properties` com suas configurações locais do MySQL:

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/controle_estoque_senai?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=America/Sao_Paulo
spring.datasource.username=SEU_USUARIO
spring.datasource.password=SUA_SENHA
spring.datasource.driver-class-name=com.mysql.cj.jdbc.Driver
```

Substitua os valores de usuário e senha pelas suas credenciais locais.

**Importante:** esse arquivo não deve ser enviado ao GitHub.

### 3. Executar o backend

Abra um terminal na pasta `controle-estoque` e execute:

```powershell
.\mvnw.cmd spring-boot:run
```

O backend será iniciado na porta 8080.

### 4. Executar o aplicativo Flutter

Em outro terminal, na pasta principal do projeto, execute:

```powershell
flutter pub get
flutter run -d chrome --web-port 5000
```

O aplicativo será aberto no Google Chrome.

## 🔗 Comunicação entre as aplicações

O aplicativo Flutter se comunica com o backend Java por meio de requisições HTTP utilizando uma API REST.

Principais rotas:

| Método | Endpoint | Descrição |
|---|---|---|
| GET | `/api/materiais` | Listar materiais |
| POST | `/api/materiais` | Cadastrar material |
| PUT | `/api/materiais/{id}` | Editar material |
| DELETE | `/api/materiais/{id}` | Excluir material |
| GET | `/api/movimentacoes` | Consultar movimentações |
| POST | `/api/movimentacoes` | Registrar movimentação |

## 🎯 Objetivo acadêmico

Aplicar conhecimentos de desenvolvimento mobile, programação orientada a objetos, integração entre frontend e backend, desenvolvimento de APIs REST e banco de dados relacional.

---

**Projeto acadêmico — SENAI**

Desenvolvido para fins educacionais e de aprendizado em desenvolvimento de software.
