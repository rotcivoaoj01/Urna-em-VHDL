library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity binario_para_bcd is
    port (
        binario  : in  std_logic_vector(7 downto 0);
        centena  : out std_logic_vector(3 downto 0);
        dezena   : out std_logic_vector(3 downto 0);
        unidade  : out std_logic_vector(3 downto 0)
    );
end entity;

architecture rtl of binario_para_bcd is
begin
    process(binario)
        variable bcd : unsigned(11 downto 0);
    begin
        bcd := (others => '0');
        for i in 7 downto 0 loop
            if bcd(3 downto 0) >= 5 then
                bcd(3 downto 0) := bcd(3 downto 0) + 3;
            end if;
            if bcd(7 downto 4) >= 5 then
                bcd(7 downto 4) := bcd(7 downto 4) + 3;
            end if;
            if bcd(11 downto 8) >= 5 then
                bcd(11 downto 8) := bcd(11 downto 8) + 3;
            end if;
            bcd := bcd(10 downto 0) & binario(i);
        end loop;
        centena <= std_logic_vector(bcd(11 downto 8));
        dezena  <= std_logic_vector(bcd(7 downto 4));
        unidade <= std_logic_vector(bcd(3 downto 0));
    end process;
end architecture;