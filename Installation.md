# Install From FIJI

Here is a [screencast](https://github.com/jeanollion/bacmman/wiki/resources/screencast/install.webm) showing the installation process

1. Download and install FIJI 64-bit version. 
2. Choose _Help_ > _Update…_ and perform updates by clicking on Apply changes.
3. Restart Fiji.
4. Choose _Help_ > _Update…_, click _Advanced Mode_ then click _Manage update sites_. Tick the check-boxes next to _BACMMAN_ and _ImageScience_, then click _Close and Apply Changes_. 
5. Restart FIJI. 
6. From the plugin menu run the _BACMMAN_>_BACteria in Mother Machine ANalyzer_ command. 

# Install from command line
Requires Git and Maven 3 and Java 8 or further. Run the following bash commands (replace `<VERSION>` by the actual version):
1. `git clone https://github.com/jeanollion/bacmman.git` 
2. `cd bacmman`
3. `mvn clean dependency:copy-dependencies package`
4. `cd bacmman-ij1_/target`
5. `java -cp dependency/*:bacmman-ij1_-<VERSION>.jar bacmman.binding.IJ1`
6. for windows users:  `java -cp .\dependency\*;.\bacmman-ij1_-<VERSION>.jar bacmman.binding.IJ1`

# GPU support
Since version 3.0.0 , bacmman ships with deep learning modules. 
The execution is done by libtensorflow (n.b.: a dl4j was also implemented but not shipped currently), and the default version as of march 2020 is tensorflow 1.15.0. 
A previous version of tensorflow can also be used, as long as the saved model are compatible with it. 

The corresponding version of cuda (10.0 for tf-1.15.0) and cudnn (v7.6.5 for cuda 10.0) have to be installed. 

## Install from FIJI:
To enable GPU support, activate the update site: `BACMMAN-DL-GPU`. To do so:
- From FIJI: Choose _Help_ > _Update…_ and perform updates by clicking on Apply changes.
- Click _Manage Update Sites_ , then _Add_ , then:
  * enter name: `TF-GPU` 
  * enter url: `https://sites.imagej.net/Tfgpu` 
- click somewhere, then _Close_, then _Apply Changes_

## Install from command line:
In the pom.xml file of the bacmmen-tf module: 
* enable the exclusion to the dependency to libtensorflow_jni 
* enable the dependency to libtensorflow_jni_gpu
* run the maven command: `mvn clean dependency:copy-dependencies package`