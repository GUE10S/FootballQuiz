CREATE DATABASE football_quiz
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE football_quiz;

CREATE TABLE usuario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    senha_hash VARCHAR(255) NOT NULL,
    tipo ENUM('JOGADOR', 'ADMIN') NOT NULL DEFAULT 'JOGADOR',
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    data_cadastro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE categoria (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(60) NOT NULL UNIQUE,
    descricao VARCHAR(255),
    ativa BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE pergunta (
    id INT AUTO_INCREMENT PRIMARY KEY,
    categoria_id INT NOT NULL,
    enunciado TEXT NOT NULL,
    dificuldade ENUM('FACIL', 'MEDIO', 'DIFICIL') NOT NULL,
    ativa BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_pergunta_categoria
        FOREIGN KEY (categoria_id)
        REFERENCES categoria(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE alternativa (
    id INT AUTO_INCREMENT PRIMARY KEY,
    pergunta_id INT NOT NULL,
    texto VARCHAR(500) NOT NULL,
    correta BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_alternativa_pergunta
        FOREIGN KEY (pergunta_id)
        REFERENCES pergunta(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE partida (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT NOT NULL,
    categoria_id INT NOT NULL,
    dificuldade ENUM('FACIL', 'MEDIO', 'DIFICIL') NOT NULL,
    data_inicio DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_fim DATETIME NULL,
    pontuacao INT NOT NULL DEFAULT 0,
    acertos INT NOT NULL DEFAULT 0,
    erros INT NOT NULL DEFAULT 0,
    total_perguntas INT NOT NULL DEFAULT 10,
    status ENUM('EM_ANDAMENTO', 'FINALIZADA', 'CANCELADA')
        NOT NULL DEFAULT 'EM_ANDAMENTO',
    CONSTRAINT fk_partida_usuario
        FOREIGN KEY (usuario_id)
        REFERENCES usuario(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_partida_categoria
        FOREIGN KEY (categoria_id)
        REFERENCES categoria(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_partida_pontuacao
        CHECK (pontuacao >= 0),
    CONSTRAINT chk_partida_acertos
        CHECK (acertos >= 0),
    CONSTRAINT chk_partida_erros
        CHECK (erros >= 0),
    CONSTRAINT chk_partida_total
        CHECK (total_perguntas > 0)
) ENGINE=InnoDB;

CREATE TABLE resposta_partida (
    id INT AUTO_INCREMENT PRIMARY KEY,
    partida_id INT NOT NULL,
    pergunta_id INT NOT NULL,
    alternativa_id INT NULL,
    acertou BOOLEAN NOT NULL,
    pontos_obtidos INT NOT NULL DEFAULT 0,
    CONSTRAINT fk_resposta_partida
        FOREIGN KEY (partida_id)
        REFERENCES partida(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_resposta_pergunta
        FOREIGN KEY (pergunta_id)
        REFERENCES pergunta(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_resposta_alternativa
        FOREIGN KEY (alternativa_id)
        REFERENCES alternativa(id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    CONSTRAINT uq_partida_pergunta
        UNIQUE (partida_id, pergunta_id),
    CONSTRAINT chk_resposta_pontos
        CHECK (pontos_obtidos >= 0)
) ENGINE=InnoDB;

CREATE INDEX idx_pergunta_categoria_dificuldade
ON pergunta(categoria_id, dificuldade, ativa);

CREATE INDEX idx_partida_usuario
ON partida(usuario_id);

CREATE INDEX idx_partida_ranking
ON partida(status, pontuacao);

CREATE INDEX idx_resposta_partida
ON resposta_partida(partida_id);

INSERT INTO categoria (id, nome, descricao) VALUES
(1, 'Transferências', 'Negociações, valores e movimentações de jogadores'),
(2, 'Atletas por Estatísticas', 'Gols, assistências, recordes e desempenho'),
(3, 'Clubes', 'História, títulos, estádios e curiosidades'),
(4, 'Competições', 'Torneios nacionais e internacionais'),
(5, 'Seleções', 'História, jogadores e conquistas das seleções')
ON DUPLICATE KEY UPDATE
descricao = VALUES(descricao);


DELIMITER //

CREATE PROCEDURE inserir_pergunta(
    IN p_categoria INT,
    IN p_dificuldade VARCHAR(10),
    IN p_enunciado TEXT,
    IN p_correta VARCHAR(500),
    IN p_errada1 VARCHAR(500),
    IN p_errada2 VARCHAR(500),
    IN p_errada3 VARCHAR(500)
)
BEGIN
    DECLARE novo_id INT;

    INSERT INTO pergunta (categoria_id, enunciado, dificuldade)
    VALUES (p_categoria, p_enunciado, p_dificuldade);

    SET novo_id = LAST_INSERT_ID();

    INSERT INTO alternativa (pergunta_id, texto, correta)
    VALUES
    (novo_id, p_correta, TRUE),
    (novo_id, p_errada1, FALSE),
    (novo_id, p_errada2, FALSE),
    (novo_id, p_errada3, FALSE);
END //

DELIMITER ;

-- TRANSFERÊNCIAS: FÁCIL

CALL inserir_pergunta(1,'FACIL','Em 2009, Cristiano Ronaldo foi transferido do Manchester United para qual clube?','Real Madrid','Barcelona','Bayern de Munique','Juventus');
CALL inserir_pergunta(1,'FACIL','Neymar deixou o Barcelona em 2017 para jogar em qual clube?','Paris Saint-Germain','Manchester City','Chelsea','Real Madrid');
CALL inserir_pergunta(1,'FACIL','Qual clube contratou Lionel Messi em 2021 após sua saída do Barcelona?','Paris Saint-Germain','Manchester United','Inter de Milão','Arsenal');
CALL inserir_pergunta(1,'FACIL','Luis Suárez deixou o Liverpool em 2014 para jogar em qual clube?','Barcelona','Real Madrid','Atlético de Madrid','Bayern de Munique');
CALL inserir_pergunta(1,'FACIL','Em 2023, Cristiano Ronaldo passou a jogar em qual clube saudita?','Al-Nassr','Al-Hilal','Al-Ittihad','Al-Ahli');
CALL inserir_pergunta(1,'FACIL','Qual clube contratou Kylian Mbappé em 2024?','Real Madrid','Manchester City','Liverpool','Bayern de Munique');
CALL inserir_pergunta(1,'FACIL','Antes de chegar ao Barcelona, Ronaldinho jogava em qual clube francês?','Paris Saint-Germain','Lyon','Monaco','Olympique de Marseille');
CALL inserir_pergunta(1,'FACIL','Qual clube brasileiro revelou Neymar para o futebol profissional?','Santos','Palmeiras','Flamengo','São Paulo');
CALL inserir_pergunta(1,'FACIL','Em 2022, Erling Haaland foi contratado por qual clube inglês?','Manchester City','Liverpool','Chelsea','Arsenal');
CALL inserir_pergunta(1,'FACIL','Qual clube contratou Philippe Coutinho vindo do Liverpool em 2018?','Barcelona','Real Madrid','Juventus','Paris Saint-Germain');
CALL inserir_pergunta(1,'FACIL','Antes de jogar no Real Madrid, Vinícius Júnior atuava em qual clube brasileiro?','Flamengo','Santos','Corinthians','Grêmio');
CALL inserir_pergunta(1,'FACIL','Qual clube contratou Endrick em 2024?','Real Madrid','Barcelona','Manchester United','Bayern de Munique');
CALL inserir_pergunta(1,'FACIL','Em 2023, Lionel Messi deixou o PSG para jogar em qual equipe?','Inter Miami','Al-Nassr','New York City FC','LA Galaxy');
CALL inserir_pergunta(1,'FACIL','Qual clube inglês contratou Cristiano Ronaldo em seu retorno à Inglaterra em 2021?','Manchester United','Manchester City','Chelsea','Arsenal');
CALL inserir_pergunta(1,'FACIL','Antes de chegar ao PSG em 2017, Kylian Mbappé jogava em qual clube francês?','Monaco','Lyon','Lille','Bordeaux');

-- TRANSFERÊNCIAS: MÉDIO

CALL inserir_pergunta(1,'MEDIO','Qual foi o valor da cláusula de rescisão paga pelo PSG para contratar Neymar em 2017?','222 milhões de euros','150 milhões de euros','180 milhões de euros','250 milhões de euros');
CALL inserir_pergunta(1,'MEDIO','De qual clube o Real Madrid contratou Cristiano Ronaldo em 2009?','Manchester United','Sporting','Porto','Chelsea');
CALL inserir_pergunta(1,'MEDIO','Qual clube vendeu Gareth Bale ao Real Madrid em 2013?','Tottenham','Arsenal','Chelsea','Liverpool');
CALL inserir_pergunta(1,'MEDIO','Antes de ser contratado pelo Manchester City, Kevin De Bruyne jogava em qual clube alemão?','Wolfsburg','Borussia Dortmund','Bayern de Munique','Schalke 04');
CALL inserir_pergunta(1,'MEDIO','Qual clube contratou Zlatan Ibrahimović vindo da Juventus em 2006?','Inter de Milão','Milan','Barcelona','Chelsea');
CALL inserir_pergunta(1,'MEDIO','Em 2013, Neymar foi contratado pelo Barcelona vindo de qual clube?','Santos','Flamengo','São Paulo','Corinthians');
CALL inserir_pergunta(1,'MEDIO','Qual clube contratou Eden Hazard em 2019?','Real Madrid','Barcelona','Paris Saint-Germain','Bayern de Munique');
CALL inserir_pergunta(1,'MEDIO','De qual clube brasileiro Gabriel Jesus foi contratado pelo Manchester City em 2017?','Palmeiras','Santos','Flamengo','Atlético Mineiro');
CALL inserir_pergunta(1,'MEDIO','Qual equipe contratou Robert Lewandowski em 2022 após sua passagem pelo Bayern de Munique?','Barcelona','Real Madrid','Chelsea','Paris Saint-Germain');
CALL inserir_pergunta(1,'MEDIO','Antes de chegar ao Liverpool em 2017, Mohamed Salah jogava em qual clube italiano?','Roma','Juventus','Napoli','Milan');
CALL inserir_pergunta(1,'MEDIO','Qual clube contratou Romelu Lukaku em 2021 vindo da Inter de Milão?','Chelsea','Manchester City','Arsenal','Tottenham');
CALL inserir_pergunta(1,'MEDIO','De qual clube o Bayern de Munique contratou Harry Kane em 2023?','Tottenham','Manchester United','Chelsea','Leicester City');
CALL inserir_pergunta(1,'MEDIO','Qual clube contratou Antoine Griezmann vindo da Real Sociedad em 2014?','Atlético de Madrid','Barcelona','Real Madrid','Sevilla');
CALL inserir_pergunta(1,'MEDIO','Antes de jogar no Real Madrid, Luka Modrić atuava em qual clube inglês?','Tottenham','Arsenal','Chelsea','Liverpool');
CALL inserir_pergunta(1,'MEDIO','Qual clube contratou Kaká em sua transferência do Milan para a Espanha em 2009?','Real Madrid','Barcelona','Atlético de Madrid','Valencia');

-- TRANSFERÊNCIAS: DIFÍCIL

CALL inserir_pergunta(1,'DIFICIL','Qual foi o valor aproximado da transferência de Philippe Coutinho do Liverpool para o Barcelona em 2018?','135 milhões de euros','90 milhões de euros','110 milhões de euros','160 milhões de euros');
CALL inserir_pergunta(1,'DIFICIL','Em 2016, Paul Pogba foi contratado pelo Manchester United vindo de qual clube?','Juventus','Roma','Inter de Milão','Milan');
CALL inserir_pergunta(1,'DIFICIL','Qual clube vendeu João Félix ao Atlético de Madrid em 2019?','Benfica','Porto','Sporting','Braga');
CALL inserir_pergunta(1,'DIFICIL','Qual foi o clube que contratou Neymar antes de sua transferência para o Barcelona em 2013?','Santos','Flamengo','Palmeiras','Corinthians');
CALL inserir_pergunta(1,'DIFICIL','Em 2014, Ángel Di María deixou o Real Madrid para jogar em qual clube?','Manchester United','Paris Saint-Germain','Chelsea','Manchester City');
CALL inserir_pergunta(1,'DIFICIL','Qual clube contratou Luis Suárez vindo do Ajax em 2011?','Liverpool','Arsenal','Chelsea','Tottenham');
CALL inserir_pergunta(1,'DIFICIL','De qual clube o Borussia Dortmund contratou Erling Haaland em 2020?','Red Bull Salzburg','Molde','Ajax','RB Leipzig');
CALL inserir_pergunta(1,'DIFICIL','Qual clube contratou Toni Kroos em 2014, após sua passagem pelo Bayern de Munique?','Real Madrid','Manchester United','Chelsea','Juventus');
CALL inserir_pergunta(1,'DIFICIL','Qual clube vendeu Cristiano Ronaldo ao Manchester United em 2003?','Sporting','Porto','Benfica','Real Madrid');
CALL inserir_pergunta(1,'DIFICIL','Em 2019, Frenkie de Jong foi contratado pelo Barcelona vindo de qual clube?','Ajax','PSV','Feyenoord','AZ Alkmaar');
CALL inserir_pergunta(1,'DIFICIL','Qual clube contratou Thiago Silva em 2020 após sua saída do Paris Saint-Germain?','Chelsea','Arsenal','Liverpool','Manchester City');
CALL inserir_pergunta(1,'DIFICIL','Qual clube italiano contratou Ronaldo Fenômeno vindo do Barcelona em 1997?','Inter de Milão','Milan','Juventus','Roma');
CALL inserir_pergunta(1,'DIFICIL','Qual foi o clube que vendeu Neymar ao Barcelona em 2013?','Santos','São Paulo','Fluminense','Corinthians');
CALL inserir_pergunta(1,'DIFICIL','De qual clube o Arsenal contratou Mesut Özil em 2013?','Real Madrid','Borussia Dortmund','Bayern de Munique','Schalke 04');
CALL inserir_pergunta(1,'DIFICIL','Qual clube contratou Didier Drogba vindo do Olympique de Marseille em 2004?','Chelsea','Arsenal','Manchester United','Liverpool');


-- ATLETAS POR ESTATÍSTICAS: FÁCIL

CALL inserir_pergunta(2,'FACIL','Qual jogador é conhecido como o maior artilheiro da história das Copas do Mundo masculinas?','Miroslav Klose','Ronaldo Fenômeno','Pelé','Lionel Messi');
CALL inserir_pergunta(2,'FACIL','Qual jogador marcou cinco gols em uma partida da Copa do Mundo de 1994?','Oleg Salenko','Romário','Roberto Baggio','Hristo Stoichkov');
CALL inserir_pergunta(2,'FACIL','Qual jogador é conhecido por ter marcado 91 gols no ano civil de 2012?','Lionel Messi','Cristiano Ronaldo','Neymar','Robert Lewandowski');
CALL inserir_pergunta(2,'FACIL','Qual jogador brasileiro venceu três Copas do Mundo como atleta?','Pelé','Ronaldo Fenômeno','Romário','Rivaldo');
CALL inserir_pergunta(2,'FACIL','Qual destes jogadores é conhecido por atuar como goleiro?','Manuel Neuer','Kylian Mbappé','Erling Haaland','Kevin De Bruyne');
CALL inserir_pergunta(2,'FACIL','Qual jogador português é conhecido por sua grande quantidade de gols pela seleção nacional?','Cristiano Ronaldo','Luís Figo','Deco','Bruno Fernandes');
CALL inserir_pergunta(2,'FACIL','Qual jogador argentino conquistou a Bola de Ouro da Copa do Mundo de 2022?','Lionel Messi','Ángel Di María','Julián Álvarez','Emiliano Martínez');
CALL inserir_pergunta(2,'FACIL','Qual atacante polonês marcou cinco gols em aproximadamente nove minutos pelo Bayern de Munique em 2015?','Robert Lewandowski','Arkadiusz Milik','Jakub Błaszczykowski','Piotr Zieliński');
CALL inserir_pergunta(2,'FACIL','Qual jogador brasileiro ficou conhecido pelo apelido de Fenômeno?','Ronaldo','Ronaldinho Gaúcho','Rivaldo','Kaká');
CALL inserir_pergunta(2,'FACIL','Qual jogador francês marcou três gols na final da Copa do Mundo de 2022?','Kylian Mbappé','Antoine Griezmann','Olivier Giroud','Karim Benzema');
CALL inserir_pergunta(2,'FACIL','Qual jogador é conhecido por ser um dos maiores artilheiros da história do futebol brasileiro?','Pelé','Cafu','Dunga','Taffarel');
CALL inserir_pergunta(2,'FACIL','Qual jogador egípcio se destacou como artilheiro do Liverpool?','Mohamed Salah','Sadio Mané','Riyad Mahrez','Hakim Ziyech');
CALL inserir_pergunta(2,'FACIL','Qual jogador brasileiro ganhou a Bola de Ouro em 2007?','Kaká','Ronaldinho Gaúcho','Rivaldo','Ronaldo Fenômeno');
CALL inserir_pergunta(2,'FACIL','Qual jogador norueguês se destacou por sua grande quantidade de gols pelo Manchester City?','Erling Haaland','Martin Ødegaard','Alexander Sørloth','Joshua King');
CALL inserir_pergunta(2,'FACIL','Qual goleiro argentino foi eleito o melhor goleiro da Copa do Mundo de 2022?','Emiliano Martínez','Franco Armani','Sergio Romero','Gerónimo Rulli');

-- ATLETAS POR ESTATÍSTICAS: MÉDIO

CALL inserir_pergunta(2,'MEDIO','Quantos gols Cristiano Ronaldo marcou na fase final da Eurocopa de 2016?','3 gols','2 gols','4 gols','5 gols');
CALL inserir_pergunta(2,'MEDIO','Qual jogador marcou o gol mais rápido da história das Copas do Mundo masculinas, em 2002?','Hakan Şükür','Ronaldo','Miroslav Klose','Michael Owen');
CALL inserir_pergunta(2,'MEDIO','Quantos gols Lionel Messi marcou na Copa do Mundo de 2022?','7 gols','5 gols','6 gols','8 gols');
CALL inserir_pergunta(2,'MEDIO','Qual jogador terminou como artilheiro da Copa do Mundo de 2018?','Harry Kane','Antoine Griezmann','Kylian Mbappé','Romelu Lukaku');
CALL inserir_pergunta(2,'MEDIO','Quem foi o artilheiro da Copa do Mundo de 2014?','James Rodríguez','Thomas Müller','Neymar','Lionel Messi');
CALL inserir_pergunta(2,'MEDIO','Qual jogador marcou quatro gols pelo Brasil na Copa do Mundo de 2002?','Ronaldo','Rivaldo','Ronaldinho Gaúcho','Roberto Carlos');
CALL inserir_pergunta(2,'MEDIO','Qual jogador marcou cinco gols contra o Wolfsburg em uma partida da Bundesliga em 2015?','Robert Lewandowski','Thomas Müller','Arjen Robben','Mario Gómez');
CALL inserir_pergunta(2,'MEDIO','Quem foi o artilheiro da Copa do Mundo de 2006?','Miroslav Klose','Thierry Henry','Zinedine Zidane','Luca Toni');
CALL inserir_pergunta(2,'MEDIO','Qual jogador marcou o gol da vitória da Alemanha na final da Copa do Mundo de 2014?','Mario Götze','Miroslav Klose','Thomas Müller','André Schürrle');
CALL inserir_pergunta(2,'MEDIO','Quantos gols Pelé marcou oficialmente em Copas do Mundo?','12 gols','10 gols','14 gols','16 gols');
CALL inserir_pergunta(2,'MEDIO','Qual jogador foi o artilheiro da Champions League na temporada 2022-23?','Erling Haaland','Kylian Mbappé','Vinícius Júnior','Karim Benzema');
CALL inserir_pergunta(2,'MEDIO','Qual jogador marcou o gol da vitória da Espanha na final da Copa do Mundo de 2010?','Andrés Iniesta','David Villa','Fernando Torres','Xavi');
CALL inserir_pergunta(2,'MEDIO','Quem foi o artilheiro da Copa do Mundo de 2010?','Thomas Müller','David Villa','Wesley Sneijder','Diego Forlán');
CALL inserir_pergunta(2,'MEDIO','Qual jogador brasileiro terminou como artilheiro da Copa do Mundo de 2002?','Ronaldo','Rivaldo','Ronaldinho Gaúcho','Bebeto');
CALL inserir_pergunta(2,'MEDIO','Qual jogador marcou três gols na final da Copa do Mundo de 1966?','Geoff Hurst','Bobby Charlton','Pelé','Eusébio');

-- ATLETAS POR ESTATÍSTICAS: DIFÍCIL

CALL inserir_pergunta(2,'DIFICIL','Quantos gols Miroslav Klose marcou em Copas do Mundo?','16 gols','15 gols','14 gols','17 gols');
CALL inserir_pergunta(2,'DIFICIL','Qual jogador marcou o gol mais rápido da história da Premier League, em 2019?','Shane Long','Sadio Mané','Jamie Vardy','Mohamed Salah');
CALL inserir_pergunta(2,'DIFICIL','Quantos gols Lionel Messi marcou na Champions League na temporada 2011-12?','14 gols','12 gols','16 gols','17 gols');
CALL inserir_pergunta(2,'DIFICIL','Quem foi o primeiro jogador a marcar gols em cinco edições diferentes da Copa do Mundo masculina?','Cristiano Ronaldo','Lionel Messi','Miroslav Klose','Pelé');
CALL inserir_pergunta(2,'DIFICIL','Qual jogador marcou 13 gols na Copa do Mundo de 1958?','Just Fontaine','Pelé','Vavá','Garrincha');
CALL inserir_pergunta(2,'DIFICIL','Qual goleiro conquistou o prêmio de melhor goleiro da Copa do Mundo de 2014?','Manuel Neuer','Keylor Navas','Sergio Romero','Thibaut Courtois');
CALL inserir_pergunta(2,'DIFICIL','Qual jogador marcou o gol mais rápido da história da final da Champions League, em 2005?','Paolo Maldini','Steven Gerrard','Andriy Shevchenko','Kaká');
CALL inserir_pergunta(2,'DIFICIL','Quantos gols Cristiano Ronaldo marcou na fase de grupos da Champions League 2015-16?','11 gols','10 gols','12 gols','9 gols');
CALL inserir_pergunta(2,'DIFICIL','Qual jogador marcou quatro gols em uma partida da Copa do Mundo de 1994 contra Camarões?','Oleg Salenko','Romário','Gabriel Batistuta','Hristo Stoichkov');
CALL inserir_pergunta(2,'DIFICIL','Quem foi o primeiro goleiro a vencer o prêmio de melhor jogador do mundo da FIFA?','Lev Yashin','Gianluigi Buffon','Oliver Kahn','Manuel Neuer');
CALL inserir_pergunta(2,'DIFICIL','Qual jogador terminou como artilheiro da Eurocopa de 2020, disputada em 2021?','Cristiano Ronaldo','Patrik Schick','Harry Kane','Karim Benzema');
CALL inserir_pergunta(2,'DIFICIL','Quantos gols Gerd Müller marcou pela Alemanha Ocidental em Copas do Mundo?','14 gols','12 gols','10 gols','16 gols');
CALL inserir_pergunta(2,'DIFICIL','Qual jogador marcou o gol mais rápido da história da Copa América, em 1991?','Dante Poli','Gabriel Batistuta','Ronaldo','Iván Zamorano');
CALL inserir_pergunta(2,'DIFICIL','Qual jogador marcou 17 gols na Champions League na temporada 2013-14?','Cristiano Ronaldo','Lionel Messi','Robert Lewandowski','Zlatan Ibrahimović');
CALL inserir_pergunta(2,'DIFICIL','Qual jogador foi o artilheiro da Copa do Mundo de 1986?','Gary Lineker','Diego Maradona','Careca','Emilio Butragueño');


-- CLUBES: FÁCIL

CALL inserir_pergunta(3,'FACIL','Qual clube é conhecido como Merengue?','Real Madrid','Barcelona','Atlético de Madrid','Sevilla');
CALL inserir_pergunta(3,'FACIL','Qual clube inglês manda seus jogos em Anfield?','Liverpool','Manchester United','Chelsea','Arsenal');
CALL inserir_pergunta(3,'FACIL','Qual clube brasileiro é conhecido como Mengão?','Flamengo','Palmeiras','Corinthians','São Paulo');
CALL inserir_pergunta(3,'FACIL','Qual clube italiano é conhecido como Juventus?','Juventus','Milan','Inter de Milão','Roma');
CALL inserir_pergunta(3,'FACIL','Qual clube espanhol tem como estádio o Camp Nou?','Barcelona','Real Madrid','Valencia','Sevilla');
CALL inserir_pergunta(3,'FACIL','Qual clube inglês tem como estádio o Old Trafford?','Manchester United','Manchester City','Liverpool','Tottenham');
CALL inserir_pergunta(3,'FACIL','Qual clube brasileiro tem como mascote o Porco?','Palmeiras','Santos','Grêmio','Cruzeiro');
CALL inserir_pergunta(3,'FACIL','Qual clube alemão é conhecido como Bayern de Munique?','Bayern de Munique','Borussia Dortmund','Bayer Leverkusen','RB Leipzig');
CALL inserir_pergunta(3,'FACIL','Qual clube brasileiro manda seus jogos na Vila Belmiro?','Santos','Corinthians','Flamengo','Botafogo');
CALL inserir_pergunta(3,'FACIL','Qual clube francês tem como principal estádio o Parc des Princes?','Paris Saint-Germain','Lyon','Monaco','Lille');
CALL inserir_pergunta(3,'FACIL','Qual clube brasileiro é conhecido como Tricolor Paulista?','São Paulo','Fluminense','Grêmio','Bahia');
CALL inserir_pergunta(3,'FACIL','Qual clube inglês é conhecido como Gunners?','Arsenal','Chelsea','Liverpool','Everton');
CALL inserir_pergunta(3,'FACIL','Qual clube brasileiro manda seus jogos na Arena do Grêmio?','Grêmio','Internacional','Juventude','Athletico Paranaense');
CALL inserir_pergunta(3,'FACIL','Qual clube italiano tem as cores vermelho e preto como tradicionais?','Milan','Juventus','Roma','Napoli');
CALL inserir_pergunta(3,'FACIL','Qual clube brasileiro é conhecido como Timão?','Corinthians','Palmeiras','Santos','Vasco da Gama');

-- CLUBES: MÉDIO

CALL inserir_pergunta(3,'MEDIO','Qual clube venceu a Champions League de 2004?','Porto','Monaco','Milan','Liverpool');
CALL inserir_pergunta(3,'MEDIO','Qual clube venceu a primeira edição da Premier League, em 1992-93?','Manchester United','Arsenal','Blackburn Rovers','Liverpool');
CALL inserir_pergunta(3,'MEDIO','Qual clube brasileiro venceu a Libertadores de 2013?','Atlético Mineiro','Corinthians','Fluminense','Grêmio');
CALL inserir_pergunta(3,'MEDIO','Qual clube venceu a Champions League de 2012?','Chelsea','Bayern de Munique','Barcelona','Real Madrid');
CALL inserir_pergunta(3,'MEDIO','Qual clube brasileiro conquistou a Libertadores de 2019?','Flamengo','River Plate','Palmeiras','Grêmio');
CALL inserir_pergunta(3,'MEDIO','Qual clube italiano venceu a Champions League de 2007?','Milan','Inter de Milão','Roma','Juventus');
CALL inserir_pergunta(3,'MEDIO','Qual clube inglês venceu a Champions League de 1999?','Manchester United','Arsenal','Liverpool','Chelsea');
CALL inserir_pergunta(3,'MEDIO','Qual clube brasileiro foi campeão mundial interclubes em 1981?','Flamengo','São Paulo','Santos','Grêmio');
CALL inserir_pergunta(3,'MEDIO','Qual clube espanhol venceu a Europa League de 2020?','Sevilla','Atlético de Madrid','Villarreal','Valencia');
CALL inserir_pergunta(3,'MEDIO','Qual clube venceu a Champions League de 2013?','Bayern de Munique','Borussia Dortmund','Real Madrid','Barcelona');
CALL inserir_pergunta(3,'MEDIO','Qual clube brasileiro conquistou a Libertadores de 2011?','Santos','Corinthians','Flamengo','Internacional');
CALL inserir_pergunta(3,'MEDIO','Qual clube inglês venceu a Premier League de forma invicta na temporada 2003-04?','Arsenal','Chelsea','Manchester United','Liverpool');
CALL inserir_pergunta(3,'MEDIO','Qual clube venceu a Champions League de 2005 na final conhecida como Milagre de Istambul?','Liverpool','Milan','Chelsea','Barcelona');
CALL inserir_pergunta(3,'MEDIO','Qual clube brasileiro venceu a Libertadores de 1999?','Palmeiras','Vasco da Gama','Cruzeiro','São Paulo');
CALL inserir_pergunta(3,'MEDIO','Qual clube venceu a Champions League de 2010?','Inter de Milão','Bayern de Munique','Barcelona','Manchester United');

-- CLUBES: DIFÍCIL

CALL inserir_pergunta(3,'DIFICIL','Qual clube venceu a primeira edição da Copa Libertadores, em 1960?','Peñarol','Olimpia','Santos','Nacional');
CALL inserir_pergunta(3,'DIFICIL','Qual clube venceu a primeira edição da Copa dos Campeões da Europa, em 1956?','Real Madrid','Milan','Benfica','Reims');
CALL inserir_pergunta(3,'DIFICIL','Qual clube brasileiro conquistou o primeiro Campeonato Brasileiro, em 1971?','Atlético Mineiro','São Paulo','Palmeiras','Botafogo');
CALL inserir_pergunta(3,'DIFICIL','Qual clube venceu a Copa Intercontinental de 2004?','Porto','Once Caldas','Boca Juniors','Milan');
CALL inserir_pergunta(3,'DIFICIL','Qual clube venceu a Copa Libertadores de 1987?','Peñarol','América de Cali','Nacional','Colo-Colo');
CALL inserir_pergunta(3,'DIFICIL','Qual clube venceu a Champions League de 1997?','Borussia Dortmund','Juventus','Real Madrid','Ajax');
CALL inserir_pergunta(3,'DIFICIL','Qual clube venceu a Copa Libertadores de 1995?','Grêmio','Atlético Nacional','Palmeiras','River Plate');
CALL inserir_pergunta(3,'DIFICIL','Qual clube venceu a Champions League de 1986?','Steaua Bucareste','Barcelona','Liverpool','Juventus');
CALL inserir_pergunta(3,'DIFICIL','Qual clube brasileiro venceu a Copa Intercontinental de 1992?','São Paulo','Santos','Flamengo','Corinthians');
CALL inserir_pergunta(3,'DIFICIL','Qual clube venceu a Champions League de 2001?','Bayern de Munique','Valencia','Real Madrid','Manchester United');
CALL inserir_pergunta(3,'DIFICIL','Qual clube venceu a Copa Libertadores de 2008?','LDU Quito','Fluminense','Boca Juniors','São Paulo');
CALL inserir_pergunta(3,'DIFICIL','Qual clube venceu a Champions League de 1991?','Estrela Vermelha','Olympique de Marseille','Milan','Barcelona');
CALL inserir_pergunta(3,'DIFICIL','Qual clube venceu a Copa Libertadores de 2006?','Internacional','São Paulo','Chivas Guadalajara','Boca Juniors');
CALL inserir_pergunta(3,'DIFICIL','Qual clube venceu a Champions League de 1989?','Milan','Steaua Bucareste','Real Madrid','Barcelona');
CALL inserir_pergunta(3,'DIFICIL','Qual clube venceu a Copa Libertadores de 1994?','Vélez Sarsfield','São Paulo','Peñarol','River Plate');

-- COMPETIÇÕES: FÁCIL

CALL inserir_pergunta(4,'FACIL','Qual seleção venceu a Copa do Mundo masculina de 2022?','Argentina','França','Brasil','Croácia');
CALL inserir_pergunta(4,'FACIL','Qual clube venceu a Champions League de 2023?','Manchester City','Real Madrid','Inter de Milão','Bayern de Munique');
CALL inserir_pergunta(4,'FACIL','Quantas seleções disputam a Copa do Mundo masculina desde 2026?','48','32','40','64');
CALL inserir_pergunta(4,'FACIL','Qual país sediou a Copa do Mundo masculina de 2014?','Brasil','África do Sul','Alemanha','Rússia');
CALL inserir_pergunta(4,'FACIL','Qual competição reúne clubes campeões da Europa?','Champions League','Copa América','Eurocopa','Libertadores');
CALL inserir_pergunta(4,'FACIL','Qual seleção venceu a Eurocopa de 2020, disputada em 2021?','Itália','Inglaterra','França','Espanha');
CALL inserir_pergunta(4,'FACIL','Qual clube venceu a Copa Libertadores de 2023?','Fluminense','Boca Juniors','Palmeiras','River Plate');
CALL inserir_pergunta(4,'FACIL','Qual seleção venceu a Copa América de 2021?','Argentina','Brasil','Uruguai','Chile');
CALL inserir_pergunta(4,'FACIL','Qual seleção venceu a Copa do Mundo feminina de 2023?','Espanha','Inglaterra','Estados Unidos','Suécia');
CALL inserir_pergunta(4,'FACIL','Qual competição é disputada entre seleções europeias?','Eurocopa','Libertadores','Copa do Brasil','Champions League');
CALL inserir_pergunta(4,'FACIL','Qual clube venceu a Champions League de 2022?','Real Madrid','Liverpool','Manchester City','Chelsea');
CALL inserir_pergunta(4,'FACIL','Qual país sediou a Copa do Mundo masculina de 2018?','Rússia','Brasil','Alemanha','Catar');
CALL inserir_pergunta(4,'FACIL','Qual seleção venceu a Copa do Mundo masculina de 2010?','Espanha','Holanda','Alemanha','Argentina');
CALL inserir_pergunta(4,'FACIL','Qual competição nacional brasileira é disputada em formato eliminatório?','Copa do Brasil','Campeonato Brasileiro Série A','Campeonato Brasileiro Série B','Campeonato Paulista');
CALL inserir_pergunta(4,'FACIL','Qual seleção venceu a Copa do Mundo masculina de 2002?','Brasil','Alemanha','Itália','França');

-- COMPETIÇÕES: MÉDIO

CALL inserir_pergunta(4,'MEDIO','Qual clube venceu a primeira edição do Mundial de Clubes da FIFA em 2000?','Corinthians','Real Madrid','Manchester United','Vasco da Gama');
CALL inserir_pergunta(4,'MEDIO','Qual seleção venceu a Eurocopa de 2016?','Portugal','França','Alemanha','Espanha');
CALL inserir_pergunta(4,'MEDIO','Qual clube venceu a Copa Libertadores de 2020?','Palmeiras','Santos','River Plate','Boca Juniors');
CALL inserir_pergunta(4,'MEDIO','Qual seleção venceu a Copa América de 2019?','Brasil','Peru','Argentina','Chile');
CALL inserir_pergunta(4,'MEDIO','Qual clube venceu a Champions League de 2019?','Liverpool','Tottenham','Ajax','Barcelona');
CALL inserir_pergunta(4,'MEDIO','Qual seleção venceu a Copa do Mundo masculina de 1998?','França','Brasil','Alemanha','Itália');
CALL inserir_pergunta(4,'MEDIO','Qual clube venceu a Copa Libertadores de 2012?','Corinthians','Boca Juniors','Santos','Fluminense');
CALL inserir_pergunta(4,'MEDIO','Qual seleção venceu a Eurocopa de 2004?','Grécia','Portugal','República Tcheca','França');
CALL inserir_pergunta(4,'MEDIO','Qual clube venceu a Champions League de 2018?','Real Madrid','Liverpool','Juventus','Bayern de Munique');
CALL inserir_pergunta(4,'MEDIO','Qual seleção venceu a Copa América de 2015?','Chile','Argentina','Brasil','Uruguai');
CALL inserir_pergunta(4,'MEDIO','Qual clube venceu a Copa Libertadores de 2017?','Grêmio','Lanús','River Plate','Flamengo');
CALL inserir_pergunta(4,'MEDIO','Qual seleção venceu a Copa do Mundo masculina de 2006?','Itália','França','Alemanha','Brasil');
CALL inserir_pergunta(4,'MEDIO','Qual clube venceu a Champions League de 2009?','Barcelona','Manchester United','Chelsea','Arsenal');
CALL inserir_pergunta(4,'MEDIO','Qual seleção venceu a Copa do Mundo masculina de 1994?','Brasil','Itália','Suécia','Argentina');
CALL inserir_pergunta(4,'MEDIO','Qual clube venceu a Copa Libertadores de 2015?','River Plate','Tigres','Atlético Nacional','Boca Juniors');

-- COMPETIÇÕES: DIFÍCIL

CALL inserir_pergunta(4,'DIFICIL','Qual seleção venceu a primeira edição da Eurocopa, em 1960?','União Soviética','Iugoslávia','França','Espanha');
CALL inserir_pergunta(4,'DIFICIL','Qual clube venceu a primeira edição da Copa Intercontinental, em 1960?','Real Madrid','Peñarol','Benfica','Santos');
CALL inserir_pergunta(4,'DIFICIL','Qual seleção venceu a Copa América de 1999?','Brasil','Uruguai','Argentina','Colômbia');
CALL inserir_pergunta(4,'DIFICIL','Qual clube venceu a Champions League de 1993?','Olympique de Marseille','Milan','Barcelona','Porto');
CALL inserir_pergunta(4,'DIFICIL','Qual seleção venceu a Copa do Mundo masculina de 1934?','Itália','Tchecoslováquia','Alemanha','Hungria');
CALL inserir_pergunta(4,'DIFICIL','Qual clube venceu a Copa Libertadores de 1988?','Nacional','Newell’s Old Boys','América de Cali','Olimpia');
CALL inserir_pergunta(4,'DIFICIL','Qual seleção venceu a Copa das Confederações de 2013?','Brasil','Espanha','Itália','México');
CALL inserir_pergunta(4,'DIFICIL','Qual clube venceu a Champions League de 1987?','Porto','Bayern de Munique','Ajax','Real Madrid');
CALL inserir_pergunta(4,'DIFICIL','Qual seleção venceu a Copa do Mundo masculina de 1978?','Argentina','Holanda','Brasil','Itália');
CALL inserir_pergunta(4,'DIFICIL','Qual clube venceu a Copa Libertadores de 1991?','Colo-Colo','Olimpia','São Paulo','Boca Juniors');
CALL inserir_pergunta(4,'DIFICIL','Qual seleção venceu a Eurocopa de 1992?','Dinamarca','Alemanha','Holanda','Suécia');
CALL inserir_pergunta(4,'DIFICIL','Qual clube venceu a Champions League de 1983?','Hamburgo','Juventus','Liverpool','Roma');
CALL inserir_pergunta(4,'DIFICIL','Qual seleção venceu a Copa do Mundo masculina de 1954?','Alemanha Ocidental','Hungria','Brasil','Uruguai');
CALL inserir_pergunta(4,'DIFICIL','Qual clube venceu a Copa Libertadores de 2004?','Once Caldas','Boca Juniors','São Paulo','Santos');
CALL inserir_pergunta(4,'DIFICIL','Qual seleção venceu a Copa América de 2001?','Colômbia','México','Brasil','Argentina');


-- SELEÇÕES: FÁCIL

CALL inserir_pergunta(5,'FACIL','Qual seleção venceu a Copa do Mundo masculina de 1958?','Brasil','Suécia','Alemanha Ocidental','Argentina');
CALL inserir_pergunta(5,'FACIL','Qual seleção é conhecida como Albiceleste?','Argentina','Brasil','Uruguai','Chile');
CALL inserir_pergunta(5,'FACIL','Qual seleção venceu a Copa do Mundo masculina de 2014?','Alemanha','Argentina','Brasil','Holanda');
CALL inserir_pergunta(5,'FACIL','Qual seleção tem como apelido Canarinho?','Brasil','Colômbia','Equador','Peru');
CALL inserir_pergunta(5,'FACIL','Qual seleção venceu a Copa do Mundo masculina de 2018?','França','Croácia','Bélgica','Alemanha');
CALL inserir_pergunta(5,'FACIL','Qual seleção tem como principal rival histórica o Brasil na América do Sul?','Argentina','México','Estados Unidos','Canadá');
CALL inserir_pergunta(5,'FACIL','Qual seleção venceu a Copa do Mundo masculina de 2006?','Itália','França','Alemanha','Portugal');
CALL inserir_pergunta(5,'FACIL','Qual seleção é conhecida como Fúria?','Espanha','Portugal','Itália','França');
CALL inserir_pergunta(5,'FACIL','Qual seleção venceu a Copa do Mundo masculina de 1998?','França','Brasil','Alemanha','Argentina');
CALL inserir_pergunta(5,'FACIL','Qual seleção tem como apelido Celeste Olímpica?','Uruguai','Paraguai','Chile','Peru');
CALL inserir_pergunta(5,'FACIL','Qual seleção venceu a Copa do Mundo masculina de 2022?','Argentina','França','Croácia','Marrocos');
CALL inserir_pergunta(5,'FACIL','Qual seleção africana chegou à semifinal da Copa do Mundo masculina de 2022?','Marrocos','Senegal','Gana','Camarões');
CALL inserir_pergunta(5,'FACIL','Qual seleção venceu a Copa do Mundo masculina de 1970?','Brasil','Itália','Alemanha Ocidental','Inglaterra');
CALL inserir_pergunta(5,'FACIL','Qual seleção europeia tem como apelido os Três Leões?','Inglaterra','França','Alemanha','Bélgica');
CALL inserir_pergunta(5,'FACIL','Qual seleção venceu a Copa do Mundo masculina de 2010?','Espanha','Holanda','Alemanha','Brasil');

-- SELEÇÕES: MÉDIO

CALL inserir_pergunta(5,'MEDIO','Qual seleção eliminou o Brasil na Copa do Mundo de 1982?','Itália','Argentina','Alemanha Ocidental','França');
CALL inserir_pergunta(5,'MEDIO','Qual seleção venceu a Eurocopa de 2004?','Grécia','Portugal','França','República Tcheca');
CALL inserir_pergunta(5,'MEDIO','Qual seleção venceu a Copa América de 2011?','Uruguai','Paraguai','Brasil','Argentina');
CALL inserir_pergunta(5,'MEDIO','Qual seleção venceu a Copa do Mundo masculina de 1990?','Alemanha Ocidental','Argentina','Itália','Brasil');
CALL inserir_pergunta(5,'MEDIO','Qual seleção perdeu a final da Copa do Mundo de 2014 para a Alemanha?','Argentina','Brasil','Holanda','França');
CALL inserir_pergunta(5,'MEDIO','Qual seleção venceu a Copa do Mundo masculina de 1986?','Argentina','Alemanha Ocidental','Brasil','França');
CALL inserir_pergunta(5,'MEDIO','Qual seleção venceu a Eurocopa de 2008?','Espanha','Alemanha','Rússia','Itália');
CALL inserir_pergunta(5,'MEDIO','Qual seleção venceu a Copa América de 2016?','Chile','Argentina','Brasil','Colômbia');
CALL inserir_pergunta(5,'MEDIO','Qual seleção foi vice-campeã da Copa do Mundo de 2010?','Holanda','Alemanha','Uruguai','Brasil');
CALL inserir_pergunta(5,'MEDIO','Qual seleção venceu a Copa do Mundo masculina de 1974?','Alemanha Ocidental','Holanda','Brasil','Argentina');
CALL inserir_pergunta(5,'MEDIO','Qual seleção venceu a Copa do Mundo masculina de 1966?','Inglaterra','Alemanha Ocidental','Portugal','União Soviética');
CALL inserir_pergunta(5,'MEDIO','Qual seleção venceu a Copa América de 1993?','Argentina','México','Colômbia','Brasil');
CALL inserir_pergunta(5,'MEDIO','Qual seleção venceu a Copa do Mundo masculina de 1954?','Alemanha Ocidental','Hungria','Brasil','Uruguai');
CALL inserir_pergunta(5,'MEDIO','Qual seleção venceu a Eurocopa de 1988?','Holanda','União Soviética','Alemanha Ocidental','Itália');
CALL inserir_pergunta(5,'MEDIO','Qual seleção venceu a Copa do Mundo masculina de 1930?','Uruguai','Argentina','Brasil','Itália');

-- SELEÇÕES: DIFÍCIL

CALL inserir_pergunta(5,'DIFICIL','Qual seleção venceu a primeira edição da Copa do Mundo masculina, em 1930?','Uruguai','Argentina','Brasil','Itália');
CALL inserir_pergunta(5,'DIFICIL','Qual seleção venceu a Copa do Mundo masculina de 1950?','Uruguai','Brasil','Suécia','Espanha');
CALL inserir_pergunta(5,'DIFICIL','Qual seleção venceu a Eurocopa de 1976?','Tchecoslováquia','Alemanha Ocidental','Holanda','Iugoslávia');
CALL inserir_pergunta(5,'DIFICIL','Qual seleção venceu a Copa América de 1987?','Uruguai','Chile','Argentina','Brasil');
CALL inserir_pergunta(5,'DIFICIL','Qual seleção venceu a Copa do Mundo masculina de 1938?','Itália','Hungria','Brasil','França');
CALL inserir_pergunta(5,'DIFICIL','Qual seleção venceu a Eurocopa de 1968?','Itália','Iugoslávia','Inglaterra','União Soviética');
CALL inserir_pergunta(5,'DIFICIL','Qual seleção venceu a Copa América de 1991?','Argentina','Brasil','Chile','Colômbia');
CALL inserir_pergunta(5,'DIFICIL','Qual seleção venceu a Copa do Mundo masculina de 1962?','Brasil','Tchecoslováquia','Chile','Hungria');
CALL inserir_pergunta(5,'DIFICIL','Qual seleção venceu a Eurocopa de 1984?','França','Espanha','Dinamarca','Alemanha Ocidental');
CALL inserir_pergunta(5,'DIFICIL','Qual seleção venceu a Copa América de 2007?','Brasil','Argentina','México','Uruguai');
CALL inserir_pergunta(5,'DIFICIL','Qual seleção venceu a Copa do Mundo masculina de 1934?','Itália','Tchecoslováquia','Alemanha','Hungria');
CALL inserir_pergunta(5,'DIFICIL','Qual seleção venceu a Eurocopa de 1996?','Alemanha','República Tcheca','Inglaterra','França');
CALL inserir_pergunta(5,'DIFICIL','Qual seleção venceu a Copa América de 1975?','Peru','Colômbia','Brasil','Chile');
CALL inserir_pergunta(5,'DIFICIL','Qual seleção venceu a Copa do Mundo masculina de 1954 após derrotar a Hungria na final?','Alemanha Ocidental','Brasil','Uruguai','Inglaterra');
CALL inserir_pergunta(5,'DIFICIL','Qual seleção venceu a Eurocopa de 1964?','Espanha','União Soviética','Hungria','Dinamarca');

-- CONFERÊNCIA FINAL

SELECT
    c.nome AS categoria,
    p.dificuldade,
    COUNT(p.id) AS total_perguntas
FROM categoria c
LEFT JOIN pergunta p ON p.categoria_id = c.id
GROUP BY c.id, c.nome, p.dificuldade
ORDER BY c.id, p.dificuldade;

SELECT COUNT(*) AS total_perguntas FROM pergunta;
SELECT COUNT(*) AS total_alternativas FROM alternativa;

DROP PROCEDURE inserir_pergunta;
