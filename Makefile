
define run_target_for_all_tasks
	@for d in chapter1 chapter2 chapter3 demos/* ; do \
		if [ -d "$$d" ]; then \
				for i in $$d/* ; do \
					if [ -d "$$i" ] && [ -f "$$i/Makefile" ]; then \
						make -C "$$i" $(1);\
						if [ $$? -ne 0 ]; then\
							echo -e "Running $(1) for $$d was unsuccessful" >&2;\
							exit 1;\
						fi;\
					fi;\
			done;\
		fi; \
	done;
endef

define run_target_for_all_lib_cores
	for i in lib/* ; do \
		if [ -d "$$i" ]; then \
				make -C "$$i" $(1);\
		fi;\
	done;
endef


clean:
	rm -rf ../README.md *.rubbercache *.aux *.log *.dvi ../.mdata
	$(call run_target_for_all_tasks,clean)
	$(call run_target_for_all_lib_cores,clean)

vcompile:
	$(call run_target_for_all_tasks,vcompile)
	$(call run_target_for_all_lib_cores,vcompile)

gcompile:
	$(call run_target_for_all_tasks,gcompile)
	$(call run_target_for_all_lib_cores,gcompile)

gsim_all:
	$(call run_target_for_all_tasks,gsim_all)
	$(call run_target_for_all_lib_cores,gsim_all)

vsim_all:
	$(call run_target_for_all_tasks,vsim_all)
	$(call run_target_for_all_lib_cores,vsim_all)
