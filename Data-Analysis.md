# Introduction
In BACMMAN, _data analysis_ means the analysis of measurements, for instance plotting the growth rate of cells or comparing conditions.
The `Data Analysis` tab helps you manage and run **Jupyter notebooks**. A notebook is an interactive document that contains blocks of code (in Python or R) and their results below them: graphs, tables, text.

Open the tab with the menu command `Run > Data Analysis`. The command is available when [Docker](Installation#docker) is installed.

![](resources/data_analysis/data_analysis.png)

_The `Data Analysis` tab. Left: notebooks of the working directory. Right: notebooks of a library. Below: the notebooks displayed in BACMMAN._

The tab contains, from top to bottom:
- `Working Directory`: the folder that contains your notebooks (see [below](#working-directory)).
- `Repository`: the library where notebooks are stored and shared (see [Notebook library](#notebook-library)).
- `Run Notebook`: the Jupyter server that runs the notebooks (see [Run a notebook](#run-a-notebook)).
- The action buttons: actions on local notebooks (left), transfers between the working directory and the library (middle), actions on notebooks of the library (right). Hover over a button to display a description.
- The list of notebooks of the working directory (`Local Notebooks`) and of the library (`Remote Notebooks`).
- Below, the notebooks displayed in BACMMAN.

# Working directory
Type the path of the folder that contains your notebooks, or right-click on the field to choose a folder or a recent one, then click `Set`.
- The notebooks (`.ipynb` files) of this folder and of its sub-folders are listed in `Local Notebooks`. Folders named `Output` and hidden folders are not listed.
- This folder is also the folder of the Jupyter server: it is available as `/data` in the notebooks. Put your notebooks next to your data, or in a parent folder, so that notebooks can read the data.

# Run a notebook
Notebooks are run by a **Jupyter server**, in your web browser. BACMMAN starts the server in a [Docker](Installation#docker) container: a Docker image contains Python or R and all the libraries needed for the analysis, so that you have nothing else to install. The GPU components of Docker are not needed.

In the `Run Notebook` panel:
- `Docker Image`: the version of the image, Python or R. The most recent version is selected by default. If the image is not installed, BACMMAN builds it the first time the server is started. This takes a few minutes and needs an internet connection.
- `Port`: the port through which the server is accessed (`http://127.0.0.1:8888` by default). Change it if it is already used, for instance by another Jupyter server.
- `Start` starts the server and opens the selected notebook in the web browser. `Stop` stops the server: modifications that are not saved in Jupyter are lost.
- `Docker Container`: the servers started by BACMMAN that are running. Selecting one sets the working directory and the port it was started with.

To open a notebook in Jupyter, double-click on it in `Local Notebooks`, or select it and click `Open in Jupyter`. The server is started if needed.

Notebooks can read the measurements and selections of BACMMAN and send selections back to BACMMAN with the [PyBacmman library](https://pypi.org/project/PyBacmman/). See [this page](Data-Analysis-with-Python) for an example.
The connection between python and BACMMAN (`Misc > Python Gateway`) is started automatically with the server. It is protected by a token, which is set automatically in the servers started by BACMMAN. If you run python outside of these servers, copy the token displayed in the log of BACMMAN when the Python gateway starts (environment variable `PYBACMMAN_TOKEN`, or argument `token=` of `store_selection`). PyBacmman 0.6.8 or higher is required.

# Display and edit notebooks in BACMMAN
Notebooks can also be displayed without starting a server: select a notebook and click `Display` (or double-click on a notebook of the library). Local notebooks are displayed on the left, notebooks of the library on the right.

![](resources/data_analysis/notebook_viewer.png)

_The tutorial notebook displayed in BACMMAN (left), with the results of its cells, next to a notebook of the library (right). The panels at the top are folded (click on their title) to give more room to the notebooks._

- Double-click on a cell to edit it. Right-click on a cell to add, remove or move cells, or to change their type (code or text).
- Results of the cells are displayed but can't be modified: run the notebook in Jupyter to update them.
- Notebooks with unsaved modifications are marked with `*` in the list, and the title above the notebook is shown in red. Click `Save` to store them, `Save as...` to store them under another name, or `Reload` to discard them.
- Jupyter modifies the notebook file directly: after working in Jupyter, click `Reload` to display the new version. Save the modifications made in BACMMAN before opening the notebook in Jupyter, otherwise one version overwrites the other.

# Notebook library
Like the [configuration](Online-Configuration-Library) and [DL model](Online-DL-Model-Library) libraries, notebooks can be stored and shared in a [repository](Repositories): a GitHub account, a GitLab account or a local folder. Choose the repository in the `Repository` panel. See the [Repositories](Repositories#connect-to-a-repository) page to connect to an account.

Notebooks of the library are listed in `Remote Notebooks`, grouped by folder. Hover over a notebook to display its description.
- `◀ Download`: copies the selected notebook of the library to the working directory (in the selected local folder).
- `Upload ▶`: stores the selected local notebook as a new notebook of the library.
- `◀ Overwrite local` / `Overwrite remote ▶`: replace the selected notebook of one side by the selected notebook of the other side.
- `Refresh list` reloads the list of notebooks of the library. `Delete` deletes the selected notebook.

Without a password, the public notebooks of a GitHub or GitLab account can be read and downloaded, but the library can't be modified.
