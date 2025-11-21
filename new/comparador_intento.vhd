library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity comparador_intento is
    Port (
        num_objetivo : in  STD_LOGIC_VECTOR(3 downto 0); -- Salida de LFSR
        intento      : in  STD_LOGIC_VECTOR(3 downto 0); -- Salida del registro de intento
        es_igual     : out STD_LOGIC;   -- '1' si acierta
        es_mayor     : out STD_LOGIC;   -- '1' si el intento es mayor
        es_menor     : out STD_LOGIC    -- '1' si el intento es menor
    );
end comparador_intento;

architecture Behavioral of comparador_intento is
begin
    process(num_objetivo, intento)
    begin
        if unsigned(intento) = unsigned(num_objetivo) then
            es_igual <= '1';
            es_mayor <= '0';
            es_menor <= '0';
        elsif unsigned(intento) > unsigned(num_objetivo) then
            es_igual <= '0';
            es_mayor <= '1';
            es_menor <= '0';
        else
            es_igual <= '0';
            es_mayor <= '0';
            es_menor <= '1';
        end if;
    end process;
end Behavioral;
