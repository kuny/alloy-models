.PHONY: help booking

all: booking trafficLight

help:
	@echo "make              - execute all models"
	@echo "make all          - execute all models"
	@echo "make booking      - execute models/booking.als"
	@echo "make trafficLight - execute models/trafficLight.als"

booking:
	@echo ""
	@echo "🐢 execute models/booking.als 🐢"
	@cd models && rm -rf booking && JDK_JAVA_OPTIONS="--enable-native-access=ALL-UNNAMED" alloy exec booking.als

trafficLight:
	@echo ""
	@echo "🐢 execute models/trafficLight.als 🐢"
	@cd models && rm -rf trafficLight && JDK_JAVA_OPTIONS="--enable-native-access=ALL-UNNAMED" alloy exec trafficLight.als
