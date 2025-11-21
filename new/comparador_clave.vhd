library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity comparador_clave is
  Port (
    clk        : in  std_logic;
    rst        : in  std_logic;
    en_comp    : in  std_logic;          -- pulso 1 clk cuando se presiona confirmar (debounceado)
    clave_prog : in  std_logic_vector(3 downto 0); -- clave almacenada
    entrada    : in  std_logic_vector(3 downto 0); -- SW3..SW0 en verificación
    hit        : out std_logic;          -- pulso 1 clk si coincide
    miss       : out std_logic           -- pulso 1 clk si no coincide
  );
end entity;

architecture rtl of comparador_clave is
  signal hit_i, miss_i : std_logic := '0';
begin
  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        hit_i  <= '0';
        miss_i <= '0';
      else
        -- por defecto, salidas en 0 (pulsos de un ciclo)
        hit_i  <= '0';
        miss_i <= '0';
        if en_comp = '1' then
          if entrada = clave_prog then
            hit_i <= '1';
          else
            miss_i <= '1';
          end if;
        end if;
      end if;
    end if;
  end process;

  hit  <= hit_i;
  miss <= miss_i;
end architecture;
