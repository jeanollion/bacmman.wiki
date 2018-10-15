In this page we explain how to adapt an image processing to another dataset. We use here two publicly available datasets that use different mother machine devices. 
This tutorial make references to the following Nature Protocol: _(link to this protocol when available)_

# Example Dataset provided with Molyso software

## Create dataset
1. Download [Molyso dataset](https://zenodo.org/record/53764/files/MM_Cglutamicum_D_aceE.ome.tiff?download=1)
2. Create a new dataset in BACMMAN using the configuration provided for [example dataset 1](https://drive.google.com/open?id=1Rq22Goszga1E85JjzjooaiyTBjFsk2U7) (See step A.i and A.ii)
3. Import the images to BACMMAN (See step A.iii) 

![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/frame1.png)
Image taken from publicly available dataset associated with Molyso: https://zenodo.org/record/53764/files/MM_Cglutamicum_D_aceE.ome.tiff?download=1

## Edit the configuration

### Edit pre-processing

The images of the _Molyso dataset_ cannot be processed with the configuration provided with _dataset 1_ because visible structures on the images perturb the processing. This can be overcome by changing several parameters. 

1. To deal with the highly inhomogeneous area around the closed-end of micro-channels, modify the parameters as in the following screenshot. Refer to the help of the _CropMicrochannelPhase2D _module and modified parameters for algorithmic details. 
![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/config_t1.png)

2. To deal with a strong signal on the left side of the images of the Molyso dataset that perturb micro-channel detection, as shown in the following screeshot add an additional constant crop after the _AutoflipY_. To do this, right-click on _AutoflipY_ and choose _add_, then select the _Simple Crop_ module and parametrize it as in the screeenshot: 
![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/config_t2.png)

3. Run the pre-processing and optionally visualize the resulting pre-processed frames (see step A.iv). 

4. After configuring the pre-processing, right-click on _BACMMAN>Configuration>Positions>xy00>Pre-processing_ and choose _Copy pipeline to template_. The previous modification will be saved to the template, and will thus be assigned to the next imported positions. If there are already other imported positions, the current pipeline can be overwritten through the _Overwrite pipeline on selected positions_ option located in the same menu. 

### Edit micro-channel segmentation
The width of micro-channel slightly differ from those of the example dataset 1. Measure the width in pixel and set the minimal / typical and maximal width of the segmentation algorithm of the microchannels as in the following screenshot:  
![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/config_mc.png)

# Example dataset provided with MoMA software

## Create dataset
1. Download [dataset](https://github.com/fjug/MoMA/wiki/datasets/MoMA_preproc_example.tar.gz)
2. Create a new dataset in BACMMAN using the configuration provided for [example dataset 1](https://drive.google.com/open?id=1Rq22Goszga1E85JjzjooaiyTBjFsk2U7)

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/frame1.png)
Image taken from the publicly available dataset associated with MoMA: https://github.com/fjug/MoMA/wiki/datasets/MoMA_preproc_example.tar.gz

## Edit the configuration
### Channels
This dataset is composed of 2 channels: phase contrast image and a fluorescence channel. In order to have BACMMAN import the images, configuration of import method and channels is requiered as shown in the following screenshot. First a second channel need to be added (right click + add + set name), then the import method corresponding to the dataset shape need to be set (in this case one file per position, channel and frame) and keywords to parse the file names need to be set: position separator (characters before position number), frame separator (characters before frame number) and channels identifiers (characters allowing to distinguish between channels). refer to the help of _Import Method_ for more details. 
![](https://github.com/jeanollion/bacmman/wiki/resources/moma/config_channels.png)

After configuration is set, import images to BACMMAN with the command _Run>Import/re-link images_

### Pre-processing
In this case pre-processing does not need to be edited. 

Note that apparently in the device used by this lab, there are visible structures close to microchannel ends. If they are present on the image they will perturb the microchannel end detection. To avoid this, the end detection can be limited to a range of distance from the bright line: 

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/config_pp_mc_range.png)

### Edit Micro-channel Segmentation
The width of micro-channel slightly differ from those of the example dataset 1. Measure the width in pixel and set the minimal / typical and maximal width of the segmentation algorithm of the microchannels as in the following screenshot:  
![](https://github.com/jeanollion/bacmman/wiki/resources/moma/config_mc.png)

### Edit Bacteria Segmentation
Several parameters need to be changed, related to differences with bacteria from example dataset 1
1. bacteria are smaller
2. there is no space between micro-channels edges and bacteria
3. contrast at border of bacteria is lower
4. when a bacteria is close to the closed-end, its intensity decreases
All parameter changes are detailed in the following screenshot:

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/config_bact.png)

### Segment Bacteria From fluorescence images
This dataset also contains fluorescence images allowing to detect bacteria. For the algorithm that detects fluorescent bacteria to work properly, background pixels around signal is required. For that purpose we will create a new object class corresponding to extended duplicated microchannel objects and then perform the segmentation of bacteria within these objects. 

1. Create Extended micro-channels: in the object class section of the configuration tree, add a new structure on thrid position, and configure it as in the following screenshot:

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/config_mcExt.png)

2. Add another object class corresponding to fluorescent bacteria and configure it. Optionally, post-filters and track-post filters from the Bacteria object class can be set also for this object class. 

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/config_bactFluo.png)

# Information for other dataset
For other datasets, in order to determine which parameter have to be modified and how to configure them, we implemented testing procedures.

## Test pre-processing 
You can test each pre-processing step by right-clicking on the step and choosing _Test Transformation_. For large dataset we advise to limit the number of frames to be tested. For this modify the _Trim Frames_ interval. Remember to set it back to the desired range after testing. In test mode, depending on the module, additional images will be displayed, and somtimes additional information is written in the console. This additional images and information allows to configure the parameters. For this, refer to the documentation of the algorithm and of its parameters.

## Test micro-channel segmentation 
In order to test the segmentation pipeline on a subset of the frames, and to display intermediate results that could help to configure, follow the following procedure
1. In the data browsing tab, right-click on the first position and choose open microchannel kymograph. Select viewfield as interactive objects
![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/test_mc1.png)
2. On the kymograph select a few frames
![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/test_mc2.png)
3. In the configuration tab right-click on the Segmentation algorithm OR the tracker and choose the test option. Intermediate images will display if available. Sometimes it is available on right-click on the image. Refer to the documentation of the algorithm and of its parameter that is displayed on hover in order to use the intermediate data for configuration. 


### Test Bacteria Segmentation 
In order to test the segmentation pipeline on a subset of the frames, and to display intermediate results that could help to configure, follow the following procedure
1. In the data browsing tab, right-click on a microchannel that is not empty choose open microchannel kymograph.

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/test_bact1.png)

2. On the kymograph select a few frames

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/test_bact2.png)

3. In the configuration tab right-click on the Segmentation algorithm OR the tracker and choose the test option. Intermediate images will display if available. Sometimes it is available on right-click on the image. Refer to the documentation of the algorithm & of its parameter that is displayed on hover in order to use the intermediate data for configuration. 
