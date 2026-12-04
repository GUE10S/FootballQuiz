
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

INSERT INTO pergunta
(id, categoria_id, enunciado, dificuldade)
VALUES
(1, 1, 'Em 2009, Cristiano Ronaldo foi transferido do Manchester United para qual clube?', 'FACIL'),
(2, 1, 'Em 2017, Neymar deixou o Barcelona para jogar em qual clube?', 'MEDIO'),
(3, 2, 'Quantos gols Lionel Messi marcou durante o ano civil de 2012, considerando todas as competições oficiais?', 'DIFICIL'),
(4, 2, 'Contra qual equipe Lionel Messi marcou cinco gols em uma única partida da Champions League, em 2012?', 'MEDIO'),
(5, 3, 'Qual é o estádio tradicionalmente associado ao Barcelona?', 'FACIL'),
(6, 3, 'Qual clube inglês manda seus jogos no estádio Anfield?', 'FACIL'),
(7, 4, 'Qual clube venceu a primeira edição da Copa Libertadores, em 1960?', 'DIFICIL'),
(8, 4, 'Qual país é o maior campeão da Copa do Mundo masculina de futebol?', 'FACIL'),
(9, 5, 'Qual seleção venceu a Copa do Mundo de 1958?', 'FACIL'),
(10, 5, 'Qual seleção enfrentou a Argentina na final da Copa do Mundo de 2022?', 'FACIL')
ON DUPLICATE KEY UPDATE
enunciado = VALUES(enunciado),
dificuldade = VALUES(dificuldade),
categoria_id = VALUES(categoria_id);

INSERT INTO alternativa
(id, pergunta_id, texto, correta)
VALUES
(1, 1, 'Real Madrid', TRUE),
(2, 1, 'Barcelona', FALSE),
(3, 1, 'Bayern de Munique', FALSE),
(4, 1, 'Juventus', FALSE),

(5, 2, 'Manchester City', FALSE),
(6, 2, 'Paris Saint-Germain', TRUE),
(7, 2, 'Real Madrid', FALSE),
(8, 2, 'Chelsea', FALSE),

(9, 3, '73 gols', FALSE),
(10, 3, '85 gols', FALSE),
(11, 3, '91 gols', TRUE),
(12, 3, '96 gols', FALSE),

(13, 4, 'Chelsea', FALSE),
(14, 4, 'Arsenal', FALSE),
(15, 4, 'Bayer Leverkusen', TRUE),
(16, 4, 'Milan', FALSE),

(17, 5, 'Santiago Bernabéu', FALSE),
(18, 5, 'Camp Nou', TRUE),
(19, 5, 'Anfield', FALSE),
(20, 5, 'Old Trafford', FALSE),

(21, 6, 'Manchester United', FALSE),
(22, 6, 'Arsenal', FALSE),
(23, 6, 'Liverpool', TRUE),
(24, 6, 'Chelsea', FALSE),

(25, 7, 'Santos', FALSE),
(26, 7, 'Peñarol', TRUE),
(27, 7, 'Boca Juniors', FALSE),
(28, 7, 'Independiente', FALSE),

(29, 8, 'Alemanha', FALSE),
(30, 8, 'Argentina', FALSE),
(31, 8, 'Brasil', TRUE),
(32, 8, 'Itália', FALSE),

(33, 9, 'Alemanha', FALSE),
(34, 9, 'Brasil', TRUE),
(35, 9, 'Argentina', FALSE),
(36, 9, 'França', FALSE),

(37, 10, 'Croácia', FALSE),
(38, 10, 'Portugal', FALSE),
(39, 10, 'França', TRUE),
(40, 10, 'Marrocos', FALSE)
ON DUPLICATE KEY UPDATE
texto = VALUES(texto),
correta = VALUES(correta);

SELECT * FROM categoria;

SELECT
    p.id,
    p.enunciado,
    c.nome AS categoria,
    p.dificuldade
FROM pergunta p
INNER JOIN categoria c
    ON p.categoria_id = c.id;

SELECT
    p.id AS pergunta_id,
    p.enunciado,
    a.id AS alternativa_id,
    a.texto,
    a.correta
FROM pergunta p
INNER JOIN alternativa a
    ON p.id = a.pergunta_id
ORDER BY p.id, a.id;

SELECT
    c.nome,
    COUNT(p.id) AS quantidade
FROM categoria c
LEFT JOIN pergunta p
    ON c.id = p.categoria_id
GROUP BY c.id, c.nome;


