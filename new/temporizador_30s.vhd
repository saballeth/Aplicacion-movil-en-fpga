library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity temporizador_30s is
  Port (
    clk        : in  std_logic;           -- mismo dominio del tick
    rst        : in  std_logic;
    tick_1hz   : in  std_logic;           -- pulso de 1 Hz
    start      : in  std_logic;           -- pulso 1 clk para iniciar
    activo     : out std_logic;           -- '1' mientras está contando
    segundos   : out unsigned(5 downto 0);-- 0..59 (muestra restante)
    done       : out std_logic            -- pulso 1 clk al terminar (llega a 0)
  );
end entity;

architecture rtl of temporizador_30s is
  type state_t is (IDLE, RUN);
  signal st       : state_t := IDLE;
  signal cnt      : unsigned(5 downto 0) := (others => '0');
  signal activo_i : std_logic := '0';
  signal done_i   : std_logic := '0';
begin
  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        st       <= IDLE;
        cnt      <= (others => '0');
        activo_i <= '0';
        done_i   <= '0';
      else
        done_i <= '0'; -- por defecto
        case st is
          when IDLE =>
            activo_i <= '0';
            if start = '1' then
              cnt      <= to_unsigned(30, 6);  -- precarga 30
              activo_i <= '1';
              st       <= RUN;
            end if;
          when RUN =>
            if tick_1hz = '1' then
              if cnt = 0 then
                activo_i <= '0';
                done_i   <= '1';
                st       <= IDLE;
              else
                cnt <= cnt - 1;
              end if;
            end if;
        end case;
      end if;
    end if;
  end process;

  segundos <= cnt;
  activo   <= activo_i;
  done     <= done_i;
end architecture;

