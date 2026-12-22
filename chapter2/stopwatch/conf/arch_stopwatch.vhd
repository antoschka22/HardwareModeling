configuration arch_stopwatch_cfg of stopwatch_tb is
	for tb
		for uut : stopwatch
			use entity work.stopwatch(arch);
		end for;
	end for;
end configuration;
