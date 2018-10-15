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

The provided images cannot be processed with the default configuration because there is a highly inhomogeneous area around the closed-end of micro-channels, but this can be overcome by changing parameters. 

You can test each pre-processing step by right-clicking on the step and choose _Test Transformation_. For large dataset it is advisable to limit the number of frames, for this modify the _Trim Frames_ interval. Remember to set it back to the desired range after testing.  

1. In the _CropMicrochannelPhase2D_ step of the first position, enable the two-peak detection and set all parameters as shown in the screenshot. Two-peak detection algorithm will detect the two highest peaks and consider the micro-channels are in between. Additional margin have to be set for each peak. We set the peak proportion to 1 because the peak is used as hallmark for cropping the image and its extension is variable between different frames so it is more stable to detected only the peak. 
![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/config_t1.png)

2. Add an additional constant crop after the _AutoflipY_ step in order to remove the strong signal on the left that can perturb micro-channel detection. Right-click on _AutoflipY_ and choose _add_, then simple Crop and parametrize it as in the image: 
![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/config_t2.png)

3. Run the pre-processing and check the resulting pre-processed frames. 

4. After configuring the pre-processing, right-click on Pre-processing and choose _copy pipeline to template_. The previous modification will be saved to the template, which will be assigned to the next imported positions. If there are already other positions, the current pipeline can be overwritten through the overwrite option in the same menu. 

### Edit Micro-channel Segmentation
The width of micro-channel slightly differ from those of the example dataset 1. Measure the width in pixel and set the minimal / typical and maximal width of the segmentation algorithm of the microchannels as in the following screenshot:  
![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/config_mc.png)

### Test Micro-channel Segmentation 
In order to test the segmentation pipeline on a subset of the frames, and to display intermediate results that could help to configure, follow the following procedure
1. In the data browsing tab, right-click on the first position and choose open microchannel kymograph. Select viewfield as interactive objects
![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/test_mc1.png)
2. On the kymograph select a few frames
![](https://github.com/jeanollion/bacmman/wiki/resources/molyso/test_mc2.png)
3. In the configuration tab right-click on the Segmentation algorithm OR the tracker and choose the test option. Intermediate images will display if available. Sometimes it is available on right-click on the image. Refer to the documentation of the algorithm & of its parameter that is displayed on hover in order to use the intermediate data for configuration. 

# Example Dataset provided with MoMA software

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

### Test Bacteria Segmentation 
In order to test the segmentation pipeline on a subset of the frames, and to display intermediate results that could help to configure, follow the following procedure
1. In the data browsing tab, right-click on a microchannel that is not empty choose open microchannel kymograph.

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/test_bact1.png)

2. On the kymograph select a few frames

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/test_bact2.png)

3. In the configuration tab right-click on the Segmentation algorithm OR the tracker and choose the test option. Intermediate images will display if available. Sometimes it is available on right-click on the image. Refer to the documentation of the algorithm & of its parameter that is displayed on hover in order to use the intermediate data for configuration. 

### Segment Bacteria From fluorescence images
This dataset also contains fluorescence images allowing to detect bacteria. For the algorithm that detects fluorescent bacteria to work properly, background pixels around signal is required. For that purpose we will create a new object class corresponding to extended duplicated microchannel objects and then perform the segmentation of bacteria within these objects. 

1. Create Extended micro-channels: in the object class section of the configuration tree, add a new structure on thrid position, and configure it as in the following screenshot:

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/config_mcExt.png)

2. Add another object class corresponding to fluorescent bacteria and configure it. Optionally, post-filters and track-post filters from the Bacteria object class can be set also for this object class. 

![](https://github.com/jeanollion/bacmman/wiki/resources/moma/config_bactFluo.png)