_This page is generated from the notebook `PyBACMMAN_Basic_Selections`, available in the [notebook library](Data-Analysis#notebook-library) (folder `Tutorials` of the public GitHub account `jeanollion`)._

# PyBacmman: measurements and selections
This notebook shows how python (statistical analysis) and BACMMAN (image analysis) work together. It explains how to:
- read the measurements extracted from a BACMMAN dataset,
- create a selection in python (for example cells of interest) and send it to BACMMAN, to look at these cells on the images,
- read the selections made in BACMMAN.

Selections are subsets of segmented objects. See [this page](https://github.com/jeanollion/bacmman/wiki/Selections) to use selections in BACMMAN.

Run the cells one after the other with `Shift + Enter`.

## Prepare the example dataset
This notebook uses the example dataset `dataset1_distnet2d`: bacteria growing in a mother machine, imaged in phase contrast (50 frames), segmented and tracked with [DiSTNet2D](https://github.com/jeanollion/bacmman/wiki/DiSTNet2D). To create it in BACMMAN:

1. **Working directory**: in the `Home` tab, choose the working directory (right-click on the field). Use the same folder as the working directory of the `Data Analysis` tab, so that the dataset is available in this notebook.
2. **Configuration**: run the menu command `Dataset > New dataset from Library`. In the `Repository` panel, choose `GitHub`, enter the username `jeanollion` and click `Load Public Configurations`. Select the configuration `ExampleDatasets > dataset1_DiSTNet2D`, click `OK`, and enter `dataset1_distnet2d` as name of the dataset.
3. **Images**: download the example images with the menu command `Import/Export > Sample Datasets > Mother Machine > Phase Contrast` (53 Mb), choose a folder, then import them in the dataset with the menu command `Run > Import/re-link Images` (select the downloaded folder).
4. **Processing**: in the `Home` tab, select the dataset and the tasks `Pre-Processing`, `Segment and Track`, `Measurements` and `Export Measurements`, then run the menu command `Run > Run Selected Tasks`. Segmentation and tracking with DiSTNet2D requires TensorFlow (see [Installation](https://github.com/jeanollion/bacmman/wiki/Installation#deep-learning)). The trained model is downloaded automatically the first time.

`Export Measurements` writes the tables of measurements in the dataset folder, where this notebook reads them. If the dataset is modified (e.g. after manual corrections), run the tasks `Measurements` and `Export Measurements` again.

## Dependencies
PyBacmman version 0.6.8 or higher is required. It is already installed in the Jupyter servers started by BACMMAN. Otherwise, remove the `#` in the next cell and run it once.

```python
# !pip install --upgrade PyBacmman matplotlib
```

```python
import os
import pandas as pd
import matplotlib.pyplot as plt
from pybacmman.dataset import Dataset
```

## Open a dataset
A `Dataset` object is created from the folder of the dataset, which contains its configuration file (`config.json`). The names of the object classes are read from the configuration.

In the Jupyter servers started by BACMMAN, the working directory is available as `/data`. Change `folder_path` if you run this notebook elsewhere.

```python
folder_path = "/data"  # folder that contains the dataset folders
print(os.listdir(folder_path))
```

```
['MotherMachineMutations', 'PyBACMMAN_Basic_Selections.ipynb', 'dataset1_distnet2d']
```

```python
dataset_name = "dataset1_distnet2d"
ds = Dataset(os.path.join(folder_path, dataset_name))
print(ds)
```

```
dataset1_distnet2d oc=['Microchannels', 'Bacteria'] path=/data/dataset1_distnet2d
```

Object classes can be renamed in python, for instance to have shorter names. Object classes can be designated by their name or by their index (`0` for the first one, `-1` for the last one).

```python
ds.set_object_class_name("Microchannels", "MC")
ds.set_object_class_name(-1, "Bact")
print(ds)
```

```
dataset1_distnet2d oc=['MC', 'Bact'] path=/data/dataset1_distnet2d
```

## Read measurements
`get_data` reads the table of measurements of an object class: one row per object (here, one bacterium at one frame).
- `Position`, `Frame` and `Indices` identify each object.
- The other columns are the measurements defined in the configuration of the dataset.

```python
data = ds.get_data("Bact")
print(f"{data.shape[0]} bacteria, {data.shape[1]} columns")
data.head()
```

```
3118 bacteria, 28 columns
```

```
        Position  PositionIdx Indices  Frame  Idx  Time BacteriaLineage  \
0  dataset1_0-50            0   0-0-0      0    0   0.0               A   
1  dataset1_0-50            0   0-0-1      0    1   0.0               B   
2  dataset1_0-50            0   0-0-2      0    2   0.0               C   
3  dataset1_0-50            0   0-0-3      0    3   0.0               D   
4  dataset1_0-50            0   0-0-4      0    4   0.0               E   

   NextDivisionFrame  PreviousDivisionFrame  SizeRatio  ...  TrackErrorPrev  \
0                6.0                    NaN        NaN  ...           False   
1                5.0                    NaN        NaN  ...           False   
2                6.0                    NaN        NaN  ...           False   
3                NaN                    NaN        NaN  ...           False   
...
```

The table is a [pandas](https://pandas.pydata.org/docs/user_guide/10min.html) dataframe: it can be filtered, grouped and plotted. For example, the distribution of the growth rate (negative values correspond to cells that shrink, often because of segmentation or tracking errors):

```python
ax = data.GrowthRateArea.hist(bins=100, range=(-0.01, 0.05))  # adjust the range to your data
ax.set_xlabel("Growth rate")
ax.set_ylabel("Number of bacteria")
ax.set_title("Growth rate of bacteria")
plt.show()
```

![](resources/PyBACMMAN_Basic_Selections/output_1.png)

## Send a selection to BACMMAN
The next cell selects long bacteria in python and sends them to BACMMAN as a new selection named `long cells`. In BACMMAN, the selection appears in the `Data Browsing` tab: it can be used to look at these bacteria on the images, or to correct them.
- BACMMAN must be open, with the Python gateway running (it is started with the Jupyter servers started by BACMMAN, or with the menu command `Misc > Python Gateway`).
- The connection is protected by a token. In the Jupyter servers started by BACMMAN, it is set automatically. Otherwise, copy the token displayed in the BACMMAN log when the gateway starts, and add `token="..."` to `store_selection`.
- If BACMMAN can't be reached, the selection is saved as a file in the dataset folder, and BACMMAN reads it the next time the dataset is opened.

```python
long_cells = data[data.Length > 7]
print(f"number of long bacteria: {long_cells.shape[0]}")
ds.store_selection(long_cells, "Bact", "long cells")
```

## Read the selections made in BACMMAN
Selections made in BACMMAN, for instance the selection `long cells` created above, or selections made by hand on the images, can be read in python. To make them available: in the `Data Browsing` tab of BACMMAN, select the selections, then run the menu command `Run > Extract Selected Selections`.

`get_selections` returns a table with one row per object of each selection (column `SelectionName`).

```python
selections = ds.get_selections()
if selections.shape[0] == 0:
    print("No selection found: extract selections from BACMMAN first (see above)")
else:
    print(selections.SelectionName.value_counts())
selections.head()
```

The measurements of the objects of a selection are obtained by giving the name of the selection to `get_data`:

```python
selection_name = "long cells"  # name of a selection extracted from BACMMAN
data_selection = ds.get_data("Bact", selection_name)
print(f"selection {selection_name}: {data_selection.shape[0]} bacteria (of {data.shape[0]})")
```

The same result is obtained with `subset_by_dataframe`, which keeps the rows of `data` that are in the selection. Objects are identified by the columns `Position` and `Indices` (add `DatasetName` when several datasets are used, see below).

```python
from pybacmman.pandas import subset_by_dataframe
subset = subset_by_dataframe(data, selections[selections.SelectionName == selection_name], on=["Position", "Indices"])
print(f"{subset.shape[0]} bacteria")
```

## Several datasets
A `DatasetList` handles several datasets at once, for instance several experiments or conditions:
- it is created from a list of `Dataset` objects, or from a folder that contains several dataset folders;
- a filter can select some of the datasets: a part of their name, or a function on their name;
- only the object classes that all datasets have in common are kept;
- `get_data` concatenates the tables of all datasets, with a column `DatasetName`;
- `store_selection` sends the objects of each dataset to the corresponding dataset.

```python
from pybacmman.dataset import DatasetList
dsl = DatasetList(path=folder_path, filter=lambda name: name.startswith("dataset"))
print(dsl)
```

```
['dataset1_distnet2d'] oc=['Microchannels', 'Bacteria']
```

```python
data_all = dsl.get_data("Bacteria")
data_all.groupby("DatasetName").GrowthRateArea.median()
```

```
DatasetName
dataset1_distnet2d    0.030166
Name: GrowthRateArea, dtype: float64
```
