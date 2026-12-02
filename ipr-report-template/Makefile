# IPR report Makefile
#   make           main.pdf      your report
#   make print     print.pdf     no full-bleed decoration, for printers
#   make print-bw  print-bw.pdf  print version converted to greyscale
#   make showcase  showcase.pdf  example report (examples/)
BUILD   := build
LATEXMK := latexmk
FLAGS   := -lualatex -interaction=nonstopmode -halt-on-error -outdir=$(BUILD)
# Greyscale conversion (keeps text and vector graphics as vectors)
GS      := gs
GSGRAY  := -q -dNOPAUSE -dBATCH -dSAFER -sDEVICE=pdfwrite \
           -sColorConversionStrategy=Gray -dProcessColorModel=/DeviceGray \
           -dCompatibilityLevel=1.5

COMMON  := $(wildcard ../common/*.tex ../common/logos/*)
SOURCES := main.tex $(wildcard styles/*.tex frontmatter/*.tex bib/*.bib figures/*) $(COMMON)
CONTENT := $(wildcard chapters/*.tex appendices/*.tex)

.PHONY: all pdf print print-bw showcase watch view clean distclean

all: pdf

pdf: main.pdf
print: print.pdf
print-bw: print-bw.pdf
showcase: showcase.pdf

print-bw.pdf: print.pdf
	$(GS) $(GSGRAY) -sOutputFile=$@ $<

main.pdf: $(SOURCES) $(CONTENT)
print.pdf: print.tex $(SOURCES) $(CONTENT)
showcase.pdf: showcase.tex $(SOURCES) $(wildcard examples/*/*.tex)

main.pdf print.pdf showcase.pdf: %.pdf:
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
	rm -f main.pdf print.pdf print-bw.pdf showcase.pdf

# Don't leave a stale PDF behind if a build fails
.DELETE_ON_ERROR:
