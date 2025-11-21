library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity fsm_juego is
    Port (
        clk            : in  STD_LOGIC;
        rst            : in  STD_LOGIC;
        tick_1hz       : in  STD_LOGIC;
        clave_ok       : in  STD_LOGIC;
        intento_ok     : in  STD_LOGIC;
        es_igual       : in  STD_LOGIC;
        game_over      : in  STD_LOGIC;
        timer_15s_done : in  STD_LOGIC;
        iniciar_ronda  : out STD_LOGIC;
        load_intento   : out STD_LOGIC;
        inc_intentos   : out STD_LOGIC;
        muestra_gan    : out STD_LOGIC;
        muestra_perd   : out STD_LOGIC;
        muestra_pista  : out STD_LOGIC;
        start_bloq_15s : out STD_LOGIC;
        jugando        : out STD_LOGIC;
        en_bloqueo     : out STD_LOGIC
    );
end fsm_juego;

architecture Behavioral of fsm_juego is
    type estado_juego is (
        IDLE, INICIO, ESPERA_INTENTO, VERIFICA, 
        MUESTRA_PISTA_ST, GANO, PERDIO, BLOQUEO_15S
    );
    signal estado, siguiente : estado_juego := IDLE;
    
    signal contador_pista : unsigned(1 downto 0) := (others => '0');
    signal contador_lose  : unsigned(1 downto 0) := (others => '0');
    signal contador_win   : unsigned(1 downto 0) := (others => '0');
    signal cuenta_pista   : std_logic := '0';
    signal cuenta_lose    : std_logic := '0';
    signal cuenta_win     : std_logic := '0';
begin

    -- Proceso secuencial: registro de estado y contadores
    process(clk, rst)
    begin
        if rst = '1' then
            estado <= IDLE;
            contador_pista <= (others => '0');
            contador_lose  <= (others => '0');
            contador_win   <= (others => '0');
        elsif rising_edge(clk) then
            estado <= siguiente;
            
            -- Contador para pistas (2s)
            if cuenta_pista = '1' then
                if tick_1hz = '1' then
                    if contador_pista = 1 then
                        contador_pista <= (others => '0');
                    else
                        contador_pista <= contador_pista + 1;
                    end if;
                end if;
            else
                contador_pista <= (others => '0');
            end if;

            -- Contador para LOSE (2s)
            if cuenta_lose = '1' then
                if tick_1hz = '1' then
                    if contador_lose = 1 then
                        contador_lose <= (others => '0');
                    else
                        contador_lose <= contador_lose + 1;
                    end if;
                end if;
            else
                contador_lose <= (others => '0');
            end if;

            -- Contador para WIN (3s)
            if cuenta_win = '1' then
                if tick_1hz = '1' then
                    if contador_win = 2 then
                        contador_win <= (others => '0');
                    else
                        contador_win <= contador_win + 1;
                    end if;
                end if;
            else
                contador_win <= (others => '0');
            end if;
        end if;
    end process;

    -- Proceso combinacional: lógica de transiciones y salidas
    process(estado, clave_ok, intento_ok, es_igual, game_over, 
            timer_15s_done, contador_pista, contador_lose, contador_win)
    begin
        -- Valores por defecto
        iniciar_ronda  <= '0';
        load_intento   <= '0';
        inc_intentos   <= '0';
        muestra_gan    <= '0';
        muestra_perd   <= '0';
        muestra_pista  <= '0';
        start_bloq_15s <= '0';
        jugando        <= '0';
        en_bloqueo     <= '0';
        cuenta_pista   <= '0';
        cuenta_lose    <= '0';
        cuenta_win     <= '0';
        siguiente      <= estado;

        case estado is
            when IDLE =>
                if clave_ok = '1' then
                    siguiente <= INICIO;
                end if;
                
            when INICIO =>
                iniciar_ronda <= '1';
                siguiente <= ESPERA_INTENTO;
                
            when ESPERA_INTENTO =>
                jugando <= '1';
                if intento_ok = '1' then
                    load_intento <= '1';
                    inc_intentos <= '1';
                    siguiente <= VERIFICA;
                end if;

            when VERIFICA =>
                jugando <= '1';
                if es_igual = '1' then
                    siguiente <= GANO;
                elsif game_over = '1' then
                    siguiente <= PERDIO;
                else
                    siguiente <= MUESTRA_PISTA_ST;
                end if;

            when MUESTRA_PISTA_ST =>
                muestra_pista <= '1';
                jugando <= '1';
                cuenta_pista <= '1';
                if contador_pista = 1 then
                    siguiente <= ESPERA_INTENTO;
                else
                    siguiente <= MUESTRA_PISTA_ST;
                end if;

            when GANO =>
                muestra_gan <= '1';
                cuenta_win  <= '1';
                if contador_win = 2 then
                    siguiente <= INICIO;
                else
                    siguiente <= GANO;
                end if;

            when PERDIO =>
                muestra_perd <= '1';
                cuenta_lose  <= '1';
                if contador_lose = 1 then
                    start_bloq_15s <= '1';
                    siguiente <= BLOQUEO_15S;
                else
                    siguiente <= PERDIO;
                end if;

            when BLOQUEO_15S =>
                en_bloqueo <= '1';
                muestra_perd <= '1';
                if timer_15s_done = '1' then
                    siguiente <= INICIO;
                end if;

            when others =>
                siguiente <= IDLE;
        end case;
    end process;

end Behavioral;