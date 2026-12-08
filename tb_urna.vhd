library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_urna is
end entity;

architecture sim of tb_urna is
    constant PERIODO_RELOGIO : time := 20 ns;  -- 50 MHz

    signal relogio : std_logic := '0';
    signal KEY     : std_logic_vector(1 downto 0) := "11";
    signal SW      : std_logic_vector(9 downto 0) := (others => '0');
    signal HEX0, HEX1, HEX2, HEX3, HEX4, HEX5 : std_logic_vector(6 downto 0);
    signal LEDR    : std_logic_vector(9 downto 0);

    procedure pressionar_botao(signal teclas : out std_logic_vector(1 downto 0);
                               constant indice : in integer) is
    begin
        teclas(indice) <= '0';
        wait for 20 * PERIODO_RELOGIO;
        teclas(indice) <= '1';
        wait for 20 * PERIODO_RELOGIO;
    end procedure;

begin

    relogio <= not relogio after PERIODO_RELOGIO/2;

    dispositivo: entity work.urna
        generic map (
            CICLOS_DEBOUNCE   => 4,
            CICLOS_TIMER_INV  => 20,
            CICLOS_TIMER_CONF => 20
        )
        port map (
            MAX10_CLK1_50 => relogio,   -- CORREÇÃO: nome da porta do topo
            KEY           => KEY,
            SW            => SW,
            HEX0 => HEX0, HEX1 => HEX1, HEX2 => HEX2,
            HEX3 => HEX3, HEX4 => HEX4, HEX5 => HEX5,
            LEDR => LEDR
        );

    estimulo: process
    begin
        -- Reset inicial
        SW(9) <= '1';
        wait for 10 * PERIODO_RELOGIO;
        SW(9) <= '0';
        wait for 5 * PERIODO_RELOGIO;

        -- ============================================================
        -- Teste 1: voto válido para candidato 01
        -- ============================================================
        report "TESTE 1: voto valido candidato 01";
        SW(7 downto 0) <= "00000001";
        wait for 5 * PERIODO_RELOGIO;
        pressionar_botao(KEY, 0);
        wait for 30 * PERIODO_RELOGIO;

        -- ============================================================
        -- Teste 2: voto inválido (05)
        -- ============================================================
        report "TESTE 2: voto invalido 05";
        SW(7 downto 0) <= "00000000";
        wait for 5 * PERIODO_RELOGIO;
        SW(7 downto 0) <= "00000101";
        wait for 5 * PERIODO_RELOGIO;
        pressionar_botao(KEY, 0);
        wait for 40 * PERIODO_RELOGIO;

        -- ============================================================
        -- Teste 3: correção com KEY1
        -- ============================================================
        report "TESTE 3: correcao com KEY1";
        SW(7 downto 0) <= "00000000";
        wait for 5 * PERIODO_RELOGIO;
        SW(7 downto 0) <= "00000010";
        wait for 5 * PERIODO_RELOGIO;
        pressionar_botao(KEY, 1);
        wait for 10 * PERIODO_RELOGIO;

        -- ============================================================
        -- Teste 4: voto único (duplo aperto)
        -- ============================================================
        report "TESTE 4: voto unico";
        SW(7 downto 0) <= "00000000";
        wait for 5 * PERIODO_RELOGIO;
        SW(7 downto 0) <= "00000011";
        wait for 5 * PERIODO_RELOGIO;
        pressionar_botao(KEY, 0);
        wait for 5 * PERIODO_RELOGIO;
        pressionar_botao(KEY, 0);
        wait for 30 * PERIODO_RELOGIO;

        -- ============================================================
        -- Teste 5: modo apuração
        -- ============================================================
        report "TESTE 5: modo apuracao";
        SW(7 downto 0) <= "00000000";
        wait for 5 * PERIODO_RELOGIO;
        SW(8) <= '1';
        wait for 5 * PERIODO_RELOGIO;
        assert LEDR(8) = '1' report "LED apuracao deve acender" severity error;

        pressionar_botao(KEY, 0);
        wait for 10 * PERIODO_RELOGIO;
        pressionar_botao(KEY, 1);
        wait for 10 * PERIODO_RELOGIO;

        SW(8) <= '0';
        wait for 5 * PERIODO_RELOGIO;
        assert LEDR(8) = '0' report "LED apuracao deve apagar" severity error;

        -- ============================================================
        -- Teste 6: reset
        -- ============================================================
        report "TESTE 6: reset";
        SW(9) <= '1';
        wait for 5 * PERIODO_RELOGIO;
        SW(9) <= '0';
        wait for 5 * PERIODO_RELOGIO;
        assert LEDR(9) = '0' report "Sem erro apos reset" severity note;

                report "FIM DOS TESTES";
        wait;  -- Congela a simulação no tempo atual
    end process;

end architecture;
