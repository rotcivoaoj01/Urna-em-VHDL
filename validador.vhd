library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity validador is
    port (
        numero : in  std_logic_vector(7 downto 0);  -- SW[7:0]
        valido : out std_logic;
        vazio  : out std_logic
    );
end entity;

architecture rtl of validador is
begin
    valido <= '1' when (numero(7 downto 4) = "0000") and
                       (numero(3 downto 0) = "0001" or
                        numero(3 downto 0) = "0010" or
                        numero(3 downto 0) = "0011" or
                        numero(3 downto 0) = "0100")
              else '0';

    vazio <= '1' when numero = "00000000" else '0';
end architecture;