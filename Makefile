QUARTO ?= quarto
PYTHON ?= python3
PORT ?= 8000

SRC_SLIDES_DIR := slides
OUT_DIR := _site
SLIDES_DIR := $(OUT_DIR)/slides
SLIDES_QMD := $(wildcard $(SRC_SLIDES_DIR)/*.qmd)
SLIDES_PDF := $(patsubst $(SRC_SLIDES_DIR)/%.qmd,$(SLIDES_DIR)/%.pdf,$(SLIDES_QMD))

.PHONY: help site pdfs all learn-markers test clean

help:
	@echo "Targets: site, pdfs, all, learn-markers, test, clean"

# Render the website (pages, notes, exercises, and slides)
site:
	$(QUARTO) render

# Slide PDFs (requires a rendered site and decktape: npm install -g decktape)
pdfs: $(SLIDES_PDF)

$(SLIDES_DIR)/%.pdf: $(SRC_SLIDES_DIR)/%.qmd _quarto.yml _quarto-pdf.yml scripts/decktape.sh
	@mkdir -p $(SLIDES_DIR) $(OUT_DIR)/output
	$(QUARTO) render $< --profile pdf --output-dir $(abspath _pdf-tmp)
	@mv _pdf-tmp/slides/$*.html $(SLIDES_DIR)/$*-pdf.html
	@python3 -m http.server $(PORT) --directory $(OUT_DIR) >/dev/null 2>&1 & echo $$! > .server.pid
	@sleep 2; ./scripts/decktape.sh "http://localhost:$(PORT)/slides/$*-pdf.html" "$@"; status=$$?; \
	  kill $$(cat .server.pid); rm -f .server.pid $(SLIDES_DIR)/$*-pdf.html; rm -rf _pdf-tmp; exit $$status
	@# Keep the PDF available under its former URL (output/*.pdf of the Marp build)
	cp "$@" $(OUT_DIR)/output/$*.pdf

all: site pdfs

# Collect slides marked with {.must_learn} into slides/00_learn_markers.qmd
learn-markers:
	$(PYTHON) scripts/extract_marked_slides.py

test:
	$(PYTHON) -m unittest discover -s tests

clean:
	rm -rf $(OUT_DIR) _freeze _pdf-tmp .quarto
