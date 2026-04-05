library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity vga_sync_count is
    generic (
        TOTAL_COLS : integer := 800;
        TOTAL_ROWS : integer := 521;
        HOR_SYNC_TIME : integer := 96;
        HOR_BACK_PORCH : integer := 48;
        HOR_DISPLAY : integer := 640;
        HOR_FRONT_PORCH : integer := 16;
        V_SYNC_TIME : integer := 2;
        V_BACK_PORCH : integer := 29;
        V_DISPLAY : integer := 480;
        V_FRONT_PORCH : integer := 10
    );
    Port (
        clk_vga   : in  STD_LOGIC;  -- 25 MHz clock
        rst       : in  STD_LOGIC;

        o_Hsync   : out STD_LOGIC;
        o_Vsync   : out STD_LOGIC;
        o_disp_en : out STD_LOGIC;

        o_x       : out STD_LOGIC_VECTOR(9 downto 0); -- column (0-639)
        o_y       : out STD_LOGIC_VECTOR(9 downto 0)  -- row (0-479)
    );
end vga_sync_count;

architecture vga of vga_sync_count is

    signal r_col_count : integer range 0 to TOTAL_COLS-1 := 0;
    signal r_row_count : integer range 0 to TOTAL_ROWS-1 := 0;

    signal r_disp_en : STD_LOGIC := '0';

begin

    COUNTER_PROC : process(clk_vga, rst)
    begin
        if rst = '1' then
            r_col_count <= 0;
            r_row_count <= 0;

        elsif rising_edge(clk_vga) then

            if r_col_count = TOTAL_COLS - 1 then
                r_col_count <= 0;

                if r_row_count = TOTAL_ROWS - 1 then
                    r_row_count <= 0;
                else
                    r_row_count <= r_row_count + 1;
                end if;

            else
                r_col_count <= r_col_count + 1;
            end if;

        end if;
    end process;

    o_Hsync <= '0' when (r_col_count < HOR_SYNC_TIME) else '1';
    o_Vsync <= '0' when (r_row_count < V_SYNC_TIME) else '1';

    DISP_EN_PROC : process(clk_vga, rst) 
    begin
        if rst = '1' then
            r_disp_en <= '0';
        elsif rising_edge(clk_vga) then
            if (r_col_count >= HOR_SYNC_TIME + HOR_BACK_PORCH) and
            (r_col_count <  HOR_SYNC_TIME + HOR_BACK_PORCH + HOR_DISPLAY) and
            (r_row_count >= V_SYNC_TIME + V_BACK_PORCH) and
            (r_row_count <  V_SYNC_TIME + V_BACK_PORCH + V_DISPLAY) then

                r_disp_en <= '1';
            else
                r_disp_en <= '0';
            end if;
        end if;
    end process;

    o_disp_en <= r_disp_en;

    o_x <= std_logic_vector(to_unsigned(
            r_col_count - (HOR_SYNC_TIME + HOR_BACK_PORCH), 10))
            when r_disp_en = '1' else (others => '0');

    o_y <= std_logic_vector(to_unsigned(
            r_row_count - (V_SYNC_TIME + V_BACK_PORCH), 10))
            when r_disp_en = '1' else (others => '0');

end vga;