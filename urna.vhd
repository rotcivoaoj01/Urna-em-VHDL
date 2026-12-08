library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity urna is
    generic (
        CICLOS_DEBOUNCE   : integer := 1_000_000;   -- 20 ms @ 50 MHz
        CICLOS_TIMER_INV  : integer := 75_000_000;  -- 1,5 s @ 50 MHz
        CICLOS_TIMER_CONF : integer := 100_000_000  -- 2 s @ 50 MHz
    );
    port (
        MAX10_CLK1_50 : in  std_logic;                 -- 50 MHz (PIN_P11)
        KEY           : in  std_logic_vector(1 downto 0);  -- KEY0, KEY1 (ativo baixo)
        SW            : in  std_logic_vector(9 downto 0);
        HEX0          : out std_logic_vector(6 downto 0);
        HEX1          : out std_logic_vector(6 downto 0);
        HEX2          : out std_logic_vector(6 downto 0);
        HEX3          : out std_logic_vector(6 downto 0);
        HEX4          : out std_logic_vector(6 downto 0);
        HEX5          : out std_logic_vector(6 downto 0);
        LEDR          : out std_logic_vector(9 downto 0)
    );
end entity;

architecture rtl of urna is
    -- Sinais de controle
    signal reset          : std_logic;
    signal numero_sw      : std_logic_vector(7 downto 0);
    signal apuracao_sw    : std_logic;

    -- Botões
    signal key0_db, key1_db       : std_logic;
    signal pulso_key0, pulso_key1 : std_logic;

    -- Validador
    signal valido, vazio : std_logic;

    -- Máquina de estados
    signal estado_saida       : std_logic_vector(2 downto 0);
    signal led_valido         : std_logic;
    signal led_voto           : std_logic;
    signal led_apuracao       : std_logic;
    signal led_erro           : std_logic;
    signal pulso_voto         : std_logic;
    signal candidato          : std_logic_vector(3 downto 0);
    signal timer_inv_iniciar  : std_logic;
    signal timer_conf_iniciar : std_logic;

    -- Temporizadores
    signal timer_inv_done, timer_conf_done : std_logic;

    -- Registrador de voto + pulso atrasado
    signal voto_registrado     : std_logic_vector(3 downto 0);
    signal pulso_voto_atrasado : std_logic;

    -- Contadores
    signal contagem1, contagem2, contagem3, contagem4 : std_logic_vector(7 downto 0);

    -- Apuração
    signal indice_apuracao    : std_logic_vector(1 downto 0);
    signal candidato_apuracao : std_logic_vector(3 downto 0);
    signal contagem_votos     : std_logic_vector(7 downto 0);
    signal bcd_centena, bcd_dezena, bcd_unidade : std_logic_vector(3 downto 0);

    -- Seletores dos displays
    signal seletor0, seletor1, seletor2, seletor3, seletor4, seletor5 : std_logic_vector(4 downto 0);
begin

    -- Mapeamento de entradas
    reset       <= SW(9);
    apuracao_sw <= SW(8);
    numero_sw   <= SW(7 downto 0);

    ----------------------------------------------------------------
    -- Botões: debounce + detecção de borda
    ----------------------------------------------------------------
    inst_db0: entity work.sincronizador_botao
        generic map (CICLOS_DEBOUNCE => CICLOS_DEBOUNCE)
        port map (relogio => MAX10_CLK1_50, reset => reset, entrada_botao => KEY(0), saida_botao => key0_db);

    inst_db1: entity work.sincronizador_botao
        generic map (CICLOS_DEBOUNCE => CICLOS_DEBOUNCE)
        port map (relogio => MAX10_CLK1_50, reset => reset, entrada_botao => KEY(1), saida_botao => key1_db);

    inst_edge0: entity work.detector_borda
        port map (relogio => MAX10_CLK1_50, reset => reset, entrada_sinal => key0_db, pulso => pulso_key0);

    inst_edge1: entity work.detector_borda
        port map (relogio => MAX10_CLK1_50, reset => reset, entrada_sinal => key1_db, pulso => pulso_key1);

    ----------------------------------------------------------------
    -- Validador
    ----------------------------------------------------------------
    inst_val: entity work.validador
        port map (numero => numero_sw, valido => valido, vazio => vazio);

    ----------------------------------------------------------------
    -- Máquina de estados
    ----------------------------------------------------------------
    inst_maq: entity work.maquina_urna
        port map (
            relogio            => MAX10_CLK1_50,
            reset              => reset,
            numero             => numero_sw,
            chave_apuracao     => apuracao_sw,
            pulso_key0         => pulso_key0,
            pulso_key1         => pulso_key1,
            valido             => valido,
            timer_inv_done     => timer_inv_done,
            timer_conf_done    => timer_conf_done,
            estado_saida       => estado_saida,
            led_valido         => led_valido,
            led_voto           => led_voto,
            led_apuracao       => led_apuracao,
            led_erro           => led_erro,
            pulso_voto         => pulso_voto,
            candidato          => candidato,
            timer_inv_iniciar  => timer_inv_iniciar,
            timer_conf_iniciar => timer_conf_iniciar
        );

    ----------------------------------------------------------------
    -- Temporizadores
    ----------------------------------------------------------------
    inst_tinv: entity work.temporizador
        generic map (CICLOS => CICLOS_TIMER_INV)
        port map (relogio => MAX10_CLK1_50, reset => reset, iniciar => timer_inv_iniciar, concluido => timer_inv_done);

    inst_tconf: entity work.temporizador
        generic map (CICLOS => CICLOS_TIMER_CONF)
        port map (relogio => MAX10_CLK1_50, reset => reset, iniciar => timer_conf_iniciar, concluido => timer_conf_done);

    ----------------------------------------------------------------
    -- Registro do voto + pulso atrasado 1 ciclo
    ----------------------------------------------------------------
    inst_regv: entity work.registrador_voto
        port map (relogio => MAX10_CLK1_50, reset => reset, carregar => pulso_voto, dado => candidato, saida => voto_registrado);

    process(MAX10_CLK1_50, reset)
    begin
        if reset = '1' then
            pulso_voto_atrasado <= '0';
        elsif rising_edge(MAX10_CLK1_50) then
            pulso_voto_atrasado <= pulso_voto;
        end if;
    end process;

    ----------------------------------------------------------------
    -- Contadores de voto
    ----------------------------------------------------------------
    inst_cont: entity work.contador_voto
        port map (
            relogio    => MAX10_CLK1_50,
            reset      => reset,
            incrementa => pulso_voto_atrasado,
            seletor    => voto_registrado,
            contagem1  => contagem1,
            contagem2  => contagem2,
            contagem3  => contagem3,
            contagem4  => contagem4
        );

    ----------------------------------------------------------------
    -- Modo apuração: índice do candidato (0..3)
    ----------------------------------------------------------------
    process(MAX10_CLK1_50, reset)
    begin
        if reset = '1' then
            indice_apuracao <= "00";
        elsif rising_edge(MAX10_CLK1_50) then
            if estado_saida = "100" then  -- APURACAO
                if pulso_key0 = '1' then
                    indice_apuracao <= std_logic_vector(unsigned(indice_apuracao) + 1);
                elsif pulso_key1 = '1' then
                    indice_apuracao <= std_logic_vector(unsigned(indice_apuracao) - 1);
                end if;
            end if;
        end if;
    end process;

    candidato_apuracao <= std_logic_vector(unsigned("00" & indice_apuracao) + 1);

    with indice_apuracao select
        contagem_votos <= contagem1 when "00",
                          contagem2 when "01",
                          contagem3 when "10",
                          contagem4 when "11",
                          contagem1 when others;

    ----------------------------------------------------------------
    -- Binário → BCD para contagem exibida
    ----------------------------------------------------------------
    inst_bcd: entity work.binario_para_bcd
        port map (binario => contagem_votos, centena => bcd_centena, dezena => bcd_dezena, unidade => bcd_unidade);

    ----------------------------------------------------------------
    -- Seletores dos displays (5 bits cada)
    ----------------------------------------------------------------
    -- seletor0 (unidades)
    process(estado_saida, numero_sw, bcd_unidade)
    begin
        case estado_saida is
            when "000" | "001" =>
                if numero_sw(3 downto 0) <= "1001" then
                    seletor0 <= "0" & numero_sw(3 downto 0);
                else
                    seletor0 <= "01010";
                end if;
            when "010" => seletor0 <= "01101";  -- r
            when "011" => seletor0 <= "01110";  -- n
            when "100" => seletor0 <= "0" & bcd_unidade;
            when others => seletor0 <= "01010";
        end case;
    end process;

    -- seletor1 (dezenas)
    process(estado_saida, numero_sw, bcd_dezena)
    begin
        case estado_saida is
            when "000" | "001" =>
                if numero_sw(7 downto 4) <= "1001" then
                    seletor1 <= "0" & numero_sw(7 downto 4);
                else
                    seletor1 <= "01010";
                end if;
            when "010" => seletor1 <= "01101";  -- r
            when "011" => seletor1 <= "10000";  -- I
            when "100" => seletor1 <= "0" & bcd_dezena;
            when others => seletor1 <= "01010";
        end case;
    end process;

    -- seletor2 (centenas / letras)
    process(estado_saida, bcd_centena)
    begin
        case estado_saida is
            when "000" | "001" => seletor2 <= "01010";
            when "010" => seletor2 <= "01100";  -- E
            when "011" => seletor2 <= "01111";  -- F
            when "100" => seletor2 <= "0" & bcd_centena;
            when others => seletor2 <= "01010";
        end case;
    end process;

    -- seletor3 sempre apagado
    seletor3 <= "01010";

    -- seletor4: candidato (unidades) no modo apuração
    process(estado_saida, candidato_apuracao)
    begin
        if estado_saida = "100" then
            if candidato_apuracao <= "1001" then
                seletor4 <= "0" & candidato_apuracao;
            else
                seletor4 <= "01010";
            end if;
        else
            seletor4 <= "01010";
        end if;
    end process;

    -- seletor5: '0' à esquerda do candidato no modo apuração
    process(estado_saida)
    begin
        if estado_saida = "100" then
            seletor5 <= "00000";  -- '0'
        else
            seletor5 <= "01010";  -- apagado
        end if;
    end process;

    ----------------------------------------------------------------
    -- Instâncias do decodificador de 7 segmentos
    ----------------------------------------------------------------
    inst_s0: entity work.decodificador_seg7 port map (seletor => seletor0, segmentos => HEX0);
    inst_s1: entity work.decodificador_seg7 port map (seletor => seletor1, segmentos => HEX1);
    inst_s2: entity work.decodificador_seg7 port map (seletor => seletor2, segmentos => HEX2);
    inst_s3: entity work.decodificador_seg7 port map (seletor => seletor3, segmentos => HEX3);
    inst_s4: entity work.decodificador_seg7 port map (seletor => seletor4, segmentos => HEX4);
    inst_s5: entity work.decodificador_seg7 port map (seletor => seletor5, segmentos => HEX5);

    ----------------------------------------------------------------
    -- LEDs
    ----------------------------------------------------------------
    LEDR(0) <= led_valido;
    LEDR(1) <= led_voto;
    LEDR(7 downto 2) <= (others => '0');
    LEDR(8) <= led_apuracao;
    LEDR(9) <= led_erro;

end architecture;
