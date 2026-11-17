### Version 4.0.0
**Changes that can modify results.** Datasets processed with an earlier version may give different values when they are processed again:
- Image features (`ImageFeature`, and modules based on it such as `SpotSegmenter`): derivatives of the Gaussian are now computed exactly. **Laplacian values are higher than before** (up to about 25% at small scales), as well as other second-derivative values (Hessian). Thresholds applied to these values, for instance in `SpotSegmenter`, may need to be increased.
- Rotation and translation of images (e.g. `AutoRotationXY`, `ImageStabilizerXY`): new interpolation methods, and the image is cropped exactly after rotation. Pixel values can differ slightly.
- Thresholds computed from histograms: the default bin size method is now `SHIMAZAKI_SHINOMOTO` (`FREEDMAN_DIACONIS` is renamed `FREEDMAN_DIACONIS_IQR`), and `IJAutoThresholder` always uses 256 bins. Thresholds can differ slightly.
- `FeatureFilter` and `FeatureFilterOR`: objects whose feature can't be computed (value NaN) are now kept. They were removed before.
- Deep learning: when `Scale Image by Image` is off, the intensity scaling is computed once on the whole movie (`DLFilter`, `ProbabilityMapSegmenter`, `DiSTNet2D`, `DiSTNet2DSegmenter`, `DLObjectClassifier`). Before, it was computed on each batch of frames.
- `SpineLength`, `SpineWidth` and spine coordinates are more accurate (smoothed contours and spine), and anisotropy is taken into account in 3D. Values differ slightly.
- Bug fix: the time of objects read from the image metadata (calibrated time points) was wrong since version 3.8.1. Run the measurements again to correct existing datasets.

**Compatibility:**
- Time points are stored in a compact format: older versions can't read the time points of datasets saved with this version.
- The `NonLocalMeansDenoise` pre-filter is removed: configurations that use it must be modified.
- Renamed modules: the object feature `Category` is now `CategoryIndex`, and the post-filter `DLObjectClassifier` is now `DLObjectClassifierPF`. Configurations that use them must be set again.
- Python ([PyBacmman](Data-Analysis-with-Python)): connecting to BACMMAN now requires a token, for security. It is set automatically in the Jupyter servers started by BACMMAN. When python runs outside of these servers, copy the token displayed in the log when the Python gateway starts (environment variable `PYBACMMAN_TOKEN`, or argument `token=` of `store_selection`). PyBacmman 0.6.8 or higher is required.
- Paths are stored with `/` in configurations: datasets can be moved between Windows and Linux / macOS.

**New features and improvements:**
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
- [Data Analysis](Data-Analysis) tab redesigned: working directory and repository side by side, buttons for all actions, notebooks can be displayed and edited in BACMMAN, unsaved modifications are indicated. The most recent Docker image is selected by default.
- Links to local repositories are stored relative to the dataset folder, so that a dataset and a library can be moved together.
- Spot detection and tracking: new post-filter `SpotQualityFilter`, `NestedSpotTracker` can compute the spot quality, intensity normalization can estimate the background with `ModeFit`.
- New thresholders `TrimmedOtsu` (robust to a few very bright objects), `MinimumError` and `ModeFit`. New automatic scalers `FluorescenceAutoScaler` and `MotherMachinePhCAutoScaler` (phase contrast mother machine images).
- New track post-filters: `SplitMergeFilter`; `ExtendTrack` can extend tracks backward or in both directions.
- Object classes: secondary list of manual post-filters. Selections: new filters (has gaps, track ends, out of bounds).
- Acquisition times are read for all image import modes.
- Kymographs: the displayed frames stay in place when scrolling to another slice.
- Progress bars for tasks and sub-tasks, including deep learning predictions.
- Faster startup when Docker is not running, fixes for Docker on Windows.
- Dependencies aligned with Fiji, with security updates.

### Version 3.9.1
**Changes that can modify results:**
- `SpotSegmenterRS`: important bug fix in the filter on the distance to the seed.
- 3D images: bug fix in the distance map (anisotropy), and `BinaryDilate` works object by object (`Erode` and `Dilate` are renamed `BinaryErode` and `BinaryDilate`, existing configurations are converted).
- `CropMicrochannelsPhase2D`: the search at the ends respects the bounds; in single peak mode, the crop margin is not limited by the distance limit.
- `DiSTNet2D`: modified criterion on center displacement, isolated track fragments are merged.

**New features and improvements:**
- `DiSTNet2D`: first version for 3D images, new `Class Balanced Loss Masking` parameter for training.
- `DLObjectClassifier` can be used as a track post-filter.
- `LAPTracker`: new distances between objects (medoid, experimental).
- Dataset extraction: crop around the area with most objects.
- Running segmentation and tracking from the `Data Browsing` tab is restored, and doesn't freeze the interface.
- Confirmation before deleting a selection. The list of datasets is sorted.
- Faster reading and writing of images stored on disk (large movies), bug fixes for 3D objects.

### Version 3.9.0
- Improved memory management for large images (in XY via tiled images as well as Z and T axis) 
- Changed histogram bin size computation method, default is FREEDMAN_DIACONIS 
- Improved support for 3D images, new 3D annotation tools. 
- GUI: tasks: removed track only and added export masks and contours. 
- Deep learning: 
  - switched from tensorflow 0.4.1 to 1.1.0: requires cuda 12.5 for GPU. Improved support for mac silicon, dropped support for windows (use WSL instead). Installation procedure is updated. 
  - support for mixed precision. 
- DiSTNet2D: improved memory management, new architecture (TemPy), new hyperparameters

### Version 3.8.7
- `DiSTNet2D`: support for tracking with gaps (new model version), gap closing, multiple input channels.
- New tracker `SegmentAroundAndLink`. New pre-filter `DivideBackground`.
- `PixMClass`: configurable architecture, multichannel prediction with `ProbabilityMapSegmenter`.
- Measurements can be extracted for the selected selections only. Selections: new `Delete` command, reorganized right-click menu.
- Keyboard shortcuts `b` / `n` change the size of the brush tool.
- Docker images (training, data analysis) are checked and updated automatically.
- Faster loading of configurations from the library.
- [Data Analysis](Data-Analysis) tab: improved start of the Jupyter server.
- Number of Z planes stored for each channel.

### Version 3.8.6
- `DiSTNet2D` and `DiSTNet2DSegmenter`: several input channels and labels, prediction of object categories. Training: dataset extraction harmonized (the `timelapse` option is removed).
- `PercentileScaler`: optional soft saturation.
- `ExtractZAxis`: plane can be chosen as a ratio of the stack.
- Newly created selections are displayed. After manual creation of objects, only the created objects are selected.
- Bug fix: image import failed with positions whose indices differ by a factor of 10 (e.g. 1 and 10).

### Version 3.8.5
**Compatibility:** `IntensityMeasurement`: the `usePreFilter` option is removed (configurations using it must be checked), and the channel is chosen directly instead of the object class (existing configurations are converted).
- Object classes: new `Dimension Mode` option to distinguish 2D and 3D objects (manual creation of 3D objects merges objects of adjacent planes), new `Allow Overlap` option used by the brush and free line tools.
- Manual erase respects tracks. Warning before manual curation actions on many objects.
- New modules: `FCS` (fluorescence correlation spectroscopy, with autocorrelation) and `IntensityPiecewiseTransformation`. Intensity measurements on the central plane.
- `DiSTNet2D`: several input channels. Test mode displays pre-filtered images.
- `ome.tiff` files are read with Bio-Formats. Clearer error messages when images can't be read.
- Configurations are loaded more robustly: parameters are matched by name first.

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