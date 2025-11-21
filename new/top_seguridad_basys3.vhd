library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity top_seguridad_basys3 is
  Port (
    clk100    : in  std_logic;
    rst_btn   : in  std_logic;                    -- BTNU (opcional/backup)
    btn_set   : in  std_logic;                    -- BTNL
    btn_conf  : in  std_logic;                    -- BTNC
    sw        : in  std_logic_vector(3 downto 0); -- SW3..SW0
    sw15_rst  : in  std_logic;                    -- SW15 para reset
    an        : out std_logic_vector(3 downto 0);
    seg       : out std_logic_vector(6 downto 0);
    dp        : out std_logic;
    led       : out std_logic_vector(8 downto 0)
  );
end entity;

architecture rtl of top_seguridad_basys3 is

  -----------------------------------------------------------------------------
  -- SEÑALES DE SEGURIDAD (FASE 1)
  -----------------------------------------------------------------------------
  signal rst              : std_logic;
  signal tick1            : std_logic;
  signal clave_reg        : std_logic_vector(3 downto 0);
  signal hit, miss        : std_logic;
  signal intentos         : unsigned(1 downto 0);
  signal zero             : std_logic;
  signal t_activo         : std_logic;
  signal t_done           : std_logic;
  signal segundos_30s     : unsigned(5 downto 0);
  signal modo_disp_seg    : std_logic;
  signal en_comp          : std_logic;
  signal dec_int          : std_logic;
  signal clear_int        : std_logic;
  signal start_bloq_30s   : std_logic;
  signal inhibir_in       : std_logic;
  signal load_clave_sig   : std_logic;
  signal st_fsm_seg       : std_logic_vector(2 downto 0);
  
  -- NUEVAS SEÑALES DE TRANSICIÓN
  signal acceso_concedido : std_logic;  -- Pulso al pasar a juego
  signal en_fase_juego    : std_logic;  -- '1' cuando está en fase juego

  -----------------------------------------------------------------------------
  -- SEÑALES DE SINCRONIZACIÓN Y DEBOUNCE
  -----------------------------------------------------------------------------
  signal btn_set_sync     : std_logic;
  signal btn_conf_sync    : std_logic;
  signal rst_btn_sync     : std_logic;
  signal btn_set_clean    : std_logic;
  signal btn_conf_clean   : std_logic;
  signal rst_clean        : std_logic;

  -----------------------------------------------------------------------------
  -- SEÑALES DE JUEGO (FASE 2)
  -----------------------------------------------------------------------------
  signal num_rand_lfsr    : std_logic_vector(3 downto 0);
  signal intento_reg      : std_logic_vector(3 downto 0);
  signal es_igual_cmp     : std_logic;
  signal es_mayor_cmp     : std_logic;
  signal es_menor_cmp     : std_logic;
 signal cuenta_intentos  : std_logic_vector(2 downto 0);
  signal game_over_flag   : std_logic;
  signal max_intentos     : std_logic_vector(2 downto 0);  -- ? 3 bits
  
  -- Señales de la FSM del juego
  signal iniciar_ronda_sig   : std_logic;
  signal load_intento_sig    : std_logic;
  signal inc_intentos_sig    : std_logic;
  signal muestra_gan_sig     : std_logic;
  signal muestra_perd_sig    : std_logic;
  signal muestra_pista_sig   : std_logic;
  signal jugando_sig         : std_logic;
  signal en_bloqueo_juego    : std_logic;
  
  -- Temporizador 15s
  signal start_bloq_15s      : std_logic;
  signal timer_15s_activo    : std_logic;
  signal timer_15s_done      : std_logic;
  signal segundos_15s        : unsigned(4 downto 0);

  -----------------------------------------------------------------------------
  -- SEÑALES DE DISPLAYS
  -----------------------------------------------------------------------------
  signal an_seguridad     : std_logic_vector(3 downto 0);
  signal seg_seguridad    : std_logic_vector(6 downto 0);
  signal an_game          : std_logic_vector(3 downto 0);
  signal seg_game         : std_logic_vector(6 downto 0);
  signal dp_i             : std_logic;

  -----------------------------------------------------------------------------
  -- SEÑALES AUXILIARES
  -----------------------------------------------------------------------------
  signal en_comp_input    : std_logic;
  signal intento_btn      : std_logic;
  signal es_igual_directo : std_logic;  -- ? Solo esta

begin

   -----------------------------------------------------------------------------
  -- LÓGICA DE SEÑALES DE CONTROL
  -----------------------------------------------------------------------------
rst              <= rst_clean or sw15_rst;  -- Reset por botón O por switch
max_intentos     <= "100";
en_comp_input    <= btn_conf_clean when (inhibir_in = '0' and en_fase_juego = '0') else '0';
intento_btn      <= btn_conf_clean when (jugando_sig = '1') else '0';
  -----------------------------------------------------------------------------
  -- SINCRONIZADORES Y DEBOUNCERS
  -----------------------------------------------------------------------------
  u_sync_set: entity work.sincronizador_2ff
    port map (clk => clk100, din => btn_set, dout => btn_set_sync);
    
  u_db_set: entity work.debouncer_pulso
    port map (clk => clk100, rst => '0', btn_in => btn_set_sync, pulse => btn_set_clean);

  u_sync_conf: entity work.sincronizador_2ff
    port map (clk => clk100, din => btn_conf, dout => btn_conf_sync);
    
  u_db_conf: entity work.debouncer_pulso
    port map (clk => clk100, rst => '0', btn_in => btn_conf_sync, pulse => btn_conf_clean);

  u_sync_rst: entity work.sincronizador_2ff
    port map (clk => clk100, din => rst_btn, dout => rst_btn_sync);
    
  u_db_rst: entity work.debouncer_pulso
    port map (clk => clk100, rst => '0', btn_in => rst_btn_sync, pulse => rst_clean);

  -----------------------------------------------------------------------------
  -- DIVISOR DE FRECUENCIA 1 Hz
  -----------------------------------------------------------------------------
  u_div: entity work.divisor_1hz
    port map (
      clk_100mhz => clk100,
      rst        => rst,
      tick_1hz   => tick1
    );

  -----------------------------------------------------------------------------
  -- MÓDULOS DE LA FASE DE SEGURIDAD
  -----------------------------------------------------------------------------
  
  -- Registro de clave programable
  u_reg_clave: entity work.registro_clave
    port map (
      clk       => clk100,
      rst       => rst,
      load      => btn_set_clean,
      clave_in  => sw,
      clave_out => clave_reg
    );

  -- Comparador de clave
  u_cmp_clave: entity work.comparador_clave
    port map (
      clk        => clk100,
      rst        => rst,
      en_comp    => en_comp_input,
      clave_prog => clave_reg,
      entrada    => sw,
      hit        => hit,
      miss       => miss
    );

  -- Contador de intentos de seguridad
  u_cnt_intentos: entity work.contador_intentos
    port map (
      clk      => clk100,
      rst      => rst,
      clear    => clear_int,
      dec      => dec_int,
      intentos => intentos,
      zero     => zero
    );

  -- Temporizador de bloqueo 30s
  u_timer_30s: entity work.temporizador_30s
    port map (
      clk      => clk100,
      rst      => rst,
      tick_1hz => tick1,
      start    => start_bloq_30s,
      activo   => t_activo,
      segundos => segundos_30s,
      done     => t_done
    );

  -- FSM de seguridad (CON NUEVAS SEÑALES)
  u_fsm_seguridad: entity work.fsm_seguridad
    port map (
      clk              => clk100,
      rst              => rst,
      btn_set          => btn_set_clean,
      btn_conf         => btn_conf_clean,
      hit              => hit,
      miss             => miss,
      intentos         => std_logic_vector(intentos),
      t_done           => t_done,
      load_clave       => load_clave_sig,
      en_comp          => en_comp,
      dec_int          => dec_int,
      clear_int        => clear_int,
      start_bloq       => start_bloq_30s,
      modo_disp        => modo_disp_seg,
      inhibir_inputs   => inhibir_in,
      st_actual        => st_fsm_seg,
      acceso_concedido => acceso_concedido,  -- NUEVO
      en_fase_juego    => en_fase_juego      -- NUEVO
    );

  -- Display de seguridad
  u_disp_seguridad: entity work.display7seg_driver
    port map (
      clk      => clk100,
      rst      => rst,
      modo     => modo_disp_seg,
      intentos => intentos,
      segundos => segundos_30s,
      an       => an_seguridad,
      seg      => seg_seguridad,
      dp       => dp_i
    );

  -----------------------------------------------------------------------------
  -- MÓDULOS DE LA FASE DE JUEGO
  -----------------------------------------------------------------------------
  
  -- LFSR generador de número aleatorio
  u_lfsr: entity work.lfsr_4bit
    port map (
      clk      => clk100,
      rst      => rst,
      en       => iniciar_ronda_sig,  -- CORREGIDO: se activa al iniciar ronda
      num_rand => num_rand_lfsr
    );

  -- Registro de intento del usuario
  u_reg_intento: entity work.registro_intento
    port map (
      clk       => clk100,
      rst       => rst,
      load      => load_intento_sig,  -- CORREGIDO: usa señal de FSM juego
      user_in   => sw,
      intento_q => intento_reg
    );

  -- Comparador de intento vs objetivo
  u_cmp_intento: entity work.comparador_intento
    port map (
      num_objetivo => num_rand_lfsr,
      intento      => intento_reg,
      es_igual     => es_igual_cmp,
      es_mayor     => es_mayor_cmp,
      es_menor     => es_menor_cmp
    );

  -- Contador de intentos del juego
  u_contador_juego: entity work.contador_intentos_juego
    port map (
      clk        => clk100,
      rst        => rst,
      new_game   => iniciar_ronda_sig,
      inc        => inc_intentos_sig,  -- CORREGIDO: usa señal de FSM
      max_int    => max_intentos,
      cuenta_out => cuenta_intentos,
      game_over  => game_over_flag
    );

  -- Temporizador de bloqueo 15s
  u_timer_15s: entity work.temporizador_15s
    port map (
      clk      => clk100,
      rst      => rst,
      tick_1hz => tick1,
      start    => start_bloq_15s,
      activo   => timer_15s_activo,
      segundos => segundos_15s,
      done     => timer_15s_done
    );

  -- FSM del juego (CON NUEVAS SEÑALES)
u_fsm_juego: entity work.fsm_juego
    port map (
      clk            => clk100,
      rst            => rst,
      tick_1hz       => tick1,
      clave_ok       => acceso_concedido,
      intento_ok     => intento_btn,
      es_igual       => es_igual_directo,  -- ? AQUÍ LA CONECTAS (cambio importante)
      game_over      => game_over_flag,
      timer_15s_done => timer_15s_done,
      iniciar_ronda  => iniciar_ronda_sig,
      load_intento   => load_intento_sig,
      inc_intentos   => inc_intentos_sig,
      muestra_gan    => muestra_gan_sig,
      muestra_perd   => muestra_perd_sig,
      muestra_pista  => muestra_pista_sig,
      start_bloq_15s => start_bloq_15s,
      jugando        => jugando_sig,
      en_bloqueo     => en_bloqueo_juego
    );

  -- Display del juego
-- En top_seguridad_basys3.vhd, instancia del display del juego:
u_disp_juego: entity work.display7seg_driver_game
  port map (
    clk           => clk100,
    rst           => rst,
    muestra_gan   => muestra_gan_sig,
    muestra_perd  => muestra_perd_sig,
    muestra_pista => muestra_pista_sig,  -- ? AÑADIR ESTA CONEXIÓN
    es_mayor      => es_mayor_cmp,
    es_menor      => es_menor_cmp,
    jugando       => jugando_sig,
    switches      => sw,
    en_bloqueo    => en_bloqueo_juego,
    segundos_bloq => segundos_15s,
    cuenta        => cuenta_intentos,
    seg           => seg_game,
    an            => an_game
  );
  
   es_igual_directo <= '1' when (unsigned(sw) = unsigned(num_rand_lfsr)) else '0';
-----------------------------------------------------------------
  -- MULTIPLEXADO DE DISPLAYS SEGÚN FASE ACTIVA
  -----------------------------------------------------------------------------
  process(en_fase_juego, an_seguridad, seg_seguridad, an_game, seg_game)
  begin
    if en_fase_juego = '1' then
      -- Fase de juego activa
      an  <= an_game;
      seg <= seg_game;
    else
      -- Fase de seguridad activa
      an  <= an_seguridad;
      seg <= seg_seguridad;
    end if;
  end process;
  
  dp <= dp_i;

   -----------------------------------------------------------------------------
  -- LÓGICA DE LEDs
  -----------------------------------------------------------------------------
  -- LED(0): Indica acceso concedido (en fase juego)
  process(clk100)
  begin
    if rising_edge(clk100) then
      if rst = '1' then
        led(0) <= '0';
      elsif acceso_concedido = '1' then
        led(0) <= '1';
      elsif en_fase_juego = '0' then
        led(0) <= '0';
      end if;
    end if;
  end process;

  -- LED(1): Indica cuando está jugando
  led(1) <= jugando_sig;
  
  -- LED(2): Indica bloqueo activo (30s o 15s)
  led(2) <= t_activo or timer_15s_activo;
  
  -- LED(3): Indicador de actividad del juego
  process(clk100)
  begin
    if rising_edge(clk100) then
      if rst = '1' or iniciar_ronda_sig = '1' then
        led(3) <= '0';
      elsif unsigned(cuenta_intentos) > 0 then
        led(3) <= cuenta_intentos(0);
      end if;
    end if;
  end process;

  -----------------------------------------------------------------------------
  -- LED(4) a LED(8): BARRA DE INTENTOS RESTANTES (5 LEDs)
  -----------------------------------------------------------------------------
  process(clk100)
    variable intentos_usados : integer range 0 to 5;
    variable intentos_quedan : integer range 0 to 5;
  begin
    if rising_edge(clk100) then
      if rst = '1' or iniciar_ronda_sig = '1' then
        -- Al inicio: 5 intentos disponibles (todos los LEDs encendidos)
        led(8 downto 4) <= "11111";
      elsif en_fase_juego = '1' then
        intentos_usados := to_integer(unsigned(cuenta_intentos));
        intentos_quedan := 5 - intentos_usados;
        
        -- Barra de progreso decreciente
        case intentos_quedan is
          when 5 => led(8 downto 4) <= "11111";  -- ????? (5 intentos)
          when 4 => led(8 downto 4) <= "01111";  -- ????? (4 intentos)
          when 3 => led(8 downto 4) <= "00111";  -- ????? (3 intentos)
          when 2 => led(8 downto 4) <= "00011";  -- ????? (2 intentos)
          when 1 => led(8 downto 4) <= "00001";  -- ????? (1 intento)
          when 0 => led(8 downto 4) <= "00000";  -- ????? (0 intentos)
          when others => led(8 downto 4) <= "00000";
        end case;
      else
        -- En fase de seguridad: LEDs apagados
        led(8 downto 4) <= "00000";
      end if;
    end if;
  end process;
end architecture;