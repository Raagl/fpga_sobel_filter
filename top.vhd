library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity top is
    port (
        clk : in std_logic;
        rst : in std_logic;

        vgaRed : out std_logic_vector(3 downto 0);
        vgaGreen : out std_logic_vector(3 downto 0);
        vgaBlue : out std_logic_vector(3 downto 0);
        Hsync : out std_logic;
        Vsync : out std_logic
    );
end top;

architecture top_arch of top is

    -- Constants
    constant DIVISOR : integer := 4;
    constant VIDEO_WIDTH : integer := 4;
    constant TOTAL_COLS_SCALED : integer := 320; 


    constant TOTAL_ROWS : integer := 525;
    constant TOTAL_COLS : integer := 800;

    constant HOR_SYNC_TIME : integer := 96;
    constant HOR_BACK_PORCH : integer := 48;
    constant HOR_DISPLAY : integer := 640;
    constant HOR_FRONT_PORCH : integer := 16;

    constant V_SYNC_TIME : integer := 2;
    constant V_BACK_PORCH : integer := 29;
    constant V_DISPLAY : integer := 480;
    constant V_FRONT_PORCH : integer := 10;
    
    -- CLOCK_DIVIDER signals
    signal clk_vga : std_logic;

    -- VGA_SYNC_COUNT signals
    signal w_Hsync : std_logic;
    signal w_Vsync : std_logic;
    signal w_disp_en : std_logic;
    signal w_x : std_logic_vector(9 downto 0);
    signal w_y : std_logic_vector(9 downto 0);

    -- IMG_DISP signals
    signal w_Hsync_id : std_logic;
    signal w_Vsync_id : std_logic;  
    signal w_red : std_logic_vector(VIDEO_WIDTH-1 downto 0);
    signal w_green : std_logic_vector(VIDEO_WIDTH-1 downto 0);
    signal w_blue : std_logic_vector(VIDEO_WIDTH-1 downto 0);

    begin
    
    CLOCK_DIVIDER_INST : entity work.clock_divider
        generic map ( DIVISOR => DIVISOR )
        port map (
            clk_in  => clk,
            rst     => rst,
            clk_vga => clk_vga
        );

    VGA_SYNC_COUNT_INST : entity work.vga_sync_count
        generic map (
            TOTAL_ROWS  => TOTAL_ROWS,
            TOTAL_COLS  => TOTAL_COLS,

            HOR_SYNC_TIME => HOR_SYNC_TIME,
            HOR_BACK_PORCH => HOR_BACK_PORCH,
            HOR_DISPLAY => HOR_DISPLAY,
            HOR_FRONT_PORCH => HOR_FRONT_PORCH,

            V_SYNC_TIME => V_SYNC_TIME,
            V_BACK_PORCH => V_BACK_PORCH,
            V_DISPLAY => V_DISPLAY,
            V_FRONT_PORCH => V_FRONT_PORCH
        )
        port map (
            clk_vga => clk_vga,
            rst => rst,
            
            o_Hsync   => w_Hsync,
            o_Vsync   => w_Vsync,
            o_disp_en => w_disp_en,
            o_x       => w_x,
            o_y       => w_y
        );

    IMG_DISP : entity work.img_disp
        generic map (
            VIDEO_WIDTH  => VIDEO_WIDTH,
            TOTAL_COLS_SCALED  => TOTAL_COLS_SCALED 
        )
        port map (
            clk_vga => clk_vga,
            rst     => rst,
            i_Hsync => w_Hsync,
            i_Vsync => w_Vsync,
            i_disp_en => w_disp_en,
            i_x     => w_x,
            i_y     => w_y,

            o_Hsync => w_Hsync_id,
            o_Vsync => w_Vsync_id,
            o_red   => w_red,
            o_green => w_green,
            o_blue  => w_blue
        );

    Hsync <= w_Hsync_id;
    Vsync <= w_Vsync_id;
    vgaRed <= w_red;
    vgaGreen <= w_green;
    vgaBlue <= w_blue;
    
end architecture;