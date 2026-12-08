# ocrtesting

Tools for processing scanned chemistry assessments. The main piece is
the **Assessment Splitter**: a static, browser-based app that takes a
scanned multi-student PDF and splits it into one PDF per assessment,
matched by QR codes printed on each page — nothing is uploaded
anywhere, it all runs client-side.

- **Web app**: https://sgarrettroe.github.io/ocrtesting/splitter
- **Documentation**: https://sgarrettroe.github.io/ocrtesting

## Workflow

1. Author assessments in LaTeX from the provided template, which
   embeds a QR code (encoding the assessment's ID) on every page.
2. Print, distribute, collect, and scan the completed packets as a
   single multi-page PDF.
3. Open the web app, drop in a YAML config listing the assessment IDs
   in order, then drop in the scanned PDF.
4. Review anything flagged for manual override, then download the
   split PDFs as a ZIP, ready to upload (e.g. to Gradescope).

Optionally, if a class's sections are scanned together in one batch, a
`sections` key in the config enables detecting a filled-in bubble on
each student's first page and grouping the split output by section
too.

See [the documentation](https://sgarrettroe.github.io/ocrtesting) for
the full walkthrough, the LaTeX template, example configs (with and
without `sections`), and `unzip_all_flat.command` — a utility for
unzipping multiple scan sessions' downloads without their output
folders colliding.

## Repository layout

- `docs/source/` — Sphinx documentation source
- `docs/source/_extra/splitter/` — the web app itself (`index.html`),
  published alongside the built docs; `examples/` and `utilities/`
  hold the downloadable config/template/script files linked from the
  docs
- `CHANGELOG.md` — dated history of every change, following
  [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)

## Building the docs locally

```bash
pip install sphinx pydata-sphinx-theme sphinx-design sphinx-copybutton
pip install -e .
cd docs && make html
```

(same steps the `docs.yml` GitHub Actions workflow runs to build and
deploy the live site)

---

## Historical notes

Earlier exploration used Ghostscript's built-in OCR device instead of
the QR-code approach above. Kept for reference; not part of the
current workflow.

See https://www.ghostscript.com/blog/ocr.html and
https://ghostscript.com/doc/9.55.0/Devices.htm#OCR-Devices.

```
export TESSDATA_PREFIX=/my/tesseract/data/
gs --permit-file-read=/my/tesseract/data/ -sDEVICE=ocr -o OutputFile=out.txt in.pdf

# crop small section of pdf for faster ocr
gs -o multicrop.pdf -sDEVICE=pdfwrite -g700x500 -c "<</PageOffset [-30 -25]>> setpagedevice" -f multibatch.pdf
# do the ocr and output to separate txt files with page number in the name
~/Downloads/ghostscript-9.55.0/bin/gs --permit-file-read=$TESSDATA_PREFIX -sDEVICE=ocr -o multicrop-ocr-%03d.txt -r600 -dDownScaleFactor=3 multicrop.pdf

# python script guessing based on page order
python process_scans2.py <batch-000.pdf>

# count pages in a batch
for x in originals/SGR_v0_001.pdf ; do echo $x: `mdls -raw -name kMDItemNumberOfPages $x` ; done

# count pages in assessments
for x in A*_SGR_v0_001.pdf ; do echo $x: `mdls -raw -name kMDItemNumberOfPages $x` ; done
```

