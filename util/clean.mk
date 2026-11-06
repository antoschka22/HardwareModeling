ifndef CLEAN_MK
CLEAN_MK=1

.PHONY: clean
clean:
	rm -f $(CLEAN_FILES)
	rm -rf $(CLEAN_DIRS)

endif
