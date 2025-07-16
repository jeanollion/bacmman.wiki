# Introduction
## What are selections ?
- Selections are subsets of an object class in a given dataset.
- Selections can either be generated from [R](#Create-Selections-from-R), [Python](#Create-Selections-from-Python), [Matlab](#Create-Selections-from-Matlab) or directly for the [GUI](#From-BACMMAN).
- It is possible to [navigate](#Navigate-Selections) selection in the GUI of bacmman in order to visualize and correct errors in a targeted way.
- They can also be exported to .csv files to be analyzed with a R or Pandas (python).

## Why are they useful ?
To illustrate the benefit of using selections, consider our work in [Robert et al. 2018](http://science.sciencemag.org/content/359/6381/1283), in which rare and slowly growing cells strongly affect the results because a part of them is in a lysis process:
- Using [R](#create-selections-from-r)/[Python](#create-selections-from-python), a selection corresponding to slowly growing cells can be generated
- This selection can be displayed on kymographs/hyperstacks in BACMMAN for visual inspection
- As BACMMAN allows to [navigate selection](#naviguate-selections), any segmentation or tracking errors in this subset can be corrected

Selections can therefore be used to ensure error-free processing for a particularly interesting subset of the data, which would take to much time if one had to inspect the whole dataset.

- They can also be used to detect cells/tracks with abnormal characteristics that are likely to correspond to segmentation or tracking errors. They can therefore allow to reduce, by several orders of magnitude, the time required for manual editing.
- More generally, selections are a useful tool for facilitating the understanding of specific behavior observed in rare cells, which can be selected and visualized easily.
- Selection also allow to visualize simultaneously elements from several object classes.

# Create Selections

All the selections of the current dataset are automatically saved in the database and will appear in the list of the `Selections` panel.

Under-the-hood, selection are simply a list of are lists of the object's *barcode* associated to a position. *Barcode* is the indices that allow to identify an object within a given position: `frame index` - `parent indices` - `index within parent`. 
To identify an object in a dataset with several positions, they must be associated with the name of the position.

_CAUTION: As selection are list of indices, if objects are modified after creating selections, the content of selection may change; in particular, set the option from the menu `Misc > Manual Curation > Relabel objects` to `false` to avoid change in object indices (label) during manual curation._

## From BACMMAN

### Manual creation

Create a selection by pressing the `Create selection` button in the `Selections` panel of the `Data Browsing` tab.
An empty selection appears in the `Selections` panel
<p>
<img align="center" src="resources/selections/manual_create1.png" height="450"/>
<img align="center" src="resources/selections/manual_create2.png" height="450"/>
</p>

To add or remove objects from this selection:
- select them on a kymograph.
- right-click on the selection and choose add or remove objects.

<p>
<img align="center" src="resources/selections/manual_create3.png" width="500"/>
<img align="center" src="resources/selections/manual_create4.png" height="500"/>
</p>

The number of objects in the selection and their object class are indicated next to the selection name.
Note that a given selection can contain only objects from a single object class.

<p>
<img align="center" src="resources/selections/manual_create5.png" height="500"/>
</p>

### Manual creation using shortcuts

Addition or removal of elements is accessible through shortcuts.
- To do so, we need to defined which selections are _active_, i.e. will be modifed when we use the shortcuts.
- Two groups of active selections, `group 0` and `group 1`, can be used.
- To add a selection to an active group, right-click on a _selection_ and enable `Active selection group 0` or `Active selection group 1`.

Shortcuts for each active selection group are listed in the `Shortcuts > Selections` of the shortcut table (`F1` or menu: `Misc > Display Shortcut table` ).
Commands are also available on right-click on a _Selection_.
- Display/hide objects or tracks
- Add/Remove objects from a selection

### Whole selections

Alternatively, selection containing all the elements contained in a _parent track_ can be generated automatically:
e.g.: in order to create a selection of bacteria:
- Select a microchannel in the `Segmentation & Tracking Results`panel
- Srom the right-click menu, choose `Create Selection > Bacteria`.

<p>
<img align="center" src="resources/selections/whole_selection1.png" height="500"/>
</p>

- A selection named *Bacteria* (or the name of the selected object class) will be created (if a selection with the same named was already existing, it will be overwritten)
- The selection will be automatically displayed (`[O]` is displayed after the selection).

<p>
<img align="center" src="resources/selections/whole_selection2.png" height="500"/>
</p>

This command can also be performed on several microchannels at the same time, or on a whole position.

### Operations on selections

Operations on one or several selections are available through right-click on selection(s).
- `Clear`: clears the content of the selected selection
- `Union`: create a new selection with the merged content of the selected selections
- `Remove all from` : remove objects contained in another selection if they are contained in the selected selection

## Create Selections from R

- See [this script](https://gist.githubusercontent.com/jeanollion/e96e1f140bd036860bfe187eab8c46c1/raw/dataset1_RScript.R)
- After exporting selections: from the `Data browsing` tab, click on the `Reload Selections` button in the `Selections` panel.

Here is the code of the R function to export selection:
```R
#install.packages(c("rjson")) # uncomment and run this command if this package is not installed
saveSelection = function(data, objectTypeIdx, selectionName, xpPath, indexCol="Indices", positionCol="Position", print=FALSE) { # function to save selections 
	#Arguments: 
	#>"data" = subset to save. 
	#>"objectTypeIdx" = index of the object type. 
	#>"selectionName" = name given to the selection. if a selection with the same name already exist, it will be overriden. 
	#>"dbPath" = path of the experiment folder    
	require(rjson)
    sel = split(as.character(data[[indexCol]]), factor(data[[positionCol]]))
    if (print) {print(sel)}
    if (length(sel)==0) {
        print("Empty list, will not be saved")
        return(F)
    } else {
        sel.path = file.path(xpPath, "Output", "Selections")
        if (!dir.exists(sel.path)) { # check path and create if necessary
            if (!dir.exists(xpPath)) {
                print(paste("experiment path not found: ", xpPath, "not found, cannot save selection"))
                return(F)
            }
            dir.create(sel.path, recursive = T)
            if (!dir.exists(sel.path)) {
                print(paste("coud not create selection dir: ", sel.path, ", cannot save selection"))
                return(F)
            }
        }
        file.path = file.path(sel.path, paste0(selectionName, ".txt"))
        json = toJSON(list('name' = selectionName, "structureIdx"=objectTypeIdx, "objects"=sel))
        if (print) print(json)
        write(json, file.path)
        print(paste(nrow(data), "objects saved to file:", file.path))
        return(T)
    }
}
```

## Create Selections from Python

We provide a [python package](https://github.com/jeanollion/PyBacmman) that contains useful function to interact with BACMMAN from pandas
```
pip install PyBacmman
```
[This Notebook](http://nbviewer.jupyter.org/gist/jeanollion/1131043adecc42bd51aa23af2f34f06c?flush_cache=true) illustrates how to create selections in python and export them to BACMMAN.

- Let say we have a dataframe `data` of measurement imported from BACMMAN.
- We can create a subset `data_subset` from any criterion and save this subset as a selection using the function `saveAndOpenSelection`

```python
from pybacmman.selections import saveAndOpenSelection
data_subset = data[data.Length>8]
print(f"number of objects: {data_subset.shape[0]}")
saveAndOpenSelection(data_subset, dsName, 1, "long cells", address='127.0.0.1', port=25335, python_proxy_port=25334)
```

- The selection is directly added to the chosen dataset in BACMMAN, which will be automatically open if necessary. This dataset should be present in the current (or recent) working directory set in BACMMAN.
- If an error occurs, it can be a problem of communication between java and python: BACMMAN includes a python gateway that is able to listen to queries from python. In the menu `Misc> Python Gateway` you can set the _adress_, _port_ and _python port_ and they must match with those set as argument of the `saveAndOpenSelection` function.

## Create Selections from Matlab

- A collection of scripts to interact with BACMMAN developed by Daniel Thédié (El Karoui Lab) can be found [here](https://gitlab.com/MEKlab/Bacmman_scripts/).
- The function to export selection can be found [here](https://gitlab.com/MEKlab/Bacmman_scripts/-/blob/main/Utilities/Create_selection.m).

# Navigate Selections
- To navigate a selection, right-click on the selection and select Enable Navigation.
- The commands `Navigate Next` and `Navigate Previous` (see `Shortcuts > Navigation/Display` (F1) ) will center the kymograph/hyperstack view on the next (or previous) objects of the selection.
- If no objects are present in the current kymograph after (or before) the current view, executing the command twice will open the next (or previous) kymograph containing objects of the selection.
- Object display can be activated/deactivated through shortcuts on active selections listed in `Shortcuts > Selection` (F1)

# Export selections
To export selections in a tabular format that can be imported in R or pandas:
- Select the appropriate selection(s) in the `Selections` panel
- Run the `Extract Selections` command from the `Run` menu and choose a folder.

Here is a code snippet to import a selection into Python:
```python
dsName = "dataset1" # change to the actual name of the experiment
folder_path = "/data/Images/BACMMAN/" # change this path so that it points to the folder containing experiment folders
selection = pd.read_csv(os.path.join(folder_path, dsName, f"{dsName}_Selections.csv"), sep=';') # 1 is for the object class #1 = bacteria
```

# Note
Selection are lists of the object's *barcode* i.e. the indices that allow to identify an object, thus if objects are modified after a selection is created, selection will not be updated.

For instance, if a selection contains the first bacteria of a microchannel containing two bacteria, if the first bacteria is deleted then the second bacteria will have its *barcode* changed automatically to the *barcode* of the former first bacteria, thus it will be part of the selection.
