package model;

public class RespostaPartida {

    private int id;
    private Pergunta pergunta;
    private Alternativa alternativaSelecionada;
    private boolean acertou;
    private int pontosObtidos;

    public RespostaPartida(int id, Pergunta pergunta, Alternativa alternativaSelecionada, boolean acertou, int pontosObtidos) {
        this.id = id;
        this.pergunta = pergunta;
        this.alternativaSelecionada = alternativaSelecionada;
        this.acertou = acertou;
        this.pontosObtidos = pontosObtidos;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public Pergunta getPergunta() {
        return pergunta;
    }

    public void setPergunta(Pergunta pergunta) {
        this.pergunta = pergunta;
    }

    public Alternativa getAlternativaSelecionada() {
        return alternativaSelecionada;
    }

    public void setAlternativaSelecionada(Alternativa alternativaSelecionada) {
        this.alternativaSelecionada = alternativaSelecionada;
    }

    public boolean isAcertou() {
        return acertou;
    }

    public void setAcertou(boolean acertou) {
        this.acertou = acertou;
    }

    public int getPontosObtidos() {
        return pontosObtidos;
    }

    public void setPontosObtidos(int pontosObtidos) {
        this.pontosObtidos = pontosObtidos;
    }
}