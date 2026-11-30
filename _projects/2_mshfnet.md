---
layout: page
title: MSHFNet
description: Multi-scale hybrid fusion network for multi-organ abdominal CT segmentation
img: assets/img/projects/synapse.png
importance: 2
category: research
---

**MSHFNet: Multi-Scale Hybrid Fusion Network for Precise Multi-Organ Abdominal CT Segmentation** (manuscript, 2026)

A dual-pathway encoder–decoder that combines a ResNet-50 CNN encoder and a Swin-B Transformer encoder, fused by a bidirectional **Cross-Attention Fusion Module** at four scales, with a deep-supervised shared decoder.

- **Synapse** (8 organs): 79.73% mean DSC, +2.25% over TransUNet; pancreas 81.47%
- **ACDC** cardiac MRI: 91.18% mean DSC

{% include figure.liquid loading="eager" path="assets/img/projects/synapse.png" title="MSHFNet on Synapse" class="img-fluid rounded z-depth-1" %}

Code: [github.com/Indroneel-roy/MSHFNet](https://github.com/Indroneel-roy/MSHFNet)
