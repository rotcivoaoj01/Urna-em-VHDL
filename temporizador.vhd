library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity temporizador is
    generic (
        CICLOS : integer := 75_000_000  -- 1,5 s @ 50 MHz
    );
    port (
        relogio    : in  std_logic;
        reset      : in  std_logic;
        iniciar    : in  std_logic;
        concluido  : out std_logic  -- fica em '1' até iniciar cair
    );
end entity;

architecture rtl of temporizador is
    signal contador       : integer range 0 to CICLOS-1;
    signal concluido_reg  : std_logic;
begin
    process(relogio, reset)
    begin
        if reset = '1' then
            contador      <= 0;
            concluido_reg <= '0';
        elsif rising_edge(relogio) then
            if iniciar = '0' then
                contador      <= 0;
                concluido_reg <= '0';
            elsif contador = CICLOS-1 then
                concluido_reg <= '1';
                contador      <= contador;  -- mantém
            else
                contador      <= contador + 1;
                concluido_reg <= '0';
            end if;
        end if;
    end process;

    concluido <= concluido_reg;
end architecture;