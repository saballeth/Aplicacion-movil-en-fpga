library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity fsm_seguridad is
  Port (
    clk, rst       : in  std_logic;
    btn_set        : in  std_logic;
    btn_conf       : in  std_logic;
    hit, miss      : in  std_logic;
    intentos       : in  std_logic_vector(1 downto 0);
    t_done         : in  std_logic;
    load_clave     : out std_logic;
    en_comp        : out std_logic;
    dec_int        : out std_logic;
    clear_int      : out std_logic;
    start_bloq     : out std_logic;
    st_actual      : out std_logic_vector(2 downto 0);
    modo_disp      : out std_logic;
    inhibir_inputs : out std_logic;
    -- NUEVAS SEÑALES PARA INTEGRACIÓN CON JUEGO
    acceso_concedido : out std_logic;  -- Pulso 1 ciclo al pasar a juego
    en_fase_juego    : out std_logic   -- '1' mientras está en fase juego
  );
end entity;

architecture rtl of fsm_seguridad is
  type st_t is (CONFIG, ESPERA, CHEQUEO, OK, FAIL, BLOQUEO, JUEGO);
  signal st, st_n : st_t := CONFIG;
  signal zero_attempts : std_logic;
begin

  zero_attempts <= '1' when (intentos = "01" and miss = '1') else '0';

  -- Registro de estado
  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        st <= CONFIG;
      else
        st <= st_n;
      end if;
    end if;
  end process;

  -- Lógica de transición/outputs
  process(st, btn_set, btn_conf, hit, miss, zero_attempts, t_done)
  begin
    -- Default outputs
    load_clave       <= '0';
    en_comp          <= '0';
    dec_int          <= '0';
    clear_int        <= '0';
    start_bloq       <= '0';
    modo_disp        <= '0';
    inhibir_inputs   <= '0';
    acceso_concedido <= '0';  -- NUEVO
    en_fase_juego    <= '0';  -- NUEVO
    st_n             <= st;

    case st is
      when CONFIG =>
        modo_disp <= '0';
        if btn_set = '1' then
          load_clave <= '1';
          st_n <= ESPERA;
        else
          st_n <= ESPERA;
        end if;

      when ESPERA =>
        modo_disp <= '0';
        if btn_set = '1' then
          load_clave <= '1';
        end if;
        if btn_conf = '1' then
          en_comp <= '1';
          st_n <= CHEQUEO;
        end if;

      when CHEQUEO =>
        modo_disp <= '0';
        if hit = '1' then
          st_n <= OK;
        elsif miss = '1' then
          if zero_attempts = '1' then
            dec_int <= '1';
            start_bloq <= '1';
            st_n <= BLOQUEO;
          else
            dec_int <= '1';
            st_n <= FAIL;
          end if;
        else
          st_n <= ESPERA;
        end if;

      when OK =>
        modo_disp <= '0';
        acceso_concedido <= '1';  -- PULSO de habilitación
        st_n <= JUEGO;

      when FAIL =>
        modo_disp <= '0';
        st_n <= ESPERA;

      when BLOQUEO =>
        modo_disp <= '1';
        inhibir_inputs <= '1';
        if t_done = '1' then
          clear_int <= '1';
          st_n <= CONFIG;
        else
          st_n <= BLOQUEO;
        end if;

      when JUEGO =>
        en_fase_juego <= '1';   -- SEÑAL de estado continua
        modo_disp <= '1';
        st_n <= JUEGO;          -- Se queda aquí (reset para salir)
    end case;
  end process;

  -- Codificación del estado
  with st select
    st_actual <= "000" when CONFIG,
                 "001" when ESPERA,
                 "010" when CHEQUEO,
                 "011" when OK,
                 "100" when FAIL,
                 "101" when BLOQUEO,
                 "110" when JUEGO,
                 "000" when others;

end architecture;