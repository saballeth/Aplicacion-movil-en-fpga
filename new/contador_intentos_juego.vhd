library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity contador_intentos_juego is
    Port (
        clk        : in  STD_LOGIC;
        rst        : in  STD_LOGIC;
        new_game   : in  STD_LOGIC;
        inc        : in  STD_LOGIC;
        max_int    : in  STD_LOGIC_VECTOR(2 downto 0); -- ? Cambiar a 3 bits
        cuenta_out : out STD_LOGIC_VECTOR(2 downto 0); -- ? Cambiar a 3 bits
        game_over  : out STD_LOGIC
    );
end contador_intentos_juego;

architecture Behavioral of contador_intentos_juego is
    signal cuenta : STD_LOGIC_VECTOR(2 downto 0) := "000"; -- ? 3 bits
    signal perder : STD_LOGIC := '0';
begin
    process(clk, rst, new_game)
    begin
        if rst = '1' or new_game = '1' then
            cuenta <= (others => '0');
            perder <= '0';
        elsif rising_edge(clk) then
            if inc = '1' and perder = '0' then
                if cuenta = max_int then
                    perder <= '1';
                else
                    cuenta <= std_logic_vector(unsigned(cuenta) + 1);
                    if std_logic_vector(unsigned(cuenta) + 1) = max_int then
                        perder <= '1';
                    end if;
                end if;
            end if;
        end if;
    end process;

    cuenta_out <= cuenta;
    game_over <= perder;
end Behavioral;