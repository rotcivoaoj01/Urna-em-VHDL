library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity registrador_voto is
    port (
        relogio   : in  std_logic;
        reset     : in  std_logic;
        carregar  : in  std_logic;
        dado      : in  std_logic_vector(3 downto 0);
        saida     : out std_logic_vector(3 downto 0)
    );
end entity;

architecture rtl of registrador_voto is
    signal saida_reg : std_logic_vector(3 downto 0);
begin
    process(relogio, reset)
    begin
        if reset = '1' then
            saida_reg <= (others => '0');
        elsif rising_edge(relogio) then
            if carregar = '1' then
                saida_reg <= dado;
            end if;
        end if;
    end process;

    saida <= saida_reg;
end architecture;