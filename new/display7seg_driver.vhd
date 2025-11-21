library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity display7seg_driver is
  Port (
    clk        : in  std_logic;         
    rst        : in  std_logic;
    modo       : in  std_logic;         
    intentos   : in  unsigned(1 downto 0);
    segundos   : in  unsigned(5 downto 0);
    an         : out std_logic_vector(3 downto 0);
    seg        : out std_logic_vector(6 downto 0);
    dp         : out std_logic
  );
end entity; 

architecture rtl of display7seg_driver is
  constant DIV_MUX : integer := 100000;
  signal div_cnt   : integer range 0 to DIV_MUX-1 := 0;
  signal mux_tick  : std_logic := '0';
  signal dig_sel   : unsigned(1 downto 0) := (others => '0');

  signal nibble_d0, nibble_d1, nibble_d2, nibble_d3 : unsigned(3 downto 0);
  signal seg_i : std_logic_vector(6 downto 0);
  signal an_i  : std_logic_vector(3 downto 0);
  signal dp_i  : std_logic := '1';

  -- Funciones auxiliares
  function to_bcd_tens(x : unsigned(5 downto 0)) return unsigned is
  begin
    return to_unsigned(to_integer(x)/10, 4);
  end function;

  function to_bcd_ones(x : unsigned(5 downto 0)) return unsigned is
  begin
    return to_unsigned(to_integer(x) mod 10, 4);
  end function;

  function hex7seg(h : unsigned(3 downto 0)) return std_logic_vector is
    variable o : std_logic_vector(6 downto 0);
  begin
    case to_integer(h) is
      when 0  => o := "0000001"; -- 0 (gfedcba)
      when 1  => o := "1001111";
      when 2  => o := "0010010";
      when 3  => o := "0000110";
      when 4  => o := "1001100";
      when 5  => o := "0100100";
      when 6  => o := "0100000";
      when 7  => o := "0001111";
      when 8  => o := "0000000";
      when 9  => o := "0000100";
      when 10 => o := "0001000"; -- A
      when 11 => o := "1100000"; -- b
      when 12 => o := "0110001"; -- C
      when 13 => o := "1000010"; -- d
      when 14 => o := "0110000"; -- E
      when 15 => o := "1111111"; -- APAGADO/TODOS OFF!
      when others => o := "1111111";
    end case;
    return o;
  end function;

  function seg_letraI return std_logic_vector is
  begin
    return "1111001";  -- 'I'
  end function;

  function seg_n return std_logic_vector is
  begin
    return "0101011";  -- 'n'
  end function;

begin
  -- Divisor de frecuencia para el multiplexado
  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        div_cnt  <= 0;
        mux_tick <= '0';
      else
        if div_cnt = DIV_MUX-1 then
          div_cnt  <= 0;
          mux_tick <= '1';
        else
          div_cnt  <= div_cnt + 1;
          mux_tick <= '0';
        end if;
      end if;
    end if;
  end process;

  -- Selector de dígito activo
  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        dig_sel <= (others => '0');
      else
        if mux_tick = '1' then
          dig_sel <= dig_sel + 1;
        end if;
      end if;
    end if;
  end process;

  -- Asignación de los nibbles a displays
  process(modo, intentos, segundos)
    variable tens : unsigned(3 downto 0);
    variable ones : unsigned(3 downto 0);
  begin
 if modo = '0' then
  nibble_d3 <= "1111"; -- D3 apagado
  nibble_d2 <= "1111"; -- D2 apagado
  nibble_d1 <= "1111"; -- D1 apagado
  nibble_d0 <= resize(intentos, 4); -- D0 muestra intentos
else
  tens := to_bcd_tens(segundos);
  ones := to_bcd_ones(segundos);
  nibble_d3 <= "1111"; -- D3 apagado
  nibble_d2 <= "1111"; -- D2 apagado
 nibble_d1 <= ones;    -- ahora D1 es unidades
nibble_d0 <= tens;    -- D0 es decenas
end if;
  end process;

  -- Multiplexado de displays (D3:D0 de izq a der)
  process(dig_sel, nibble_d0, nibble_d1, nibble_d2, nibble_d3, modo)
  begin
    an_i <= "1111";
    dp_i <= '1';
 case dig_sel is
  when "00" => -- D3 (más a la izquierda)
    an_i <= "0111";
    seg_i <= hex7seg(nibble_d3);
  when "01" => -- D2
    an_i <= "1011";
    seg_i <= hex7seg(nibble_d2);
  when "10" => -- D1
    an_i <= "1101";
    seg_i <= hex7seg(nibble_d1);
  when others => -- D0 (más a la derecha)
    an_i <= "1110";
    seg_i <= hex7seg(nibble_d0); -- Este es el que muestra los intentos
end case;
  end process;

  -- Salidas finales
  an  <= an_i;
  seg <= seg_i;
  dp  <= dp_i;
end architecture;

