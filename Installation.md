# Install From FIJI

Here is a [screencast](https://github.com/jeanollion/bacmman/wiki/resources/screencast/install.webm) showing the installation process

1. Download and install FIJI 64-bit version. 
2. Choose Help > Update… 
3. Perform any needed updates by clicking on Apply changes 
4. Restart Fiji
5. Re-run the updater, click Advanced Mode then click Manage update sites. Tick the check-boxes next to “BACMMAN” and “ImageScience”. 
6. Click Close and Apply Changes, and restart FIJI. 
7. From the plugin menu run the BACMMAN>BACteria in Mother Machine ANalyzer command. 

# Install from command line
Requires Git and Maven 3 and Java 8 or further. Run the following bash commands (replace `<VERSION>` by the actual version):
1. `git clone https://github.com/jeanollion/bacmman.git` 
2. `cd bacmman`
3. `mvn clean dependency:copy-dependencies package`
4. `cd bacmman-ij1_/target`
5. `java -cp dependency/*:bacmman-ij1_-<VERSION>.jar bacmman.binding.IJ1`