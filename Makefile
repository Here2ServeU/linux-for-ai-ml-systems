# Shortcuts. Each one runs the plain command beside it.
.PHONY: help tools ready
help:
	@echo "make tools   is this machine set up?     bash setup/doctor.sh"
	@echo "make ready   ready for the next course?  bash setup/ready.sh"
tools:
	@bash setup/doctor.sh
ready:
	@bash setup/ready.sh
