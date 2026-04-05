library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity addr_calc is
    port (
        clk_vga : in std_logic;
        rst     : in std_logic;
        i_x     : in std_logic_vector(9 downto 0);
        i_y     : in std_logic_vector(9 downto 0);
        o_addra : out std_logic_vector(16 downto 0)
     );
end addr_calc;

architecture addr of addr_calc is

    -- Scaling signal
    signal s_x,s_y : unsigned(9 downto 0);
    signal r1_addra, r2_addra : unsigned(16 downto 0);

begin
    ADDR_CALC_PROC : process(clk_vga)
    begin
        if rising_edge(clk_vga) then
            if rst = '1' then
                s_x <= (others => '0');
                s_y <= (others => '0');
                r1_addra <= (others => '0');
                r2_addra <= (others => '0');
            else
                -- Scaling (640x480 to 320x240) and 2D to 1D address
                s_x <= unsigned('0' & i_x(9 downto 1));  -- div by 2
                s_y <= unsigned('0' & i_y(9 downto 1));  -- div by 2
                -- 320*y + x => 256*y + 64*y + x => 2^8*y + 2^6*y + x
                r1_addra <= shift_left(resize(s_y,17), 8) + shift_left(resize(s_y,17), 6) + resize(s_x,17);
                r2_addra <= r1_addra; -- delay 1 cycle
            end if;
        end if;
    end process;

    -- o_addra updates after 2 cycle
    o_addra <= std_logic_vector(r2_addra);

end architecture;
