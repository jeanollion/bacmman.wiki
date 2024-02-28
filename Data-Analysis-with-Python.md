This page illustrates how to interact between python (statistical analysis) and BACMMAN (image analysis).
In particular it is very useful to generate subsets of objects of interest from python and visualize them in BACMMAN.

# Basic usage

Selections are subsets of segmented objects.
They can be created either in BACMMAN or in python.
See [this page](https://github.com/jeanollion/bacmman/wiki/Selections) for more details on how to use selection in BACMMAN.

This tutorial illustrates how to:
- Read measurements exported from BACMMAN
- Import selections created in BACMMAN
- Create selections in python and export them to BACMMAN:

## Dependencies
Version >=0.6.1 of PyBacmman is required (`pip install --upgrade PyBacmman`)

```python
pip install PyBacmman matplotlib
```


```python
import pandas as pd
import os
from pybacmman.dataset import Dataset
```

# Dataset Object
- a Dataset object is created by giving the path to the dataset folder that contains the configuration file
- if this folder contains a configuration file, a valid dataset object will be created, and the object class names will be imported

```python
folder_path = "/storage/Images/Workshop" # change this path so that it points to the folder containing experiment folders
dsName = "MotherMachine"
ds = Dataset(os.path.join(folder_path, dsName))
print(ds)
```
> MotherMachine oc=['Microchannels', 'Bacteria'] path=/storage/Images/Workshop/MotherMachine

- object class names can be modified
```python
ds.set_object_class_name("Microchannels", "MC")
ds.set_object_class_name(-1, "Bact")
print(ds)
```
> MotherMachine oc=['MC', 'Bact'] path=/storage/Images/Workshop/MotherMachine

## Import Measurements from BACMMAN

- The next command will read measurements exported from bacmman
- `1` is for the object class #1 = bacteria. alternatively object class name can also be used

```python
data = ds.get_data(1) 
print(data)
```

<div>

<table border="1" class="dataframe">
  <thead>
    <tr style="text-align: right;">
      <th></th>
      <th>Position</th>
      <th>PositionIdx</th>
      <th>Indices</th>
      <th>Frame</th>
      <th>Idx</th>
      <th>Time</th>
      <th>BacteriaLineage</th>
      <th>NextDivisionFrame</th>
      <th>PreviousDivisionFrame</th>
      <th>SizeRatio</th>
      <th>...</th>
      <th>TrackErrorPrev</th>
      <th>BacteriaCenterX</th>
      <th>BacteriaCenterY</th>
      <th>BacteriaCenterZ</th>
      <th>GrowthRateArea</th>
      <th>SizeAtBirthArea</th>
      <th>Size</th>
      <th>GrowthRateLength</th>
      <th>SizeAtBirthLength</th>
      <th>Length</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <th>0</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>0-0-0</td>
      <td>0</td>
      <td>0</td>
      <td>0.0</td>
      <td>A</td>
      <td>5.0</td>
      <td>NaN</td>
      <td>NaN</td>
      <td>...</td>
      <td>False</td>
      <td>0.7500</td>
      <td>1.7311</td>
      <td>0.0</td>
      <td>0.031858</td>
      <td>2.2556</td>
      <td>2.2746</td>
      <td>0.030178</td>
      <td>2.8169</td>
      <td>2.8022</td>
    </tr>
    <tr>
      <th>1</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>0-0-1</td>
      <td>0</td>
      <td>1</td>
      <td>0.0</td>
      <td>B</td>
      <td>4.0</td>
      <td>NaN</td>
      <td>NaN</td>
      <td>...</td>
      <td>False</td>
      <td>0.6717</td>
      <td>4.4859</td>
      <td>0.0</td>
      <td>0.037086</td>
      <td>2.3185</td>
      <td>2.3102</td>
      <td>0.029628</td>
      <td>2.8055</td>
      <td>2.7930</td>
    </tr>
    <tr>
      <th>2</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>0-0-2</td>
      <td>0</td>
      <td>2</td>
      <td>0.0</td>
      <td>C</td>
      <td>NaN</td>
      <td>NaN</td>
      <td>NaN</td>
      <td>...</td>
      <td>False</td>
      <td>0.7341</td>
      <td>7.5325</td>
      <td>0.0</td>
      <td>-0.021801</td>
      <td>3.1801</td>
      <td>2.1916</td>
      <td>-0.014285</td>
      <td>3.4087</td>
      <td>2.4818</td>
    </tr>
    <tr>
      <th>3</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>0-0-3</td>
      <td>0</td>
      <td>3</td>
      <td>0.0</td>
      <td>D</td>
      <td>NaN</td>
      <td>NaN</td>
      <td>NaN</td>
      <td>...</td>
      <td>False</td>
      <td>0.7297</td>
      <td>10.0219</td>
      <td>0.0</td>
      <td>-0.032620</td>
      <td>2.7481</td>
      <td>2.1441</td>
      <td>-0.029575</td>
      <td>3.1067</td>
      <td>2.5174</td>
    </tr>
    <tr>
      <th>4</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>0-0-4</td>
      <td>0</td>
      <td>4</td>
      <td>0.0</td>
      <td>E</td>
      <td>NaN</td>
      <td>NaN</td>
      <td>NaN</td>
      <td>...</td>
      <td>False</td>
      <td>0.6734</td>
      <td>13.0442</td>
      <td>0.0</td>
      <td>-0.095301</td>
      <td>2.5061</td>
      <td>2.1283</td>
      <td>-0.079399</td>
      <td>3.0058</td>
      <td>2.6062</td>
    </tr>
    <tr>
      <th>...</th>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
    </tr>
    <tr>
      <th>2782</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>49-14-1</td>
      <td>49</td>
      <td>1</td>
      <td>196.0</td>
      <td>AHHHHHHHHT</td>
      <td>NaN</td>
      <td>48.0</td>
      <td>1.1099</td>
      <td>...</td>
      <td>False</td>
      <td>0.6600</td>
      <td>3.8810</td>
      <td>0.0</td>
      <td>NaN</td>
      <td>NaN</td>
      <td>2.3973</td>
      <td>NaN</td>
      <td>NaN</td>
      <td>2.4197</td>
    </tr>
    <tr>
      <th>2783</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>49-14-2</td>
      <td>49</td>
      <td>2</td>
      <td>196.0</td>
      <td>AHHHHHHHTH</td>
      <td>NaN</td>
      <td>47.0</td>
      <td>1.1534</td>
      <td>...</td>
      <td>False</td>
      <td>0.6646</td>
      <td>6.7062</td>
      <td>0.0</td>
      <td>0.030377</td>
      <td>2.2704</td>
      <td>2.9155</td>
      <td>0.030341</td>
      <td>2.4078</td>
      <td>3.0979</td>
    </tr>
    <tr>
      <th>2784</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>49-14-3</td>
      <td>49</td>
      <td>3</td>
      <td>196.0</td>
      <td>AHHHHHHHTT</td>
      <td>NaN</td>
      <td>47.0</td>
      <td>1.1162</td>
      <td>...</td>
      <td>False</td>
      <td>0.7094</td>
      <td>9.4957</td>
      <td>0.0</td>
      <td>0.027377</td>
      <td>1.9223</td>
      <td>2.3933</td>
      <td>0.024445</td>
      <td>2.1540</td>
      <td>2.6160</td>
    </tr>
    <tr>
      <th>2785</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>49-14-4</td>
      <td>49</td>
      <td>4</td>
      <td>196.0</td>
      <td>AHHHHHHTHH</td>
      <td>NaN</td>
      <td>47.0</td>
      <td>1.1523</td>
      <td>...</td>
      <td>False</td>
      <td>0.6683</td>
      <td>12.4986</td>
      <td>0.0</td>
      <td>0.036595</td>
      <td>2.5278</td>
      <td>3.3823</td>
      <td>0.028740</td>
      <td>2.6439</td>
      <td>3.2923</td>
    </tr>
    <tr>
      <th>2786</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>49-14-5</td>
      <td>49</td>
      <td>5</td>
      <td>196.0</td>
      <td>AHHHHHHTHT</td>
      <td>NaN</td>
      <td>47.0</td>
      <td>NaN</td>
      <td>...</td>
      <td>False</td>
      <td>0.6641</td>
      <td>15.4414</td>
      <td>0.0</td>
      <td>-0.037930</td>
      <td>2.8649</td>
      <td>1.9305</td>
      <td>-0.037824</td>
      <td>2.8911</td>
      <td>1.9508</td>
    </tr>
  </tbody>
</table>
<p>2787 rows × 28 columns</p>
</div>


```python
ax = data.GrowthRateArea.hist(bins=100, range=(-0.01, 0.05))
ax.set_xlabel("Growth Rate")
ax.set_title("Bacteria MutH Growth Rate")
```

![png](resources/PyBACMMAN_Basic_Selections/output_7_1.png)


## Import Selections from BACMMAN

- The next command will read selection exported from bacmman
- To export selection from BACMMAN select selections from the _data browsing_ tab and run the menu command _Run > Extract Selected Selections_


```python
selection = ds.get_selections()
print(selection)
```
<div>
<table border="1" class="dataframe">
  <thead>
    <tr style="text-align: right;">
      <th></th>
      <th>Position</th>
      <th>PositionIdx</th>
      <th>ObjectClassIdx</th>
      <th>Indices</th>
      <th>Frame</th>
      <th>SelectionName</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <th>0</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>1</td>
      <td>0-0-3</td>
      <td>0</td>
      <td>bact</td>
    </tr>
    <tr>
      <th>1</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>1</td>
      <td>0-0-2</td>
      <td>0</td>
      <td>bact</td>
    </tr>
    <tr>
      <th>2</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>1</td>
      <td>0-0-5</td>
      <td>0</td>
      <td>bact</td>
    </tr>
    <tr>
      <th>3</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>1</td>
      <td>0-0-4</td>
      <td>0</td>
      <td>bact</td>
    </tr>
    <tr>
      <th>4</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>1</td>
      <td>4-0-1</td>
      <td>4</td>
      <td>bact</td>
    </tr>
    <tr>
      <th>...</th>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
      <td>...</td>
    </tr>
    <tr>
      <th>23</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>1</td>
      <td>5-0-2</td>
      <td>5</td>
      <td>bact</td>
    </tr>
    <tr>
      <th>24</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>1</td>
      <td>1-0-3</td>
      <td>1</td>
      <td>bact</td>
    </tr>
    <tr>
      <th>25</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>1</td>
      <td>5-0-3</td>
      <td>5</td>
      <td>bact</td>
    </tr>
    <tr>
      <th>26</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>1</td>
      <td>1-0-2</td>
      <td>1</td>
      <td>bact</td>
    </tr>
    <tr>
      <th>27</th>
      <td>dataset1_0-50</td>
      <td>0</td>
      <td>1</td>
      <td>1-0-1</td>
      <td>1</td>
      <td>bact</td>
    </tr>
  </tbody>
</table>
</div>

A selection can be used to subset a dataframe:
- either through the function pandas.subset_by_DataFrame use both _Position_ and _Indices_ columns to identify an object (in case several dataset are involved --see DatasetList section-- use also _DatasetName_).
- or directly by indicating its name in dataset.get_data

```python
from pybacmman.pandas import subset_by_DataFrame
subset = subset_by_DataFrame(data, selection, on=["Position", "Indices"])
print(f"number of rows in data: {data.shape[0]}, selection: {selection.shape[0]} subset: {subset.shape[0]}")
```
> number of rows in data: 2787, selection: 28 subset: 28

```python
subset2 = ds.get_data(1, "long cells")
print(f"number of rows in data: {data.shape[0]}, selection: {selection.shape[0]} subset: {subset2.shape[0]}")
```
> number of rows in data: 2787, selection: 28 subset: 28


## Export Selections To BACMMAN

- The next command will create a subset of data containing only long cells, and save it as a selection directly into BACMMAN.
- BACMMAN should be open before executing this command.
- BACMMAN includes a python gateway that is able to listen to queries from python. In the menu Misc> Python Gateway you can set the adress, port and python port and they must match with those set as argument of the _store_selection_ function. If an error occurs, it can be a problem of communication between java and python
- In case BACMMAN is not open or a communication error occurs, at text file will be saved and BACMMAN will read it next time it will be open. 


```python
data_subset = data[data.Length>7]
print(f"number of objects: {data_subset.shape[0]}")
ds.store_selection(data_subset, 1, "long cells", address='127.0.0.1', port=25333, python_proxy_port=25334)
```
> number of objects: 4

# Dataset List Object
- DatasetList objects are designed to manipulate several datasets 
- They can be created either by: 
  - passing a list of Dataset objects 
  - or by passing a folder path that contains several dataset folders. 
  - In the latter case a filter can be passed in order to select only a subset of existing datasets. Filter can be either a part of the dataset name or a function on the names
- Retained object classes are the common object classes between all datasets
- get_data will concatenate data from each dataset in the DatasetList object
- save_selection will save the corresponding object from each dataset

```python
from pybacmman.dataset import DatasetList
name_filter = lambda f:"JL" in f or "FL17" in f
dsl  = DatasetList(path = folder_path, filter=name_filter)
print(dsl)
```
 
