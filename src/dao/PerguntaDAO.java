
package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Pergunta;
import model.Categoria;
import model.Alternativa;
import util.Conexao;

public class PerguntaDAO {

    public boolean cadastrar(Pergunta pergunta) {
        String sql = "INSERT INTO pergunta (categoria_id, enunciado, dificuldade, ativa) VALUES (?, ?, ?, ?)";

        try (Connection conexao = Conexao.conectar()) {
            conexao.setAutoCommit(false);

            try (PreparedStatement stmt = conexao.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                stmt.setInt(1, pergunta.getCategoria().getId());
                stmt.setString(2, pergunta.getEnunciado());
                stmt.setString(3, pergunta.getDificuldade());
                stmt.setBoolean(4, pergunta.isAtiva());
                stmt.executeUpdate();

                try (ResultSet rs = stmt.getGeneratedKeys()) {
                    if (!rs.next()) {
                        throw new SQLException("Não foi possível obter o ID da pergunta.");
                    }

                    inserirAlternativas(conexao, rs.getInt(1), pergunta.getAlternativas());
                }
            }

            conexao.commit();
            return true;

        } catch (SQLException e) {
            System.out.println("Erro ao cadastrar pergunta: " + e.getMessage());
            return false;
        }
    }

    private void inserirAlternativas(Connection conexao, int perguntaId, List<Alternativa> alternativas) throws SQLException {
        String sql = "INSERT INTO alternativa (pergunta_id, texto, correta) VALUES (?, ?, ?)";

        try (PreparedStatement stmt = conexao.prepareStatement(sql)) {
            for (Alternativa alternativa : alternativas) {
                stmt.setInt(1, perguntaId);
                stmt.setString(2, alternativa.getTexto());
                stmt.setBoolean(3, alternativa.isCorreta());
                stmt.addBatch();
            }

            stmt.executeBatch();
        }
    }

    public List<Pergunta> listar() {
        List<Pergunta> perguntas = new ArrayList<>();

        String sql = "SELECT p.*, c.nome AS categoria_nome, c.descricao AS categoria_descricao, c.ativa AS categoria_ativa "
                   + "FROM pergunta p INNER JOIN categoria c ON p.categoria_id = c.id";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement stmt = conexao.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                perguntas.add(mapearPergunta(conexao, rs));
            }

        } catch (SQLException e) {
            System.out.println("Erro ao listar perguntas: " + e.getMessage());
        }

        return perguntas;
    }

    public List<Pergunta> listarParaQuiz(int categoriaId, String dificuldade) {
        List<Pergunta> perguntas = new ArrayList<>();

        String sql = "SELECT p.*, c.nome AS categoria_nome, c.descricao AS categoria_descricao, c.ativa AS categoria_ativa "
                   + "FROM pergunta p "
                   + "INNER JOIN categoria c ON p.categoria_id = c.id "
                   + "WHERE p.categoria_id = ? AND p.dificuldade = ? "
                   + "AND p.ativa = TRUE AND c.ativa = TRUE "
                   + "ORDER BY RAND() LIMIT 10";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement stmt = conexao.prepareStatement(sql)) {

            stmt.setInt(1, categoriaId);
            stmt.setString(2, dificuldade);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    perguntas.add(mapearPergunta(conexao, rs));
                }
            }

        } catch (SQLException e) {
            System.out.println("Erro ao buscar perguntas para o quiz: " + e.getMessage());
        }

        return perguntas;
    }

    private Pergunta mapearPergunta(Connection conexao, ResultSet rs) throws SQLException {
        Categoria categoria = new Categoria(
            rs.getInt("categoria_id"),
            rs.getString("categoria_nome"),
            rs.getString("categoria_descricao"),
            rs.getBoolean("categoria_ativa")
        );

        Pergunta pergunta = new Pergunta(
            rs.getInt("id"),
            categoria,
            rs.getString("enunciado"),
            rs.getString("dificuldade"),
            rs.getBoolean("ativa")
        );

        pergunta.setAlternativas(buscarAlternativas(conexao, pergunta.getId()));

        return pergunta;
    }

    private List<Alternativa> buscarAlternativas(Connection conexao, int perguntaId) throws SQLException {
        List<Alternativa> alternativas = new ArrayList<>();
        String sql = "SELECT * FROM alternativa WHERE pergunta_id = ?";

        try (PreparedStatement stmt = conexao.prepareStatement(sql)) {
            stmt.setInt(1, perguntaId);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    alternativas.add(new Alternativa(
                        rs.getInt("id"),
                        rs.getString("texto"),
                        rs.getBoolean("correta")
                    ));
                }
            }
        }

        return alternativas;
    }

    public boolean atualizar(Pergunta pergunta) {
        String sql = "UPDATE pergunta SET categoria_id = ?, enunciado = ?, dificuldade = ?, ativa = ? WHERE id = ?";

        try (Connection conexao = Conexao.conectar()) {
            conexao.setAutoCommit(false);

            try {
                try (PreparedStatement stmt = conexao.prepareStatement(sql)) {
                    stmt.setInt(1, pergunta.getCategoria().getId());
                    stmt.setString(2, pergunta.getEnunciado());
                    stmt.setString(3, pergunta.getDificuldade());
                    stmt.setBoolean(4, pergunta.isAtiva());
                    stmt.setInt(5, pergunta.getId());

                    if (stmt.executeUpdate() == 0) {
                        throw new SQLException("Pergunta não encontrada.");
                    }
                }

                try (PreparedStatement stmt = conexao.prepareStatement("DELETE FROM alternativa WHERE pergunta_id = ?")) {
                    stmt.setInt(1, pergunta.getId());
                    stmt.executeUpdate();
                }

                inserirAlternativas(conexao, pergunta.getId(), pergunta.getAlternativas());

                conexao.commit();
                return true;

            } catch (SQLException e) {
                conexao.rollback();
                throw e;
            }

        } catch (SQLException e) {
            System.out.println("Erro ao atualizar pergunta: " + e.getMessage());
            return false;
        }
    }

    public boolean excluir(int id) {
        String sql = "UPDATE pergunta SET ativa = FALSE WHERE id = ?";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement stmt = conexao.prepareStatement(sql)) {

            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;

        } catch (SQLException e) {
            System.out.println("Erro ao excluir pergunta: " + e.getMessage());
            return false;
        }
    }
}
