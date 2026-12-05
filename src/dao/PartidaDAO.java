package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import util.Conexao;
import java.util.ArrayList;
import java.util.List;

public class PartidaDAO {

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
}