# Urna Eletrônica Didática em FPGA DE10-Lite

Projeto final da disciplina de Laboratório: uma urna eletrônica didática descrita em **VHDL** e implementada na placa **Terasic DE10-Lite** (Intel MAX 10 – 10M50DAF484C7G). O sistema é síncrono (`CLOCK_50`) e controlado por uma **Máquina de Estados Finitos (FSM)** que gerencia as etapas de espera, digitação, confirmação e apuração dos votos.

## Integrantes

- Gabriel Costa Begalli Rezende
- Christopher Silvestre Rodrigues Evangelista
- João Victor Souza Santos

---

## 1. Visão geral

O eleitor digita o número do candidato (dois dígitos) nas chaves deslizantes e confirma com um botão. O voto é validado, registrado em um contador do respectivo candidato e o sistema retorna ao estado de espera para o próximo eleitor. Um modo de apuração, ativado por uma chave reservada, exibe a contagem de cada candidato nos displays de sete segmentos.

### Decisões de projeto

| Item | Definição |
|---|---|
| Linguagem / ferramenta | VHDL / Quartus Prime Lite |
| Clock | `CLOCK_50` (50 MHz) |
| Candidatos aceitos | 4 candidatos: **01, 02, 03 e 04** |
| Códigos inválidos | `00` (vazio), `05`–`99` e qualquer dígito BCD maior que 9 |
| Largura dos contadores | 8 bits por candidato (0 a 255 votos) |
| Lógica dos botões | `KEY` é ativo em nível baixo; após o sincronizador/debounce, o sinal interno é ativo em alto |
| Persistência dos votos | Os contadores são mantidos entre eleitores e **zerados apenas pelo reset** (`SW[9]`) |

---

## 2. Mapa de entradas e saídas (DE10-Lite)

A DE10-Lite possui apenas **dois botões (KEY0 e KEY1)** e 10 chaves (SW0–SW9). O mapeamento abaixo considera essa limitação.

### Entradas

| Sinal | Função | Observação |
|---|---|---|
| `CLOCK_50` | Clock do sistema | Base de toda a sincronização |
| `KEY[0]` | **CONFIRMAR** | Em apuração: próximo candidato |
| `KEY[1]` | **CORRIGIR** | Em apuração: candidato anterior |
| `SW[3:0]` | Dígito das **unidades** do candidato | BCD (0–9) |
| `SW[7:4]` | Dígito das **dezenas** do candidato | BCD (0–9) |
| `SW[8]` | **Modo apuração** (1 = exibir resultados) | Só é aceito no estado ESPERA |
| `SW[9]` | **RESET** geral (ativo em 1) | Zera FSM, registradores e contadores |

### Saídas

| Sinal | Função |
|---|---|
| `HEX1`–`HEX0` | Número do candidato digitado (dezena/unidade) |
| `HEX5`–`HEX4` | Número do candidato em apuração |
| `HEX2`–`HEX0` | Contagem de votos do candidato (3 dígitos decimais) na apuração; mensagens de status (`Err`, `FIn`) nos demais estados |
| `LEDR[0]` | Número digitado é um candidato válido |
| `LEDR[1]` | Voto registrado com sucesso (aceso durante CONFIRMADO) |
| `LEDR[8]` | Sistema em modo de apuração |
| `LEDR[9]` | Alerta de erro (código inválido ou confirmação sem digitar) |

> A atribuição de pinos físicos deve seguir o manual da DE10-Lite (arquivo `.qsf` / *Pin Planner*).

---

## 3. Arquitetura

```
 SW[7:0] ──────────────────────────► registrador do voto ──► decodificador de candidato
                                                │                     │
 KEY[0] ─► sync + debounce ─► detector de borda ─┤                     ▼
 KEY[1] ─► sync + debounce ─► detector de borda ─┼──► FSM ──► contadores (cand. 1..4)
 SW[8]  ─► sync ──────────────────────────────── ┤       │
 SW[9]  ─► sync (reset) ──────────────────────── ┘       ├──► LEDR
                                                          └──► decodificadores 7 seg ──► HEX0..HEX5
```

### Módulos previstos

| Módulo | Descrição |
|---|---|
| `sync_debounce` | Sincronizador de 2 flip-flops + filtro de ~20 ms para `KEY0`, `KEY1`, `SW8` e `SW9` |
| `edge_detect` | Gera **um único pulso de 1 ciclo** por acionamento do botão |
| `reg_voto` | Registrador que guarda o código digitado (8 bits, BCD) |
| `validador` | Verifica se as dezenas e unidades são BCD e se o código está entre 01 e 04 |
| `contador_voto` | Quatro contadores de 8 bits com habilitação por candidato |
| `fsm_urna` | Máquina de estados principal |
| `timer` | Temporizador para as mensagens de erro (~1,5 s) e de fim de voto (~2 s) |
| `bin_to_bcd` | Converte a contagem (0–255) para 3 dígitos decimais |
| `seg7_dec` | Decodificador de dígitos/símbolos para o display de sete segmentos |
| `top` | Entidade de topo que interliga todos os módulos aos pinos da placa |

---

## 4. Máquina de Estados (FSM)

```mermaid
stateDiagram-v2
    [*] --> ESPERA : reset
    ESPERA --> DIGITANDO : SW[7:0] ≠ 0 (após armar)
    ESPERA --> APURACAO : SW[8] = 1
    DIGITANDO --> CONFIRMADO : KEY0 e código válido
    DIGITANDO --> INVALIDO : KEY0 e código inválido/vazio
    DIGITANDO --> ESPERA : KEY1 (corrigir)
    INVALIDO --> DIGITANDO : fim do timer de erro
    CONFIRMADO --> ESPERA : fim do timer de "FIn"
    APURACAO --> ESPERA : SW[8] = 0
```

Qualquer estado retorna a **ESPERA** com os contadores zerados quando `SW[9] = 1` (reset).

### Descrição dos estados

| Estado | O que acontece | Displays / LEDs |
|---|---|---|
| **ESPERA** | Aguarda o eleitor. Só fica "armado" depois que `SW[7:0] = 0`; isso impede que as mesmas chaves gerem um segundo voto. | HEX: `----` |
| **DIGITANDO** | O registrador acompanha `SW[7:0]`. O validador indica se o código é válido. | HEX1–0: número digitado; `LEDR[0]` = válido |
| **INVALIDO** | Confirmação de código inválido ou vazio. Nenhum voto é contado. Retorna a DIGITANDO após ~1,5 s para o eleitor corrigir. | HEX: `Err`; `LEDR[9]` aceso |
| **CONFIRMADO** | O contador do candidato é incrementado **uma única vez** (no ciclo de entrada do estado). Depois aguarda o timer. | HEX: `FIn`; `LEDR[1]` aceso |
| **APURACAO** | Exibe a contagem de um candidato por vez. `KEY0` avança e `KEY1` volta entre os candidatos 01–04. | HEX5–4: candidato; HEX2–0: votos; `LEDR[8]` aceso |

### Garantia de apenas um voto por confirmação

1. O botão passa por sincronizador e debounce.
2. O detector de borda converte o nível em **um pulso de 1 ciclo de clock**; manter o botão pressionado não gera novos pulsos.
3. O incremento do contador ocorre somente na transição DIGITANDO → CONFIRMADO.
4. Após o voto, o estado ESPERA só arma novamente com `SW[7:0] = 0`, exigindo nova digitação.

---

## 5. Comportamento por situação

| Situação | Comportamento |
|---|---|
| **Candidato válido** (01–04) | `LEDR[0]` acende; `KEY0` registra o voto |
| **Candidato inválido** (00, 05–99, dígito > 9) | `LEDR[0]` apagado; `KEY0` leva a INVALIDO (`Err` + `LEDR[9]`) e nenhum voto é contado |
| **Confirmar sem digitar** | Tratado como código inválido (`00`) |
| **Correção** | `KEY1` em DIGITANDO descarta o registrador e volta a ESPERA |
| **Confirmação** | Voto somado ao candidato, mensagem `FIn` e retorno a ESPERA |
| **Apuração** | `SW[8] = 1` em ESPERA; navegação com KEY0/KEY1; `SW[8] = 0` sai do modo |
| **Reset** | `SW[9] = 1`: FSM volta a ESPERA, registrador e **todos os contadores são zerados** (votos perdidos) |

---

## 6. Estrutura sugerida do repositório

```
.
├── README.md
├── src/
│   ├── top.vhd
│   ├── sync_debounce.vhd
│   ├── edge_detect.vhd
│   ├── reg_voto.vhd
│   ├── validador.vhd
│   ├── contador_voto.vhd
│   ├── fsm_urna.vhd
│   ├── timer.vhd
│   ├── bin_to_bcd.vhd
│   └── seg7_dec.vhd
├── sim/
│   └── tb_urna.vhd
├── quartus/
│   ├── urna.qpf
│   └── urna.qsf
└── docs/
    └── diagrama_estados.png
```

---

## 7. Como compilar e gravar

1. Abrir o projeto `quartus/urna.qpf` no **Quartus Prime Lite**.
2. Conferir a entidade de topo (`top`) e as atribuições de pinos da DE10-Lite.
3. Executar **Processing → Start Compilation**.
4. Conectar a placa via USB-Blaster, abrir **Tools → Programmer** e gravar o arquivo `.sof`.

## 8. Plano de testes

| # | Teste | Resultado esperado |
|---|---|---|
| 1 | Reset com `SW[9] = 1` | Contadores em 0, estado ESPERA |
| 2 | Digitar `02` e pressionar KEY0 | `FIn`, `LEDR[1]` aceso, contador do cand. 02 = 1 |
| 3 | Manter KEY0 pressionado | Apenas 1 voto registrado |
| 4 | Digitar `07` e pressionar KEY0 | `Err`, `LEDR[9]` aceso, nenhum voto contado |
| 5 | Pressionar KEY0 com chaves em `00` | `Err`, nenhum voto contado |
| 6 | Digitar `03` e pressionar KEY1 | Registrador descartado, volta a ESPERA |
| 7 | Votar duas vezes seguidas sem zerar as chaves | Segundo voto só ocorre após zerar `SW[7:0]` |
| 8 | `SW[8] = 1` | Apuração exibe votos por candidato; KEY0/KEY1 navegam |
| 9 | Reset durante a votação | Retorno a ESPERA com votos zerados |

Os testes 1 a 7 devem ser simulados em *testbench* (ModelSim/Questa) antes da gravação na placa.

---

## 9. Atendimento às observações da correção

| Observação | Resolução |
|---|---|
| 1. KEY[2] não existe na DE10-Lite | Apuração movida para `SW[8]`; KEY0/KEY1 apenas navegam entre candidatos |
| 2. Definir entrada de reset | `SW[9]` é o reset geral (ativo em 1, sincronizado) |
| 3. Codificação de `SW[9:0]` | `SW[7:4]` = dezenas e `SW[3:0]` = unidades, em BCD; só 01–04 são válidos |
| 4. Estados da FSM e um voto por confirmação | Cinco estados detalhados na seção 4 e garantia na seção 4.1 por detector de borda |
| 5. Candidatos, contadores, exibição e reinício | 4 candidatos, contadores de 8 bits, apuração em HEX5–0 e votos zerados no reset |

---

## 10. Status

- [x] Proposta aprovada e correções incorporadas
- [ ] Implementação VHDL dos módulos
- [ ] Simulação (testbench)
- [ ] Síntese e gravação na DE10-Lite
- [ ] Testes em placa
