# IPR LaTeX templates

Slides and a report template styled after the Institute for Plasma Research
(IPR) identity: IPR colours, the bilingual institute name, and the IPR, DAE,
HBNI, ITER-India and ITER logos.

| Template | Folder | Output |
|---|---|---|
| Presentation (beamer, metropolis theme, 16:9) | `ipr-beamer-template/` | slides, 4-per-page handout |
| Report (book class, A4, two-sided) | `ipr-report-template/` | screen PDF, print PDF |

Both are built with LuaLaTeX.

## Preview

Pages from the showcase builds (`make showcase`). Regenerate these images with `make previews`.

**Slides**

<p>
  <img src="docs/preview/slides-title.png" width="49%" alt="Title slide">
  <img src="docs/preview/slides-section.png" width="49%" alt="Section divider slide">
  <img src="docs/preview/slides-blocks.png" width="49%" alt="Slide with equations and coloured blocks">
  <img src="docs/preview/slides-chart.png" width="49%" alt="Slide with a pgfplots chart">
</p>

**Report**

<p>
  <img src="docs/preview/report-title.png" width="24%" alt="Report title page">
  <img src="docs/preview/report-chapter.png" width="24%" alt="Chapter opening page">
  <img src="docs/preview/report-definition.png" width="24%" alt="Page with a numbered definition box">
  <img src="docs/preview/report-chart.png" width="24%" alt="Page with a results chart">
</p>

## Requirements

- A recent **TeX Live** or **MacTeX** (2023 or newer) with `lualatex` and `latexmk`.
  The fonts used (Fira Sans, Fira Math, New Computer Modern) ship with TeX Live.
- **make**.
- **Ghostscript** (`gs`), only for the black-and-white targets.

The Hindi institute name uses Kohinoor Devanagari (macOS) or Noto Sans
Devanagari when installed, and otherwise falls back to the New Computer
Modern Devanagari font from TeX Live. No extra fonts are needed.

## Quick start

```sh
make            # build both: ipr-beamer-template/main.pdf and ipr-report-template/main.pdf
make showcase   # build the filled-in example slides and report, to see every feature
```

Then open `showcase.pdf` in each folder to see what the templates can do.

## Start your own report or talk

Use a standalone copy rather than editing this repository. The command below
copies a template into a new folder, puts the brand file and logos inside it,
and makes it a new git repository:

```sh
make new-report DEST=~/Latex/my-report
make new-slides DEST=~/Latex/my-talk

cd ~/Latex/my-report
make
git commit -m "Start from IPR template"
```

The copy builds on its own and can be moved anywhere. It does not receive
later changes to this repository.

## Make targets

Run these at the top level to build both templates, or inside one template folder.

| Target | Slides folder | Report folder |
|---|---|---|
| `make` | `main.pdf` | `main.pdf` |
| `make handout` | `handout.pdf`: 4 slides per page, section dividers left out | |
| `make print` | | `print.pdf`: no page-filling backgrounds, for printers |
| `make print-bw` | `handout-bw.pdf`: greyscale handout | `print-bw.pdf`: greyscale print version |
| `make showcase` | `showcase.pdf`: example slides | `showcase.pdf`: example report |
| `make watch` | rebuild `main.pdf` on every save | same |
| `make view` | build and open `main.pdf` | same |
| `make clean` | delete `build/` | same |
| `make distclean` | also delete the generated PDFs | same |

All intermediate files go to `build/` in each template folder.

If you add or replace an image and the PDF does not change, run `make clean`
and build again.

## Repository layout

```
common/
  ipr-brand.tex          colours, fonts, logos, IPR name block (shared by both)
  logos/                 IPR, DAE, HBNI, ITER-India and ITER logos
ipr-beamer-template/
  main.tex               title information and list of sections
  sections/              your slides, one file per section
  figures/               your images
  bib/references.bib     your references
  styles/preamble.tex    theme and layout (no need to edit)
  examples/              content for the showcase build
ipr-report-template/
  main.tex               report information and list of chapters
  frontmatter/           title page, certificate, declaration, abstract,
                         acknowledgements, acronyms
  chapters/              your chapters
  appendices/            your appendices
  figures/               your images
  bib/references.bib     your references
  styles/preamble.tex    layout and styles (no need to edit)
  examples/              content for the showcase build
docs/preview/            README preview images (make previews)
new-project.sh           used by make new-report / make new-slides
```

## Writing slides

1. **Title page.** Edit the block at the top of `ipr-beamer-template/main.tex`:
   `\title`, `\subtitle`, `\author` (with the email link) and `\institute`.
   The short forms in square brackets appear in the footer.
2. **Content.** Write frames in `sections/01_introduction.tex` and the other
   section files. Each file starts with `\section{...}`, which also creates a
   section divider slide. To add or remove a section, edit the
   `\input{\contentdir/...}` lines in `main.tex`.
3. **Figures** go in `figures/`. Include them with `\includegraphics{name}`.
4. **References** go in `bib/references.bib`. Cite them with `\cite{key}`; the
   reference list is printed on the last slide.

Useful in slides: `\alert{text}` highlights in IPR orange; the `block`,
`alertblock` and `exampleblock` environments, and pgfplots charts, follow the
IPR colours.

## Writing the report

1. **Report information.** Edit the `\newcommand` block at the top of
   `ipr-report-template/main.tex`: title, short title (page header), subtitle,
   author, email, supervisors and their affiliations, period, institute, place
   and date. The title page, certificate and declaration fill themselves in
   from these.
2. **Front matter.** Write `frontmatter/abstract.tex` and
   `frontmatter/acknowledgements.tex`.
3. **Chapters and appendices.** Write in `chapters/` and `appendices/`. To add
   or remove one, edit the `\input{\contentroot ...}` lines in `main.tex`.
4. **Abbreviations.** Declare them in `frontmatter/acronyms.tex`:
   ```latex
   \DeclareAcronym{iter}{short = ITER, long = International Thermonuclear Experimental Reactor}
   ```
   Write `\ac{iter}` in the text. The first use is spelled out in full, later
   uses are short, and the list of abbreviations is generated automatically.
5. **Figures and references** work as in the slides.

Coloured boxes available in the report:

```latex
\begin{keybox}{Key result} ... \end{keybox}        % blue title bar
\begin{alertbox}{Caution} ... \end{alertbox}       % orange title bar
\begin{notebox} ... \end{notebox}                  % light, no title
\begin{definition}{Title}{label} ... \end{definition}  % numbered, cite with \ref{def:label}
```

The report is two-sided: chapters start on right-hand pages and blank pages
are inserted where needed. For a screen-only PDF, change the class options in
`main.tex` to `[12pt, a4paper, oneside, openany]`.

## Brand colours

Defined in `common/ipr-brand.tex` and available in both templates:

| Name | Hex | Use |
|---|---|---|
| `iprblue` | `#0056A5` | headings, links, title bar |
| `iprdarkblue` | `#004B9A` | darker blue accents |
| `iprorange` | `#F07C20` | lines, bullets, bars (not text) |
| `iprorangetext` | `#B85A00` | orange text (readable on white) |
| `iprpeach` | `#FEEADA` | backgrounds and gradients |
| `iprdark` | `#0B1F3A` | body text |

Use them as `\textcolor{iprblue}{...}` or `\color{iprorangetext}`.

## Troubleshooting

- **Bibliography backend.** Both templates use biblatex with the `bibtex`
  backend, which produces one harmless warning ("fall-back bibtex backend").
  If `biber` works on your machine, you can switch to
  `backend=biber, sorting=none` in each `styles/preamble.tex` so references
  are numbered in order of citation.
- **A build failed.** The full log is in `build/main.log` (or `build/print.log`,
  `build/handout.log`, ...). The search term `! ` finds the first error.
- **Old output after replacing an image.** Run `make clean`, then build again.

## License

The templates, styles, Makefiles and scripts are released under the
[MIT License](LICENSE). Documents you write with them are yours and need no
license notice.

**The logos are not covered by the MIT License.** The files in
`common/logos/` (IPR, DAE, HBNI, ITER-India and ITER) and the IPR name
block belong to their respective organisations. They are included only so
the templates build as intended; check that your use of them is permitted.
See [LICENSE](LICENSE) for details.
