# IPR templates -- build both from here
#   make            slides + report      (main.pdf in each folder)
#   make slides     ipr-beamer-template/main.pdf
#   make report     ipr-report-template/main.pdf
#   make showcase   example slides + example report
#   make handout    printable slide handout
#   make print      printer version of the report
#   make print-bw   black-and-white versions (report print + slide handout)
#   make previews   README preview images (docs/preview/*.png)
#   make clean      remove build folders
#   make new-report DEST=~/Latex/my-report   standalone report repo
#   make new-slides DEST=~/Latex/my-talk     standalone slides repo
SLIDES := ipr-beamer-template
REPORT := ipr-report-template

.PHONY: all slides report showcase handout print print-bw previews clean distclean new-report new-slides

all: slides report

slides:
	$(MAKE) -C $(SLIDES)

report:
	$(MAKE) -C $(REPORT)

showcase:
	$(MAKE) -C $(SLIDES) showcase
	$(MAKE) -C $(REPORT) showcase

handout:
	$(MAKE) -C $(SLIDES) handout

print:
	$(MAKE) -C $(REPORT) print

print-bw:
	$(MAKE) -C $(REPORT) print-bw
	$(MAKE) -C $(SLIDES) print-bw

# Render chosen showcase pages to PNG for the README
PNG = gs -q -dNOPAUSE -dBATCH -sDEVICE=png16m -dTextAlphaBits=4 -dGraphicsAlphaBits=4
previews: showcase
	mkdir -p docs/preview
	$(PNG) -r150 -dFirstPage=1  -dLastPage=1  -sOutputFile=docs/preview/slides-title.png      $(SLIDES)/showcase.pdf
	$(PNG) -r150 -dFirstPage=3  -dLastPage=3  -sOutputFile=docs/preview/slides-section.png    $(SLIDES)/showcase.pdf
	$(PNG) -r150 -dFirstPage=9  -dLastPage=9  -sOutputFile=docs/preview/slides-blocks.png     $(SLIDES)/showcase.pdf
	$(PNG) -r150 -dFirstPage=12 -dLastPage=12 -sOutputFile=docs/preview/slides-chart.png      $(SLIDES)/showcase.pdf
	for c in iter torus stellarator w7x ipr; do \
	  (cd $(REPORT) && latexmk -lualatex -interaction=nonstopmode -halt-on-error -outdir=build \
	    -jobname=showcase-$$c -usepretex="\def\reportcover{$$c}" showcase.tex) && \
	  $(PNG) -r100 -dFirstPage=1 -dLastPage=1 -sOutputFile=docs/preview/report-cover-$$c.png \
	    $(REPORT)/build/showcase-$$c.pdf || exit 1; \
	done
	$(PNG) -r100 -dFirstPage=3  -dLastPage=3  -sOutputFile=docs/preview/report-title.png      $(REPORT)/showcase.pdf
	$(PNG) -r100 -dFirstPage=21 -dLastPage=21 -sOutputFile=docs/preview/report-chapter.png    $(REPORT)/showcase.pdf
	$(PNG) -r100 -dFirstPage=23 -dLastPage=23 -sOutputFile=docs/preview/report-definition.png $(REPORT)/showcase.pdf
	$(PNG) -r100 -dFirstPage=27 -dLastPage=27 -sOutputFile=docs/preview/report-chart.png      $(REPORT)/showcase.pdf

new-report new-slides:
	@test -n "$(DEST)" || { echo "usage: make $@ DEST=path"; exit 1; }
	./new-project.sh $(@:new-%=%) "$(DEST)"

clean:
	$(MAKE) -C $(SLIDES) clean
	$(MAKE) -C $(REPORT) clean

distclean:
	$(MAKE) -C $(SLIDES) distclean
	$(MAKE) -C $(REPORT) distclean
