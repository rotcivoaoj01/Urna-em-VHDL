library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity maquina_urna is
    port (
        relogio            : in  std_logic;
        reset              : in  std_logic;
        numero             : in  std_logic_vector(7 downto 0);
        chave_apuracao     : in  std_logic;
        pulso_key0         : in  std_logic;
        pulso_key1         : in  std_logic;
        valido             : in  std_logic;
        timer_inv_done     : in  std_logic;
        timer_conf_done    : in  std_logic;
        -- saídas
        estado_saida       : out std_logic_vector(2 downto 0);
        led_valido         : out std_logic;
        led_voto           : out std_logic;
        led_apuracao       : out std_logic;
        led_erro           : out std_logic;
        pulso_voto         : out std_logic;
        candidato          : out std_logic_vector(3 downto 0);
        timer_inv_iniciar  : out std_logic;
        timer_conf_iniciar : out std_logic
    );
end entity;

architecture rtl of maquina_urna is
    type tipo_estado is (ESPERA, DIGITANDO, INVALIDO, CONFIRMADO, APURACAO);
    signal estado, proximo_estado : tipo_estado;
    signal zero_visto : std_logic;
begin
    ----------------------------------------------------------------
    -- Registrador de estado + flag zero_visto (CORRIGIDO)
    --
    -- Regras da flag zero_visto:
    --   * reset              -> zero_visto = 1  (permite o 1º voto)
    --   * numero = "00"      -> zero_visto = 1  (em QUALQUER estado)
    --   * entra em DIGITANDO -> zero_visto = 0  (exige novo 00 depois)
    --
    -- Isso mantém a proteção contra voto duplo (o usuário ainda
    -- precisa passar por 00 depois de cada voto), mas permite que o
    -- 00 ocorra durante CONFIRMADO ("Fin"), o que é o comportamento
    -- natural de quem já está preparando o próximo voto.
    ----------------------------------------------------------------
    process(relogio, reset)
    begin
        if reset = '1' then
            estado     <= ESPERA;
            zero_visto <= '1';
        elsif rising_edge(relogio) then
            estado <= proximo_estado;

            if numero = "00000000" then
                zero_visto <= '1';                -- viu 00 -> libera próxima digitação
            elsif proximo_estado = DIGITANDO then
                zero_visto <= '0';                -- entrou em DIGITANDO -> exige novo 00
            end if;
        end if;
    end process;

    ----------------------------------------------------------------
    -- Lógica combinacional de próximo estado
    ----------------------------------------------------------------
    process(estado, numero, chave_apuracao, pulso_key0, pulso_key1,
            valido, timer_inv_done, timer_conf_done, zero_visto)
    begin
        proximo_estado <= estado;
        case estado is
            when ESPERA =>
                if chave_apuracao = '1' then
                    proximo_estado <= APURACAO;
                elsif numero /= "00000000" and zero_visto = '1' then
                    proximo_estado <= DIGITANDO;
                end if;

            when DIGITANDO =>
                if pulso_key1 = '1' then
                    proximo_estado <= ESPERA;
                elsif pulso_key0 = '1' then
                    if valido = '1' then
                        proximo_estado <= CONFIRMADO;
                    else
                        proximo_estado <= INVALIDO;
                    end if;
                end if;

            when INVALIDO =>
                if timer_inv_done = '1' then
                    proximo_estado <= DIGITANDO;
                end if;

            when CONFIRMADO =>
                if timer_conf_done = '1' then
                    proximo_estado <= ESPERA;
                end if;

            when APURACAO =>
                if chave_apuracao = '0' then
                    proximo_estado <= ESPERA;
                end if;

            when others =>
                proximo_estado <= ESPERA;
        end case;
    end process;

    ----------------------------------------------------------------
    -- Saídas combinacionais
    ----------------------------------------------------------------
    led_valido         <= '1' when estado = DIGITANDO and valido = '1' else '0';
    led_voto           <= '1' when estado = CONFIRMADO else '0';
    led_apuracao       <= '1' when estado = APURACAO else '0';
    led_erro           <= '1' when estado = INVALIDO else '0';
    pulso_voto         <= '1' when estado = DIGITANDO and pulso_key0 = '1' and valido = '1' else '0';
    candidato          <= numero(3 downto 0);
    timer_inv_iniciar  <= '1' when estado = INVALIDO else '0';
    timer_conf_iniciar <= '1' when estado = CONFIRMADO else '0';

    with estado select
        estado_saida <= "000" when ESPERA,
                        "001" when DIGITANDO,
                        "010" when INVALIDO,
                        "011" when CONFIRMADO,
                        "100" when APURACAO,
                        "000" when others;
end architecture;