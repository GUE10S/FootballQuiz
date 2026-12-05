
package model;

import interfaces.Pontuavel;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class Partida implements Pontuavel {

    private int id;
    private Jogador jogador;
    private Categoria categoria;
    private String dificuldade;
    private LocalDateTime dataInicio;
    private LocalDateTime dataFim;
    private int acertos;
    private int erros;
    private List<RespostaPartida> respostas;

    public Partida(int id, Jogador jogador, Categoria categoria, String dificuldade) {
        this.id = id;
        this.jogador = jogador;
        this.categoria = categoria;
        this.dificuldade = dificuldade;
        this.dataInicio = LocalDateTime.now();
        this.respostas = new ArrayList<>();
    }

    @Override
    public int calcularPontuacao() {
        int pontosPorAcerto;

        switch (dificuldade) {
            case "FACIL":
                pontosPorAcerto = 10;
                break;
            case "MEDIO":
                pontosPorAcerto = 20;
                break;
            case "DIFICIL":
                pontosPorAcerto = 30;
                break;
            default:
                pontosPorAcerto = 0;
        }

        return acertos * pontosPorAcerto;
    }

    public int getPontuacao() {
        return calcularPontuacao();
    }

    public void adicionarResposta(RespostaPartida resposta) {
        if (resposta == null || resposta.getPergunta() == null || dataFim != null) {
            return;
        }

        for (RespostaPartida existente : respostas) {
            if (existente.getPergunta() != null
                    && existente.getPergunta().getId() == resposta.getPergunta().getId()) {
                return;
            }
        }

        respostas.add(resposta);

        if (resposta.isAcertou()) {
            acertos++;
        } else {
            erros++;
        }
    }

    public void finalizar() {
        if (dataFim == null) {
            dataFim = LocalDateTime.now();
        }
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public Jogador getJogador() {
        return jogador;
    }

    public void setJogador(Jogador jogador) {
        this.jogador = jogador;
    }

    public Categoria getCategoria() {
        return categoria;
    }

    public void setCategoria(Categoria categoria) {
        this.categoria = categoria;
    }

    public String getDificuldade() {
        return dificuldade;
    }

    public void setDificuldade(String dificuldade) {
        this.dificuldade = dificuldade;
    }

    public LocalDateTime getDataInicio() {
        return dataInicio;
    }

    public LocalDateTime getDataFim() {
        return dataFim;
    }

    public int getAcertos() {
        return acertos;
    }

    public int getErros() {
        return erros;
    }

    public int getTotalPerguntas() {
        return respostas.size();
    }

    public List<RespostaPartida> getRespostas() {
        return Collections.unmodifiableList(respostas);
    }
}
