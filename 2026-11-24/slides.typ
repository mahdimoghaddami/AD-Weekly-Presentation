// Three-slide sample based on source PDF pages 1, 14, and 12.
#import "@preview/touying:0.8.0": config-page, slide, themes
#import themes.simple: simple-theme, slide
#import "theme.typ": *

#show: simple-theme.with(
  aspect-ratio: "16-9",
  primary: ink,
  header: none,
  header-right: none,
  footer: none,
  footer-right: context [#text(
    size: page-number-size,
    fill: page-number-fill,
  )[#counter(page).display() / #counter(page).final().first()]],
  subslide-preamble: none,
  config-page(width: 960pt, height: 540pt, margin: (bottom: slide-margin, rest: slide-margin), fill: cream),
)

#show: apply-theme.with()

#slide(config: config-page(fill: olive, footer: none))[
  #set text(fill: cream)
  #set par(leading: 0.4em)
  #align(right)[#text(page-number-size)[#datetime.today().display("[month repr:long] [day], [year]")]]
  #align(horizon)[#grid(
    columns: (1fr, 1fr),
    [#text(font: "Libertinus Serif", size: 85pt)[fMRIPrep is done!]],
    [#image("assets/cover.png", width: 100%, height: 250pt, fit: "contain")],
  )]
  #v(20pt)
  #align(bottom)[Mahdi Moghaddami]
  #v(-8pt)
  #line(length: 100%, stroke: 0.6pt + cream)
]



#section-slide("fMRIPrep Completion")

#split-slide(
  38%,
  [#slide-title([Full Run Results], color: cream)
    #align(bottom)[
      - #text(weight: "bold")[Initial 12-hour run:] `3` failures, `15` timeouts across `3,218` sessions.

      - #text(weight: "bold")[Rerun with 24-hour limit:] `3,215` succeeded (`99.91%`), `3` permanent failures.

      - #text(weight: "bold")[Average runtime / visit:] `5h 41min`

      - #text(weight: "bold")[Total storage used:] `7.9 TB`
    ]
  ],
  [
    #set text(size: 13pt)
    #table(
      columns: (1fr, 1fr, 1.15fr, 1.15fr),
      inset: (x: 8pt, y: 7pt),
      stroke: 0.5pt + rgb("d0d4c8"),
      fill: (col, row) => if row == 0 { olive } else { rgb("f9faf7") },
      align: center,
      table.header(
        text(fill: cream, weight: "bold")[Succeeded],
        text(fill: cream, weight: "bold")[Failed],
        text(fill: cream, weight: "bold")[Avg / Visit],
        text(fill: cream, weight: "bold")[Storage Used],
      ),
      [*`3,215`*], [*`3`*], [*`5h 41min`*], [*`7.9 TB`*],
    )

    #v(12pt)
    #set text(size: 14.5pt)
    *The 3 Permanently Failed Sessions:*
    1. `sub-127S5132` / `ses-20210514`:
      - Has `5` other visits; right hemisphere is physically sliced off.
    2. `sub-127S6147` / `ses-20180213`:
      - Has `2` other visits; extreme backward head pitch (chin up).
    3. `sub-057S6746` / `ses-20190611`:
      - Single-visit subject (low impact); blurred gray/white/CSF borders next to scalp caused FreeSurfer's white-matter segmentation to bridge across non-brain boundaries.
  ],
)

#slide[
  #slide-title("Visual Inspection: 3 Failed T1w Scans")
  #v(8pt)
  #align(center)[#image("assets/failed_scans_inspection.png", height: 405pt, fit: "contain")]
]

#section-slide("Cortical Morphometry")

#split-slide(
  38%,
  [#slide-title([Regional Cortical Morphometry], color: cream)
    #align(bottom)[
      - #text(weight: "bold")[Regional:] divided into anatomical atlas ROIs (`entorhinal`, `precuneus`, `superiorfrontal`, `middletemporal`).

      - #text(weight: "bold")[Cortical:] outer folded gray-matter sheet (deep subcortical structures live in `aseg.stats`).

      - #text(weight: "bold")[Morphometry:] thickness, surface area, gray-matter volume, and folding/curvature.
    ]
  ],
  [
    *Example (`lh/rh.aparc.stats` — Desikan–Killiany, 34 ROIs/hemisphere):*
    #v(4pt)
    #set text(size: 12.5pt)
    #table(
      columns: (1.35fr, 1.9fr, 1.25fr),
      inset: (x: 7pt, y: 5.5pt),
      stroke: 0.5pt + rgb("d0d4c8"),
      fill: (col, row) => if row == 0 { olive } else if calc.odd(row) { rgb("f9faf7") } else { cream },
      table.header(
        text(fill: cream, weight: "bold")[Column],
        text(fill: cream, weight: "bold")[Meaning],
        text(fill: cream, weight: "bold")[`entorhinal` (`002S0295`)],
      ),
      [`StructName`], [Cortical region (atlas parcel)], [`entorhinal`],
      [`SurfArea`], [Cortical surface area ($"mm"^2$)], [`422`],
      [`GrayVol`], [Cortical gray-matter volume ($"mm"^3$)], [`1850`],
      [`ThickAvg` / `ThickStd`], [Mean & SD cortical thickness ($"mm"$)], [`3.271` / `0.662`],
      [`MeanCurv` / `GausCurv`], [Surface curvature metrics], [`0.081` / `0.019`],
      [`FoldInd` / `CurvInd`], [Cortical folding & intrinsic curvature indices], [`5` / `0.4`],
    )
  ],
)

// #split-slide(
//   36%,
//   [#slide-title([Cortical Curvature], color: cream)
//     #align(bottom)[
//       - Measures the 3D folded cortical mesh: `lh/rh.aparc.stats` uses the gray/white boundary (`lh.white` / `rh.white`); `aparc.pial.stats` uses the outer gray/CSF pial surface.

//       - Every mesh point has two principal curvatures $k_1, k_2$ ($"mm"^(-1)$; sharper bend = larger $|k|$, flat = $0$).

//       - #text(weight: "bold")[Why useful in AD:] Atrophy thins/shrinks gyri and widens sulci, measurably altering folding geometry alongside thickness and volume.
//     ]
//   ],
//   [
//     #set text(size: 12.5pt)
//     #table(
//       columns: (0.95fr, 1.55fr, 2.35fr),
//       inset: (x: 7pt, y: 6pt),
//       stroke: 0.5pt + rgb("d0d4c8"),
//       fill: (col, row) => if row == 0 { olive } else if calc.odd(row) { rgb("f9faf7") } else { cream },
//       table.header(
//         text(fill: cream, weight: "bold")[Column],
//         text(fill: cream, weight: "bold")[Formula / Definition],
//         text(fill: cream, weight: "bold")[Plain-English Intuition],
//       ),
//       [*`MeanCurv`*],
//       [Mean of $|(k_1 + k_2) / 2|$ ($"mm"^(-1)$)],
//       [*How sharply folded* gyri & sulci are (extrinsic bending; absolute value stops gyri `+` and sulci `−` from canceling).],

//       [*`GausCurv`*],
//       [Mean of $|k_1 dot.op k_2|$ ($"mm"^(-2)$)],
//       [*Intrinsic "bumpiness" / double-bending* (non-zero on spheres/saddles; `0` on a rolled flat sheet).],

//       [*`FoldInd`*],
//       [Sum of $|k_1|(|k_1| - |k_2|) thin d A$ (unitless)],
//       [*Total ridge-like cortical folding* (gyrification) integrated over parcel area.],

//       [*`CurvInd`*],
//       [Integrated positive Gaussian curvature (unitless)],
//       [*Total intrinsic surface distortion* across the parcel.],
//     )
//   ],
// )

#section-slide("Atlas Alignment & Fusion")

#split-slide(
  38%,
  [#slide-title([Are We Locked Into One Atlas?], color: cream)
    #align(bottom)[
      - #text(weight: "bold")[No] — nothing in `fMRIPrep` locks us into a single atlas.

      - #text(weight: "bold")[Best Practice:] Decide the target atlas before #box[`/scratch`] expires so we extract functional edges and matching structural node features in the exact same ROI parcellation on Matilda in one pass.
    ]
  ],
  [
    1. *Pre-Computed FreeSurfer Atlases (`extracted_freesurfer_stats/`):*
      - *DKT* (`aparc.DKTatlas.stats`): `62` cortical ROIs
      - *Desikan–Killiany* (`aparc.stats`): `68` cortical ROIs
      - *Destrieux* (`aparc.a2009s.stats`): `148` cortical ROIs
      - *(plus subcortical ROIs in `aseg.stats`: hippocampus, amygdala, thalamus, caudate, putamen)*

    2. *Functional Connectivity (Edges) — Any Atlas & Resolution:*
      - Preprocessed BOLD stays at full voxel (`MNI152NLin2009cAsym`, 2 mm) — supports *Schaefer 100/200/400*, *Glasser 360*, *AAL3*, *Destrieux 148*, and multi-resolution ablations.

    3. *Structural Features for Finer Atlases:*
      - Full `freesurfer/*.tar` archives on Matilda allow projecting *any* surface atlas onto each subject's cortical mesh.
  ],
)

#split-slide(
  38%,
  [#slide-title([Matching fMRI & T1w Atlases], color: cream)
    #align(bottom)[
      - In brain graph $G = (V, E, X)$:
        - Edges $A_(i j)$ come from fMRI connectivity.
        - Node features $x_i$ come from T1w / FreeSurfer morphometry.

      - For #text(weight: "bold")[node-level fusion], $x_i$ and row $i$ of $A$ must use the #text(weight: "bold")[exact same atlas and ROI ordering] during GNN message passing.
    ]
  ],
  [
    1. *Node-Level Fusion (Matched Atlas — Preferred):*
      - Both fMRI and T1w share one parcellation (e.g., Schaefer-200 + subcortical, DK 68 + subcortical, or Destrieux 148 + subcortical).
      - Directly propagates local atrophy across functionally connected regions during message passing.

    2. *Late Fusion (Different Atlases Possible):*
      - Pool an fMRI-only GNN (e.g., Schaefer-200 edges + connectivity-row) into a graph embedding, then concatenate a separate T1w MLP branch on FreeSurfer's 68- or 148-ROI table.

    3. *Include Subcortical ROIs (Hippocampus & Amygdala for AD):*
      - Cortical atlases omit deep structures; standard AD setup is *Cortical + Subcortical* (e.g., `68 DK + 14 aseg = 82` nodes, or `Schaefer 100/200 + 14/16` subcortical).
      - Subcortical ROIs have volume (`aseg.stats`) but no cortical thickness/area/curvature #sym.arrow.r add a binary `is_cortical` flag + zero-padded cortical features (or start with shared normalized volume + fMRI nodal features).
  ],
)

// #section-slide("Additional T1w Features")

// #slide[
//   #slide-title([Pre-Computed T1w Features], venue: [`(extracted_freesurfer_stats/*/stats/)`])
//   #v(14pt)
//   #set text(size: 11.5pt)
//   #table(
//     columns: (1.45fr, 2.55fr, 2.3fr),
//     inset: (x: 7pt, y: 5.5pt),
//     stroke: 0.5pt + rgb("d0d4c8"),
//     fill: (col, row) => if row == 0 { olive } else if calc.odd(row) { rgb("f9faf7") } else { cream },
//     table.header(
//       text(fill: cream, weight: "bold")[Source File],
//       text(fill: cream, weight: "bold")[What It Gives Us],
//       text(fill: cream, weight: "bold")[Why It's Useful for AD],
//     ),
//     [`lh/rh.aparc*.stats` & `aparc.pial.stats`],
//     [Regional cortical thickness (`ThickAvg`, `ThickStd`), GM volume, white & pial surface area, curvature/folding (`MeanCurv`, `GausCurv`, `FoldInd`, `CurvInd`) across DK (`68`), DKT (`62`), Destrieux (`148`).],
//     [Primary markers of regional cortical atrophy.],

//     [`aseg.stats`],
//     [`45` subcortical & ventricular volumes + T1w intensity (`normMean`, `normStdDev`): hippocampus, amygdala, thalamus, caudate, putamen, ventricles, corpus callosum, `WM-hypointensities`; globals (`eTIV`, `BrainSegVol`, `CortexVol`, `VentricleChoroidVol`).],
//     [Hippocampal/amygdala shrinkage & ventricular expansion (hallmark AD); `WM-hypointensities` (vascular lesions); `eTIV` normalizes head size.],

//     [`wmparc.stats`],
//     [Regional white-matter volume & T1w intensity directly beneath each of the `68` cortical ROIs (`wm-lh-entorhinal`, `wm-lh-precuneus`, ...).],
//     [Captures local white-matter degeneration tied to each cortical node.],

//     [`lh/rh.w-g.pct.stats`],
//     [Gray–white matter intensity contrast (%) (`Mean`, `StdDev`, `SNR`) per cortical ROI.],
//     [Blurring of the gray–white boundary reflects microstructural/myelin loss — sensitive early AD biomarker (often shifts before gross thinning).],

//     [`lh/rh.BA_exvivo.stats`],
//     [Cytoarchitectonic Brodmann-area morphometry (`entorhinal_exvivo`, `perirhinal_exvivo`).],
//     [Perirhinal/entorhinal cortex is where Braak Stage I–II tau pathology begins.],
//   )
// ]

// #split-slide(
//   38%,
//   [#slide-title([Beyond `.stats` Tables], color: cream)
//     #align(bottom)[
//       - Saved `derivatives/` and `freesurfer/*.tar` archives on Matilda (and later the 8 TB drive) enable richer surface-, voxel-, and graph-level T1w features.

//       - #text(weight: "bold")[Longitudinal RNN:] Any feature family can be fed across visits or converted into explicit annualized atrophy rates:
//         $ (Delta "feature") / (Delta t) $
//     ]
//   ],
//   [
//     1. *Regional Sulcal Depth (`sulc`):*
//       - Already computed at every cortical vertex (`*_sulc.shape.gii` / `surf/lh.sulc`) — average per ROI in any surface atlas.

//     2. *Gray-Matter Probability / VBM Density:*
//       - Average `*_label-GM_probseg.nii.gz` (plus `WM`/`CSF` probability maps) inside any volumetric atlas ROI (e.g., Schaefer, AAL).

//     3. *Morphometric Similarity Networks (MSN — Structural Edges):*
//       - Compute pairwise correlations across regions' standardized T1w feature vectors (thickness, area, volume, curvature, contrast) to form a *structural graph* alongside the functional fMRI graph.

//     4. *3D CNN / Radiomics Embeddings:*
//       - Extract texture or deep 3D image representations directly from preprocessed 3D T1w volumes (`*_desc-preproc_T1w.nii.gz`).
//   ],
// )

#section-slide("Thank you!")
