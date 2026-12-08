# Urna Eletrônica Didática em FPGA DE10-Lite

Urna eletrônica em **VHDL** para a placa **DE10-Lite**, controlada por uma FSM síncrona (`MAX10_CLK1_50`). O eleitor digita o candidato nas chaves, confirma com um botão e o voto é somado a um contador. A apuração aparece nos displays de sete segmentos.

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
| `HEX1–HEX0` | Número digitado; mensagens `Err` e `Fin` |
| `HEX5–HEX4` / `HEX2–HEX0` | Na apuração: candidato / votos |
| `LEDR[0]` | Código válido |
| `LEDR[1]` | Voto registrado |
| `LEDR[8]` | Modo apuração ativo |
| `LEDR[9]` | Erro |

---

## Como Usar (Passo a Passo)

### 1. Ligando e Preparando a Placa
1. Conecte o cabo USB-Blaster e ligue a placa.
2. Grave o arquivo `.sof` pelo Quartus (`Tools` -> `Programmer` -> `Start`).
3. **Atenção:** Certifique-se de que o `SW[9]` (reset, o primeiro switch da esquerda) está **para baixo** (posição 0). Se ele estiver para cima, a urna ficará travada.

### 2. Como Votar
A entrada é em **BCD (Binário Codificado em Decimal)**. Como os candidatos são de 01 a 04, você usará apenas os switches da direita (`SW[3:0]`), deixando a dezena (`SW[7:4]`) em `0000`.

| Para votar em... | Ligue APENAS estes switches | Display mostrará |
| :--- | :--- | :--- |
| **Candidato 01** | `SW[0]` | `01` |
| **Candidato 02** | `SW[1]` | `02` |
| **Candidato 03** | `SW[0]` + `SW[1]` | `03` |
| **Candidato 04** | `SW[2]` | `04` |

1. Posicione os switches conforme a tabela.
2. Verifique se o **`LEDR[0]` acendeu** (indicando que o código é válido).
3. Aperte o botão **`KEY[0]`** (Confirmar).
4. Os displays mostrarão a mensagem **`Fin`** por cerca de 2 segundos e o `LEDR[1]` acenderá.
5. **Importante:** Antes de votar no próximo candidato, **desligue todos os switches** (coloque em `00`) e depois ligue o switch do próximo candidato.

> **Códigos Inválidos:** Se você digitar um código como `05`, `08` ou `00` e apertar `KEY[0]`, a urna mostrará a mensagem **`Err`** por 1,5 segundos e o voto **não será contado**.

### 3. Como Consultar a Apuração
1. Deixe os switches de votação em `00`.
2. Suba o **`SW[8]`** (Modo Apuração).
3. O `LEDR[8]` acenderá.
4. Os displays mostrarão o candidato (`HEX5` e `HEX4`) e a quantidade de votos (`HEX2`, `HEX1` e `HEX0`).
   * Exemplo: Se `HEX5-4` mostra `02` e `HEX2-0` mostra `003`, o candidato 02 tem 3 votos.
5. Aperte **`KEY[0]`** para ir para o próximo candidato (01 -> 02 -> 03 -> 04 -> 01).
6. Aperte **`KEY[1]`** para voltar ao candidato anterior.
7. Para sair da apuração, abaixe o `SW[8]`.

### 4. Como Resetar a Urna (Apagar todos os votos)
1. Suba o **`SW[9]`** (Reset) por meio segundo.
2. Abaixe o **`SW[9]`**.
3. Todos os contadores serão zerados e a urna voltará ao estado inicial.

---

## FSM

> **Nota:** O sinal `SW[9] = 1` (Reset) tem prioridade máxima e retorna a máquina de estados para `ESPERA` a partir de qualquer estado, além de zerar todos os contadores.

```mermaid
stateDiagram-v2
    [*] --> ESPERA
    ESPERA --> DIGITANDO : SW[7:0] ≠ 0
    ESPERA --> INVALIDO : KEY0 (código 00)
    ESPERA --> APURACAO : SW[8] = 1
    
    DIGITANDO --> CONFIRMADO : KEY0 e código válido (01 a 04)
    DIGITANDO --> INVALIDO : KEY0 e código inválido
    DIGITANDO --> ESPERA : KEY1 ou SW[7:0] = 0
    
    INVALIDO --> ESPERA : fim do timer (~1,5 s) e SW[7:0] = 0
    INVALIDO --> DIGITANDO : fim do timer (~1,5 s) e SW[7:0] ≠ 0
    
    CONFIRMADO --> ESPERA : fim do timer (~2 s)
    APURACAO --> ESPERA : SW[8] = 0
