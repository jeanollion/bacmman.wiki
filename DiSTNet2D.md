# Segmentation and Tracking with DiSTNet2D

This tutorial is based on the work described in [this publication](https://arxiv.org/abs/2310.19641).
DiSTNet2D is a deep learning-based method that simultaneously segment and track bacteria, leveraging temporal information from neighboring frames.

We will see how to:
1. Import trained weights and load a movie to analyze it with DiSTNet2D in BACMMAN
2. Run the analysis
3. Visualize and export results

If necessary, [install bacmman](Installation), along with Tensorflow 2. Follow the [Install From FIJI](Installation#install-from-fiji) and the [Tensorflow 2.x (CPU)](Installation#tensorflow-2x-cpu) or [Tensorflow 2.x (GPU)](Installation#tensorflow-2x-gpu) instructions. If you do not know which option to choose between CPU and GPU, choose CPU.

## Launching Bacmman
Start the BACMMAN plugin
In Fiji, go to Plugins > BACMMAN > BACteria in Mother Machine ANalyzer.

Set Working directory (at the first use):
Right-click on the Working directory area.
Select a folder where you want to store BACMMAN data.

## Creating a new dataset
Go to Dataset > New dataset from online library.
Enter username: XXXXXX. (To be released soon)
Click Load Public Configuration.
Select Distnet2D > PhC-C2DH-PA14 (or Fluo-C2DH-HBEC). 
Choose a local name for the dataset.
Click OK.
