In this page we explain how to adapt an image processing to another dataset. 
* First we use here two publicly available datasets that use different mother machine devices. 
* Then we explain how to test pre-processing, segmentation and/or tracking in order to determine module parameters for other datasets. 
This tutorial make references to the following Nature Protocol: _(link to this protocol when available)_

# Example dataset provided with Molyso software

## Create dataset
1. Download [Molyso dataset](https://zenodo.org/record/53764/files/MM_Cglutamicum_D_aceE.ome.tiff?download=1)
2. Create a new dataset in BACMMAN using the configuration provided for [example dataset 1](https://drive.google.com/open?id=1Rq22Goszga1E85JjzjooaiyTBjFsk2U7) (See step A.i and A.ii)
3. From the configuration tab, add a channel image as in the following screenshot (this has to be done prior to importation of image)
![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/config_channel.png)

4. Import the images to BACMMAN (See step A.iii) 

(Note: in the version of FIJI of 19th November 2018, a bug may occur preventing from importing the image: the two channels of the image are mixed into one single channel. In that case, the image should be opened, converted to hyperstack (Image>Hyperstack>Stack to Hyperstack, set 2 channels and 250 frame), then saved as tiff (File>Save as>Tiff...)

![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/frame1.png)
Image taken from publicly available dataset associated with Molyso: https://zenodo.org/record/53764/files/MM_Cglutamicum_D_aceE.ome.tiff?download=1

## Edit the configuration

### Edit pre-processing

The images of the _Molyso dataset_ cannot be processed with the configuration provided with _dataset 1_ because visible structures on the images perturb the processing. This can be overcome by changing several parameters. 

1. To deal with the highly inhomogeneous area around the closed-end of micro-channels, modify the parameters as in the following screenshot. Refer to the help of the _CropMicrochannelPhase2D_ module and modified parameters for algorithmic details. 
![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/config_t1.png)

2. To deal with a strong signal on the left side of the images of the Molyso dataset that perturb micro-channel detection, as shown in the following screeshot add an additional constant crop after the _AutoflipY_. To do this, right-click on _AutoflipY_ and choose _add_, then select the _Simple Crop_ module and parametrize it as in the screeenshot: 
![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/config_t2.png)

3. Run the pre-processing and optionally visualize the resulting pre-processed frames (see step A.iv). 

4. After configuring the pre-processing, right-click on _BACMMAN>Configuration>Positions>xy00>Pre-processing_ and choose _Copy pipeline to template_. The previous modification will be saved to the template, and will thus be assigned to the next imported positions. If there are already other imported positions, the current pipeline can be overwritten through the _Overwrite pipeline on selected positions_ option located in the same menu. 

### Micro-channel and Bacteria segmentation
The same algorithms and parameter as defined in dataset 1 can be used. 

Note that some microchannels have aberrant shapes and should be removed prior to bacteria segmentation, otherwise false positive or misshaped bacteria will be detected. 

# Example dataset provided with MoMA software

## Create dataset
1. Download [dataset](https://github.com/fjug/MoMA/wiki/datasets/MoMA_preproc_example.tar.gz) and extract it.
2. Create a new dataset in BACMMAN using the configuration provided for [example dataset 1](https://drive.google.com/open?id=1Rq22Goszga1E85JjzjooaiyTBjFsk2U7) (See step A.i and A.ii)

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/frame1.png)
Image taken from the publicly available dataset associated with MoMA: https://github.com/fjug/MoMA/wiki/datasets/MoMA_preproc_example.tar.gz

## Edit the configuration
### Channels and import method
This dataset is composed of 2 channels: a phase contrast and a fluorescence channel. In order to import the images in BACMMAN, the import method and channels need to be configured as shown in the following screenshot. First add a second channel (right click on _Channel Images_, choose _Add Element_ and set the name for this new channel, for instance "fluo"), then set the import parameters as shown in the screenshot. For more details on the latter parameters, refer to the help of _Import Method_. 
![](https://github.com/jeanollion/bacmman/wiki/resources/moma/config_channels.png)

After this configuration is set, import images to BACMMAN with the command _Run>Import/re-link images_ (See step A.iii)

### Pre-processing
In this case pre-processing does not need to be edited. 

NB: Note however that in the mother machine device used by this lab, there are sometimes (on some positions) visible structures close to microchannel ends. When such structures are present on the image they perturb the microchannel end detection. To avoid this, the end detection should be limited to a range of distance from the bright line as shown in the following screenshot: 

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/config_pp_mc_range.png)

### Edit micro-channel segmentation
The width of micro-channels from Molyso dataset slightly differ from those of the example dataset 1. Measure the micro-channel width in pixel. Then, as shown in the following screenshot set the minimal, typical and maximal width parameter of the segmentation algorithm of the microchannels:  
![](https://github.com/jeanollion/bacmman/wiki/resources/moma/config_mc.png)

### Edit bacteria segmentation
Several parameters need to be changed, related to differences with bacteria from example dataset 1
1. bacteria are smaller
2. there is no space between micro-channels edges and bacteria
3. contrast at border of bacteria is lower
4. when a bacterium is close to the closed micro-channel end, its intensity decreases

All parameter changes are detailed in the following screenshot:

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/config_bact.png)

### Segment bacteria from fluorescence images
This dataset also contains fluorescence images allowing to detect bacteria. To work properly, the algorithm that detects fluorescent bacteria needs background around foreground bacteria signal. For that purpose we will create a new object class corresponding to extended duplicated microchannel objects and then perform the segmentation of bacteria within these objects. 

1. Create extended duplicated micro-channel object class: in configuration, right click on _Object Classes_ and choose _Add Element_, set its name and configure it as in the following screenshot:

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/config_mcExt.png)

2. Create Fluorescent bacteria object class: right-click on _Bacteria_ and choose _Duplicate_, set the name of the newly created object class, and put it after the extended microchannel object class (because it should be segmented afterwards), by drag and drop (or through the right click menu). Then configure it as in the following screenshot. 

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/config_bactFluo.png)

# Test procedures to adapt configuration for other datasets
For other datasets, in order to determine which parameter have to be modified and how to configure them, we implemented testing procedures.

## Test pre-processing 
You can test each pre-processing step by right-clicking on the step and choosing _Test Transformation_. For large dataset we advise to limit the number of frames to be tested. For this modify the _Trim Frames_ interval. Remember to set it back to the desired range after testing. In test mode, depending on the module, additional images will be displayed, and somtimes additional information is written in the console. This additional images and information allows to configure the parameters. For this, refer to the documentation of the algorithm and of its parameters.

## Test micro-channel segmentation 
In order to test the segmentation pipeline on a subset of the frames, and to display intermediate results that could help to configure, follow the following procedure
1. As in the following screenshot, from the data browsing tab, right-click on a position and choose open microchannel kymograph. In the interactive objects menu select _Viewfield_. 
![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/test_mc1.png)
2. As in the following screenshot, on the kymograph select a few frames that you want to test the segmentation on.
![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/test_mc2.png)
3. From the configuration tab, unfold the parameter _Object Class>Microchannels>Processing Pipeline_
- In order to test segmentation only, right-click on the _Segmentation algorithm_ and choose _Test Segmentation_
- In order to test tracking only, right-click on the Tracking algorithm and choose _Test Track Only_ 
- In order to test both segmentation tracking, right-click on the Tracking algorithm and choose _Test Segmentation and Tracking_

In test mode, depending on the module, additional images will be displayed, and somtimes additional information is written in the console. This additional images and information allows to configure the parameters. For this, refer to the documentation of the algorithm and of its parameters.


### Test bacteria segmentation 
In order to test the segmentation pipeline on a subset of the frames, and to display intermediate results that could help to configure, follow the following procedure
1. In the data browsing tab, right-click on a microchannel that is not empty choose open microchannel kymograph.

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/test_bact1.png)

2. On the kymograph select a few frames

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/test_bact2.png)

3. From the configuration tab, unfold the parameter _Object Class>Bacteria>Processing Pipeline_
- In order to test segmentation only, right-click on the _Segmentation algorithm_ and choose _Test Segmentation_
- In order to test tracking only, right-click on the Tracking algorithm and choose _Test Track Only_ 
- In order to test both segmentation tracking, right-click on the Tracking algorithm and choose _Test Segmentation and Tracking_

In test mode, depending on the module, additional images will be displayed, and somtimes additional information is written in the console. This additional images and information allows to configure the parameters. For this, refer to the documentation of the algorithm and of its parameters.
