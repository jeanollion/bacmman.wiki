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