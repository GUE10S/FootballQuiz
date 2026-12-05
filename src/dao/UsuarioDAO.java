package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import model.Jogador;
import util.Conexao;
import java.sql.ResultSet;
import model.Usuario;
import model.Administrador;
import util.SenhaUtil;
import java.util.ArrayList;
import java.util.List;

public class UsuarioDAO {

    public boolean cadastrar(Jogador jogador) {
    String sql = "INSERT INTO usuario (nome, email, senha_hash, tipo) VALUES (?, ?, ?, 'JOGADOR')";

    try (Connection conexao = Conexao.conectar();
         PreparedStatement stmt = conexao.prepareStatement(sql)) {

        String senhaHash = SenhaUtil.gerarHash(jogador.getSenha());

        stmt.setString(1, jogador.getNome());
        stmt.setString(2, jogador.getEmail());
        stmt.setString(3, senhaHash);

        stmt.executeUpdate();
        return true;

    } catch (Exception e) {
        System.out.println("Erro ao cadastrar usuário: " + e.getMessage());
        return false;
    }
}
    public Usuario buscarPorEmail(String email) {
    String sql = "SELECT * FROM usuario WHERE email = ? AND ativo = TRUE";
    
    try (Connection conexao = Conexao.conectar();
         PreparedStatement stmt = conexao.prepareStatement(sql)) {

        stmt.setString(1, email);

        try (ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) {
                int id = rs.getInt("id");
                String nome = rs.getString("nome");
                String senha = rs.getString("senha_hash");
                String tipo = rs.getString("tipo");

                if (tipo.equals("ADMIN")) {
                    return new Administrador(id, nome, email, senha, true);
                }

                return new Jogador(id, nome, email, senha, true);
            }
        }

    } catch (SQLException e) {
        System.out.println("Erro ao buscar usuário: " + e.getMessage());
    }

        return null;
}

    public Usuario autenticar(String email, String senha) {
        Usuario usuario = buscarPorEmail(email);

        if (usuario == null) {
            return null;
        }

        try {
            if (SenhaUtil.verificarSenha(senha, usuario.getSenha())) {
                return usuario;
            }
        } catch (Exception e) {
            System.out.println("Erro ao autenticar usuário: " + e.getMessage());
        }

        return null;
    }
    public List<Jogador> listarJogadores() {
        List<Jogador> jogadores = new ArrayList<>();
        String sql = "SELECT id, nome, email, ativo FROM usuario WHERE tipo = 'JOGADOR' ORDER BY nome";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement stmt = conexao.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                Jogador jogador = new Jogador(
                    rs.getInt("id"),
                    rs.getString("nome"),
                    rs.getString("email"),
                    "",
                    rs.getBoolean("ativo")
                );

                jogadores.add(jogador);
            }

        } catch (SQLException e) {
            System.out.println("Erro ao listar jogadores: " + e.getMessage());
        }

        return jogadores;
    }
    public boolean alterarStatus(int id, boolean ativo) {
        String sql = "UPDATE usuario SET ativo = ? WHERE id = ? AND tipo = 'JOGADOR'";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement stmt = conexao.prepareStatement(sql)) {

            stmt.setBoolean(1, ativo);
            stmt.setInt(2, id);

            return stmt.executeUpdate() > 0;

        } catch (SQLException e) {
            System.out.println("Erro ao alterar status: " + e.getMessage());
            return false;
        }
    }
}