library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity detector_borda is
    port (
        relogio        : in  std_logic;
        reset          : in  std_logic;
        entrada_sinal  : in  std_logic;   -- já debounced (ativo baixo)
        pulso          : out std_logic    -- 1 ciclo por borda de descida
    );
end entity;

architecture rtl of detector_borda is
    signal sinal_anterior : std_logic;
begin
    process(relogio, reset)
    begin
        if reset = '1' then
            sinal_anterior <= '1';
        elsif rising_edge(relogio) then
            sinal_anterior <= entrada_sinal;
        end if;
    end process;

    pulso <= '1' when sinal_anterior = '1' and entrada_sinal = '0' else '0';
end architecture;