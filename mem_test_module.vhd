library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
USE ieee.numeric_std.ALL;
use std.textio.all;
use ieee.std_logic_textio.all;


entity mem_test_module is
	               
  generic(
  
  	       g_USE_DEBUG_MODE_i : in natural := 0   -- To use COE file
  	     );
  
  Port (
    clk_i : in STD_LOGIC; 
    rst_i : in STD_LOGIC;
    control_reg_i : in STD_LOGIC_VECTOR(7 downto 0);

    done_o : out STD_LOGIC;
    
    --master_mode_i : in STD_LOGIC_VECTOR ( 4 downto 0 );
    ena_i : in STD_LOGIC;
    wea_i : in STD_LOGIC_VECTOR ( 0 to 0 );
    addra_i : in STD_LOGIC_VECTOR ( 17 downto 0 ); -- 8 locations of 256x256 memory
    dina_i : in STD_LOGIC_VECTOR ( 79 downto 0 );
    --vouta : out STD_LOGIC;
    --dbg_qualify_state_i : in STD_LOGIC;
    enb_i : in STD_LOGIC;
    web_i : in STD_LOGIC_VECTOR ( 0 to 0 );
    addrb_i : in STD_LOGIC_VECTOR ( 17 downto 0 ); -- 8 locations of 256x256 memory
    doutb_o : out STD_LOGIC_VECTOR ( 79 downto 0 )
    
    
  );

end mem_test_module;

architecture stub of mem_test_module is

signal enable_decode_b_mem_d : std_logic;
signal enable_decode_h_mem_d : std_logic;
signal enable_decode_h_star_mem_d : std_logic;


signal enable_mem_b_d : std_logic;
signal enable_mem_h_d : std_logic;
signal enable_mem_h_star_d : std_logic;

signal enable_mem_b_r : std_logic;
signal enable_mem_h_r : std_logic;
signal enable_mem_h_star_r : std_logic;

signal enb_input_mem_r    : std_logic;
signal web_input_mem_r    : std_logic_vector( 0 downto 0);
signal addrb_input_mem_r  : std_logic_vector( 15 downto 0);

signal ena_output_mem_r    : std_logic;
signal wea_output_mem_r    : std_logic_vector( 0 downto 0);
signal addra_output_mem_r  : std_logic_vector( 15 downto 0);	
	
signal data_out_emul_b    : std_logic_vector( 79 downto 0);
signal data_out_emul_h    : std_logic_vector( 79 downto 0);
signal data_out_emul_h_star : std_logic_vector( 79 downto 0);
	
signal data_out_float_mult : std_logic_vector( 79 downto 0);
signal data_out_float_mult_lower_data : std_logic_vector(31 downto 0);

signal mult_input_from_mux_d : std_logic_vector(79 downto 0);
signal mult_input_from_mux_r : std_logic_vector(79 downto 0); 

constant ZEROS_8           : std_logic_vector(7 downto 0):= x"00";	
constant ZEROS_32           : std_logic_vector(31 downto 0):= x"00000000";


-- Tomorrow do a true dual port where we do not 
-- share the enable and write_enbale signals

 	
 COMPONENT blk_true_dual_port_mem_gen_1 
  Port ( 
    clka : in STD_LOGIC;
    ena : in STD_LOGIC;
    wea : in STD_LOGIC_VECTOR ( 0 to 0 );
    addra : in STD_LOGIC_VECTOR ( 15 downto 0 );
    dina : in STD_LOGIC_VECTOR ( 79 downto 0 );
    douta : out STD_LOGIC_VECTOR ( 79 downto 0 );
    clkb : in STD_LOGIC;
    enb : in STD_LOGIC;
    web : in STD_LOGIC_VECTOR ( 0 to 0 );
    addrb : in STD_LOGIC_VECTOR ( 15 downto 0 );
    dinb : in STD_LOGIC_VECTOR ( 79 downto 0 );
    doutb : out STD_LOGIC_VECTOR ( 79 downto 0 )
  );
  
 END COMPONENT;
 	
 COMPONENT floating_point_0 
  port( 
  aclk : in STD_LOGIC;
  s_axis_a_tvalid : in STD_LOGIC;
  s_axis_a_tready : out STD_LOGIC;
  s_axis_a_tdata  : in STD_LOGIC_VECTOR ( 31 downto 0 );
  s_axis_b_tvalid : in STD_LOGIC;
  s_axis_b_tready : out STD_LOGIC;
  s_axis_b_tdata  : in STD_LOGIC_VECTOR ( 31 downto 0 );
  m_axis_result_tvalid : out STD_LOGIC;
  m_axis_result_tready : in STD_LOGIC;
  m_axis_result_tdata : out STD_LOGIC_VECTOR ( 31 downto 0 )
  );
  
 END COMPONENT;
 
  COMPONENT mem_test_st_machine_controller
    generic(
	    --g_USE_DEBUG_i  =>  ONE) -- 0 = no debug , 1 = debug
	      g_USE_DEBUG_MODE_i  : natural :=  0 -- 0 = no debug , 1 = debug
    );
    
    port(
    	
    	  clk_i                                     : in std_logic;
        rst_i               	                    : in std_logic;
        
        master_mode_i                             : in std_logic_vector(4 downto 0);
        mem_init_start_i                          : in std_logic;
        fft_rdy_i                                 : in std_logic;
        
        control_reg_i                             : in std_logic_vector( 7 downto 0);
        
        done_o                                    : out std_logic;
                                                    
        enb_input_mem_o                           : out std_logic;                                                                                        
        web_input_mem_o                           : out std_logic_vector(0 downto 0);
        addrb_input_mem_o                         : out std_logic_vector(15 downto 0);
        
        ena_output_mem_o                          : out std_logic;                                                                                        
        wea_output_mem_o                          : out std_logic_vector(0 downto 0);
        addra_output_mem_o                        : out std_logic_vector(15 downto 0)
                                                
                                           
    );
    
 END COMPONENT;
	
begin
	
	
-- Generate enable signals for memories
decode_memory : process( addra_i(17 downto 16))
	
	begin
		
		case addra_i(17 downto 16) is
			
			when "00" => -- write to B
				
				enable_decode_b_mem_d <= '1';
				enable_decode_h_mem_d <= '0';
				enable_decode_h_star_mem_d <= '0';
				
		  when "01" => -- write to H
		  			  			
				enable_decode_b_mem_d <= '0';
				enable_decode_h_mem_d <= '1';
				enable_decode_h_star_mem_d <= '0';
			  
		  when "10" => -- write to H*
		  			  			
				enable_decode_b_mem_d <= '0';
				enable_decode_h_mem_d <= '0';
				enable_decode_h_star_mem_d <= '1';
				
		  when others =>
		  			  		  			  			
				enable_decode_b_mem_d <= '0';
				enable_decode_h_mem_d <= '0';
				enable_decode_h_star_mem_d <= '0';
				
 end case;
end process decode_memory;

enable_mem_b_d 			<= enable_decode_b_mem_d and ena_i;
enable_mem_h_d 			<= enable_decode_h_mem_d and ena_i;
enable_mem_h_star_d	<= enable_decode_h_star_mem_d and ena_i;


reg_enables : process(clk_i,rst_i)
	
	begin
		if(rst_i = '1') then
			enable_mem_b_r      <= '0';
			enable_mem_h_r      <= '0';
			enable_mem_h_star_r <= '0';
		elsif(clk_i'event and clk_i='1') then
			enable_mem_b_r <= enable_mem_b_d;
			enable_mem_h_r <= enable_mem_h_d;
			enable_mem_h_star_r <= enable_mem_h_star_d;
	    end if;
end process reg_enables;


			
		  	
		  	
  -----------------------------------------
  -- mem_intf
  -----------------------------------------.
u1 :  blk_true_dual_port_mem_gen_1   -- emulating B
  PORT MAP ( 
    clka 		=> clk_i,--: in STD_LOGIC;
    ena 		=> enable_mem_b_r,--: in STD_LOGIC;
    wea 		=> wea_i,--: in STD_LOGIC_VECTOR ( 0 to 0 );
    addra 	=> addra_i(15 downto 0),--: in STD_LOGIC_VECTOR ( 15 downto 0 );
    dina 		=> dina_i,--: in STD_LOGIC_VECTOR ( 79 downto 0 );
    douta 	=> open,--: out STD_LOGIC_VECTOR ( 79 downto 0 );
    clkb 		=> clk_i,--: in STD_LOGIC;
    enb 		=> enb_input_mem_r,--: in STD_LOGIC;
    web 		=> web_input_mem_r,--: in STD_LOGIC_VECTOR ( 0 to 0 );
    addrb   => addrb_input_mem_r,--: in STD_LOGIC_VECTOR ( 15 downto 0 );
    dinb    => (others=> '0'),--: in STD_LOGIC_VECTOR ( 79 downto 0 );
    doutb   => data_out_emul_b--: out STD_LOGIC_VECTOR ( 79 downto 0 )
  );
  
u2 :  blk_true_dual_port_mem_gen_1   -- emulating H
  PORT MAP ( 
    clka 		=> clk_i,--: in STD_LOGIC;
    ena 		=> enable_mem_h_r,--: in STD_LOGIC;
    wea 		=> wea_i,--: in STD_LOGIC_VECTOR ( 0 to 0 );
    addra 	=> addra_i(15 downto 0),--: in STD_LOGIC_VECTOR ( 15 downto 0 );
    dina 		=> dina_i,--: in STD_LOGIC_VECTOR ( 79 downto 0 );
    douta 	=> open,--: out STD_LOGIC_VECTOR ( 79 downto 0 );
    clkb 		=> clk_i,--: in STD_LOGIC;
    enb 		=> enb_input_mem_r,--: in STD_LOGIC;
    web 		=> web_input_mem_r,--: in STD_LOGIC_VECTOR ( 0 to 0 );
    addrb   => addrb_input_mem_r,--: in STD_LOGIC_VECTOR ( 15 downto 0 );
    dinb    => (others=> '0'),--: in STD_LOGIC_VECTOR ( 79 downto 0 );
    doutb   => data_out_emul_h--: out STD_LOGIC_VECTOR ( 79 downto 0 )
  );
 		
u3 :  blk_true_dual_port_mem_gen_1   -- emulating H*
  PORT MAP ( 
    clka 		=> clk_i,--: in STD_LOGIC;
    ena 		=> enable_mem_h_star_r,--: in STD_LOGIC;
    wea 		=> wea_i,--: in STD_LOGIC_VECTOR ( 0 to 0 );
    addra 	=> addra_i(15 downto 0),--: in STD_LOGIC_VECTOR ( 15 downto 0 );
    dina 		=> dina_i,--: in STD_LOGIC_VECTOR ( 79 downto 0 );
    douta 	=> open,--: out STD_LOGIC_VECTOR ( 79 downto 0 );
    clkb 		=> clk_i,--: in STD_LOGIC;
    enb 		=> enb_input_mem_r,--: in STD_LOGIC;
    web 		=> web_input_mem_r,--: in STD_LOGIC_VECTOR ( 0 to 0 );
    addrb   => addrb_input_mem_r,--: in STD_LOGIC_VECTOR ( 15 downto 0 );
    dinb    => (others=> '0'),--: in STD_LOGIC_VECTOR ( 79 downto 0 );
    doutb   => data_out_emul_h_star--: out STD_LOGIC_VECTOR ( 79 downto 0 )
  );

u4 :  blk_true_dual_port_mem_gen_1   -- Output Memory
  PORT MAP ( 
    clka 		=> clk_i,--: in STD_LOGIC;
    ena 		=> ena_output_mem_r,--: in STD_LOGIC;
    wea 		=> wea_output_mem_r,--: in STD_LOGIC_VECTOR ( 0 to 0 );
    addra 	=> addra_output_mem_r,--: in STD_LOGIC_VECTOR ( 15 downto 0 );
    dina 		=> data_out_float_mult,--: in STD_LOGIC_VECTOR ( 79 downto 0 );
    douta 	=> open,--: out STD_LOGIC_VECTOR ( 79 downto 0 );
    clkb 		=> clk_i,--: in STD_LOGIC;
    enb 		=> enb_i,--: in STD_LOGIC;
    web 		=> web_i,--: in STD_LOGIC_VECTOR ( 0 to 0 );
    addrb   => addrb_i(15 downto 0),--: in STD_LOGIC_VECTOR ( 15 downto 0 );
    dinb    => (others=> '0'),--: in STD_LOGIC_VECTOR ( 79 downto 0 );
    doutb   => doutb_o--: out STD_LOGIC_VECTOR ( 79 downto 0 )
  );

 
 
 
 mux_mem : process(control_reg_i(2 downto 1)) -- Select H or H* 
 	
 	begin
 		
 		case control_reg_i(2 downto 1) is
 			
 			when "01" =>  -- select h
 				
 				mult_input_from_mux_d <= data_out_emul_h;
 				
 				
 			when  "10" => -- select h*
 				
 				mult_input_from_mux_d <= data_out_emul_h_star;
 				
 			when others =>
 				
 				mult_input_from_mux_d <= (others=> '0');
 					
 	 end case;
 end process;
 
 reg_mux : process(clk_i, rst_i)
 	
 	 begin 
 	 	
 	 	 if (rst_i = '1') then
 	 	
 	 	 	 mult_input_from_mux_r  <= (others=> '0');
 	 	 	
 	 	 elsif( clk_i'event and clk_i = '1') then
 	 	 	 mult_input_from_mux_r  <= mult_input_from_mux_d;
 	 	 	 
 	 	 end if;
 	 	 	
 end process reg_mux;
 
 -----------------------------------------
 -- mult
 -----------------------------------------
 u5 :  floating_point_0 
  PORT MAP ( 
  aclk => clk_i,  											--aclk : in STD_LOGIC;
  s_axis_a_tvalid =>  enb_input_mem_r,   --s_axis_a_tvalid : in STD_LOGIC;
  s_axis_a_tready =>  open,  									--s_axis_a_tready : out STD_LOGIC;
  s_axis_a_tdata => data_out_emul_b(31 downto 0),  									--s_axis_a_tdata : in STD_LOGIC_VECTOR ( 31 downto 0 );
  s_axis_b_tvalid => enb_input_mem_r, 									--s_axis_b_tvalid : in STD_LOGIC;
  s_axis_b_tready =>  open, 									--s_axis_b_tready : out STD_LOGIC;
  s_axis_b_tdata =>   mult_input_from_mux_r(31 downto 0),									--s_axis_b_tdata : in STD_LOGIC_VECTOR ( 31 downto 0 );
  m_axis_result_tvalid =>  ena_output_mem_r, 						--m_axis_result_tvalid : out STD_LOGIC;
  m_axis_result_tready => '1',  						--m_axis_result_tready : in STD_LOGIC;
  m_axis_result_tdata =>  data_out_float_mult_lower_data 							--m_axis_result_tdata : out STD_LOGIC_VECTOR ( 31 downto 0 )
  );

data_out_float_mult <= ZEROS_8 &ZEROS_32 & ZEROS_8 & data_out_float_mult_lower_data;
 
 -----------------------------------------
 -- state machine
 -----------------------------------------
 
    U6 :  mem_test_st_machine_controller
    GENERIC MAP(
	    --g_USE_DEBUG_i  =>  ONE) -- 0 = no debug , 1 = debug
	      g_USE_DEBUG_MODE_i  =>  g_USE_DEBUG_MODE_i -- 0 = no debug , 1 = debug
    )
    
    PORT MAP(
    	
    	  clk_i                                     => clk_i, --: in std_logic;
        rst_i               	                    => rst_i, --: in std_logic;
        
        master_mode_i                             => "00000",
        mem_init_start_i                          => control_reg_i(0),
        fft_rdy_i                                 => '1',
        
        control_reg_i                             => control_reg_i,
        
        done_o                                    => done_o,
                                                    
        enb_input_mem_o                           => enb_input_mem_r, --: in std_logic_vector(4 downto 0);                                                                                        
        web_input_mem_o                           => web_input_mem_r,--: in std_logic;
        addrb_input_mem_o                         => addrb_input_mem_r,
        
        ena_output_mem_o                          => ena_output_mem_r, --: in std_logic_vector(4 downto 0);                                                                                        
        wea_output_mem_o                          => wea_output_mem_r,--: in std_logic;
        addra_output_mem_o                        => addra_output_mem_r 
                                                
                                           
    );
    
-- internal signals

 

  
   
  
end architecture stub;