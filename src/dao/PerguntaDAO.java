package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Pergunta;
import model.Categoria;
import model.Alternativa;
import util.Conexao;

public class PerguntaDAO {

    public boolean cadastrar(Pergunta pergunta) {
        String sql = "INSERT INTO pergunta (categoria_id, enunciado, dificuldade, ativa) VALUES (?, ?, ?, ?)";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement stmt = conexao.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS)) {

            stmt.setInt(1, pergunta.getCategoria().getId());
            stmt.setString(2, pergunta.getEnunciado());
            stmt.setString(3, pergunta.getDificuldade());
            stmt.setBoolean(4, pergunta.isAtiva());

            stmt.executeUpdate();

            try (ResultSet rs = stmt.getGeneratedKeys()) {
                if (rs.next()) {
                    int id = rs.getInt(1);

                    for (Alternativa alternativa : pergunta.getAlternativas()) {
                        cadastrarAlternativa(conexao, id, alternativa);
                    }
                }
            }

            return true;

        } catch (SQLException e) {
            System.out.println("Erro ao cadastrar pergunta: " + e.getMessage());
            return false;
        }
    }

    private void cadastrarAlternativa(Connection conexao, int perguntaId, Alternativa alternativa) throws SQLException {
        String sql = "INSERT INTO alternativa (pergunta_id, texto, correta) VALUES (?, ?, ?)";

        try (PreparedStatement stmt = conexao.prepareStatement(sql)) {
            stmt.setInt(1, perguntaId);
            stmt.setString(2, alternativa.getTexto());
            stmt.setBoolean(3, alternativa.isCorreta());
            stmt.executeUpdate();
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
                perguntas.add(pergunta);
            }

        } catch (SQLException e) {
            System.out.println("Erro ao listar perguntas: " + e.getMessage());
        }

        return perguntas;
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

            try (PreparedStatement stmt = conexao.prepareStatement(sql)) {
                stmt.setInt(1, pergunta.getCategoria().getId());
                stmt.setString(2, pergunta.getEnunciado());
                stmt.setString(3, pergunta.getDificuldade());
                stmt.setBoolean(4, pergunta.isAtiva());
                stmt.setInt(5, pergunta.getId());
                stmt.executeUpdate();
            }

            String excluir = "DELETE FROM alternativa WHERE pergunta_id = ?";

            try (PreparedStatement stmt = conexao.prepareStatement(excluir)) {
                stmt.setInt(1, pergunta.getId());
                stmt.executeUpdate();
            }

            for (Alternativa alternativa : pergunta.getAlternativas()) {
                cadastrarAlternativa(conexao, pergunta.getId(), alternativa);
            }

            conexao.commit();
            return true;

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
            stmt.executeUpdate();

            return true;

        } catch (SQLException e) {
            System.out.println("Erro ao excluir pergunta: " + e.getMessage());
            return false;
        }
    }

}