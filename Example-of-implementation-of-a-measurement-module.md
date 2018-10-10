# Introduction 
In this tutorial we will illustrate how to create a Measurement module (also named plugin) for BACMMAN. 
We chose here to implement a method to estimate fluorescence in cells, as described in [Kaiser et al. 2018](https://www.nature.com/articles/s41467-017-02505-0) that will analyze the fluorescence for each detected bacteria by fitting a function on a fluorescence profile that includes the area on the sides of the bacteria.

This tutorial is made for beginners in java programming, so many basic aspects of code editing are detailed
For complete beginners we strongly recommend to follow a java tutorial in order to get familiar with the basic notions such as types, variables, methods, arguments, class, interface etc... (for instance [this one](https://www.learnjavaonline.org/))

More advanced programmers can simply look at the [code](https://github.com/jeanollion/fluorescence_fit/blob/master/src/main/java/fluo_fit/FluoFit.java) of the example of implementation

# Install
## Tools
There are several options to create a module. Either a single .java file containing an "_"character in its name. For more complex programs containing several files, one will need a .jar archive with a plugins.config file listing all the module classes it contains. In this tutorial we propose to use the latter solution which is more generic, together with Maven which allows to manage dependencies.

To edit the code we strongly advise to use an IDE, such as IntelliJ, Netbeans, ecllipse... this tutorial is made with intelliJ.

Install [IntelliJ](https://www.jetbrains.com/idea/download/)

# Edit code

## Create project
In the IDE, create a new maven project:
1. File>new>Project, select Maven
2. As project SDK select 1.8. 
<img src="https://github.com/jeanollion/bacmman/wiki/resources/create_module/intelliJ_jdk.png" height="200" align="right">
If it is not available, you need to [install it](https://www.oracle.com/technetwork/java/javase/downloads/jdk8-downloads-2133151.html), and then click on the _New..._ button on the right and select the directory of the newly installed JDK 8. 
3. Click Next
4. Enter _bacmman.modules_ as `groudId` and _fluorescence_fit_ as `artifactId` (identifier of the project) (we intentionally put a "_" in the name.  

## Import dependencies
The project contains a _pom.xml_ file, related to maven, which mainly contains the dependencies and information on the project. 
In this file add the following code to add bacmman as dependency just before `</project>`:
```xml
     <dependencies>
        <dependency>
            <groupId>com.github.jeanollion.bacmman</groupId>
            <artifactId>bacmman-core</artifactId>
            <version>v2.2.0</version>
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

<img src="https://github.com/jeanollion/bacmman/wiki/resources/create_module/intelliJ_pom.png" height="300">

Note: At this stage the dependency should not appear in red. If it still appears in red, it mean it was not found on the remote server, try to remove maven cache located at `~/.m2/repository/com/github/` , at re-import from maven

## Create module
In the left panel, unfold the folders fluorescence_fit>src>main>java, right click on java and create a package named _bacmman.plugins.plugins.measurements_. Right-click on the package and create a java class named _FluorescenceFit_ (note: proposed package & class name follow BAMMAN architecture but it is not necessary). 

<img src="https://github.com/jeanollion/bacmman/wiki/resources/create_module/intelliJ_createClass.png" height="400">

Copy and paste the [code of the module](https://github.com/jeanollion/bacmman-modules-fluorescence_fit/blob/master/src/main/java/bacmman/plugins/plugins/measurements/FluorescenceFit.java) in the newly create file (overwrite all). See the comments in the code for detailed explanations of the different parts. 

# Compile and plug
## Add a reference to the module
1. From the left panel right click on resources ( fluorescence_fit>src>main>resources) and choose New>file. Name it plugins.config
2. Edit the plugins.config file and add the content of [this file](https://github.com/jeanollion/bacmman-modules-fluorescence_fit/blob/master/src/main/resources/plugins.config)
   * The first part is the location in the ImageJ menu
   * the second part the name of the module as it will appear in BACMMAN
   * the last part is the address of the measurement we created  in the form _package_name.class_name_

## Create the jar
On the right click on _Maven Projects_, click on the button _Execute Maven Goal_ and in the _Command Line_ field write _package_. It will generate a .jar file in the target subfolder of the project. 

## Plug the module
Put the .jar file in the plugin directory of Fiji. Restart Fiji.
Start BACMMAN and open a dataset, in the configuration tab add a new measurement and select the module which is associated to the command name given in the plugins.config file.
