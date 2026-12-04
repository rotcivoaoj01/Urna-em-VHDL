library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity sincronizador_botao is
    generic (
        CICLOS_DEBOUNCE : integer := 1_000_000  -- 20 ms @ 50 MHz
    );
    port (
        relogio       : in  std_logic;
        reset         : in  std_logic;
        entrada_botao : in  std_logic;   -- ativo baixo
        saida_botao   : out std_logic    -- ativo baixo
    );
end entity;

architecture rtl of sincronizador_botao is
    signal sinc0, sinc1  : std_logic;
    signal contador      : integer range 0 to CICLOS_DEBOUNCE;
    signal estado_botao  : std_logic;
begin
    process(relogio, reset)
    begin
        if reset = '1' then
            sinc0 <= '1';
            sinc1 <= '1';
        elsif rising_edge(relogio) then
            sinc0 <= entrada_botao;
            sinc1 <= sinc0;
        end if;
    end process;

    process(relogio, reset)
    begin
        if reset = '1' then
            contador     <= 0;
            estado_botao <= '1';
        elsif rising_edge(relogio) then
            if sinc1 = estado_botao then
                contador <= 0;
            else
                if contador = CICLOS_DEBOUNCE - 1 then
                    estado_botao <= sinc1;
                    contador     <= 0;
                else
                    contador <= contador + 1;
                end if;
            end if;
        end if;
    end process;

    saida_botao <= estado_botao;
end architecture;