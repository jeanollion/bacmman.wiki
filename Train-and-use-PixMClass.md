# PixMClass : a multiclass pixel classifier
PixMClass is a segmentation method based on neural network that classifies pixel into background/forground/contour. 
It has been described used in the work [Near-infrared co-illumination of fluorescent proteins reduces photobleaching and phototoxicity](https://doi.org/10.1038/s41587-023-01893-7). Please cite this work when using this method. 

It is similar to [Ilastik pixel classification](https://www.ilastik.org/documentation/pixelclassification/pixelclassification) procedure, but uses a deep neural network.

Make sure [Docker](https://github.com/jeanollion/bacmman/wiki/Installation#docker) is installed. 

## Training Set
For cell segmentation, one typically defines 3 categories of pixels: inside cells, outside cells and cell outer edges (third category allows a better separation of neighboring cells).

### Generate a training set using BACMMAN software:
- create a new dataset from the online library, `username = jeanollion`, `folder = Seg3Class`, `configuration = TrainingSet`. For help see the [doc](https://github.com/jeanollion/bacmman/wiki/Online-Configuration-Library#create-dataset-from-the-library).
- import images:
  - from the configuration tab set the import method that correspond to your images;
  - run the command `import/re-link images` from the menu `Run` : position should appear in the position list
- generate the training set by drawing areas of `Background` and `Contour` object classes
  - from the `data browsing` tab right click on a position and choose `open hyperstack`
  - choose the object class to edit by pressing `i`
  - use the selection brush tool to draw areas for each object class. For contours should be closed, and with a line-width of typically 3 pixels (double click on the tool to set the size). See the [doc on manual edition](https://github.com/jeanollion/bacmman/wiki/Data-Curation#creation-1)
  - automatically close the contours: from the `home` tab select the position that have been edited, chose `Segment and Track` in the task panel and `Filled Contours` in the object panel. from the `Run` menu choose `Run selected Tasks`.

## Model Training
- Make sure Docker is started. 
- From the menu `Run` choose `Train Neural Network`
- Set a `Working Directory` that will be used to train the neural network (preferably an empy directory)
- In the `Configuration` panel right-click on `Method` and choose `PixMClass`. 
- Export the previously generated training set (from the `Extract Dataset` panel):  
  - Select the channel image(s) to export
  - Select the 3 object classes of the training set
  - To export all the images that contain at least one segmented object, leave the `Selection` parameter to `NEW` and no position selected, otherwise specific position or [Selections](https://github.com/jeanollion/bacmman/wiki/Selections) can be chosen. 
  - Click on the `Extract` button
![](https://github.com/jeanollion/bacmman/wiki/resources/pixmclass/export_trainingset.png)
- Set the training parameters:
  - set a name for the trained model (`Model Name` parameter of the `Training` section) 
  - select the previously exported file (`File Path` in the first element of the `Dataset List` section)
  - refer to the help of other parameter to tune them. In particular, the scaling parameter of the `Dataset List` > `Dataset` > `Data Augmentation` section should be adjusted properly to image type / pixel distribution )
  - click on `Set + Write` button to save the parameters
- Start the training by clicking on the `Start` button of the Training panel
- If training is stopped before the end, model can be exported by clicking on the `Save Model` button.
- When training stops click on `Export to Library` to export the trained model to your [online library](https://github.com/jeanollion/bacmman/wiki/Online-Configuration-Library)
![](https://github.com/jeanollion/bacmman/wiki/resources/pixmclass/config_training.png)

## Prediction
- This step currently requires to [install Tensorflow](https://github.com/jeanollion/bacmman/wiki/Installation#deep-learning) and can be performed with or without a GPU. 
- Create a new dataset from the online library, `username = jeanollion`, `folder = Seg3Class`, `configuration = Prediction`.
- Import some images
- From the `Configuration Test` tab, choose `Processing` in the `Step` panel and right-click on `Tensorflow Model` to choose `Configure from Library` as in the screenshot. The library will open, choose the previously uploaded model and click on `Configure Parameter`
- To test the prediction, right-click on `Segmentation algorithm` and choose `Test Segmenter`
![](https://github.com/jeanollion/bacmman/wiki/resources/pixmclass/configure_model.png)
