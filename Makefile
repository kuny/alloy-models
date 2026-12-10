.PHONY: booking
all: booking

booking:
	@echo "🐢 execute models/booking.als"
	@cd models && rm -rf booking && alloy exec booking.als
