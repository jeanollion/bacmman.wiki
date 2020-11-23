# Frequently Asked Questions

### I. I segmented bacteria using a given detection channel (e.g. phase-contrast), how can I compute the mean intensity of another detection channel (e.g. GFP) within the segmented bacteria ?

You first need to create an object class associated to the other detection channel (called here `GFP`). This object class doesn't need to contain a processing pipeline.

Then add the measurement `ObjectFeatures` and configure it: 
- for the parameter `Object class` select the object class of the segmented bacteria. 
- Right-click on the `Features` parameter and add a feature, select the feature called `Mean`. 
- Within the parameters of the feature select the `GFP` object class for the `Intensity` parameter.  

You can add several features that will be computed within the Bacteria object class (e.g. maximum intensity, SNR, length, area etc...).

### II. Can I measure the mean gradient magnitude within an object ? 
If you want to perform an intensity measurement on an channel after applying pre-filters (such as gradient magnitude): follow the answer to I., then add and element to the `Pre-Filters` parameter, choose `ImageFeature` then `Gradient`.

### III. Two measurements appear in red in the configuration panel but they both are well configured
This means both measurement have the same target object class and the same output name (column name in the output file), in other words they cannot be distinguished in the output file. 
You need to either change the target object class, or the name; the latter can usually be changed by a parameter of the measurement module.