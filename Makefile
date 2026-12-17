.PHONY: \
	all \
	check \
	help \
	models/booking.als \
	models/traffic_light.als \
	models/one_time_token.als \
	models/sokoban.als

MODELS := models
ALLOY := JDK_JAVA_OPTIONS="--enable-native-access=ALL-UNNAMED" alloy
SOLVER := minisat
TYP := json
CMD := exec

ifneq ($(filter $(CMD),exec gui),)
ifeq ($(CMD),exec)

all: \
	models/booking.als \
	models/traffic_light.als \
	models/one_time_token.als \
	models/sokoban.als

check:
	@python3 check_conventions.py 

models/booking.als:
	@echo "\n🐢 alloy $(CMD) models/booking.als 🐢"
	@cd $(MODELS) && rm -rf booking && $(ALLOY) $(CMD) --solver $(SOLVER) -t $(TYP) booking.als

models/traffic_light.als:
	@echo "\n🐢 alloy $(CMD) models/traffic_light.als 🐢"
	@cd $(MODELS) && rm -rf traffic_light && $(ALLOY) $(CMD) --solver $(SOLVER) -t $(TYP) traffic_light.als

models/one_time_token.als:
	@echo "\n🐢 alloy $(CMD) models/one_time_token.als 🐢"
	@cd $(MODELS) && rm -rf one_time_token && $(ALLOY) $(CMD) --solver $(SOLVER) -t $(TYP) one_time_token.als

models/sokoban.als:
	@echo "\n🐢 alloy $(CMD) models/sokoban.als 🐢"
	@cd $(MODELS) && rm -rf sokoban && $(ALLOY) $(CMD) --solver $(SOLVER) -t $(TYP) sokoban.als



else

all: help

models/booking.als:
	@echo "\n🐢 alloy $(CMD) models/booking.als 🐢"
	@cd $(MODELS) && rm -rf booking && $(ALLOY) $(CMD) booking.als

models/traffic_light.als:
	@echo "\n🐢 alloy $(CMD) models/traffic_light.als 🐢"
	@cd $(MODELS) && rm -rf traffic_light && $(ALLOY) $(CMD) traffic_light.als

models/one_time_token.als:
	@echo "\n🐢 alloy $(CMD) models/one_time_token.als 🐢"
	@cd $(MODELS) && rm -rf one_time_token && $(ALLOY) $(CMD) one_time_token.als

models/sokoban.als:
	@echo "\n🐢 alloy $(CMD) models/sokoban.als 🐢"
	@cd $(MODELS) && rm -rf sokoban && $(ALLOY) $(CMD) sokoban.als

endif

else

all: help

models/booking.als: help

models/traffic_light.als: help

models/one_time_token.als: help

models/sokoban.als: help

endif

help:
	@echo ""
	@echo "usage:"
	@echo "  make                    🐢 execute all models"
	@echo "  make all                🐢 execute all models"
	@echo "  make *.als              🐢 execute *.als"
	@echo "  make *.als CMD=gui      🐢 open gui *.als"

