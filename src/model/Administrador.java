package model;

public class Administrador extends Usuario {

    public Administrador(int id, String nome, String email, String senha, boolean ativo) {
        super(id, nome, email, senha, ativo);
    }

    @Override
    public String getTipo() {
        return "ADMIN";
    }

    @Override
    public boolean temPermissaoAdministrativa() {
        return true;
    }
}