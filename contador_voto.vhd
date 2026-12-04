library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity contador_voto is
    port (
        relogio    : in  std_logic;
        reset      : in  std_logic;
        incrementa : in  std_logic;                     -- pulso de 1 ciclo
        seletor    : in  std_logic_vector(3 downto 0);  -- candidato 1..4
        contagem1  : out std_logic_vector(7 downto 0);
        contagem2  : out std_logic_vector(7 downto 0);
        contagem3  : out std_logic_vector(7 downto 0);
        contagem4  : out std_logic_vector(7 downto 0)
    );
end entity;

architecture rtl of contador_voto is
    signal cont1, cont2, cont3, cont4 : unsigned(7 downto 0);
begin
    process(relogio, reset)
    begin
        if reset = '1' then
            cont1 <= (others => '0');
            cont2 <= (others => '0');
            cont3 <= (others => '0');
            cont4 <= (others => '0');
        elsif rising_edge(relogio) then
            if incrementa = '1' then
                case seletor is
                    when "0001" => if cont1 < 255 then cont1 <= cont1 + 1; end if;
                    when "0010" => if cont2 < 255 then cont2 <= cont2 + 1; end if;
                    when "0011" => if cont3 < 255 then cont3 <= cont3 + 1; end if;
                    when "0100" => if cont4 < 255 then cont4 <= cont4 + 1; end if;
                    when others => null;
                end case;
            end if;
        end if;
    end process;

    contagem1 <= std_logic_vector(cont1);
    contagem2 <= std_logic_vector(cont2);
    contagem3 <= std_logic_vector(cont3);
    contagem4 <= std_logic_vector(cont4);
end architecture;