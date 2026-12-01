#import "@preview/touying:0.8.0": config-page, themes
#import themes.simple: simple-theme, slide
#import "theme.typ": *

#show: simple-theme.with(
  aspect-ratio: "16-9",
  primary: ink,
  header: none,
  header-right: none,
  footer: none,
  footer-right: context [#text(size: page-number-size, fill: page-number-fill)[
    #counter(page).display() / #counter(page).final().first()
  ]],
  subslide-preamble: none,
  config-page(width: 960pt, height: 540pt, margin: slide-margin, fill: cream),
)

#show: apply-theme.with(text-size: 19pt, math-size: 21pt)

#let headline(title) = [
  #slide-title(title, font-size: 38pt)
  #v(16pt)
]

#let data-table(columns, headers, ..cells) = table(
  columns: columns,
  inset: (x: 13pt, y: 12pt),
  stroke: 0.5pt + rgb("d0d4c8"),
  fill: (col, row) => if row == 0 { olive } else if calc.odd(row) { rgb("f9faf7") } else { cream },
  table.header(..headers.map(label => text(fill: cream, weight: "bold", label))),
  ..cells.pos(),
)

#let metric(value, label) = [
  #text(font: heading-font, fill: olive, weight: "bold", size: 64pt, value)
  #linebreak()
  #text(size: 21pt, label)
]

#slide(config: config-page(fill: olive, footer: none))[
  #set text(fill: cream)
  #align(right)[#text(size: 12pt)[December 1, 2026]]
  #align(horizon)[
    #grid(
      columns: (1.4fr, 1fr),
      gutter: 12pt,
      align: horizon,
      [#text(font: heading-font, size: 55pt)[
        Longitudinal \
        Alzheimer’s Modeling \
        with MRI
      ]],
      [#align(center)[#image("assets/cover.png", width: 100%, height: 235pt, fit: "contain")]],
    )
  ]
  #align(bottom)[
    Mahdi Moghaddami
    #v(4pt)
    #line(length: 100%, stroke: 0.6pt + cream)
  ]
]

// Sources: fMRIPrep run summary, both FC extraction manifests, freesurfer_session_global.csv.
#slide[
  #headline([MRI Processing Is Complete])

  #v(30pt)
  #grid(
    columns: (1fr, 1fr),
    align: left,
    metric([3,215], [visits processed]),
    metric([1,321], [ADNI participants]),
  )

  #v(40pt)
  *fMRIPrep.* Three of 3,218 visits failed preprocessing.

  *Feature extraction.* Both atlases have connectivity bundles and matched FreeSurfer measurements for all 3,215 processed visits.
]

// Sources: Schaefer and Destrieux atlas ROI metadata TSVs and cortical and subcortical CSVs.
#slide[
  #headline([A Shared ROI Order Links fMRI and T1w])

  #data-table(
    (1.55fr, 1.8fr, 1.05fr, 0.72fr),
    ([Atlas], [Cortical parcels], [Subcortical], [Total]),
    [*Schaefer* · primary], [200 · Yeo 7 networks], [14], [*214*],
    [*Destrieux* · comparison], [148 · gyri and sulci], [14], [*162*],
  )

  #v(20pt)
  Both atlases include the same 14 subcortical regions, including bilateral hippocampus and amygdala.

  #v(8pt)
  *Example.* Schaefer ROI 205 is the left hippocampus. Its FreeSurfer volume goes with row and column 204 in the zero-based connectivity matrix.

  #v(14pt)
  #text(size: 11pt)[
    #link("https://doi.org/10.1093/cercor/bhx179")[Schaefer et al. (2018)] ·
    #link("https://pubmed.ncbi.nlm.nih.gov/20547229/")[Destrieux et al. (2010)]
  ]
]

#slide[
  #headline([One Multimodal Graph per Visit])

  The graph $G_t = (V, E_t, X_t, u_t)$ uses the same atlas regions $V$ at every visit.

  #v(16pt)
  #data-table(
    (1.25fr, 2.85fr, 1.4fr),
    ([Graph component], [Examples], [Source]),
    [*Edges* $E_t$], [Pairwise correlations of regional BOLD signals], [FC bundles],
    [*Node features* $X_t$], [Regional anatomy and the fraction of BOLD amplitude in the low-frequency band (fALFF)], [FreeSurfer + fMRI],
    [*Visit features* $u_t$], [Age, sex, ventricular and whole-brain volumes], [Session-level CSV],
  )

]

// Source: 09-extract-fc-matrices.py and the Schaefer FC extraction manifest.
#split-slide(
  38%,
  [
    #slide-title([Functional Edges], color: cream, font-size: 36pt)
    #align(bottom)[
      #text(font: heading-font, weight: "bold", size: 60pt)[139]
      #linebreak()
      retained BOLD frames in one scan with 214 Schaefer atlas regions
    ]
  ],
  [
    #v(17pt)
    *Build the matrices.* Average BOLD within each ROI, trim startup frames, then filter and regress out motion and tissue signals.

    #v(13pt)
    *Compare two edge estimates.* Use Pearson correlation for the baseline and Ledoit–Wolf partial correlation as a comparison. Shrinkage stabilizes estimation in short scans.

    #v(13pt)
    *Apply the ROI mask.* Exclude invalid BOLD regions before constructing edges. Let the GNN handle self-loops.

    #v(18pt)
    #text(size: 11pt)[
      Filtering and regression rationale in #link("https://pubmed.ncbi.nlm.nih.gov/30666750/")[Lindquist et al. (2019)]
    ]
  ],
)

// Sources: atlas-aligned cortical/subcortical FreeSurfer CSVs and fALFF in the FC bundles.
#slide[
  #headline([Cortical and Subcortical Node Features])

  #data-table(
    (1.2fr, 3.3fr),
    ([Node type], [Baseline inputs]),
    [*Cortical*], [Thickness, surface area, gray-matter volume, folding, gray–white contrast, and fALFF],
    [*Subcortical*], [Volume, normalized T1w intensity, and fALFF],
  )

  #v(21pt)
  *Head-size adjustment.* Divide volumes by estimated intracranial volume (eTIV) and surface area by eTIV#super[2/3]. Standardize thickness, folding, and contrast within training folds.

  #v(10pt)
  *Shared embedding space.* Use separate cortical and subcortical encoders that map both sets of measurements to the same width before message passing.
]

// Sources: FC extraction manifests and freesurfer_cortical_destrieux148.csv.
#split-slide(
  38%,
  [
    #slide-title([Quality Control and Evaluation], color: cream, font-size: 36pt)
    #align(bottom)[
      #text(weight: "bold")[Next step]
      #linebreak()
      Join the fMRI and FreeSurfer QC records by `session_tag`.
    ]
  ],
  [
    #v(15pt)
    *Visit QC.* Combine fMRI head motion from the FC manifest with FreeSurfer surface quality (Euler number).

    #v(12pt)
    *ROI QC.* Mask structural measurements from parcels with zero surface vertices. Destrieux has 25 such rows across 17 visits.

    #v(12pt)
    *Evaluation.* Split by participant. Fit scaling and any harmonization on training folds. Use diagnosis as the target and reserve scanner metadata for QC and sensitivity analyses.
  ],
)

// Source: participant IDs and visit dates in freesurfer_session_global.csv.
#slide[
  #headline([Longitudinal Modeling Baseline])

  #v(12pt)
  #grid(
    columns: (1fr, 0.13fr, 1.25fr, 0.13fr, 1fr),
    align: (left + horizon, center + horizon, left + horizon, center + horizon, left + horizon),
    [*Encode each visit* \
     Pool the MRI graph with a GNN.],
    [#text(size: 23pt, fill: orange)[#sym.arrow.r]],
    [*Add visit context* \
     Add $u_t$ and years since the previous visit.],
    [#text(size: 23pt, fill: orange)[#sym.arrow.r]],
    [*Model the sequence* \
     Predict visit diagnosis with a time-aware GRU.],
  )

  #v(28pt)
  #line(length: 100%, stroke: 0.6pt + rgb("d0d4c8"))
  #v(18pt)
  *Before QC*, 774 participants have repeat visits and 547 have one visit. The model needs to handle irregularly spaced visits and sequences of different lengths.

  #v(10pt)
  *First comparison.* Test whether visit history improves diagnosis prediction over a single-visit GNN.
]
