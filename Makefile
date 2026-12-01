# IPR templates -- build both from here
#   make            slides + report      (main.pdf in each folder)
#   make slides     ipr-beamer-template/main.pdf
#   make report     ipr-report-template/main.pdf
#   make showcase   example slides + example report
#   make handout    printable slide handout
#   make print      printer version of the report
#   make clean      remove build folders
SLIDES := ipr-beamer-template
REPORT := ipr-report-template

.PHONY: all slides report showcase handout print clean distclean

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

clean:
	$(MAKE) -C $(SLIDES) clean
	$(MAKE) -C $(REPORT) clean

distclean:
	$(MAKE) -C $(SLIDES) distclean
	$(MAKE) -C $(REPORT) distclean
