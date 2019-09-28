# Configure image import
## Supported organization of input images
* _Single file_: A single file contains all frames, detection channels and positions
* _One file per channel and position_: For each position, there is one file per detection channel, which contains all frames. File names must contain the user-defined channel keywords (defined in _Detection Channel_). For a given position, the file names should differ only by their channel keyword.
* _One file per channel, position and frame_: A single file corresponds to a single position, a single detection channel and a single frame. All files must have the same extension. File names must contain the user-defined channel keywords (defined in _Detection Channel_), the user-defined _position separator_, and contain the user-defined _frame separator_ followed by the frame index. For a given position, the file names should only differ by their channel keyword and their frame index

## Image calibration
Image calibration should be imported from image metadata. For .dv files, image calibration is found in the .log file (if existing). 

To check image calibration has been correctly imported, open the input images of a position, hit: Ctrl + shit + P, and check pixel width/height and voxel depth. 

If calibration has not been correctly imported, it can be manually set: in the Configuration tab, unfold _Pre-processing for all positions_ and the position in which calibration should be modified, unfold _Pre-processing_ and right click on _Voxel Calibration_, choose _Custom calibration_ and set the calibration values. 
* To set this change on all imported position, right-click on _Pre-processing_ click on _Select all_ and on _Overwrite pipeline on selected positions_. 
* To set this change on the next imported position right-click on _Pre-processing_ and choose _Copy pipeline to template_

