library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity decodificador_seg7 is
    port (
        seletor    : in  std_logic_vector(4 downto 0);
        segmentos  : out std_logic_vector(6 downto 0)  -- ativo baixo: g,f,e,d,c,b,a
    );
end entity;

architecture rtl of decodificador_seg7 is
    signal padrao : std_logic_vector(6 downto 0);
begin
    process(seletor)
    begin
        case seletor is
            when "00000" => padrao <= "0111111"; -- 0
            when "00001" => padrao <= "0000110"; -- 1
            when "00010" => padrao <= "1011011"; -- 2
            when "00011" => padrao <= "1001111"; -- 3
            when "00100" => padrao <= "1100110"; -- 4
            when "00101" => padrao <= "1101101"; -- 5
            when "00110" => padrao <= "1111101"; -- 6
            when "00111" => padrao <= "0000111"; -- 7
            when "01000" => padrao <= "1111111"; -- 8
            when "01001" => padrao <= "1101111"; -- 9
            when "01010" => padrao <= "0000000"; -- apagado
            when "01011" => padrao <= "1000000"; -- traço (-)
            when "01100" => padrao <= "1111001"; -- E
            when "01101" => padrao <= "1000100"; -- r
            when "01110" => padrao <= "1010100"; -- n
            when "01111" => padrao <= "1110001"; -- F
            when "10000" => padrao <= "0110000"; -- I
            when others  => padrao <= "0000000"; -- apagado
        end case;
    end process;

    segmentos <= not padrao;
end architecture;