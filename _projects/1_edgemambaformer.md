---
layout: page
title: EdgeMambaFormer
description: Edge-guided cross-scale Mamba Transformer for colonoscopy polyp segmentation
img: assets/img/projects/EdgeMambaFormer.png
importance: 1
category: research
---

**EdgeMambaFormer: Edge-Guided Cross-Scale Mamba Transformer with Wavelet-Based Boundary Attention for Colonoscopy Polyp Segmentation** (manuscript, 2026)

A tri-hybrid CNN–Mamba–Transformer built on a PVT v2-B2 encoder, with:

- a parameter-free **Wavelet Edge Attention Gate (WaveletEAG)**,
- a bidirectional **Cross-Scale Mamba Module (CSMM)**, and
- a dual-branch Transformer decoder.

It reaches the best mDice/mIoU on 3 of 4 polyp benchmarks — Kvasir-SEG 0.935/0.884, CVC-ClinicDB 0.941/0.892, CVC-ColonDB 0.889/0.812 (+8.1 pp mDice over Polyp-PVT) — with 25.4M parameters.

{% include figure.liquid loading="eager" path="assets/img/projects/EdgeMambaFormer.png" title="EdgeMambaFormer" class="img-fluid rounded z-depth-1" %}

Code: [github.com/Indroneel-roy/EdgeMambaFormer](https://github.com/Indroneel-roy/EdgeMambaFormer)
