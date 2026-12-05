
package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Partida;
import model.RespostaPartida;
import util.Conexao;

public class PartidaDAO {

    public boolean iniciarPartida(Partida partida) {
        String sql = "INSERT INTO partida "
                + "(usuario_id, categoria_id, dificuldade, total_perguntas) "
                + "VALUES (?, ?, ?, 10)";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement stmt = conexao.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            stmt.setInt(1, partida.getJogador().getId());
            stmt.setInt(2, partida.getCategoria().getId());
            stmt.setString(3, partida.getDificuldade());

            stmt.executeUpdate();

            try (ResultSet rs = stmt.getGeneratedKeys()) {
                if (rs.next()) {
                    partida.setId(rs.getInt(1));
                    return true;
                }
            }

        } catch (SQLException e) {
            System.out.println("Erro ao iniciar partida: " + e.getMessage());
        }

        return false;
    }

    public boolean registrarResposta(int partidaId, RespostaPartida resposta) {
        if (resposta == null || resposta.getPergunta() == null
                || resposta.getAlternativaSelecionada() == null) {
            return false;
        }

        String sql = "INSERT INTO resposta_partida "
                + "(partida_id, pergunta_id, alternativa_id, acertou, pontos_obtidos) "
                + "VALUES (?, ?, ?, ?, ?)";

        try (Connection conexao = Conexao.conectar()) {
            conexao.setAutoCommit(false);

            try {
                String verificar = "SELECT status FROM partida WHERE id = ? FOR UPDATE";

                try (PreparedStatement stmt = conexao.prepareStatement(verificar)) {
                    stmt.setInt(1, partidaId);

                    try (ResultSet rs = stmt.executeQuery()) {
                        if (!rs.next() || !"EM_ANDAMENTO".equals(rs.getString("status"))) {
                            throw new SQLException("Partida não está em andamento.");
                        }
                    }
                }

                try (PreparedStatement stmt = conexao.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                    stmt.setInt(1, partidaId);
                    stmt.setInt(2, resposta.getPergunta().getId());
                    stmt.setInt(3, resposta.getAlternativaSelecionada().getId());
                    stmt.setBoolean(4, resposta.isAcertou());
                    stmt.setInt(5, resposta.getPontosObtidos());

                    stmt.executeUpdate();

                    try (ResultSet rs = stmt.getGeneratedKeys()) {
                        if (rs.next()) {
                            resposta.setId(rs.getInt(1));
                        }
                    }
                }

                String atualizar = "UPDATE partida SET "
                        + "acertos = acertos + ?, "
                        + "erros = erros + ?, "
                        + "pontuacao = pontuacao + ? "
                        + "WHERE id = ?";

                try (PreparedStatement stmt = conexao.prepareStatement(atualizar)) {
                    stmt.setInt(1, resposta.isAcertou() ? 1 : 0);
                    stmt.setInt(2, resposta.isAcertou() ? 0 : 1);
                    stmt.setInt(3, resposta.getPontosObtidos());
                    stmt.setInt(4, partidaId);
                    stmt.executeUpdate();
                }

                conexao.commit();
                return true;

            } catch (SQLException e) {
                conexao.rollback();
                throw e;
            }

        } catch (SQLException e) {
            System.out.println("Erro ao registrar resposta: " + e.getMessage());
            return false;
        }
    }

    public boolean finalizarPartida(int partidaId) {
        String consultar = "SELECT total_perguntas, "
                + "(SELECT COUNT(*) FROM resposta_partida WHERE partida_id = p.id) AS respondidas "
                + "FROM partida p WHERE id = ? AND status = 'EM_ANDAMENTO'";

        String atualizar = "UPDATE partida SET status = 'FINALIZADA', "
                + "data_fim = CURRENT_TIMESTAMP WHERE id = ?";

        try (Connection conexao = Conexao.conectar()) {
            conexao.setAutoCommit(false);

            try {
                try (PreparedStatement stmt = conexao.prepareStatement(consultar)) {
                    stmt.setInt(1, partidaId);

                    try (ResultSet rs = stmt.executeQuery()) {
                        if (!rs.next() || rs.getInt("respondidas") != rs.getInt("total_perguntas")) {
                            throw new SQLException("A partida ainda possui perguntas não respondidas.");
                        }
                    }
                }

                try (PreparedStatement stmt = conexao.prepareStatement(atualizar)) {
                    stmt.setInt(1, partidaId);

                    if (stmt.executeUpdate() == 0) {
                        throw new SQLException("Não foi possível finalizar a partida.");
                    }
                }

                conexao.commit();
                return true;

            } catch (SQLException e) {
                conexao.rollback();
                throw e;
            }

        } catch (SQLException e) {
            System.out.println("Erro ao finalizar partida: " + e.getMessage());
            return false;
        }
    }

    public List<Object[]> listarResultados() {
        List<Object[]> resultados = new ArrayList<>();

        String sql = "SELECT p.id, u.nome, c.nome AS categoria, "
                + "p.dificuldade, p.pontuacao, p.acertos, p.erros, "
                + "p.data_inicio, p.data_fim "
                + "FROM partida p "
                + "INNER JOIN usuario u ON p.usuario_id = u.id "
                + "INNER JOIN categoria c ON p.categoria_id = c.id "
                + "WHERE p.status = 'FINALIZADA' "
                + "ORDER BY p.data_inicio DESC";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement stmt = conexao.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                resultados.add(new Object[]{
                    rs.getInt("id"),
                    rs.getString("nome"),
                    rs.getString("categoria"),
                    rs.getString("dificuldade"),
                    rs.getInt("pontuacao"),
                    rs.getInt("acertos"),
                    rs.getInt("erros"),
                    rs.getTimestamp("data_inicio"),
                    rs.getTimestamp("data_fim")
                });
            }

        } catch (SQLException e) {
            System.out.println("Erro ao listar resultados: " + e.getMessage());
        }

        return resultados;
    }

    public List<Object[]> listarHistorico(int jogadorId) {
        List<Object[]> historico = new ArrayList<>();

        String sql = "SELECT p.id, c.nome AS categoria, p.dificuldade, "
                + "p.pontuacao, p.acertos, p.erros, p.data_inicio, p.data_fim "
                + "FROM partida p "
                + "INNER JOIN categoria c ON p.categoria_id = c.id "
                + "WHERE p.usuario_id = ? AND p.status = 'FINALIZADA' "
                + "ORDER BY p.data_inicio DESC";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement stmt = conexao.prepareStatement(sql)) {

            stmt.setInt(1, jogadorId);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    historico.add(new Object[]{
                        rs.getInt("id"),
                        rs.getString("categoria"),
                        rs.getString("dificuldade"),
                        rs.getInt("pontuacao"),
                        rs.getInt("acertos"),
                        rs.getInt("erros"),
                        rs.getTimestamp("data_inicio"),
                        rs.getTimestamp("data_fim")
                    });
                }
            }

        } catch (SQLException e) {
            System.out.println("Erro ao listar histórico: " + e.getMessage());
        }

        return historico;
    }

    public List<Object[]> listarRanking() {
        List<Object[]> ranking = new ArrayList<>();

        String sql = "SELECT u.id, u.nome, "
                + "COUNT(p.id) AS partidas, "
                + "COALESCE(SUM(p.pontuacao), 0) AS pontuacao_total, "
                + "COALESCE(MAX(p.pontuacao), 0) AS melhor_pontuacao "
                + "FROM usuario u "
                + "LEFT JOIN partida p ON u.id = p.usuario_id "
                + "AND p.status = 'FINALIZADA' "
                + "WHERE u.tipo = 'JOGADOR' AND u.ativo = TRUE "
                + "GROUP BY u.id, u.nome "
                + "ORDER BY pontuacao_total DESC, melhor_pontuacao DESC, u.nome ASC";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement stmt = conexao.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            int posicao = 1;

            while (rs.next()) {
                ranking.add(new Object[]{
                    posicao++,
                    rs.getInt("id"),
                    rs.getString("nome"),
                    rs.getInt("partidas"),
                    rs.getInt("pontuacao_total"),
                    rs.getInt("melhor_pontuacao")
                });
            }

        } catch (SQLException e) {
            System.out.println("Erro ao listar ranking: " + e.getMessage());
        }

        return ranking;
    }
}