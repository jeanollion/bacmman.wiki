# Segmentation and Tracking with DiSTNet2D

This tutorial is based on the work described in [this publication](https://arxiv.org/abs/2310.19641).
DiSTNet2D is a deep learning-based method that simultaneously segment and track bacteria, leveraging temporal information from neighboring frames.

We will see how to:
1. Import trained weights and load a movie to analyze it with DiSTNet2D in BACMMAN
2. Run the analysis
3. Visualize and export results

If necessary, [install bacmman](Installation), along with Tensorflow 2. Follow the [Install From FIJI](Installation#install-from-fiji) and the [Tensorflow 2.x (CPU)](Installation#tensorflow-2x-cpu) or [Tensorflow 2.x (GPU)](Installation#tensorflow-2x-gpu) instructions. If you do not know which option to choose between CPU and GPU, choose CPU.
