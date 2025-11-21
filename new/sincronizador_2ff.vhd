library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sincronizador_2ff is
  Port (
    clk    : in  std_logic;
    din    : in  std_logic;   -- señal asíncrona del botón
    dout   : out std_logic    -- señal sincronizada al clk
  );
end entity;

architecture rtl of sincronizador_2ff is
  signal ff1, ff2 : std_logic := '0';
begin
  process(clk)
  begin
    if rising_edge(clk) then
      ff1 <= din;
      ff2 <= ff1;
    end if;
  end process;
  dout <= ff2;
end architecture;
