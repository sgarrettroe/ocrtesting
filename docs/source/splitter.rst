:orphan:

Assessment Splitter Web App
============================

The Assessment Splitter is a static browser-based tool that takes a scanned
multi-student PDF of assessments and splits it into one PDF per assessment,
matched by QR codes embedded on each page.

.. button-link:: ./splitter/index.html
   :color: primary
   :expand:

   ➜ Launch the Assessment Splitter

The app runs entirely in your browser — no server, no upload — so scanned
student work never leaves your machine.

How it works
------------

Each assessment page carries three QR codes (top-of-center, bottom-left,
bottom-right) encoding the assessment ID. The workflow is:

1. Author the assessments in LaTeX using the provided template
2. Print, distribute, collect, and scan the completed packets as a single
   multi-page PDF
3. Open the app, drop in a YAML config listing the assessment IDs in order,
   then drop in the scanned PDF
4. Review any pages flagged for manual override, then download the split
   PDFs as a ZIP
5. Upload the split PDFs to Gradescope to the appropriate assignment by
   title and version.

Example configuration file
--------------------------

Configuration files are in `yaml`, one variable `assessment_list` set
to an array (dashes are convenient but not required, [ ... ] would work, too).
Note, no leading 'A'. Just the number of the Knowledge
Focus, which may have a dot for Unit.KF format, e.g., 5.1. Just numbering,
e.g., 1, also works.)

In Unit.KF format, e.g., General Chemistry,

.. code-block:: yaml

    assessment_list:
      - 'Assessment 5.1a'
      - 'Assessment 5.1a'
      - 'Assessment 1.1c'
      - 'Assessment 1.2c'
      - 'Assessment 1.3c'
      - 'Assessment 2.1c'
      - 'Assessment 2.2c'
      - 'Assessment 2.3c'
      - 'Assessment 3.1c'
      - 'Assessment 3.2c'
      - 'Assessment 3.3c'
      - 'Assessment 4.1c'
      - 'Assessment 4.2c'
      - 'Assessment 4.3b'

In KF format, e.g., Physical Chemistry,

.. code-block:: yaml

    assessment_list:
          - '11'
          - '10'
          - '9'
          - '8'
          - '7'
          - '6'
          - '5'
          - '4'
          - '3'
          - '2'
          - '1'
          - '0'



Flattening downloaded zips
---------------------------

Each scan downloads its own ZIP. If you're collecting many scans
into one destination folder, e.g., many scan batches for the final
assessment retakes, double-clicking a ZIP in
Finder still wraps its contents in a new folder named after the ZIP.
That's a macOS Archive Utility behavior, not something the ZIP's own
contents control, so it happens no matter how the app itself names
things inside the archive. Unzipping several sessions' worth this way
means dragging files out of several ZIP-named folders by hand, every
time.

The ``unzip_all_flat.command`` script below solves this: place it once at
the top of your scan collection folder, e.g., `Scans/`.
Then, double-click it any time
you've added new ZIPs anywhere in the tree beneath it. It recursively
finds every ``*_split.zip`` and extracts each one flat, directly into
whichever folder it's already sitting in — no wrapper folder, no manual
merging.

To use it:

1. Download the script below (rename it to end in ``.command`` if your
   browser saves it with a ``.txt`` extension) and move it to the
   top-level folder of your scan collection — the one containing your
   per-section subfolders.
2. Make it executable — only needed once, the first time:

   .. code-block:: console

       chmod +x unzip_all_flat.command

3. Double-click it whenever you've added new ZIPs. A Terminal window
   briefly shows progress; press any key to close it when done.

Related resources
-----------------

- :download:`Example configuration (YAML) sections <_extra/splitter/examples/assessments_config_sections.yaml>`
- :download:`Example configuration (YAML) w/o sections <_extra/splitter/examples/assessments_config_no_sections.yaml>`
- :download:`LaTeX template with embedded QR codes <_extra/splitter/examples/qrcode_assessment_template.tex>`
- :download:`unzip_all_flat.command <_extra/splitter/utilities/unzip_all_flat.command>` — flattens
  downloaded ZIPs recursively; see `Flattening downloaded zips`_ above

See the source in the repository at ``docs/source/_extra/splitter/``.
