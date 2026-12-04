package model;

public class Jogador extends Usuario {

    public Jogador(int id, String nome, String email, String senha, boolean ativo) {
        super(id, nome, email, senha, ativo);
    }

    @Override
    public String getTipo() {
        return "JOGADOR";
    }

    @Override
    public boolean temPermissaoAdministrativa() {
        return false;
    }
}