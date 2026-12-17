.PHONY: \
	all \
	check \
	help \
	models/booking.als \
	models/traffic_light.als

MODELS := models
ALLOY := JDK_JAVA_OPTIONS="--enable-native-access=ALL-UNNAMED" alloy
SOLVER := minisat
TYP := json
CMD := exec

ifneq ($(filter $(CMD),exec gui),)
ifeq ($(CMD),exec)

all: \
	models/booking.als \
	models/traffic_light.als

check:
	@python3 check_conventions.py 

models/booking.als:
	@echo "\n🐢 alloy $(CMD) models/booking.als 🐢"
	@cd $(MODELS) && rm -rf booking && $(ALLOY) $(CMD) --solver $(SOLVER) -t $(TYP) booking.als

models/traffic_light.als:
	@echo "\n🐢 alloy $(CMD) models/traffic_light.als 🐢"
	@cd $(MODELS) && rm -rf traffic_light && $(ALLOY) $(CMD) --solver $(SOLVER) -t $(TYP) traffic_light.als


else

all: help

models/booking.als:
	@echo "\n🐢 alloy $(CMD) models/booking.als 🐢"
	@cd $(MODELS) && rm -rf booking && $(ALLOY) $(CMD) booking.als

models/traffic_light.als:
	@echo "\n🐢 alloy $(CMD) models/traffic_light.als 🐢"
	@cd $(MODELS) && rm -rf traffic_light && $(ALLOY) $(CMD) traffic_light.als

endif

else

all: help

models/booking.als: help

models/traffic_light.als: help

endif

help:
	@echo ""
	@echo "usage:"
	@echo "  make                    🐢 execute all models"
	@echo "  make all                🐢 execute all models"
	@echo "  make *.als              🐢 execute *.als"
	@echo "  make *.als CMD=gui      🐢 open gui *.als"

