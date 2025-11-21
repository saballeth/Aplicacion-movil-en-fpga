library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity registro_intento is
    Port (
        clk       : in  STD_LOGIC;
        rst       : in  STD_LOGIC;
        load      : in  STD_LOGIC;            -- Pulso cuando el usuario presiona "Enter"
        user_in   : in  STD_LOGIC_VECTOR(3 downto 0); -- Switches
        intento_q : out STD_LOGIC_VECTOR(3 downto 0)  -- Valor de intento almacenado
    );
end registro_intento;

architecture Behavioral of registro_intento is
    signal intento_reg : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
begin
    process(clk, rst)
    begin
        if rst = '1' then
            intento_reg <= (others => '0'); -- Reinicia registro
        elsif rising_edge(clk) then
            if load = '1' then              -- Carga cuando recibe pulso
                intento_reg <= user_in;
            end if;
        end if;
    end process;

    intento_q <= intento_reg;
end Behavioral;

