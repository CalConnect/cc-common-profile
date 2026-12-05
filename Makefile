SHELL := /bin/bash

ADOC_SRC := $(wildcard sources/*.adoc)

WSD := $(wildcard sources/models/*.wsd)
PNG := $(patsubst sources/models/%,sources/images/%,$(patsubst %.wsd,%.png,$(WSD)))

PLANTUML ?= plantuml

COMPILE_CMD_LOCAL := metanorma
COMPILE_CMD_DOCKER := docker run --rm -v "$$(pwd)":/metanorma -w /metanorma ribose/metanorma metanorma

ifdef METANORMA_DOCKER
	COMPILE_CMD := $(COMPILE_CMD_DOCKER)
else
	COMPILE_CMD := $(COMPILE_CMD_LOCAL)
endif

.PHONY: all
## Compile every document under sources/ in its stated output formats
all: models
	$(COMPILE_CMD) $(ADOC_SRC)

.PHONY: models
## Render the model diagrams (sources/models/*.wsd) to sources/images/*.png
models: $(PNG)

sources/images/%.png: sources/models/%.wsd
	$(PLANTUML) -tpng -o ../images/ $<

.PHONY: bundle
## Run `bundle` to install the bundled Ruby gem dependencies
bundle: Gemfile
	bundle

.PHONY: clean
## Remove the compiled documents
clean:
	rm -f sources/*.xml sources/*.html sources/*.pdf sources/*.rxl sources/*.abort
	rm -rf sources/*_images sources/*_files

.PHONY: help
## Print help for targets with comments
help:
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "%-10s %s\n", $$1, $$2}'
