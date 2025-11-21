library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity divisor_1hz is
  Port (
    clk_100mhz : in  std_logic;
    rst        : in  std_logic;
    tick_1hz   : out std_logic
  );
end entity;

architecture rtl of divisor_1hz is
  constant DIVISOR : unsigned(26 downto 0) := to_unsigned(100_000_000 - 1, 27);
  signal count     : unsigned(26 downto 0) := (others => '0');
  signal tick_i    : std_logic := '0';
begin
  process(clk_100mhz)
  begin
    if rising_edge(clk_100mhz) then
      if rst = '1' then
        count  <= (others => '0');
        tick_i <= '0';
      else
        if count = DIVISOR then
          count  <= (others => '0');
          tick_i <= '1';
        else
          count  <= count + 1;
          tick_i <= '0';
        end if;
      end if;
    end if;
  end process;

  tick_1hz <= tick_i;
end architecture;

