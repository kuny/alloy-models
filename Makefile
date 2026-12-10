.PHONY: help booking

DIR := models
ALLOY := JDK_JAVA_OPTIONS="--enable-native-access=ALL-UNNAMED" alloy exec

all: booking trafficLight

help:
	@echo "make              - execute all models"
	@echo "make all          - execute all models"
	@echo "make booking      - execute models/booking.als"
	@echo "make trafficLight - execute models/trafficLight.als"

booking:
	@echo ""
	@echo "🐢 execute models/booking.als 🐢"
	@cd $(DIR) && rm -rf booking && $(ALLOY) booking.als

trafficLight:
	@echo ""
	@echo "🐢 execute models/trafficLight.als 🐢"
	@cd $(DIR) && rm -rf trafficLight && $(ALLOY) trafficLight.als
