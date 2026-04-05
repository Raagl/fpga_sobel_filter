library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity clock_divider is
    generic (DIVISOR : integer := 4); -- 100MHZ -> 25MHZ (COUNT TO DIVISOR/2  - 1)
    port (
        clk_in : in std_logic;
        rst : in std_logic;
        clk_vga : out std_logic
    );
end clock_divider;

architecture clock_div of clock_divider is

    signal count : integer range 0 to (DIVISOR-1) := 0;
    signal temp : std_logic := '0';
    
begin

	process(clk_in, rst)
	begin
		if rst = '1' then
			count <= 0;
			temp <= '0';
		elsif rising_edge(clk_in) then
			if count = (DIVISOR/2) -1 then
				temp <= not temp;
				count <= 0;
			else
				count <= count + 1;
			end if;
		end if;	
	end process;
	clk_vga <= temp;

end clock_div;