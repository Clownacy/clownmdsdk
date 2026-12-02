	include /opt/clownmdsdk/cartridge.mk

CXXFLAGS += -O3 -Wall -Wextra -Wpedantic -std=c++26 -fvisibility=hidden -flto
LDFLAGS += -save-temps=obj -Xlinker -Map=bin/output.map 

ifneq ($(DEBUG), 1)
  CXXFLAGS += -DNDEBUG
endif

OBJDIR := bin

SOURCES := \
	main \
	container/doubly-linked-list \
	container/pool \
	container/singly-linked-list \
	controller-manager \
	level-manager \
	object-manager \
	objects/base \
	objects/bullet \
	objects/player \
	sprite-manager \
	sprite-table

OBJECTS := $(addprefix $(OBJDIR)/, $(addsuffix .o, $(SOURCES)))
DEPENDENCIES := $(addprefix $(OBJDIR)/, $(addsuffix .d, $(SOURCES)))

all: $(OBJDIR)/rom.bin

$(OBJDIR)/%.o: %.cpp
	@mkdir -p $(@D)
	$(CXX) $< -o $@ -c $(CXXFLAGS) -MMD -MP -MF $(OBJDIR)/$*.d

$(OBJDIR)/rom.bin: $(OBJECTS)
	@mkdir -p $(@D)
	$(CXX) $^ -o $@ $(CXXFLAGS) $(LDFLAGS)

include $(wildcard $(DEPENDENCIES))
