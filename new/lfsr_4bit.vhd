library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity lfsr_4bit is
    Port ( 
        clk      : in  STD_LOGIC;
        rst      : in  STD_LOGIC;
        en       : in  STD_LOGIC;
        num_rand : out STD_LOGIC_VECTOR(3 downto 0)
    );
end lfsr_4bit;

architecture Behavioral of lfsr_4bit is
    signal state : STD_LOGIC_VECTOR(3 downto 0) := "1011";
begin
    process(clk, rst)
    begin
        if rst = '1' then
            state <= "1011";
        elsif rising_edge(clk) then
            if en = '1' then
                state(3 downto 1) <= state(2 downto 0);
                state(0) <= state(3) xor state(2);
            end if;
        end if;
    end process;
    
    -- Mapeo simple: Si LFSR = 15, output = 0
    num_rand <= "0000" when state = "1111" else state;
    
end Behavioral;
