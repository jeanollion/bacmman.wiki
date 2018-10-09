# Install From FIJI

[Screencast](https://github.com/jeanollion/bacmman/wiki/resources/screencast/install.webm)

1. Download and install FIJI 64-bit version. 
2. Choose Help > Update… 
3. Perform any needed updates by clicking on Apply changes 
4. Restart Fiji
5. Re-run the updater, click Advanced Mode then click Manage update sites. Tick the check-boxes next to “BACMMAN” and “ImageScience”. 
6. Click Close and Apply Changes, and restart FIJI. 
7. From the plugin menu run the BACMMAN>BACteria in Mother Machine ANalyzer command. 

# Install from command line
Requires git and maven 3 and java 8 or further. Run the following bash commands (replace <VERSION> by the actual version):
1. `git clone https://github.com/jeanollion/bacmman.git` 
2. `cd bacmman`
3. `mvn clean dependency:copy-dependencies package`
4. `cd bacmman-ij1_/target`
5. `java -cp dependency/*:bacmman_ij1_-<VERSION>.jar bacmman.binding.IJ1`

# Run commands in headless mode
1. Generate tasks from the Home tab of the GUI by opening a dataset, selecting positions, object classes and tasks to run and right-clicking in the Tasks to execute panel and choosing Add current task to task list.
2. Repeat step 1 with other tasks if necessary
3. Save the tasks list to a file by right-clicking in the Tasks to execute panel and choosing Save to file to save all tasks in a single file in order to run them successively. Alternatively, you can choose Split and Save to files in order to generate several files, each one containing all the tasks of a given position. This allows to run them in parallel because they are independent. 
4. Run the tasks in headless mode: after installing as a stand-alone application (see above), run the following command from the `bacmman/bacmman-core/target` directory: (replace _<VERSION>_ by the actual version and _<taskfile.json>_ by the path to a .json task file generated in 3):
   ```
   java -cp dependency/*:bacmman-headless-<VERSION>.jar bacmman.ui.ProcessTasks <taskfile.json>
   ```