import java.sql.Connection;
import java.sql.PreparedStatement;
import model.Administrador;
import util.Conexao;
import util.SenhaUtil;

public class CriarAdministrador {

    public static void main(String[] args) {
        String sql = "INSERT INTO usuario (nome, email, senha_hash, tipo) VALUES (?, ?, ?, 'ADMIN')";

        try (Connection conexao = Conexao.conectar();
             PreparedStatement stmt = conexao.prepareStatement(sql)) {

            stmt.setString(1, "Administrador");
            stmt.setString(2, "admin@footballquiz.com");
            stmt.setString(3, SenhaUtil.gerarHash("Admin123!"));

            stmt.executeUpdate();

            System.out.println("Administrador criado com sucesso!");

        } catch (Exception e) {
            System.out.println("Erro: " + e.getMessage());
        }
    }
    
}
