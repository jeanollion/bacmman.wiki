# Data Curation

To edit segmentation and tracking:
- Open an interactive _Kymograph_ or _Hyperstack_
- Set the object class you wish to edit as _interactive structure_ (it can be changed by pressing i when an interactive image is active): all actions will be performed on this object class. 
- Hold `Shift` to add objects to the current selection
- When an action requires drawing with an imageJ tool (e.g. freehand line) first draw, and before releasing the mouse press the modifiers key(s) (e.g. Ctrl, Shift, Alt).
- All the shortcuts only work when the active image is an interactive images (_Kymograph_ or _Hyperstack_)
- Note that you can select whole tracks in track mode (press `S` to toggle ON/OFF track mode). This is useful to [split](#Splitting) / [merge](#Merging) / [post-filter](#Post-Filtering) whole tracks at once. 
- Tracking links are propagated automatically as much as possible when performing curation of segmentation (Splitting / Merging / Region creation), but it is sometimes impossible so always remember check (Ctrl + Q) and [correct them](Data-Curation#Tracking-Links). 
- Always edit the parent object class before the child object class (e.g. microchannel is parent class of bacteria in the case of bacteria growing in microchannels). After editing a parent object class, segmentation and tracking of children class may need to be re-run (except when deleting a whole parent track).
- A simple [undo](#Undo) feature is available
- Press `F1` to display all the shortcuts (`F1` to hide them).

***

_CAUTION: Manual curation can interfere with existing [selections](Selections). As selection are list of indices, if objects are modified after creating selections, the content of selection may change; in particular, set the option from the menu `Misc > Manual Curation > Relabel objects` to `false` to avoid change in object indices (label) during manual curation._


## Manual Curation

### Splitting
To split a segmented region: 
- Draw a line using the `freehand line tool` that cuts an object into two parts 
- Holding `ctrl` key before releasing the mouse button.
- If the line allows to define two distinct regions, they will be created and displayed in yellow.
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/menu_freehand.png" height="75" />
<p>
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/splitM1.png" height="150" />
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/right-arrow.png" height="50" />
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/splitM2.png" height="150" />
</p>
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/split.gif" height="256" />

***
### Creation
To create a segmented region _de novo_: 
- Draw its contours using the `freehand line tool`, the `ellipse tool` or the `oval tool`, or paint it using the `selection brush tool`
- Hold `ctrl + shift` keys before releasing the mouse button. 
- The contour should be closed or closed by another segmented region.
- The segmented object will be displayed in yellow.  
- To create segmented regions and merge them directly with existing segmented regions that are in contact, Hold `shift` instead of `ctrl + shift`. 
<p>
<img align="top" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/menu_oval.png" height="100" />
<img align="top" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/menu_freehand.png" height="75" />
</p>
<p>
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/segM1.png" height="150" />
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/right-arrow.png" height="50" />
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/segM2.png" height="150" />
</p>
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/create.gif" height="256" />

### Rub Out
- draw the area to erase with the `selection brush tool`
- Hold `ctrl + shift` keys before releasing the mouse button. 

***
### Merging
- Select several segmented objects
- Press `ctrl + M`
<p>
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/merge1.png" height="150" />
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/right-arrow.png" height="50" />
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/merge2.png" height="150" />
</p>
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/merge.gif" height="256" />

Merging is performed frame-wise, so segmented object from several frames can be selected.

***
### Deletion
- Select one or several segmented objects
- Press `ctrl + D`
- Deletion is performed frame-wise, so segmented object from several frames can be selected.
<p>
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/split1.png" height="150" />
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/right-arrow.png" height="50" />
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/delete.png" height="150" />
</p>
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/delete.gif" height="256" />

### Pruning: 
- Select a segmented object 
- Press `ctrl + P`
- The selected object as well as all linked objects (at next frames) will be deleted

***

## Semi-automatic Curation of Segmentation

### Splitting
Semi-automatic splitting requires an algorithm.
It can be set in the parameter of the object class, alternatively some Segmenters are able to split segmented object.

<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/config_manual_splitter.png" height="350" />

- Select one or several segmented object. 
- Press `ctrl + S` to split.
- Each selected object will be split in two (if possible).  
<p>
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/split1.png" height="150" />
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/right-arrow.png" height="50" />
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/split2.png" height="150" />
</p>

***
### Creation
Semi-automatic segmentation requires an algorithm.
It can be set in the parameter of the object class, alternatively some Segmenters are able to create segmented objects from user-defined points.

<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/config_manual_seg.png" height="350" />

- Press `C` to select the `multi-point tool`
- Click on the center of objects
- Press `ctrl + C` to segment the objects: they will be displayed in yellow. New objects cannot be created in areas where objects are already created.
- Press `C` to select the previous tool.
<p>
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/seg1.png" height="150" />
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/right-arrow.png" height="50" />
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/split2.png" height="150" />
</p>

***
### Post-Filtering
User-defined post-filters can be applied to selected objects during manual curation. This is useful for instance to apply a binary closing or to filter objects according to size.
Post-filters are set in the parameters of the object class to be edited (parameter `Manual Post-Filters`)

<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/config_manual_post_filters.png" height="350" />

- Select one or several segmented objects
- Press `ctrl + F`
<p>
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/postfilter1.png" height="150"/>
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/right-arrow.png" height="50"/>
<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/postfilter2.png" height="150"/>
</p>
in this example the applied post-filter is a **binary close** filter that removes invaginations

***
## Tracking Links

Select several segmented objects from several frames:
- press `ctrl + L` to link them
- press `ctrl + U` to unlink them
- press `ctrl + R` to reset all associated links

<img align="center" src="https://github.com/jeanollion/bacmman/wiki/resources/manual_curation/link.gif" height="256" />

_Notes:_
- When several objects at frame F and several object at frame F+1 are selected, an algorithm that minimizes globally distances will choose the links.
- Whether segmented objects can merge / split in time is defined in the parameters of the object class. If a merge / split link is assigned to an object class that do not accept them, an error will be flagged for the link. 

*** 

## Undo feature

When performing manual curation, mistakes can easily happen. 
BACMMAN provides a simple undo mechanism to revert changes to last commit.  
One has to commit the changes frequently. 

- Activate it from the menu `Misc > Manual Curation > Safe Mode (undo)` 
- After making changes you want to keep, commit them from the menu: `Misc > Manual Curation > Commit Changes`
- To rollback to last commit from the menu: `Misc > Manual Curation > Revert Changes`
- Note that if the program is closed without committing changes, they are lost. 