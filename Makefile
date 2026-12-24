QUARTO ?= quarto
PYTHON ?= python3
DOCKER_IMAGE ?= digital-work-lecture-decktape
DECKTAPE_STAMP := .build/decktape-image.stamp

SRC_SLIDES_DIR := slides
OUT_DIR := _site
SLIDES_DIR := $(OUT_DIR)/slides
SLIDES_QMD := $(wildcard $(SRC_SLIDES_DIR)/*.qmd)
SLIDES_PDF := $(patsubst $(SRC_SLIDES_DIR)/%.qmd,$(SLIDES_DIR)/%.pdf,$(SLIDES_QMD))
SLIDES_PDF_DEPS := _quarto.yml _quarto-pdf.yml course.yml $(SRC_SLIDES_DIR)/_metadata.yml \
	$(wildcard assets/*.css assets/*.html assets/*.lua assets/images/*) scripts/decktape.sh Dockerfile

# Do not keep incomplete PDFs when a step fails
.DELETE_ON_ERROR:

.PHONY: help site pdfs decktape-image decktape-image-check all learn-markers test clean

help:
	@echo "Targets: site, pdfs, decktape-image, all, learn-markers, test, clean"

# Render the website (pages, notes, exercises, and slides)
site:
	$(QUARTO) render

# Slide PDFs (require Docker; a rendered site is not needed)
pdfs: $(SLIDES_PDF)

# Build the DeckTape image when the Dockerfile changes or the image is missing.
$(DECKTAPE_STAMP): Dockerfile
	docker build --tag "$(DOCKER_IMAGE)" .
	@mkdir -p "$(dir $@)"
	@touch "$@"

decktape-image-check: $(DECKTAPE_STAMP)
	@docker image inspect "$(DOCKER_IMAGE)" >/dev/null 2>&1 || $(MAKE) --no-print-directory decktape-image

# Force a rebuild of the DeckTape image
decktape-image:
	@rm -f "$(DECKTAPE_STAMP)"
	@$(MAKE) --no-print-directory "$(DECKTAPE_STAMP)"

# The last step keeps the PDF available under its former URL (output/*.pdf of the Marp build).
$(SLIDES_DIR)/%.pdf: $(SRC_SLIDES_DIR)/%.qmd $(SLIDES_PDF_DEPS) | decktape-image-check
	@set -eu; \
	  tmp_dir="$(abspath _pdf-tmp)/$*"; \
	  trap 'rm -rf "$$tmp_dir"' EXIT; \
	  trap 'exit 1' INT TERM; \
	  mkdir -p "$(SLIDES_DIR)" "$(OUT_DIR)/output" "$$tmp_dir"; \
	  $(QUARTO) render "$<" --profile pdf --output-dir "$$tmp_dir"; \
	  docker run --rm \
	    --env HOST_UID="$$(id -u)" \
	    --env HOST_GID="$$(id -g)" \
	    --volume "$(CURDIR):/work" \
	    --workdir /work \
	    "$(DOCKER_IMAGE)" \
	    ./scripts/decktape.sh "_pdf-tmp/$*/slides/$*.html" "$@"; \
	  cp "$@" "$(OUT_DIR)/output/$*.pdf"

all: site pdfs

# Collect slides marked with {.must_learn} into slides/00_learn_markers.qmd
learn-markers:
	$(PYTHON) scripts/extract_marked_slides.py

test:
	$(PYTHON) -m unittest discover -s tests

clean:
	rm -rf $(OUT_DIR) _freeze _pdf-tmp .build .quarto
