In this tutorial we will create a BACMMAN Singularity/Apptainer image and use it to perform a task.


# Create the Singularity/Apptainer image
Create a file `bacmman.def` with the following content:
```bash
Bootstrap: docker
From: nvidia/cuda:11.2.2-cudnn8-devel-ubuntu20.04

%post
    apt-get update && apt-get install -y --no-install-recommends \
        openjdk-11-jdk maven \
        python3 python3-pip python3-dev \
        wget curl git ca-certificates unzip zip \
        build-essential

    # TensorFlow 2.11.0 GPU
    python3 -m pip install --upgrade pip
    python3 -m pip install tensorflow==2.11.0

    # Optional: Verify installations
    java -version
    python3 -c "import tensorflow as tf; print(tf.__version__)"

    cd /opt
    git clone https://github.com/jeanollion/bacmman.git
    cd bacmman
    mvn clean dependency:copy-dependencies package -Dmaven.test.skip=true
    cd bacmman-headless/target/
    cd dependency/
    JAR_FILE=$(find . -maxdepth 1 -name "objectbox-linux-*.jar" | head -n 1)
    jar xf "$JAR_FILE" native/libobjectbox-jni-linux-x64.so
    mv native/libobjectbox-jni-linux-x64.so ../libobjectbox-jni-linux-x64.so 

%labels
    Author Irshad Abibouraguimane
    Version 0.4

%runscript
    echo "Running Bacmman on task: $1"

    if [ -z "$1" ]; then
        echo "Error: No task provided." >&2
        echo "Usage: apptainer run bacmman-singularity.sif /path/to/task" >&2
        exit 1
    fi

    cd /opt/bacmman/bacmman-headless/target
    JAR_FILE=$(find . -maxdepth 1 -name "bacmman-headless-*.jar" -printf "%f\n" | head -n 1)
    java -cp dependency/*:$JAR_FILE bacmman.ui.ProcessTasks $1 

```

You can then build the image.
- Using Singularity:
```bash
sudo singularity build bacmman-img.sif /path/to/bacmman.def
```
- Using Apptainer:
```bash
sudo apptainer build bacmman-img.sif /path/to/bacmman.def
```

# Generate the task file in BACMMAN

1. Open a dataset
2. Configure a task as you would normally in the `Home` tab
3. In the panel `Tasks to execute`:
	1. `Right-click > Add Current task to list`
	2. `Right-click on the task > Save to File`
	3.  Enter a name for the task file: e.g `task.json` for the purpose of this tutorial

# Preparing the `data` folder for the container
The following steps will help you set up a `data` folder that will be passed to the container, containing everything needed to run your task inside the Singularity/Apptainer environment.
1. Create a `data` folder
2. Copy and paste the bacmman dataset folder including the `task.json` inside the `data` folder
3. If the `positions` data are not inside the folder, copy and paste them inside the `data` folder
4. If the task is using a neural network model (e.g `DistNet2D`, `PixMClass`), copy and paste the model inside the `data` folder
5.   Fix all paths to models and positions in `{Dataset Name}_config.json`.
> - Use absolute paths starting with `/data/...`  even if the `data` folder is not at the root of your local filesystem. Inside the Singularity/Apptainer container, `data` will be at the root directory. 
> - **Example:** if the model is located inside `data` in the folder `model`, put `/data/model` as the path to the model.
6. Open the `task.json` file and fix the `dir` path to your dataset.
> - Use absolute paths starting with `/data/...` like in the previous step
> - **Example:** If your dataset folder is named `dataset`, set `dir` to `/data/dataset`.
7.  Your `data` folder should now be ready to be passed to the container

# Run the task

You can now run the task using the image you built and the `data` folder.

- If using Singularity:
```bash
singularity run --nv --bind data/:/data bacmman-img.sif /data/dataset/task.json
  ```
- If using Apptainer
```bash
apptainer run --nv --bind data/:/data bacmman-img.sif /data/dataset/task.json
```
> - Change the `/data/dataset/task.json` to whatever is the correct path to the `task.json` file. Again we use an absolute path starting with `/data/` because the `data` folder is bound  to `/data` in the container

# Results

- Once the task is finished, you can find the results inside the `Output` folder of your Dataset.
- You can simply copy them back to your original dataset folder to visualize and analyze the results in `BACMMAN`.
