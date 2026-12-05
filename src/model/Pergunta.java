package model;

import java.util.ArrayList;
import java.util.List;

public class Pergunta {

    private int id;
    private Categoria categoria;
    private String enunciado;
    private String dificuldade;
    private boolean ativa;
    private List<Alternativa> alternativas;

    public Pergunta(int id, Categoria categoria, String enunciado, String dificuldade, boolean ativa) {
        this.id = id;
        this.categoria = categoria;
        this.enunciado = enunciado;
        this.dificuldade = dificuldade;
        this.ativa = ativa;
        this.alternativas = new ArrayList<>();
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public Categoria getCategoria() {
        return categoria;
    }

    public void setCategoria(Categoria categoria) {
        this.categoria = categoria;
    }

    public String getEnunciado() {
        return enunciado;
    }

    public void setEnunciado(String enunciado) {
        this.enunciado = enunciado;
    }

    public String getDificuldade() {
        return dificuldade;
    }

    public void setDificuldade(String dificuldade) {
        this.dificuldade = dificuldade;
    }

    public boolean isAtiva() {
        return ativa;
    }

    public void setAtiva(boolean ativa) {
        this.ativa = ativa;
    }

    public List<Alternativa> getAlternativas() {
        return alternativas;
    }
    
    public void setAlternativas(List<Alternativa> alternativas) {
        this.alternativas = alternativas;
    }

    public void adicionarAlternativa(Alternativa alternativa) {
        alternativas.add(alternativa);
    }
}