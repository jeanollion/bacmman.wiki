# Frequently Asked Questions

### I. I segmented bacteria using on channel (e.g. phase-contrast), how can I compute the mean intensity of another channel (e.g. GFP) within the segmented bacteria ?

You first need to create an object class associated to the other channel (called here `GFP`). This object class doesn't need to contain a processing pipeline.

Then add the measurement `ObjectFeatures`, for the parameter `Object class` select the object class of the segmented bacteria. 
Right-click on the Features parameter and add a feature, select the feature called `Mean`. Select the `GFP` object class for the `Intensity` parameter of the feature.  
You can add several features that will be computed within the Bacteria object class (e.g. maximum intensity, SNR, length, area etc...).

### II. Can I measure the mean gradient magnitude within an object ? 
If you want to perform an intensity measurement on an channel after applying pre-filters (such as gradient magnitude): follow the answer to I., then add and element to the `Pre-Filters` parameter, choose `ImageFeature` then `Gradient`.