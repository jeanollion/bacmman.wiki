# Introduction
In BACMMAN, the term data analysis refers to the analysis of measurements. 
The `Data Analysis` tab allows to manage data analysis notebooks through an online library, and provide a user friendly way to execute a Jupyter Notebook.
A Jupyter Notebook is an interactive documents that displays code cells and their output below (graphs, tables etc..).
Display the data analysis tab from the menu command  `Run > Data Analysis`

![](resources/data_analysis.png)

Start by setting a working directory, either by typing the directory or through right-click menu, which gives the option to choose a directory or to recall a previously chosen directory. 
Click on Set + Load button to set the directory. 
The working directory is the root directory for the `Local Notebooks` browser (see [Notebook library section](#notebook-library)) and for the Notebook server (see [Notebook sever section](#notebook-library)).

# Notebook sever
The notebook server is a a program allowing to edit and execute notebooks interactively. 

This functionality requires installation of [docker](https://github.com/jeanollion/bacmman/wiki/Installation#docker), the part related to GPU is not necessary.
Docker is a platform that allows to package applications and their dependencies into portable containers, ensuring they run consistently across different environments.
A Docker image contains a list of software, which includes everything needed to run it: code, runtime, libraries, and settings. 
A Docker container is a running instance of a Docker image, providing an isolated and portable environment for executing the software.

The `Run Notebook` panel allows to manage the notebook sever on which a notebook will be executed. 
Select the Docker image (usually the latest version). 
When clicking on the `Start` button, a container will be created associated to the selected port and working directory. 
The notebook server associated to this container is accessible from a web browser at the address 127.0.0.1:8888. 
The port is usually 8888, but it can be changed if it is not free (for instance if another container is already running on this port). 
If the docker image is not already installed, BACMMAN will install it (this can take a few minutes depending on the internet connection speed).

See [this page](Data-Analysis-with-Python) for an example of data analysis using python and the [PyBacmman library](https://pypi.org/project/PyBacmman/). 

# Notebook library
Similarly to [configuration](Online-Configuration-Library) and [dl model](Online-DL-Model-Library) libraries, BACMMAN allows to store and exchange notebooks through a github account.  

The left panel named `Local Notebooks` allows to browse Notebooks located in the working directory. 
Double click on a notebook to execute it in the selected container if any, or to create a new container. 
Right click on a notebook to upload it to the server (authentication is required). 

The right panel named `Remote Notebooks` allows to browse Notebooks located on the server. 
Some notebooks are private and require authentication to be seen. 
Right click on a notebook to download it.

For authentication, see [this page](Online-Configuration-Library#Login-to-the-library)