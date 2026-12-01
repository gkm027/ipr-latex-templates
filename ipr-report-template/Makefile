# IPR report Makefile
#   make           main.pdf      your report
#   make print     print.pdf     no full-bleed decoration, for printers
#   make showcase  showcase.pdf  example report (examples/)
BUILD   := build
LATEXMK := latexmk
FLAGS   := -lualatex -interaction=nonstopmode -halt-on-error -outdir=$(BUILD)

COMMON  := $(wildcard ../common/*.tex ../common/logos/*)
SOURCES := main.tex $(wildcard styles/*.tex frontmatter/*.tex bib/*.bib figures/*) $(COMMON)
CONTENT := $(wildcard chapters/*.tex appendices/*.tex)

.PHONY: all pdf print showcase watch view clean distclean

all: pdf

pdf: main.pdf
print: print.pdf
showcase: showcase.pdf

main.pdf: $(SOURCES) $(CONTENT)
print.pdf: print.tex $(SOURCES) $(CONTENT)
showcase.pdf: showcase.tex $(SOURCES) $(wildcard examples/*/*.tex)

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
	rm -f main.pdf print.pdf showcase.pdf

# Don't leave a stale PDF behind if a build fails
.DELETE_ON_ERROR:
