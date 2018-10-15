# **BACMMAN: BACteria in Mother Machine Analyzer**
is a software allowing fast and reliable automated image analysis of high-throughput 2D/3D time-series images from mother machine experiments. 
The [mother machine](https://www.cell.com/current-biology/fulltext/S0960-9822(10)00524-5) is a very popular microfluidic device allowing investigating biological processes in bacteria at the single-cell level.

# Which data can be processed by BACMMAN ? 

BACMMAN was designed to analyse data from Mother machine experiments. BACMMAN can segment and track bacteria imaged either in phase-contrast or in fluorescence, as well as segment and track intracellular spots. The intracellular spots can be for instance DNA replication errors, i.e. mismatches which is the case of the data from [Robert et al. Mutation dynamics and fitness effects followed in single cells, Science 2018](http://science.sciencemag.org/content/359/6381/1283). Here, we provide three examples of different datasets analysed by BACMMAN from that publication. To download this data see [Example Datasets](Example-Datasets).
However, BACMMAN is very modular and  can easily be adapted to analyze other kinds of data. For this, new pre-processing, segmentation, tracking and measurements modules can be developed and easily plugged-in. As an example we provide in the [Developer Documentation](/Developer-Documentation) a [tutorial](Example-of-implementation-of-a-measurement-module) on how to develop a new measurement module and how to plug it into BACMMAN. 
Also we provide a tutorial showing how [to adapt an existing configuration to other datasets](How-to-Adapt-Configuration) using two publicly available datasets from other labs. 
BACMMAN relies on [bioformat](https://www.openmicroscopy.org/bio-formats/) so it can in principle use all supported formats. 

## Fluorescence Images 

![](https://github.com/jeanollion/bacmman/wiki/resources/fluo.gif)

## Phase-contrast images

![](https://github.com/jeanollion/bacmman/wiki/resources/phase.gif)

# Features
## Automatic pre-processing
BACMMAN contains various modules for automatic cropping, rotation, flipping, registration etc.. for both phase-contrast images and fluorescence images. This allows configuring different pipelines that are adapted to different types of images.

| Raw images |  | Pre-processed images |
| :---:         |     :---:      |          :---: |
| <img src="https://github.com/jeanollion/bacmman/wiki/resources/phase_raw.png" height="180">   | <img src="https://github.com/jeanollion/bacmman/wiki/resources/right-arrow.jpg" width="50">     | <img src="https://github.com/jeanollion/bacmman/wiki/resources/phase_preProcessed.png" height="150">    |


## Automatic Segmentation and tracking
BACMMAN can segment and track bacteria and intracellular spots. For that purpose different modules are available and can be configured in the GUI. 

To visualize segmentation and tracking results, BACMMAN generates interactive Kymographs that display contours of objects, tracking links and measurements. Navigation within and between kymographs is facilitated by shortcuts. 

Bacteria segmented in phase-contrast images:
![](https://github.com/jeanollion/bacmman/wiki/resources/result_phase.png)

Fluorescent spots segmented within bacteria:
![](https://github.com/jeanollion/bacmman/wiki/resources/result_fluo.png)

## Manual Editing
Object contours and track links can be edited manually. List of commands are available from the _Help_ menu.
This is illustrated in [screencast #2](https://www.github.com/jeanollion/bacmman/wiki/resources/screencast/manual_correction_dataset2.webm). 

## Output data
Output data is exported as tabular data, compatible with most statistical processing software such as R and Python (Pandas). 
One file per object class is generated. 
Each line corresponds to a segmented object at a given frame and each column corresponds to a measurement performed on this object. 

## Interplay between statistical analysis and image visualization
During data analysis through R or Pandas a fraction of objects (i.e. cells, intracellular spots...) having interesting characteristics can be identified from the whole dataset. Such sub-populations of objects (termed _selections_) generated from R or Pandas can easily be browsed in BACMMAN allowing their visualization and/or editing if necessary.
This allows to visualize / edit only a fraction of the whole dataset. 

![](https://github.com/jeanollion/bacmman/wiki/resources/selection.png)

## Versatility
During configuration, testing procedures are available to help parameter optimization for each step of pre-processing, segmentation and tracking ([See this page](How-to-Adapt-Configuration)). 
In addition, new modules for pre-processing, segmentation, tracking and measurements can be developed and plugged-in as illustrated [in this tutorial](https://github.com/jeanollion/bacmman/wiki/Example-of-implementation-of-a-measurement-module).
For more information see the [Developer Documentation](Developer-Documentation)

## Command line mode (headless mode)
BACMMAN can be run in console mode. Tasks can be defined from the GUI and run on a remote sever in headless mode. 

1. From the Home tab of the GUI generate tasks by: (1) opening a dataset, (2) selecting positions, object classes and tasks to run (3) right-clicking in the _Tasks to execute_ panel and choosing add current task to task list.
2. Repeat step 1 with other tasks if necessary
3. Save the tasks list to a file by right-clicking in the _Tasks to execute panel_ and choosing _Save to file_ to save all tasks in a single file in order to run them successively. Alternatively, you can choose _Split and Save to files_ in order to generate several files, each one containing all the tasks of a given position. Because in this latter case the tasks are independent, this allows to run them in parallel. 
4. Run the tasks in headless mode: after installing as a stand-alone application (see [install page](Installation)), run the following command from the `bacmman/bacmman-core/target` directory: (replace `<VERSION>` by the actual version and `<taskfile.json>` by the path to a .json task file generated in 3):
   ```
   java -cp dependency/*:bacmman-headless-<VERSION>.jar bacmman.ui.ProcessTasks <taskfile.json>
   ```