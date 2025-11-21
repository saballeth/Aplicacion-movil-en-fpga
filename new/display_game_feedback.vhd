    ------------------------------------------------------------------
    -- Multiplexado de 4 dígitos (rueda fija para mostrar "GANA")
    ------------------------------------------------------------------
    signal mux_sel : unsigned(1 downto 0) := (others => '0');

    process(clk)
    begin
        if rising_edge(clk) then
            mux_sel <= mux_sel + 1;
        end if;
    end process;

    ------------------------------------------------------------------
    -- Control de anodos (escaneo)
    ------------------------------------------------------------------
    with mux_sel select
        an <= "1110" when "00",   -- Dígito 0
              "1101" when "01",   -- Dígito 1
              "1011" when "10",   -- Dígito 2
              "0111" when others; -- Dígito 3

    ------------------------------------------------------------------
    -- Selección del carácter según mensaje y dígito
    ------------------------------------------------------------------
    signal caracter : STD_LOGIC_VECTOR(6 downto 0);

    process(mensaje, mux_sel)
    begin
        case mensaje is

            ----------------------------------------------------------
            -- MENSAJE DE GANAR: "G A N A"
            ----------------------------------------------------------
            when MSG_GANADO =>
                case mux_sel is
                    when "00" => caracter <= "0000010"; -- G
                    when "01" => caracter <= "0001000"; -- A
                    when "10" => caracter <= "0101011"; -- n (forma de N)
                    when "11" => caracter <= "0001000"; -- A
                    when others => caracter <= "1111111";
                end case;

            ----------------------------------------------------------
            -- MENSAJE PERDIDO: "O---"
            ----------------------------------------------------------
            when MSG_PERDIDO =>
                case mux_sel is
                    when "00" => caracter <= "1000000"; -- O
                    when others => caracter <= "1111111";
                end case;

            ----------------------------------------------------------
            -- MENSAJE MAYOR: "n---"
            ----------------------------------------------------------
            when MSG_MAYOR =>
                case mux_sel is
                    when "00" => caracter <= "0100100"; -- n
                    when others => caracter <= "1111111";
                end case;

            ----------------------------------------------------------
            -- MENSAJE MENOR: "u---"
            ----------------------------------------------------------
            when MSG_MENOR =>
                case mux_sel is
                    when "00" => caracter <= "0100001"; -- u
                    when others => caracter <= "1111111";
                end case;

            ----------------------------------------------------------
            -- VACÍO O ESPERA
            ----------------------------------------------------------
            when others =>
                caracter <= "1111111"; -- apagado

        end case;
    end process;

    ------------------------------------------------------------------
    -- Salida al display
    ------------------------------------------------------------------
    seg <= caracter;
