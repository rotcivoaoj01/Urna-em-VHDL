# Urna Eletrônica Didática em FPGA DE10-Lite

Urna eletrônica em **VHDL** para a placa **DE10-Lite**, controlada por uma FSM síncrona (`CLOCK_50`). O eleitor digita o candidato nas chaves, confirma com um botão e o voto é somado a um contador. A apuração aparece nos displays de sete segmentos.

**Integrantes:** Gabriel Costa Begalli Rezende, Christopher Silvestre Rodrigues Evangelista e João Victor Souza Santos.

## Regras

- **Candidatos válidos:** 01 a 04. Qualquer outro código, inclusive 00, é inválido.
- **Contadores:** 4 contadores de 8 bits (0 a 255). Só o reset os zera.
- **Botões:** sincronizador, debounce de ~20 ms e detector de borda (1 pulso por aperto).

## Entradas e saídas

A DE10-Lite tem só `KEY0` e `KEY1`, então a apuração e o reset ficam em chaves.

| Sinal | Função |
|---|---|
| `KEY[0]` | Confirmar (na apuração: próximo candidato) |
| `KEY[1]` | Corrigir (na apuração: candidato anterior) |
| `SW[7:4]` / `SW[3:0]` | Dezena / unidade do candidato, em BCD |
| `SW[8]` | Modo apuração |
| `SW[9]` | Reset (zera FSM e contadores) |
| `HEX1–HEX0` | Número digitado; mensagens `Err` e `FIn` |
| `HEX5–HEX4` / `HEX2–HEX0` | Na apuração: candidato / votos |
| `LEDR[0]` | Código válido |
| `LEDR[1]` | Voto registrado |
| `LEDR[8]` | Modo apuração ativo |
| `LEDR[9]` | Erro |

## FSM

```mermaid
stateDiagram-v2
    [*] --> ESPERA
    ESPERA --> DIGITANDO : SW[7:0] ≠ 0
    ESPERA --> APURACAO : SW[8] = 1
    DIGITANDO --> CONFIRMADO : KEY0 e código válido
    DIGITANDO --> INVALIDO : KEY0 e código inválido ou vazio
    DIGITANDO --> ESPERA : KEY1
    INVALIDO --> DIGITANDO : fim do timer (~1,5 s)
    CONFIRMADO --> ESPERA : fim do timer (~2 s)
    APURACAO --> ESPERA : SW[8] = 0
```

- `SW[9] = 1` leva qualquer estado a ESPERA e zera os votos.
- **Um voto por confirmação:** o contador soma só na entrada de CONFIRMADO, por um pulso de 1 ciclo. Depois do voto, ESPERA só aceita nova digitação após `SW[7:0] = 0`.
- **Erro:** código inválido ou confirmação sem digitar mostra `Err`, acende `LEDR[9]` e não conta voto.

## Módulos

`top`, `sync_debounce`, `edge_detect`, `reg_voto`, `validador`, `contador_voto`, `fsm_urna`, `timer`, `bin_to_bcd`, `seg7_dec`.

## Compilar

1. Abrir o projeto no Quartus Prime Lite.
2. Conferir a entidade de topo (`top`) e os pinos da DE10-Lite.
3. Compilar e gravar o `.sof` pelo Programmer (USB-Blaster).
