Aluno: Ronan Gabriel Silva Oliveira

FOOTBALLQUIZ

1. SOBRE O PROJETO

O FootballQuiz é um sistema de perguntas e respostas sobre futebol, desenvolvido em Java com interface gráfica Swing e banco de dados MySQL.

O objetivo é testar os conhecimentos dos jogadores sobre diferentes assuntos relacionados ao futebol, com perguntas divididas por categorias e níveis de dificuldade.

2. FUNCIONALIDADES

JOGADOR
- Cadastro e login.
- Escolha de categoria e dificuldade.
- Realização de partidas com 10 perguntas.
- Visualização da pontuação obtida.
- Consulta ao histórico de partidas.
- Consulta ao ranking.

ADMINISTRADOR
- Gerenciamento de perguntas.
- Gerenciamento de categorias.
- Gerenciamento de jogadores.
- Consulta aos resultados das partidas.

3. CATEGORIAS E PERGUNTAS

O sistema possui cinco categorias:
- Clubes
- Atletas
- Competições
- Seleções
- Transferências

Cada categoria possui 15 perguntas por nível de dificuldade: Fácil, Médio e Difícil.

Ao todo, o banco de dados contém 225 perguntas, cada uma com quatro alternativas.

OBSERVAÇÃO: Os comandos INSERT utilizados para popular o banco de dados com as perguntas e alternativas foram elaborados com auxílio de inteligência artificial (IA).

4. LÓGICA DO SISTEMA

AUTENTICAÇÃO
O sistema verifica o e-mail e a senha informados no banco de dados. Após a autenticação, identifica se o usuário é jogador ou administrador e direciona para a tela correspondente.

PARTIDAS
Cada partida contém 10 perguntas da categoria e dificuldade selecionadas. As alternativas são embaralhadas durante a apresentação, evitando que a resposta correta apareça sempre na mesma posição.

PONTUAÇÃO
A pontuação depende da dificuldade da pergunta:
- Fácil: 10 pontos.
- Médio: 20 pontos.
- Difícil: 30 pontos.

A cada resposta correta, os pontos correspondentes são adicionados à pontuação da partida.

HISTÓRICO
Ao finalizar uma partida, o resultado é armazenado no banco de dados, permitindo consultar partidas anteriores.

RANKING
O ranking organiza os jogadores de acordo com a pontuação total acumulada, apresentando também a quantidade de partidas e a melhor pontuação individual.

ADMINISTRAÇÃO
O administrador pode realizar operações de cadastro, consulta, alteração e exclusão dos registros disponíveis nas telas de gerenciamento.

5. ACESSO DO ADMINISTRADOR

A conta administrativa deve estar cadastrada previamente no banco de dados. O cadastro de jogadores disponível na tela inicial não cria contas de administrador.

Para facilitar os testes, utilize a conta administrativa preparada para o projeto:

E-mail: admin@footballquiz.com
Senha: Admin123!

6. TECNOLOGIAS UTILIZADAS

- Java
- Java Swing
- MySQL
- JDBC
- NetBeans
- XAMPP

7. ESTRUTURA DO PROJETO

- model: classes que representam os dados e entidades do sistema.
- dao: classes responsáveis pela comunicação com o banco de dados.
- view: telas e interfaces gráficas.
- util: classes utilitárias, como a conexão com o banco de dados.
- interfaces: interfaces utilizadas no projeto.
- database: arquivo SQL para criação e população do banco de dados.

8. CONCEITOS DE ORIENTAÇÃO A OBJETOS

O projeto utiliza os seguintes conceitos:

- Encapsulamento: atributos privados e métodos de acesso.
- Herança: as classes Jogador e Administrador herdam da classe Usuario.
- Abstração: a classe Usuario representa uma estrutura abstrata para os tipos de usuários.
- Polimorfismo: utilização de comportamentos definidos por classes e interfaces.
- Interface: a interface Pontuavel define o comportamento de pontuação.
- Coleções: utilização de ArrayList para armazenar e manipular conjuntos de dados.

9. TRATAMENTO DE EXCEÇÕES E VALIDAÇÕES

O sistema utiliza tratamento de exceções para lidar com possíveis falhas durante a execução.

- SQLException: utilizada para tratar erros relacionados às operações com o banco de dados, como consultas e alterações nos registros.
- Try-with-resources: utilizado nas operações JDBC para garantir o fechamento automático de recursos, como conexões, comandos e resultados.
- Validações: verificações são realizadas para evitar operações inválidas, como iniciar uma partida sem perguntas suficientes ou responder sem selecionar uma alternativa.

Esses mecanismos ajudam a evitar interrupções inesperadas e contribuem para o funcionamento correto do sistema.

10. INSTRUÇÕES PARA EXECUÇÃO

REQUISITOS
- Java JDK instalado.
- NetBeans instalado.
- XAMPP instalado.
- MySQL em funcionamento.

CONFIGURAÇÃO DO BANCO DE DADOS

1. Abra o XAMPP Control Panel.
2. Inicie o serviço MySQL.
3. Acesse o phpMyAdmin pelo navegador.
4. Importe o arquivo database/football.quiz.sql, disponível na pasta do projeto.
5. O script cria a estrutura do banco de dados e insere os registros necessários para o funcionamento do sistema.

CONFIGURAÇÃO DA CONEXÃO

A conexão com o banco de dados é configurada na classe util.Conexao.

Caso necessário, ajuste o endereço do servidor, a porta, o nome do banco de dados, o usuário e a senha de acordo com a configuração local do MySQL.

O banco de dados utilizado pelo projeto se chama football_quiz.

EXECUÇÃO DO SISTEMA

1. Abra o NetBeans.
2. Selecione a opção para abrir um projeto existente.
3. Localize e abra a pasta FootballQuiz.
4. Verifique se a conexão com o MySQL está configurada corretamente.
5. Execute o projeto utilizando a classe view.TelaLogin como classe principal.

TESTES

Para testar as funcionalidades de jogador, utilize a opção de cadastro disponível na tela inicial e crie uma conta.

Para testar as funcionalidades administrativas, utilize:

E-mail: admin@footballquiz.com
Senha: Admin123!

A conta administrativa precisa estar cadastrada no banco de dados. Caso não esteja disponível após a importação do script, será necessário cadastrá-la antes de realizar o login administrativo.