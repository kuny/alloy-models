.PHONY: all help booking

DIR := models
ALLOY := JDK_JAVA_OPTIONS="--enable-native-access=ALL-UNNAMED" alloy
CMD := exec

ifneq ($(filter $(CMD),exec gui),)
ifeq ($(CMD),exec)

all: booking trafficLight

else

all: 
	@echo "CMD must be exec"
endif

booking:
	@echo ""
	@echo "🐢 alloy $(CMD) models/booking.als 🐢"
	@cd $(DIR) && rm -rf booking && $(ALLOY) $(CMD) booking.als

trafficLight:
	@echo ""
	@echo "🐢 alloy $(CMD) models/trafficLight.als 🐢"
	@cd $(DIR) && rm -rf trafficLight && $(ALLOY) $(CMD) trafficLight.als

endif

help:
	@echo "make                      - execute all models"
	@echo "make all                  - execute all models"
	@echo "make booking              - execute models/booking.als"
	@echo "make trafficLight         - execute models/trafficLight.als"
	@echo "make booking CMD=gui      - open gui models/booking.als"
	@echo "make trafficLight CMD=gui - open gui models/trafficLight.als"

