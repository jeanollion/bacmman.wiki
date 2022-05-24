# Install From FIJI

Here is a [screencast](https://github.com/jeanollion/bacmman/wiki/resources/screencast/install.webm) showing the installation process

1. Download and install [FIJI 64-bit](https://imagej.net/software/fiji/downloads). 
2. Select the menu command _Help_ > _Update…_ and perform any updates by clicking on _Apply changes_, if any update was proposed: restart Fiji and go back to _Help_ > _Update…_ 
4. Click _Advanced Mode_ then click _Manage update sites_. 
5. Select `BACMMAN` and `ImageScience`, then click _Apply Changes_. 
6. Restart FIJI. 
7. Optional : to use modules that rely on deep learning, install deep learning update site (see below)
8. From the plugin menu run the _BACMMAN_>_BACteria in Mother Machine ANalyzer_ command. 

# Install from command line
Requires Git and Maven 3 and Java 8 or further. Run the following bash commands (replace `<VERSION>` by the actual version):
1. to clone (download) the source code, execute: `git clone https://github.com/jeanollion/bacmman.git` 
2. move to the directory: `cd bacmman`
3. If you will use deep learning modules: modify the pom.xml file of the bacmman-tf2 sub-directory and set your OS in the `javacpp.platform` property and whether you use GPU or not in the `javacpp.platform.extension` property. Note that GPU is not supported for MacOS
4. to download dependencies and compile, execute: `mvn clean dependency:copy-dependencies package -Dmaven.test.skip=true`
5. move to the directory: `cd bacmman-ij1_/target`
6. to run bacmman from the terminal, execute: 
   - for unix OS: `java -cp dependency/*:bacmman-ij1_-<VERSION>.jar bacmman.binding.IJ1` 
   - or for windows:  `java -cp .\dependency\*;.\bacmman-ij1_-<VERSION>.jar bacmman.binding.IJ1`

# Omero Binding
Since version 3.3.0 Bacmman can fetch source images directly from a [Omero server](https://www.openmicroscopy.org/omero/).  
To use this feature, [install the Omero Fiji Plugin](https://omero-guides.readthedocs.io/en/latest/fiji/docs/installation.html) version 5.6+  [from the download page](https://www.openmicroscopy.org/omero/downloads/)

# Deep Learning

**By default BACMMAN uses Tensorflow 2x. You need to choose and either GPU or CPU version (choose CPU if you are not sure whether your machine has a GPU). Note that GPU versions are not available for MACOSX**
Legacy Tensorflow 1x versions are provided below but not supported anymore. 

## Tensorflow 2.x (CPU)
Since version 3.1.0, bacmman includes binding for tensorflow 2.x. 

### Install from FIJI:
After having installed BACMMAN, restart FIJI and activate the update site: `BACMMAN-DL`. To do so:
1. Select the menu command _Help_ > _Update…_ and perform any updates by clicking on _Apply changes_, if any update was proposed: restart Fiji and go back to _Help_ > _Update…_ 
2. Click _Advanced Mode_ then click _Manage update sites_. 
3. If `BACMMAN-DL-GPU` is selected, deselect it. 
4. Select `BACMMAN-DL`, then click _Apply Changes_. 
5. Restart FIJI. 


### Install from command line:
- In the pom.xml file of the bacmman module, set the `tensorflow.version` property to 2
- Run the maven command: `mvn clean dependency:copy-dependencies package`

## Tensorflow 2.x (GPU)
**Only for Linux and Windows**
Since version 3.1.0, bacmman includes binding with tensorflow 2.x. 
[Cuda 11.0, 11.1 or 11.2](https://developer.nvidia.com/cuda-downloads) and [cudnn 8.x](https://docs.nvidia.com/deeplearning/cudnn/install-guide/index.html) need to be installed. 

### Install from FIJI:
After having installed bacmman, restart FIJI and activate the update site: `BACMMAN-DL-GPU`. To do so:
1. Select the menu command _Help_ > _Update…_ and perform any updates by clicking on _Apply changes_, if any update was proposed: restart Fiji and go back to _Help_ > _Update…_ 
2. Click _Advanced Mode_ then click _Manage update sites_. 
3. If `BACMMAN-DL` is selected, deselect it. 
4. Select `BACMMAN-DL-GPU`, then click _Apply Changes_. 
5. Restart FIJI. 

### Install from command line:
- In the pom.xml file of the bacmman module set the `tensorflow.version` property to 2
- In the pom.xml file of the bacmman-tf2 module set the `javacpp.platform.extension` property to `-gpu`
- Run the maven command: `mvn clean dependency:copy-dependencies package`

## Tensorflow 1.x CPU (LEGACY)
Since version 3.0.0 , bacmman ships with deep learning modules that run with tensorflow 1.x. 
The execution is done by `libtensorflow`, and the default version as of march 2020 is tensorflow 1.15.0. 
A previous version of tensorflow can also be used, as long as the saved model are compatible with it. 

### Install from FIJI:
To enable GPU support, activate the update site: `BACMMAN-TF`. To do so:
- From FIJI: Choose _Help_ > _Update…_ and perform updates by clicking on Apply changes.
- Click _Manage Update Sites_ , then _Add_ , then:
  * enter name: `BACMMAN-TF` 
  * enter url: `https://sites.imagej.net/BACMMAN-TF` 
- click somewhere, then _Close_, then _Apply Changes_

### Install from command line:
- In the pom.xml file of the bacmman module set the `tensorflow.version` property to 1
- In the pom.xml file of the bacmman-tf1 module: 
   - disable the exclusion to the dependency to libtensorflow_jni 
   - disable the dependency to libtensorflow_jni_gpu
Run the maven command: `mvn clean dependency:copy-dependencies package`


## Tensorflow 1.x with GPU support (LEGACY)
**Only for Linux and Windows**
Since version 3.0.0 , bacmman ships with deep learning modules that run with tensorflow 1.x. 
The execution is done by `libtensorflow`, and the default version as of march 2020 is tensorflow 1.15.0. 
A previous version of tensorflow can also be used, as long as the saved model are compatible with it. 

The corresponding version of cuda (10.0 for tf-1.15.0) and cudnn (v7.6.5 for cuda 10.0) have to be installed. 

### Install from FIJI:
To enable GPU support, activate the update site: `BACMMAN-TF-GPU`. To do so:
- From FIJI: Choose _Help_ > _Update…_ and perform updates by clicking on Apply changes.
- Click _Manage Update Sites_ , then _Add_ , then:
  * enter name: `BACMMAN-TF-GPU` 
  * enter url: `https://sites.imagej.net/BACMMAN-TF-GPU` 
- click somewhere, then _Close_, then _Apply Changes_

### Install from command line:
- In the pom.xml file of the bacmman module set the `tensorflow.version` property to 1
- In the pom.xml file of the bacmman-tf1 module: 
   - enable the exclusion to the dependency to libtensorflow_jni 
   - enable the dependency to libtensorflow_jni_gpu
Run the maven command: `mvn clean dependency:copy-dependencies package`
