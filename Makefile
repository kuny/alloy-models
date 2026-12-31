.PHONY: \
	all \
	check \
	help \
	models/booking.als \
	models/traffic_light.als \
	models/one_time_token.als \
	models/sokoban.als \
	models/editing_permissions.als \
	models/retry_after_timeout.als \
	models/capability/basics.als \
	models/capability/acl_vs_capability.als \
	models/capability/unforgeability.als \
	models/capability/grant_and_invoke.als \
	models/capability/delegation.als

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
	models/sokoban.als \
	models/editing_permissions.als \
	models/retry_after_timeout.als \
	models/capability/basics.als \
	models/capability/acl_vs_capability.als \
	models/capability/unforgeability.als \
	models/capability/grant_and_invoke.als \
	models/capability/delegation.als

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

models/editing_permissions.als:
	@echo "\n🐢 alloy $(CMD) models/editing_permissions.als 🐢"
	@cd $(MODELS) && rm -rf editing_permissions && $(ALLOY) $(CMD) --solver $(SOLVER) -t $(TYP) editing_permissions.als

models/retry_after_timeout.als:
	@echo "\n🐢 alloy $(CMD) models/retry_after_timeout.als 🐢"
	@cd $(MODELS) && rm -rf retry_after_timeout && $(ALLOY) $(CMD) --solver $(SOLVER) -t $(TYP) retry_after_timeout.als



models/capability/basics.als:
	@echo "\n🐢 alloy $(CMD) models/capability/basics.als 🐢"
	@cd $(MODELS)/capability && rm -rf basics && $(ALLOY) $(CMD) --solver $(SOLVER) -t $(TYP) basics.als

models/capability/acl_vs_capability.als:
	@echo "\n🐢 alloy $(CMD) models/capability/acl_vs_capability.als 🐢"
	@cd $(MODELS)/capability && rm -rf acl_vs_capability && $(ALLOY) $(CMD) --solver $(SOLVER) -t $(TYP) acl_vs_capability.als

models/capability/unforgeability.als:
	@echo "\n🐢 alloy $(CMD) models/capability/unforgeability.als 🐢"
	@cd $(MODELS)/capability && rm -rf unforgeability && $(ALLOY) $(CMD) --solver $(SOLVER) -t $(TYP) unforgeability.als

models/capability/grant_and_invoke.als:
	@echo "\n🐢 alloy $(CMD) models/capability/grant_and_invoke.als 🐢"
	@cd $(MODELS)/capability && rm -rf grant_and_invoke && $(ALLOY) $(CMD) --solver $(SOLVER) -t $(TYP) grant_and_invoke.als

models/capability/delegation.als:
	@echo "\n🐢 alloy $(CMD) models/capability/delegation.als 🐢"
	@cd $(MODELS)/capability && rm -rf delegation && $(ALLOY) $(CMD) --solver $(SOLVER) -t $(TYP) delegation.als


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

models/editing_permissions.als:
	@echo "\n🐢 alloy $(CMD) models/editing_permissions.als 🐢"
	@cd $(MODELS) && rm -rf editing_permissions && $(ALLOY) $(CMD) editing_permissions.als

models/retry_after_timeout.als:
	@echo "\n🐢 alloy $(CMD) models/retry_after_timeout.als 🐢"
	@cd $(MODELS) && rm -rf retry_after_timeout && $(ALLOY) $(CMD) retry_after_timeout.als



models/capability/basics.als:
	@echo "\n🐢 alloy $(CMD) models/capability/basics.als 🐢"
	@cd $(MODELS)/capability && rm -rf basics && $(ALLOY) $(CMD) basics.als

models/capability/acl_vs_capability.als:
	@echo "\n🐢 alloy $(CMD) models/capability/acl_vs_capability.als 🐢"
	@cd $(MODELS)/capability && rm -rf acl_vs_capability && $(ALLOY) $(CMD) acl_vs_capability.als

models/capability/unforgeability.als:
	@echo "\n🐢 alloy $(CMD) models/capability/unforgeability.als 🐢"
	@cd $(MODELS)/capability && rm -rf unforgeability && $(ALLOY) $(CMD) unforgeability.als

models/capability/grant_and_invoke.als:
	@echo "\n🐢 alloy $(CMD) models/capability/grant_and_invoke.als 🐢"
	@cd $(MODELS)/capability && rm -rf grant_and_invoke && $(ALLOY) $(CMD) grant_and_invoke.als

models/capability/delegation.als:
	@echo "\n🐢 alloy $(CMD) models/capability/delegation.als 🐢"
	@cd $(MODELS)/capability && rm -rf delegation && $(ALLOY) $(CMD) delegation.als

endif

else

all: help

models/booking.als: help

models/traffic_light.als: help

models/one_time_token.als: help

models/sokoban.als: help

models/editing_permissions.als: help

models/retry_after_timeout.als: help

models/capability/basics.als: help

models/capability/acl_vs_capability.als: help

models/capability/unforgeability.als: help

models/capability/grant_and_invoke.als: help

models/capability/delegation.als: help

endif

help:
	@echo ""
	@echo "usage:"
	@echo "  make                    🐢 execute all models"
	@echo "  make all                🐢 execute all models"
	@echo "  make *.als              🐢 execute *.als"
	@echo "  make *.als CMD=gui      🐢 open gui *.als"

