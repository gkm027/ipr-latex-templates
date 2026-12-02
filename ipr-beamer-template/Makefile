# IPR slides Makefile
#   make           main.pdf      your slides (sections/)
#   make handout   handout.pdf     4 slides per page, for printing
#   make print-bw  handout-bw.pdf  handout converted to greyscale
#   make showcase  showcase.pdf    example slides (examples/)
BUILD   := build
LATEXMK := latexmk
FLAGS   := -lualatex -interaction=nonstopmode -halt-on-error -outdir=$(BUILD)
# Greyscale conversion (keeps text and vector graphics as vectors)
GS      := gs
GSGRAY  := -q -dNOPAUSE -dBATCH -dSAFER -sDEVICE=pdfwrite \
           -sColorConversionStrategy=Gray -dProcessColorModel=/DeviceGray \
           -dCompatibilityLevel=1.5

COMMON  := $(wildcard ../common/*.tex ../common/logos/*)
SOURCES := main.tex $(wildcard styles/*.tex bib/*.bib figures/*) $(COMMON)

.PHONY: all pdf handout print-bw showcase watch view clean distclean

all: pdf

pdf: main.pdf
handout: handout.pdf
print-bw: handout-bw.pdf
showcase: showcase.pdf

handout-bw.pdf: handout.pdf
	$(GS) $(GSGRAY) -sOutputFile=$@ $<

main.pdf: $(SOURCES) $(wildcard sections/*.tex)
handout.pdf: handout.tex $(SOURCES) $(wildcard sections/*.tex)
showcase.pdf: showcase.tex $(SOURCES) $(wildcard examples/*.tex)

main.pdf handout.pdf showcase.pdf: %.pdf:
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
	rm -f main.pdf handout.pdf handout-bw.pdf showcase.pdf

# Don't leave a stale PDF behind if a build fails
.DELETE_ON_ERROR:
