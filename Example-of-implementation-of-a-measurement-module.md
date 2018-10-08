# Introduction 
In this tutorial we will illustrate how to create a Measurement module (also named plugin) for BACMMAN. 
We chose here to implement a method to estimate fluorescence in cells, as described in [Kaiser et al. 2018](https://www.nature.com/articles/s41467-017-02505-0)

This tutorial is made for beginners in java programming, so many basic aspects of code editing are detailed
For complete beginners we strongly recommend to follow a java tutorial in order to get familiar with the basic notions such as types, variables, methods, arguments, class, interface etc... (for instance [this one](https://www.learnjavaonline.org/))

More advanced programmers can simply look at the [code](https://github.com/jeanollion/fluorescence_fit/blob/master/src/main/java/fluo_fit/FluoFit.java) of the example of implementation

# Install
## Tools
There are several options to create a module. Either a single .java file containing an "_"character in its name. For more complex programs containing several files, one will need a .jar archive with a plugins.config file listing all the module classes it contains. In this tutorial we propose to use the latter solution which is more generic, together with Maven which allows to manage dependencies.

To edit the code we strongly advise to use an IDE, such as IntelliJ, Netbeans, ecllipse... this tutorial is made with intelliJ.

Install [IntelliJ](https://www.jetbrains.com/idea/download/)

# Edit code

Here is the final [code](https://github.com/jeanollion/bacmman-modules-fluorescence_fit/blob/master/src/main/java/bacmman/plugins/plugins/measurements/FluorescenceFit.java) of the example of implementation

## Create project
In the IDE, create a new maven project:
1. File>new>Project, select Maven
2. As project SDK select 1.8. 
<img src="https://github.com/jeanollion/bacmman/wiki/resources/create_module/intelliJ_jdk.png" height="200">
If it is not available, you need to [install it](https://www.oracle.com/technetwork/java/javase/downloads/jdk8-downloads-2133151.html), and then click on the _New..._ button on the right and select the directory of the newly installed JDK 8. 
3. Click Next
4. Enter _bacmman.modules_ as groudId and _fluorescence_fit_ as artifactId (identifier of the project) (we intentionally put a "_" in the name.  

## Import dependencies
The project contains a _pom.xml_ file, related to maven, which mainly contains the dependencies and information on the project. 
In this file add the following code to add bacmman as dependency just before `</project>`:
```xml
     <dependencies>
        <dependency>
            <groupId>com.github.jeanollion</groupId>
            <artifactId>bacmman</artifactId>
           <version>v2.1.4</version>
        </dependency>
    </dependencies>
    <repositories>
        <repository>
            <id>jitpack.io</id>
            <url>https://jitpack.io</url>
        </repository>
    </repositories>
    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-compiler-plugin</artifactId>
                <version>3.8.0</version>
                <configuration>
                    <source>1.8</source>
                    <target>1.8</target>
                </configuration>
            </plugin>
        </plugins>
    </build>
```
To download the dependency, click on enable auto import on the popup, or click on the _Maven Projects_ button located on the right-end bar and click on the button _Reimport all Maven Projects_

## Create module
In the left panel, unfold the folders fluorescence_fit>src>main>java, right click on java and create a package named "fluo_fit", right click on this package and create a java class named "FluoFit.

After the name of the class write `implements Measurement`. The Measurement class need to be imported so that it's recognized in the context of this class. For this, either [turn on the auto-import feature](https://www.jetbrains.com/help/idea/creating-and-optimizing-imports.html) or click on the word Measurement, press Alt+Enter and select _import Measurement_. The same way in the following instructions, when you paste code that refers to un-imported classes you will need to import them. 

Click on Measurement and press Alt+Enter and select _Implement methods_ and press Ok. All methods of the interface Measurement are implemented. In the following lines we will modify them.

## Input Parameters
Add input parameters of the module: 
- the index of the bacteria class
- the index of an object class which associated channel is the fluorescence channel
- the size of the segment on which fluorescence will be fitted.
Copy and paste the following code juste after `public class FluoFit implements Measurement {`
```java
private ObjectClassParameter bacteriaClass = new ObjectClassParameter("Bacteria");
private BoundedNumberParameter fitXRange = new BoundedNumberParameter("Fit X-range", 0, 100, 0, null);
private ObjectClassParameter fluo = new ObjectClassParameter("Fluorescence Channel");
private TextParameter suffix = new TextParameter("Suffix", "", false);
```
Then return all those parameters in the method `getParameters()` so that they can be available for configuration in the GUI:
```java
@Override
public Parameter[] getParameters() {
  return new Parameter[]{bacteriaClass, fluo, fitXRange, suffix};
}
```

## Implementation

This module will analyse the fluorescence for each detected bacteria by fitting a function on a fluorescence profile that includes the area on the sides of the bacteria.

The method `getCallObjectClassIdx()` will define the object class on which this measurement will be applied. In our case it will be the bacteria, that will be selected in the corresponding `ObjectClassParameter` when configuring the module.
```java
@Override
public int getCallObjectClassIdx() {
    return bacteriaClass.getSelectedClassIdx();
}
```
The method `callOnlyOnTrackHeads()` specify whether the module should be run on each bacteria or only on track-heads. In our case it will be run on each bacteria so the method should return false.
```java
@Override
public boolean callOnlyOnTrackHeads() {
    return false;
}
```
The method `getMeasurementKeys()` defines the output of the measurement: the key that correspond to the column name in the extracted table and the associated object class index. 
In our case there are two output values (background and amplitude), both associated to bacteria.
```java
    @Override
    public List<MeasurementKey> getMeasurementKeys() {
        String suf = suffix.getValue();
        int bIdx = bacteriaClass.getSelectedClassIdx();
        return new ArrayList<MeasurementKey>(2) {{
            add(new MeasurementKeyObject("FluoAmplitude"+suf, bIdx));
            add(new MeasurementKeyObject("FluoBackground"+suf, bIdx));
        }};
    }
```
### Main method
The method `performMeasurement(StructureObject structureObject)` is the actual call to the measurement. The input is the object representing the bacteria. For more clarity, rename it to _bacteria_
```java
@Override
public void performMeasurement(StructureObject bacteria) {
}
```
The StructureObject class gives access to: 
- the tracking links information (previous, next, and trackhead) 
- the parent (in the case of bacteria the parent is the microchannel object that contains the bacteria) and children if existing (e.g. the bacteria for a microchannel object)
- the raw images cropped according to the bounds of the object
- the region which contains the spatial information (bounding box, voxels, mask) 

The first step is to collect the fluorescence data. In our case we need to have access to fluorescence beyond the bounds of the microchannel, thus we will use the whole view-field image which is contained in the "root" parent object accessed through the method `getRoot()`. 
The following code collects the fluorescence profile (paste it in the method `performMeasurement`):
```java
Image fluoImage = bacteria.getRoot().getRawImage(fluo.getSelectedClassIdx()); 
int yMin = bacteria.getBounds().yMin();
int yMax = bacteria.getBounds().yMax();
int xMin = Math.max(fluoImage.xMin(), (int)(bacteria.getBounds().xMean() - fitXRange.getValue().intValue()/2d)); 
int xMax = Math.min(fluoImage.xMax(), (int)(bacteria.getBounds().xMean() + fitXRange.getValue().intValue()/2d)); 
int z = bacteria.getBounds().zMin();
double[] observedFluo = IntStream.rangeClosed(xMin, xMax).mapToDouble(x -> {
    return IntStream.rangeClosed(yMin, yMax)
                    .mapToDouble(y -> fluoImage.getPixelWithOffset(x, y, z)).sum(); 
}).toArray();
```
Once the fluorescence is collected we call the fitting method, with initial guess for parameters, as in Kaiser et al. 2018 (paste this code block in the method `performMeasurement` just after the previous code block):
```java
double muStart = bacteria.getBounds().xMean() - xMin; // middle of peak starts at middle of bacteria object. -xMin because in the fitting function the index is 0-based
double wStart = 5.5; // in a more general case, should it be a value depending on bacteria width ?
double[] muBounds = new double[]{40, 60};
double[] wBounds = new double[] {3, 12};
double precision = 1e-3;
int maxIterations = 500;
double[] fittedParams = fitFluo(observedFluo, muStart, muBounds, wStart, wBounds, maxIterations, precision);
```
Once the parameters of the fit are computed we store them in the measurements of the object (paste this code block in the method `performMeasurement` just after the previous code block):
```java
bacteria.getMeasurements().setValue("FluoAmplitude"+suffix.getValue(), fittedParams[0]);
bacteria.getMeasurements().setValue("FluoBackground"+suffix.getValue(), fittedParams[1]);
```

The fitting procedure relies on three methods other methods, as described in Kaiser et al 2018. Paste them after the method we just implemented. If some class appear in red (they could not be automatically imported because they exist in several library), import them manually (click on the class and press Alt+Enter) and always choose the class from the java library. 
```java
     /**
     * Fits fluorescence profile {@param c_i} with a Lorenzian distribution using expectation maximization procedure as described in: Kaiser, Matthias, Florian Jug, Thomas Julou, Siddharth Deshpande, Thomas Pfohl, Olin K. Silander, Gene Myers, and Erik van Nimwegen. 2018. “Monitoring Single-Cell Gene Regulation Under Dynamically Controllable Conditions with Integrated Microfluidics and Software.” Nature Communications 9 (1):212. https://doi.org/10.1038/s41467-017-02505-0.
     * ci = noise + B + A / ( (1 + i - mu) / w )^2
     * @param c_i observed fluorescence profile
     * @param wStart starting value for width of distribution
     * @param muBounds range [muMin, muMax] for mu optimization
     * @param muStart starting value for center of peak
     * @param wBounds range [wMin, wMax] for w optimization
     * @param maxIterationNumber maximum iteration number
     * @param precision precision of parameter search
     * @return array with fitted values of  A, B, i_mid, w
     */
    public static double[] fitFluo(double[] c_i, double muStart, double[] muBounds, double wStart, double[] wBounds, int maxIterationNumber, double precision) {
        // step 1
        double cMax = Arrays.stream(c_i).max().getAsDouble();
        double cMin = Arrays.stream(c_i).min().getAsDouble();
        // step 2
        double[] params = new double[] {cMax - cMin, cMin, muStart, wStart};
        double[] ro_i = new double[c_i.length];
        List<Double> diffList = new ArrayList<>(maxIterationNumber);
        int iteration = 0;
        double diff = Double.POSITIVE_INFINITY;
        while (iteration++ < maxIterationNumber && diff > precision) diffList.add(diff = iterate(c_i, ro_i, params, muBounds, wBounds, precision));
        
        //Utils.plotProfile("Convergence", ArrayUtil.toPrimitive(diffList), "iteration number", "sum of parameter relative error");
        return params;
    }
    /**
     * Updates {@param parameters} array after one round of parameter fitting
     * @param c_i observed values
     * @param ro_i estimated values of ro_i. ro_i = 1 / (1 + ( (i - mu) / w )^2 )
     * @param parameters parameter array (0=A, 1=B, 2=iMid (mu), 3=w)
     * @param muBounds range for mu optimisation 
     * @param wBounds range for w optimisation
     * @param precision precision for mi and w search
     */
    private static double iterate(double[] c_i, double[] ro_i, double[] parameters, double[] muBounds, double[] wBounds, double precision) {
        // update ro_i array using previous parameters
        IntStream.range(0, c_i.length).forEach(i -> ro_i[i] = 1/(1+Math.pow((i-parameters[2])/parameters[3], 2)));
        
        // step 3: compute ro
        Function<IntToDoubleFunction, Double> sum = fun -> IntStream.range(0, c_i.length).mapToDouble(fun).sum();
        double ro = Arrays.stream(ro_i).sum();
        
        // step 4: compute new value of B
        double B =  1d/c_i.length * sum.apply(i -> parameters[1] * c_i[i] / (parameters[1] + parameters[0] * ro_i[i]) );
        
        // step 5: compute new value of A
        double A =  1d/ro * sum.apply(i -> parameters[0] * c_i[i] * ro_i[i] / (parameters[1] + parameters[0] * ro_i[i]) );
        
        // step 6
        // find mu using root of derivative function with updated values of A and B
        DoubleBinaryOperator ro_f_i_mu = (i, mu) -> 1/(1+Math.pow((i-mu)/parameters[3], 2));
        DoubleUnaryOperator d_mu = mu -> sum.apply(i-> {
                    double ro_i_ = ro_f_i_mu.applyAsDouble(i, mu);
                    return (i-mu)*ro_i_*ro_i_ * (c_i[i] - (B + A * ro_i_) );
                } );
        double mu = getRootBisection(d_mu, 1000, precision, muBounds);
        
        // step 7 find new w using root of derivative function with updated values of A, B, and mu
        DoubleBinaryOperator ro_f_i_w = (i, w) -> 1/(1+Math.pow((i-mu)/w, 2));
        DoubleUnaryOperator d_w = w -> sum.apply(i-> {
            double ro_i_ = ro_f_i_w.applyAsDouble(i, w);
            return ro_i_ * (1 - ro_i_) * (-1 + c_i[i] / (B + A * ro_i_) );
        });
        double w = getRootBisection(d_w, 1000, precision, wBounds);
        
        // compute parameter relative error to estimate fit precision
        double diff = Math.abs((A-parameters[0])/(A+parameters[0])) + Math.abs((B-parameters[1])/(B+parameters[1])) + Math.abs((mu-parameters[2]) / (mu+parameters[2])) + Math.abs((w-parameters[3]) / (w+parameters[3]));
        
        // update parameters
        parameters[0] = A;
        parameters[1] = B;
        parameters[2] = mu;
        parameters[3] = w;
        //logger.debug("fit: Bck{} Fluo: {}, mu: {}, width: {}, ro: {}", B, A, mu, w, ro);
        return diff;
    }
    private static void plot(String title, DoubleUnaryOperator function, double[] x) {
        double[] values = Arrays.stream(x).map(function).toArray();
        Utils.plotProfile(title, values, x, null, null);
    }
    private static void plot(double[] observed, double[] parameters) {
        double[] estimated_c_i = IntStream.range(0, observed.length).mapToDouble(i -> parameters[1] + parameters[0] / (1 + Math.pow((i - parameters[2])/parameters[3], 2) )).toArray();
        double[] x = IntStream.range(0, observed.length).mapToDouble(i -> i).toArray(); // centered on iMid
        Utils.plotProfile("observed and estimated fluo", estimated_c_i, x, observed, x);
    }
    
    
    /**
     * Finds a root of {@param function} within range {@param bounds} using bisection method
     * @param function
     * @param maxIteration maximum number of iteration
     * @param precision precision of the search 
     * @param bounds range of the search [left bound, right bound] 
     * @return a root of {@param function}
     */
    public static double getRootBisection(DoubleUnaryOperator function, int maxIteration, double precision, double[] bounds) {
        double x=bounds[0], xLeft = bounds[0], xRight = bounds[1];
        double error = xRight-xLeft;
        int iter = 0;
        
        double fLeft = function.applyAsDouble(xLeft);
        double fx = fLeft;
        while (Math.abs(error) > precision && iter<maxIteration && fx!=0 ) {
            x = ((xLeft+xRight)/2);
            fx = function.applyAsDouble(x);
            if ((fLeft*fx) < 0) {
                xRight  = x;
                error = xRight-xLeft;
            } else {
                xLeft = x;
                error = xRight-xLeft;
                fLeft = fx;
            }
            ++iter;
        }
        return x;
    }
```

## Help
Optionally the `ToolTip` interface can be implemented in order to add a description and help, that will be displayed on hover.
The method `setToolTip(String help)` of the parameters can also be used to add a description and configuration help for the parameter. It will be displayed on hover.

# Compile and plug
## Add a reference to the module
1. From the left panel right click on resources ( fluorescence_fit>src>main>resources) and choose New>file. Name it plugins.config
2. Edit the plugins.config file and add the following line: 
   
   `Plugins>BACMMAN>Modules, "FluorescenceFit", fluo_fit.FluoFit`
   * The first part is the location in the ImageJ menu
   * the second part the name of the module as it will appear in BACMMAN
   * the last part is the address of the measurement we created  in the form _package_name.class_name_

## Create the jar
On the right click on _Maven Projects_, click on the button _Execute Maven Goal_ and in the _Command Line_ field write _package_. It will generate a .jar file in the target subfolder of the project. 

## Plug the module
Put the .jar file in the plugin directory of Fiji. Restart Fiji.
Start BACMMAN and open a dataset, in the configuration tab add a new measurement and select the module which is associated to the command name given in the plugins.config file.
