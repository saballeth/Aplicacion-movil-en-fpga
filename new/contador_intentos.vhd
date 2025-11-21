library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity contador_intentos is
  Port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    clear     : in  std_logic;           -- recarga a 3
    dec       : in  std_logic;           -- pulso 1 clk por fallo
    intentos  : out unsigned(1 downto 0);-- 0..3
    zero      : out std_logic            -- '1' cuando intentos=0
  );
end entity;

architecture rtl of contador_intentos is
  signal cnt : unsigned(1 downto 0) := "11"; -- inicia en 3
begin
  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        cnt <= "11";                    -- 3
      elsif clear = '1' then
        cnt <= "11";                    -- recarga a 3
      elsif dec = '1' then
        if cnt /= "00" then
          cnt <= cnt - 1;               -- decrementa si > 0
        end if;
      end if;
    end if;
  end process;

  intentos <= cnt;
  zero     <= '1' when cnt = "00" else '0';
end architecture;

