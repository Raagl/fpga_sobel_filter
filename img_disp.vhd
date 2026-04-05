library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity img_disp is
    generic (
        VIDEO_WIDTH : integer := 4;
        TOTAL_COLS_SCALED  : integer := 320 
    );
    port (
        clk_vga : in std_logic;
        rst     : in std_logic;
        i_Hsync : in std_logic;
        i_Vsync : in std_logic;
        i_disp_en : in std_logic;
        i_x     : in std_logic_vector(9 downto 0);
        i_y     : in std_logic_vector(9 downto 0);

        o_Hsync : out std_logic;
        o_Vsync : out std_logic;
        o_red   : out std_logic_vector(VIDEO_WIDTH-1 downto 0);
        o_green : out std_logic_vector(VIDEO_WIDTH-1 downto 0);
        o_blue  : out std_logic_vector(VIDEO_WIDTH-1 downto 0)
     );
end img_disp;

architecture img of img_disp is

    -- BRAM signals
    signal w_addra     : std_logic_vector(16 downto 0);
    signal w_pixel_rgb : std_logic_vector(11 downto 0);

    -- GRAY scale signals
    signal w_en_gray : std_logic := '1';
    signal w_pixel_gray : std_logic_vector(3 downto 0);

    -- Gauss signals
    signal w_en_gauss : std_logic := '1';
    signal w_pixel_gauss : std_logic_vector(3 downto 0);

    -- Pipeline delay
    type delay_array is array (0 to 12) of std_logic;
    signal hs_pipe, vs_pipe, de_pipe : delay_array;
 
    type x_delay_array is array (0 to 8) of std_logic_vector(9 downto 0);
    signal x_pipe : x_delay_array;
    
    -- VGA signals
    signal r_red   : std_logic_vector(VIDEO_WIDTH-1 downto 0);
    signal r_green : std_logic_vector(VIDEO_WIDTH-1 downto 0);
    signal r_blue  : std_logic_vector(VIDEO_WIDTH-1 downto 0);

    component blk_mem_gen_0
        port (
            clka : in std_logic;
            ena  : in std_logic;
            wea  : in std_logic_vector(0 downto 0);
            addra: in std_logic_vector(16 downto 0);
            dina : in std_logic_vector(11 downto 0);
            douta: out std_logic_vector(11 downto 0)
        );
    end component;

begin

    ADDR_CALC_INST : entity work.addr_calc
        port map (
            clk_vga => clk_vga,
            rst     => rst,
            i_x     => i_x,
            i_y     => i_y,
            o_addra => w_addra
        );
    
    BRAM_INST : blk_mem_gen_0
        port map (
            clka  => clk_vga,
            ena   => '1',
            wea   => (others =>'0'), -- read mode
            addra => w_addra,
            dina  => (others => '0'), -- No data to write
            douta => w_pixel_rgb
        );

    GRAY_SCALE_INST : entity work.gray_scale
        port map (
            clk_vga => clk_vga,
            rst     => rst,
            i_en    => w_en_gray,
            i_pixel => w_pixel_rgb,
            o_pixel => w_pixel_gray
        );

    GAUSSIAN_FILTER_INST : entity work.gaussian_filter
        generic map (TOTAL_COLS_SCALED => TOTAL_COLS_SCALED)
        port map (
            clk_vga => clk_vga,
            rst     => rst,
            i_en    => w_en_gauss,
            i_pixel => w_pixel_gray,
            i_x     => x_pipe(8), -- delayed i_x
            o_pixel => w_pixel_gauss
        );

    DELAY_PROC : process(clk_vga, rst)
    begin
        if rst = '1' then
            hs_pipe  <= (others => '0');
            vs_pipe  <= (others => '0');
            de_pipe  <= (others => '0');
            x_pipe   <= (others => (others => '0'));
        elsif rising_edge(clk_vga) then
            -- 2 (address calc) + 2 (BRAM) + 4 (gray_scale) = 8 cycles delay
            for i in 1 to 8 loop
                x_pipe(i) <= x_pipe(i-1);
            end loop;
            x_pipe(0) <= i_x;           

            -- 2 (address calc) + 2 (BRAM) + 4 (gray calc) + 4 (gaussian_filter) = 12 cycles delay
            for i in 1 to 12 loop
                hs_pipe(i) <= hs_pipe(i-1);
            end loop;
            hs_pipe(0) <= i_Hsync;

            for i in 1 to 12 loop
                vs_pipe(i) <= vs_pipe(i-1);
            end loop;
            vs_pipe(0) <= i_Vsync;
            
            for i in 1 to 12 loop
                de_pipe(i) <= de_pipe(i-1);
            end loop;
            de_pipe(0) <= i_disp_en;
        end if;
    end process;
    --
    VGA_COLOR_PROC : process(clk_vga, rst)
    begin
        if rst = '1' then
            r_red   <= (others => '0');
            r_green <= (others => '0');
            r_blue  <= (others => '0');
        elsif rising_edge(clk_vga) then
            if de_pipe(12) = '1' then
                r_red   <= w_pixel_gauss;
                r_green <= w_pixel_gauss;
                r_blue  <= w_pixel_gauss;
            else
                r_red   <= (others => '0');
                r_green <= (others => '0');
                r_blue  <= (others => '0');
            end if;
        end if;
    end process;

    o_Hsync <= hs_pipe(12);
    o_Vsync <= vs_pipe(12);
    o_red   <= r_red;
    o_green <= r_green;
    o_blue  <= r_blue;

end img;
