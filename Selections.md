# Introduction
## What are selections
Selections are subsets of an object class in a given dataset. 
Selections can either be generated from R or Pandas (python), or directly for the GUI. 
It is possible to navigate selection in the GUI of bacmman in order to visualize and correct errors.
They can also be exported to .csv files to be analysed with a R or Pandas (python).

Selection are lists of the object's *barcode* i.e. the indices that allow to identify an object (frame number, parent indices, index within parent). If objects are deleted after a selection is created, selection will not be updated. For instance, if we have a selection containing the first bacteria of a microchannel containing two bacteria, if we delete the first bacteria, then the second bacteria will have its *barcode* changed automatically to the *barcode* of the former first bacteria, thus it will be part of the selection. 

## Why are they useful ?
To illustrate the benefit of using selections, consider our work in Robert et al. 2018, in which rare, slowly growing cells strongly affect the results. 
Using R, we created a selection corresponding to slowly growing cells, displayed this selection on kymographs in BACMMAN for visual inspection, and corrected any segmentation or tracking errors. Selections can thus be used to ensure error-free processing for a particularly interesting subset of the data. 
They can also be used to detect cells with abnormal characteristics that are likely to correspond to segmentation or tracking errors. 
They can therefore reduce, by several orders of magnitude, the time required for manual editing. 
More generally, selections are a useful tool for facilitating the understanding of specific behaviour observed in rare cells, which can be selected and visualized easily.
(from Ollion et al. 2019, Nature Protocols)gi

Selection also allow to visualize simultaneously elements from several object classes. 

# Create Selections
All the selections of the current dataset are automatically saved in the database and will appear in the list of the Selections panel.

## From BACMMAN
Create a selection by pressing the `Create selection` button in the `Selections` panel of the `Data Browsing` tab.
To add or remove objects from this selection, select them on a kymograph, right-click on the selection and choose add or remove objects. 
The number of objects in the selection and the index of their object class are indicated next to the selection name.

Addition or removal of elements is accessible through shortcuts and will be performed only on selections set as active. 
To allow such actions to be simultaneously applied to several selections, active selections can be grouped. 
Two groups of active selections, *group 0* and *group 1*, can be used. 
To add a selection to an active group, right-click on a selection and enable `Active selection group 0` or `Active selection group 1`. 
Shortcuts for each active selection group are listed in the `Shortcuts > Selections` menu (F1).
Commands are also available on right-click on a Selection. 

Alternatively, selection containing all the elements contained in a parent track can be generated automatically: 
e.g.: in order to create a selection of bacteria: select a microchannel in the `Segmentation & Tracking Results`panel; from the right-click menu, choose `Create Selection > Bacteria`. 
A selection named *Microchannels* (or the name of the selected object class) will be created (if a selection with the same named was already existing, it will be cleared)
The selection will be automatically displayed. 
This command can also be performed on several microchannels at the same time, or on a whole position.

Set operations on several selections are available through right-click on selection(s).

## From R
See [this notebook](https://gist.githubusercontent.com/jeanollion/e96e1f140bd036860bfe187eab8c46c1/raw/dataset1_RScript.R) 
After exporting selections: from the `Data browsing` tab, click on the `Reload Selections` button in the `Selections` panel.

## From Pandas
See [this notebook](https://gist.github.com/jeanollion/5b44fa1a4360b7c6555c59f757a10757/raw/dataset1_python.ipynb). We also provide a [python package](https://github.com/jeanollion/PyBacmman) that contains useful function to interact with BACMMAN from pandas

# Naviguate Selections
To navigate a selection, right-click on the selection and select Enable Navigation. 
The commands Navigate Next and Navigate Previous (see `Shortcuts > Navigation/Display` (F1) ) will center the kymograph view on the next (or previous) objects of the selection. 
If no objects are present in the current kymograph after (or before) the current view, executing the command twice will open the next (or previous) kymograph containing objects of the
selection.

Object display can be activated/deactivated through shortcuts on active selections listed in `Shortcuts > Selection` (F1)

# Export selections
To export selections in a tabular format that can be imported in R or pandas, select the appropriate selection(s) in the `Selections` panel and run the `Extract Selections` command
from the `Run` menu and choose a folder. 
