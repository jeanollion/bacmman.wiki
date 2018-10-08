**This wiki is under construction. **

BACMMAN BACteria in Mother Maching Analyzer
is a software allowing fast and reliable automated image analysis of high-throughput 2D/3D time-series images from mother machine. 
Mother machine is a very popular microfluidic device allowing investigating biological processes in bacteria at the single-cell level.

# Which data can be processed by BACMMAN ? 

BACMMAN was designed to analyse data from Mother machine experiments, either phase-contrast or fluorescence data or combination of the two. 
It is [extensible](https://github.com/jeanollion/bacmman/wiki/Developer-Documentation) so in principle it can analyse other kind of data. 

The following examples are the type of data analysed in [Robert et al. Mutation dynamics and fitness effects followed in single cells, Science 2018](http://science.sciencemag.org/content/359/6381/1283).

To download data see: [Example Datasets](Example-Datasets)

## Fluorescence Images 
Bacteria visible with a fluorescence marker and embedded structure (in this case mismatches)

![](https://github.com/jeanollion/bacmman/wiki/resources/fluo.gif)

## Phase-contrast images
![](https://github.com/jeanollion/bacmman/wiki/resources/phase.gif)

## Other datasets
When data differs slightly from the shown example (e.g. shape of the microfluidic device) some changes in the configuration need to be done. Here is a tutorial showing how [to adapt an existing configuration to datasets](How-to-Adapt-Configuration) using two publicly available datasets from other labs. 

# Developer Documentation
BACMMAN has a modular structure and all steps of image processing can be extended. See the [Developer Documentation](Developer-Documentation)
