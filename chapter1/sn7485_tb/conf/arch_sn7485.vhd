configuration arch_sn7485_cfg of sn7485_tb is
	for tb
		for uut : sn7485
			use entity work.sn7485(arch);
		end for;
	end for;
end configuration;
