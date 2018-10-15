# **BACMMAN: BACteria in Mother Machine Analyzer**
is a software allowing fast and reliable automated image analysis of high-throughput 2D/3D time-series images from mother machine experiments. 
The mother machine is a very popular microfluidic device allowing investigating biological processes in bacteria at the single-cell level.

# Which data can be processed by BACMMAN ? 

BACMMAN was designed to analyse data from Mother machine experiments. BACMMAN can segment and track bacteria imaged either in phase-contrast or in fluorescence, as well as segment and track intra-cellular spots. The intracellular spots can be for instance DNA replication errors, i.e. mismatches which is the case of the data from [Robert et al. Mutation dynamics and fitness effects followed in single cells, Science 2018](http://science.sciencemag.org/content/359/6381/1283). Here, we provide three examples of different datasets analysed by BACMMAN from that publication. To download this data see [Example Datasets](Example-Datasets)

However, BACMMAN is very modular and  can easily be adapted to analyze other kinds of data. For this, new pre-processing, segmentation, tracking and measurements modules can be developed and easily plugged-in. As an example we provide in the [Developer Documentation](/Developer-Documentation) a [tutorial](Example-of-implementation-of-a-measurement-module) on how to develop a new measurement module and how to plug it into BACMMAN. 

BACMMAN relies on [bioformat](https://www.openmicroscopy.org/bio-formats/) so it can in principle use all supported formats. 

## Fluorescence Images 
Bacteria visible with a fluorescence marker and possibly embedded structure (in this case mismatches)

![](https://github.com/jeanollion/bacmman/wiki/resources/fluo.gif)

## Phase-contrast images

![](https://github.com/jeanollion/bacmman/wiki/resources/phase.gif)

The pre-processing pipeline provided with [dataset 1](Example-Datasets) relies on the presence of a bright line between micro-channels and main channel for automatic automatic rotation and cropping.  

When the width of microchannel differ from those contained in the dataset 1, they need to be set in the configuration. The current provided algorithm can also process open-end channel, and images containing two bright lines on each side of the micro-channels. Here is a tutorial showing how [to adapt an existing configuration to datasets](How-to-Adapt-Configuration) using two publicly available datasets from other labs. 

# Features
## Automatic pre-processing
BACMMAN contains various modules for automatic cropping, rotation, flipping, registration etc.. for both phase-contrast images and fluorescence images. Pipelines can be adapted to different images ([see this tutorial](How-to-Adapt-Configuration)). 

| Raw images |  | Pre-processed images |
| :---:         |     :---:      |          :---: |
| <img src="https://github.com/jeanollion/bacmman/wiki/resources/phase_raw.png" height="180">   | <img src="https://github.com/jeanollion/bacmman/wiki/resources/right-arrow.jpg" width="50">     | <img src="https://github.com/jeanollion/bacmman/wiki/resources/phase_preProcessed.png" height="150">    |


## Automatic Segmentation and tracking of several object classes
Several objects classes can be defined (such as micro-channels, bacteria, spots within bacteria...) and segmentation and tracking pipeline can be adapted. Object classes can be inter-dependent: for instance bacteria are segmented within micro-channels and spots are segmented within bacteria. 

## Kymograph visualization of segmentation and tracking results
To visualize segmentation and tracking results, BACMMAN generates interactive Kymographs that display contours of objects, tracking links and measurements. Navigation within and between kymographs is agile thanks to shortcuts. 

Bacteria segmented in phase-contrast images:
![](https://github.com/jeanollion/bacmman/wiki/resources/result_phase.png)

Spots segmented within bacteria:
![](https://github.com/jeanollion/bacmman/wiki/resources/result_fluo.png)

## Manual Edition
Object contours and track links can be edited manually. 
See the [screencast](https://www.github.com/jeanollion/bacmman/wiki/resources/screencast/manual_correction_dataset2.webm) associated with example dataset 2. 

## Output data
Export to tabular data, compatible with most statistical processing software such as R and Python (pandas). 
One file per object class is generated, each line corresponds to an observed object at a given frame and each column corresponds to a measured feature on the object. 
 
## Interplay between statistical analysis and image visualization

Sub-populations of objects (termed _selections_) can be generated from R or Pandas and browsed in BACMMAN, in order to visualize / edit only a fraction of the whole dataset. 

![](https://github.com/jeanollion/bacmman/wiki/resources/selection.png)

## Extensibility 
Pre-processing modules, segmentation, tracking and measurements modules can be developed and plugged-in as exemplified [in this tutorial](https://github.com/jeanollion/bacmman/wiki/Example-of-implementation-of-a-measurement-module)
For more information see the [Developer Documentation](Developer-Documentation)

## Command line mode (headless mode)
BACMMAN can be run in console mode. Jobs can be defined from the GUI and run on a remote sever in headless mode. 

1. Generate tasks from the Home tab of the GUI by opening a dataset, selecting positions, object classes and tasks to run and right-clicking in the Tasks to execute panel and choosing Add current task to task list.
2. Repeat step 1 with other tasks if necessary
3. Save the tasks list to a file by right-clicking in the Tasks to execute panel and choosing Save to file to save all tasks in a single file in order to run them successively. Alternatively, you can choose Split and Save to files in order to generate several files, each one containing all the tasks of a given position. This allows to run them in parallel because they are independent. 
4. Run the tasks in headless mode: after installing as a stand-alone application (see [install page](Installation)), run the following command from the `bacmman/bacmman-core/target` directory: (replace `<VERSION>` by the actual version and `<taskfile.json>` by the path to a .json task file generated in 3):
   ```
   java -cp dependency/*:bacmman-headless-<VERSION>.jar bacmman.ui.ProcessTasks <taskfile.json>
   ```