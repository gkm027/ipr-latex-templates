# IPR templates -- build both from here
#   make            slides + report      (main.pdf in each folder)
#   make slides     ipr-beamer-template/main.pdf
#   make report     ipr-report-template/main.pdf
#   make showcase   example slides + example report
#   make handout    printable slide handout
#   make print      printer version of the report
#   make print-bw   black-and-white versions (report print + slide handout)
#   make clean      remove build folders
#   make new-report DEST=~/Latex/my-report   standalone report repo
#   make new-slides DEST=~/Latex/my-talk     standalone slides repo
SLIDES := ipr-beamer-template
REPORT := ipr-report-template

.PHONY: all slides report showcase handout print print-bw clean distclean new-report new-slides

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

new-report new-slides:
	@test -n "$(DEST)" || { echo "usage: make $@ DEST=path"; exit 1; }
	./new-project.sh $(@:new-%=%) "$(DEST)"

clean:
	$(MAKE) -C $(SLIDES) clean
	$(MAKE) -C $(REPORT) clean

distclean:
	$(MAKE) -C $(SLIDES) distclean
	$(MAKE) -C $(REPORT) distclean
