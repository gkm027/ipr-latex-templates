# IPR slides Makefile
#   make           main.pdf      your slides (sections/)
#   make handout   handout.pdf   4 slides per page, for printing
#   make showcase  showcase.pdf  example slides (examples/)
BUILD   := build
LATEXMK := latexmk
FLAGS   := -lualatex -interaction=nonstopmode -halt-on-error -outdir=$(BUILD)

COMMON  := $(wildcard ../common/*.tex ../common/logos/*)
SOURCES := main.tex $(wildcard styles/*.tex bib/*.bib figures/*) $(COMMON)

.PHONY: all pdf handout showcase watch view clean distclean

all: pdf

pdf: main.pdf
handout: handout.pdf
showcase: showcase.pdf

main.pdf: $(SOURCES) $(wildcard sections/*.tex)
handout.pdf: handout.tex $(SOURCES) $(wildcard sections/*.tex)
showcase.pdf: showcase.tex $(SOURCES) $(wildcard examples/*.tex)

%.pdf:
	$(LATEXMK) $(FLAGS) $*.tex
	cp $(BUILD)/$*.pdf $@

# Continuously rebuild main.pdf on file changes
watch:
	$(LATEXMK) $(FLAGS) -pvc main.tex

view: pdf
	open main.pdf

clean:
	rm -rf $(BUILD)

distclean: clean
	rm -f main.pdf handout.pdf showcase.pdf

# Don't leave a stale PDF behind if a build fails
.DELETE_ON_ERROR:
