library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity registro_clave is
  Port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    load      : in  std_logic;                 -- pulso 1 clk para cargar
    clave_in  : in  std_logic_vector(3 downto 0); -- SW3..SW0 al configurar
    clave_out : out std_logic_vector(3 downto 0)  -- valor almacenado
  );
end entity;

architecture rtl of registro_clave is
  signal reg : std_logic_vector(3 downto 0) := (others => '0');
begin
  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        reg <= (others => '0');
      elsif load = '1' then
        reg <= clave_in;
      end if;
    end if;
  end process;

  clave_out <= reg;
end architecture;
