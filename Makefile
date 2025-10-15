# Makefile for compiling and uploading arduino sketches
PANDOC  = pandoc
PDFLAGS  ?=  --from=gfm --to=html5+smart --css style.css -s --mathjax

MDCONFIG = config.json
MDSOURCES = article.md header.md
MDTEMP = index.md
MDOUTPUT = $(patsubst %.md,%.html, $(filter %.md,$(MDTEMP)))

.PHONY: all help vars clean cleaner

all: $(MDOUTPUT)

%.html: %.md
	$(PANDOC) $(PDFLAGS) -o $@ $<

$(MDTEMP): $(MDSOURCES) $(MDCONFIG)
	./mktemplate.sh $(MDCONFIG) $(MDSOURCES) > $@

RM = rm -f
clean:
	$(RM) $(MDTEMP)

cleaner:
	$(RM) $(MDTEMP)
	$(RM) $(MDOUTPUT)

# print variables
vars:
	@echo "PANDOC                   $(PANDOC)"
	@echo "PDFLAGS                  $(PDFLAGS)"
	@echo "MDCONFIG                 $(MDCONFIG)"
	@echo "MDSOURCES                $(MDSOURCES)"
	@echo "MDTEMP                   $(MDTEMP)"
	@echo "MDOUTPUT                 $(MDOUTPUT)"

# print help
help:
	@echo "make all     compile the article markdown to html"
	@echo "make help    show this help message"
	@echo "make vars    show variables"
	@echo "make clean   delete temp files and outputs"
