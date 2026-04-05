library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity gray_scale is
    port (
        clk_vga : in std_logic;
        rst     : in std_logic;
        i_en    : in std_logic;
        i_pixel : in std_logic_vector(11 downto 0);
        o_pixel : out std_logic_vector(3 downto 0)
     );
end gray_scale;

architecture gray of gray_scale is

    --Gray scale process signals
    signal r_red , r_green, r_blue : unsigned(3 downto 0);
    signal r_mul1, r_mul2, r_mul3, r_sum1, r_sum : unsigned(11 downto 0);
    signal r_pixel_gray : std_logic_vector(3 downto 0);

begin

    GRAY_SCALE_PROC : process(clk_vga)
    begin
        if rising_edge(clk_vga) then
            if rst = '1' then
                r_red   <= (others => '0');
                r_green <= (others => '0');
                r_blue  <= (others => '0');
                r_mul1  <= (others => '0');
                r_mul2  <= (others => '0');
                r_mul3  <= (others => '0');
                r_sum   <= (others => '0');
                r_pixel_gray <= (others => '0');
            else
                -- split the pix to rgb
                r_red   <= unsigned(i_pixel(11 downto 8));
                r_green <= unsigned(i_pixel(7 downto 4));
                r_blue  <= unsigned(i_pixel(3 downto 0));

                -- gray_scale conversion
                --0.299*r + 0.587*g + 0.114*b
                -- 77*r + 150*g + 29*b, scaled by 2^8 
                r_mul1 <= to_unsigned(77, 8) * r_red;
                r_mul2 <= to_unsigned(150, 8) * r_green;
                r_mul3 <= to_unsigned(29, 8) * r_blue;
                r_sum1  <= r_mul1 + r_mul2;
                r_sum <= r_sum1 + r_mul3;
                if i_en = '1' then
                    r_pixel_gray <= std_logic_vector(r_sum(11 downto 8)); --divide by 2^8 and take last 4 bits
                end if;
            end if;
        end if;
    end process;

    -- o_pixel updated after 4 cycle  
    o_pixel <= r_pixel_gray;

end architecture;
