.PHONY: \
	all \
	help \
	models/booking.als \
	models/trafficLight.als

MODELS := models
ALLOY := JDK_JAVA_OPTIONS="--enable-native-access=ALL-UNNAMED" alloy
SOLVER := minisat
TYP := json
CMD := exec

ifneq ($(filter $(CMD),exec gui),)
ifeq ($(CMD),exec)

all: \
	models/booking.als \
	models/trafficLight.als

models/booking.als:
	@echo "\n🐢 alloy $(CMD) models/booking.als 🐢"
	@cd $(MODELS) && rm -rf booking && $(ALLOY) $(CMD) --solver $(SOLVER) -t $(TYP) booking.als

models/trafficLight.als:
	@echo "\n🐢 alloy $(CMD) models/trafficLight.als 🐢"
	@cd $(MODELS) && rm -rf trafficLight && $(ALLOY) $(CMD) --solver $(SOLVER) -t $(TYP) trafficLight.als


else

all: help

models/booking.als:
	@echo "\n🐢 alloy $(CMD) models/booking.als 🐢"
	@cd $(MODELS) && rm -rf booking && $(ALLOY) $(CMD) booking.als

models/trafficLight.als:
	@echo "\n🐢 alloy $(CMD) models/trafficLight.als 🐢"
	@cd $(MODELS) && rm -rf trafficLight && $(ALLOY) $(CMD) trafficLight.als

endif

else

all: help

models/booking.als: help

models/trafficLight.als: help

endif

help:
	@echo ""
	@echo "usage:"
	@echo "  make                    🐢 execute all models"
	@echo "  make all                🐢 execute all models"
	@echo "  make *.als              🐢 execute *.als"
	@echo "  make *.als CMD=gui      🐢 open gui *.als"

