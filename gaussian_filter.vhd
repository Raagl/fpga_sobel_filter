library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity gaussian_filter is
    generic (TOTAL_COLS_SCALED : integer := 320);
    port (
        clk_vga : in std_logic;
        rst     : in std_logic;
        i_en    : in std_logic;
        i_pixel : in std_logic_vector(3 downto 0);
        i_x     : in std_logic_vector(9 downto 0);
        o_pixel : out std_logic_vector(3 downto 0)
    );
end gaussian_filter;

architecture gauss of gaussian_filter is

    -- Filter process signals
    signal r_sum            : unsigned(6 downto 0);
    signal r_fil_1d         : std_logic_vector(3 downto 0);

    -- Pipeline delays
    type x_delay_array is array (0 to 3) of unsigned(9 downto 0);
    signal x_pipe : x_delay_array;
    type p_delay_array is array (0 to 2) of unsigned(3 downto 0);
    signal p_pipe : p_delay_array;
    type en_delay_array is array (0 to 3) of std_logic;
    signal en_pipe : en_delay_array;

begin

    FILTER_1D_PROC : process(clk_vga)
    begin
        if rising_edge(clk_vga) then
            if rst = '1' then
                p_pipe   <= (others => (others => '0'));
                x_pipe   <= (others => (others => '0'));
                en_pipe  <= (others => '0');
                r_sum    <= (others => '0');
                r_fil_1d <= (others => '0');
            else
                for i in 1 to 2 loop
                    p_pipe(i) <= p_pipe(i-1);
                end loop;
                p_pipe(0) <= unsigned(i_pixel);
                -- [1 2 1] 1D kernel
                r_sum <= resize(p_pipe(0),7) + resize(shift_left(p_pipe(1), 1), 7) + resize(p_pipe(2), 7);

                -- delay i_x and i_en by 4 cycles
                for i in 1 to 3 loop
                    x_pipe(i) <= x_pipe(i-1);
                end loop;
                x_pipe(0) <= unsigned(i_x);

                for i in 1 to 3 loop
                    en_pipe(i) <= en_pipe(i-1);
                end loop;
                en_pipe(0) <= i_en;

                if en_pipe(3) = '1' then
                -- remove edge cases
                    if (x_pipe(3) < 2) or (x_pipe(3) > TOTAL_COLS_SCALED - 3) then -- don't consider first 2 pixel and last 2 pixel
                        r_fil_1d <= (others => '0');
                    else
                        r_fil_1d <= std_logic_vector(r_sum(5 downto 2)); -- div by 4
                    end if;
                end if;
            end if;
        end if;
    end process;

    -- r_fil_1d is updated after 4 cycles
    o_pixel <= r_fil_1d;

end architecture;