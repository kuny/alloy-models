.PHONY: all help models/booking.als models/trafficLight.als

DIR := models
ALLOY := JDK_JAVA_OPTIONS="--enable-native-access=ALL-UNNAMED" alloy
CMD := exec

ifneq ($(filter $(CMD),exec gui),)
ifeq ($(CMD),exec)

all: models/booking.als models/trafficLight.als

else

all: help

endif

models/booking.als:
	@echo ""
	@echo "🐢 alloy $(CMD) models/booking.als 🐢"
	@cd $(DIR) && rm -rf booking && $(ALLOY) $(CMD) booking.als

models/trafficLight.als:
	@echo ""
	@echo "🐢 alloy $(CMD) models/trafficLight.als 🐢"
	@cd $(DIR) && rm -rf trafficLight && $(ALLOY) $(CMD) trafficLight.als

else

models/booking.als: help

models/trafficLight.als: help

endif

help:
	@echo ""
	@echo "usage:"
	@echo "  make                                 - execute all models"
	@echo "  make all                             - execute all models"
	@echo "  make models/booking.als              - execute models/booking.als"
	@echo "  make models/trafficLight.als         - execute models/trafficLight.als"
	@echo "  make models/booking.als CMD=gui      - open gui models/booking.als"
	@echo "  make models/trafficLight.als CMD=gui - open gui models/trafficLight.als"

