# Data Curation

To edit segmentation and tracking:
- Open a Kymograph
- Set the object class you wish to edit as interactive structure.
- After Splitting / Merging / Region creation: check and update [tracking links](Data-Curation#Tracking-Links).

Press `F1` to display all the shortcuts (`F1` to hide them).

## Semi-automatic Curation of Segmentation

### Splitting
Semi-automatic splitting requires an algorithm.
It can be set in the parameter of the object class, alternatively some Segmenters are able to split segmented object.

- Select one or several segmented object. 
- Press `ctrl + S` to split.
- Each selected object will be split in two (if possible).  

### Creation
Semi-automatic segmentation requires an algorithm.
It can be set in the parameter of the object class, alternatively some Segmenters are able to create segmented objects from user-defined points.

- Press `C` to select the `multi-point tool`
- Click on the center of objects
- Press `ctrl + C` to segment the objects: they will be displayed in yellow. New objects cannot be created in areas where objects are already created.
- Press `C` to select the previous tool.

## Manual Curation

### Splitting
To split a segmented region simply draw a line using the `freehand line tool` that cuts an object while holding `ctrl` key.
If the line allows to define two regions, they will be created and displayed in yellow.

### Creation
To create a segmented region _de novo_, simply draw its contours using the `freehand line tool` while holding `ctrl + shift` keys.
The contour should be closed or closed by another segmented region.
The segmented object will be displayed in yellow.  

### Merging
- Select several segmented objects
- Press `ctrl + M`

Merging is performed frame-wise, so segmented object from several frames can be selected.

### Tracking Links

Select several segmented objects from several frames:
- press `ctrl + L` to link them
- press `ctrl + U` to unlink them
- press `ctrl + R` to reset all associated links

_Notes:_
- When several objects at frame F and several object at frame F+1 are selected, an algorithm that minimizes globally distances will choose the links.
- Whether segmented objects can merge / split in time is defined in the parameters of the object class.
