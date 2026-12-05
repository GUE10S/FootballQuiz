
package model;

import java.util.ArrayList;
import java.util.Collections;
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

    public boolean validarAlternativas() {
        if (alternativas.size() != 4) {
            return false;
        }

        int corretas = 0;

        for (Alternativa alternativa : alternativas) {
            if (alternativa == null || alternativa.getTexto() == null
                    || alternativa.getTexto().trim().isEmpty()) {
                return false;
            }

            if (alternativa.isCorreta()) {
                corretas++;
            }
        }

        return corretas == 1;
    }

    public Alternativa getAlternativaCorreta() {
        for (Alternativa alternativa : alternativas) {
            if (alternativa != null && alternativa.isCorreta()) {
                return alternativa;
            }
        }

        return null;
    }

    public boolean verificarResposta(Alternativa alternativa) {
        return alternativa != null
                && alternativa.isCorreta()
                && alternativas.contains(alternativa);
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
        return Collections.unmodifiableList(alternativas);
    }

    public void setAlternativas(List<Alternativa> alternativas) {
        this.alternativas = alternativas == null
                ? new ArrayList<>()
                : new ArrayList<>(alternativas);
    }

    public void adicionarAlternativa(Alternativa alternativa) {
        if (alternativa != null) {
            alternativas.add(alternativa);
        }
    }
}
