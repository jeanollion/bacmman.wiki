### Next version (in development)
- Libraries in GitHub, GitLab or local repositories (see [Repositories](Repositories)):
  - Configurations, DL models and notebooks can be stored in a GitHub account (gists), a GitLab account (snippets, on gitlab.com or a self-hosted server) or a local folder.
  - Tokens can be generated for GitHub and GitLab. They are stored per repository type and server.
  - Links to configurations and model files are bare ids for GitHub and URLs for other repositories.
- New `Import/Export > Synchronize Libraries...` window: copies configurations, DL models and notebooks from one repository to another. It is incremental and symmetric, converts links between items, and can optionally delete items and overwrite changes. DL model weights can be stored in a separate account. See [Synchronize Libraries](Repositories#synchronize-libraries).
- `Import/Export` menu: `Online Configuration Library` and `Online DL Model library` are renamed `Configuration Library` and `DL Model Library`. `Dataset > New dataset from Online Library` is renamed `New dataset from Library`.
- [Configuration library](Online-Configuration-Library):
  - New `Repository A vs Repository B` mode and `Scope` selector. Configurations can be edited, dragged and dropped in both trees, and unsaved modifications are indicated.
  - Transfer between repositories: `Overwrite B to A` / `Overwrite A to B` replace the selected configuration. `Copy B to A` / `Copy A to B` create a new configuration in the folder selected in the other repository.
  - When a block linked with auto update is modified, it can be saved to the linked configuration or unlinked.
  - `Edit configuration in library` works with configurations of any repository.
  - The `Duplicate to another account` actions are removed: use the synchronization window instead.
- [DL Model library](Online-DL-Model-Library):
  - Optional model file account, to store model weights in another account of the same server.
  - `Export To Library` in the training tab enables the `Store Model From Training` button of the library. Connection errors can be fixed and retried from the library.
  - Deleting a model also deletes its model file (and all its parts) from the account that holds it, unless another model of the library uses it (e.g. a duplicated model). If the file can't be deleted, the model is kept and a warning with the file URL is displayed in the log.
  - `Configure From Library` stores a URL for model files stored on GitLab or in a local folder. Before, they were wrongly read as GitHub ids.
- Pre-processing:
  - The root objects are adjusted to the number of frames of the position.
  - An explicit error is raised if stored objects don't match the size of the pre-processed images, or if pre-processed channels have different sizes.
- `ImageStabilizerXY`: new `Remove Black Borders` option.
- `ModeFit`: better estimation when the main peak is not well sampled.
- Progress monitoring: progress never goes backward. Processing steps and image import report detailed sub-steps.
- Memory: images displayed by the transformation test are released when their window is closed. This fixes OutOfMemoryError after several tests.
- Headless test command line tool (configuration test without user interface).

### Version 3.9.0
- Improved memory management for large images (in XY via tiled images as well as Z and T axis) 
- Changed histogram bin size computation method, default is FREEDMAN_DIACONIS 
- Improved support for 3D images, new 3D annotation tools. 
- GUI: tasks: removed track only and added export masks and contours. 
- Deep learning: 
  - switched from tensorflow 0.4.1 to 1.1.0: requires cuda 12.5 for GPU. Improved support for mac silicon, dropped support for windows (use WSL instead). Installation procedure is updated. 
  - support for mixed precision. 
- DiSTNet2D: improved memory management, new architecture (TemPy), new hyperparameters

### Version 3.8.4
- New [Data Analysis](Data-Analysis) tab with Jupyter Notebook library and Jupyter Notebook server (through docker)
- Module parameters have been changed:
  - BoundingBox measurement is now more consistent with RelativePosition measurement (no retro-compatibility)
  - DiSTnet2D: regarding tracking > post-processing: `range` parameter is no longer under post-processing and is renamed 'post-processing range' (no retro-compatibility). `Post-processing` is now a list (retro-compatibility is ensured).

### Version 3.8.3
- Added DockerEngine for neural network prediction (in addition to TF2Engine). Requires [Docker](https://github.com/jeanollion/bacmman/wiki/Installation#docker) with GPU passthrough. 

### Version 3.8.2
- Configuration library: configuration blocks keep track of their ID to facilitate update of configurations made of different blocks. See [this page](https://github.com/jeanollion/bacmman/wiki/Online-Configuration-Library#manage-configurations-blocks) for more information. 
- Reduce memory footprint for pre-processing.

### Version 3.8.1
- Added feature: in track mode, ctrl + click displays a track and all connected tracks
- Added feature for Kymographs: display next/previous tracks; this is useful to review kymographs that contains several layers of objects in the direction of the kymograph, in which track links would overlap. This is the case of large microchannels for instance. The minimal distance between links is controlled by the parameter: `Misc > Interactive Image Options > Kymograph Options > Display Track Distance`. 
- Improved memory management: videos that do not fit in memory can be processed, intermediate images will be automatically stored on the disk, in the folder of the database, and removed afterwards. 

### Version 3.8.0
- Both Kymographs and Hyperstacks now use lazy-loading of images (meaning they load each slice when needed) which improves responsiveness. 
- Kymographs are now multichannel.
- Kymographs are sliced: each slice correspond to several timepoints. The size of each slice in pixels is defined in the menu `Misc > Interactive Image Options > Kymograph Options > Frame Overlap`, which controls the number of timepoints on each slice. The Overlap between two successive slices is defined in the same menu. 
- added **Views** : draw a rectangle on an hyperstack, and before releasing the mouse, press shift+ctrl to generate a kymograph view or ctrl+alt to generate a hyperstack view of the current selection. `v` key synchronize ROI display between different views of the same parent track. 
- Added new database storage for segmented objects: `ObjectBox` (the previous one is called `MapDB`). For conversion use the menu `Options > Database > Database Type` . When using MapDB database it is not safe to perfom manual curation of a parent object class (e.g. microchannels) after segmentation and tracking have of a children (e.g. bacteria) class have been performed. The ObjectBox database removes this limitation, it is also faster for writing on disk. 
- Modified scrolling shortcut for different axis (Z-slices, time, channels, X, Y): see F1 table for shortcuts.  
- Added a new display mode for objects: all objects from all object classes are displayed with one color per object class (see F1 table for shortcuts).  
- A color for ROIs can be configured per each object class. 

_better late than never!!! updates are listed from January 2024 on_