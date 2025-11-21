library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity display7seg_driver_game is
    Port (
        clk            : in  STD_LOGIC;
        rst            : in  STD_LOGIC;
        muestra_gan    : in  STD_LOGIC;
        muestra_perd   : in  STD_LOGIC;
        muestra_pista  : in  STD_LOGIC;
        es_mayor       : in  STD_LOGIC;
        es_menor       : in  STD_LOGIC;
        jugando        : in  STD_LOGIC;
        switches       : in  STD_LOGIC_VECTOR(3 downto 0);
        en_bloqueo     : in  STD_LOGIC;
        segundos_bloq  : in  unsigned(4 downto 0);
        cuenta         : in  STD_LOGIC_VECTOR(2 downto 0);
        seg            : out STD_LOGIC_VECTOR(6 downto 0);
        an             : out STD_LOGIC_VECTOR(3 downto 0)
    );
end display7seg_driver_game;

architecture Behavioral of display7seg_driver_game is
    signal clk_div  : unsigned(16 downto 0) := (others => '0');
    signal digito   : unsigned(1 downto 0) := (others => '0');
    signal patrones : std_logic_vector(6 downto 0);
    signal mensaje  : std_logic_vector(27 downto 0);

    function hex7seg(h : unsigned(3 downto 0)) return std_logic_vector is
    begin
        case to_integer(h) is
            when 0 => return "0000001";
            when 1 => return "1001111";
            when 2 => return "0010010";
            when 3 => return "0000110";
            when 4 => return "1001100";
            when 5 => return "0100100";
            when 6 => return "0100000";
            when 7 => return "0001111";
            when 8 => return "0000000";
            when 9 => return "0000100";
            when others => return "1111111";
        end case;
    end function;

    function letra7seg(c : character) return std_logic_vector is
begin
    case c is
        -- Letras para WIN (CORREGIDAS)
        when 'W' => return "1010101"; -- W (segmentos b,d,f - aproximación)
        when 'I' => return "1001111"; -- I (segmentos b,c)
        when 'N' => return "0101011"; -- N (segmentos a,c,e,g)
        
        -- Letras para LOSE
        when 'L' => return "1110001"; -- L (segmentos d,e,f)
        when 'O' => return "0000001"; -- O (segmentos a,b,c,d,e,f)
        when 'S' => return "0100100"; -- S (segmentos a,c,d,f,g)
        when 'E' => return "0110000"; -- E (segmentos a,d,e,f,g)
        
        -- Letras para SUBE/BAJA
        when 'U' => return "1000001"; -- U (segmentos b,c,d,e,f)
        when 'B' => return "1100000"; -- B (segmentos c,d,e,f,g)
        when 'A' => return "0001000"; -- A (segmentos a,b,c,e,f,g)
        when 'J' => return "1000111"; -- J (segmentos b,c,d)
        when 'H' => return "1001000"; -- H (segmentos b,c,e,f,g)
        when 'G' => return "1000010"; -- G (segmentos a,c,d,e,f)
        
        when ' ' => return "1111111"; -- espacio (todos apagados)
        when others => return "1111111";
    end case;
end function;

begin
    -- Divisor de reloj
    process(clk, rst)
    begin
        if rst = '1' then
            clk_div <= (others => '0');
            digito <= (others => '0');
        elsif rising_edge(clk) then
            if clk_div = 99999 then
                clk_div <= (others => '0');
                digito <= digito + 1;
            else
                clk_div <= clk_div + 1;
            end if;
        end if;
    end process;

    -- GENERACIÓN DEL MENSAJE
    process(muestra_gan, muestra_perd, es_mayor, es_menor, jugando,
            switches, en_bloqueo, segundos_bloq, muestra_pista)
        variable valor : integer range 0 to 15;
        variable tens  : unsigned(3 downto 0);
        variable ones  : unsigned(3 downto 0);
    begin
        valor := to_integer(unsigned(switches));
        tens  := to_unsigned(to_integer(segundos_bloq)/10, 4);
        ones  := to_unsigned(to_integer(segundos_bloq) mod 10, 4);

        if muestra_gan = '1' then
            -- WIN
            mensaje(27 downto 21) <= letra7seg('N');
            mensaje(20 downto 14) <= letra7seg('I');
            mensaje(13 downto 7)  <= letra7seg('W');
            mensaje(6 downto 0)   <= letra7seg('-');

        elsif en_bloqueo = '1' and muestra_perd = '1' then
            -- Bloqueo 15s (BL + tiempo) - CORREGIDO
            mensaje(27 downto 21) <= letra7seg('-');
            mensaje(20 downto 14) <= letra7seg('-');
            mensaje(13 downto 7)  <= hex7seg(ones);  -- ? decenas en posición correcta
            mensaje(6 downto 0)   <= hex7seg(tens);  -- ? unidades en posición correcta

        elsif muestra_perd = '1' and en_bloqueo = '0' then
            -- LOSE
            mensaje(27 downto 21) <= letra7seg('E');
            mensaje(20 downto 14) <= letra7seg('S');
            mensaje(13 downto 7)  <= letra7seg('O');
            mensaje(6 downto 0)   <= letra7seg('L');

       elsif muestra_pista = '1' and es_mayor = '1' then
    -- BAJA (el objetivo es menor que tu intento)
    mensaje(27 downto 21) <= letra7seg('A');
    mensaje(20 downto 14) <= letra7seg('J');
    mensaje(13 downto 7)  <= letra7seg('A');
    mensaje(6 downto 0)   <= letra7seg('B');

elsif muestra_pista = '1' and es_menor = '1' then
    -- SUBE (el objetivo es mayor que tu intento)
    mensaje(27 downto 21) <= letra7seg('E');
    mensaje(20 downto 14) <= letra7seg('B');
    mensaje(13 downto 7)  <= letra7seg('U');
    mensaje(6 downto 0)   <= letra7seg('S');

        elsif jugando = '1' then
            -- Switches en tiempo real (CORRECTO)
            mensaje(27 downto 21) <= letra7seg('P');
            mensaje(20 downto 14) <= letra7seg(' ');
            mensaje(13 downto 7)  <= hex7seg(to_unsigned(valor mod 10, 4)); -- unidades
            mensaje(6 downto 0)   <= hex7seg(to_unsigned(valor / 10, 4));   -- decenas

        else
            mensaje <= (others => '1');
        end if;
    end process;

    -- MULTIPLEXADO DE DISPLAYS
    process(digito, mensaje)
    begin
        case digito is
            when "00" => patrones <= mensaje(6 downto 0);    an <= "1110";
            when "01" => patrones <= mensaje(13 downto 7);   an <= "1101";
            when "10" => patrones <= mensaje(20 downto 14);  an <= "1011";
            when "11" => patrones <= mensaje(27 downto 21);  an <= "0111";
            when others => patrones <= "1111111";            an <= "1111";
        end case;
    end process;

    seg <= patrones;
end Behavioral;
