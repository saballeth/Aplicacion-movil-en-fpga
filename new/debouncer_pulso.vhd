library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity debouncer_pulso is
  generic (
    CLK_FREQ_HZ : integer := 100_000_000; -- 100 MHz Basys3
    DEBOUNCE_MS : integer := 10           -- ventana 10 ms
  );
  Port (
    clk     : in  std_logic;
    rst     : in  std_logic;
    btn_in  : in  std_logic;   -- ya sincronizado con 2FF
    pulse   : out std_logic    -- pulso 1 ciclo al detectar flanco de subida estable
  );
end entity;

architecture rtl of debouncer_pulso is
  constant N_CYCLES : integer := CLK_FREQ_HZ / 1000 * DEBOUNCE_MS;
  signal cnt        : integer range 0 to N_CYCLES := 0;
  signal stable     : std_logic := '0';
  signal prev       : std_logic := '0';
  signal pulse_i    : std_logic := '0';
begin
  process(clk)
  begin
    if rising_edge(clk) then
      if rst='1' then
        cnt     <= 0;
        stable  <= '0';
        prev    <= '0';
        pulse_i <= '0';
      else
        pulse_i <= '0';
        if btn_in = stable then
          cnt <= 0;
        else
          if cnt = N_CYCLES then
            stable <= btn_in;
            cnt    <= 0;
            if btn_in = '1' and prev = '0' then
              pulse_i <= '1';    -- flanco de subida estable
            end if;
            prev <= btn_in;
          else
            cnt <= cnt + 1;
          end if;
        end if;
      end if;
    end if;
  end process;

  pulse <= pulse_i;
end architecture;

