If you are working on a cluster with SLURM installed follow the instructions below to train a DistNet2D or a PixMClass model.


# Prepare the training dataset folder in BACMMAN

1. Go to `Run > Train Neural Network`.
2. Set a `Working Directory`.
3. Configure the training using the left panel as usual. More instructions [here](Training-DiSTNet2D) if it is your first time training a model. 
4. Click on `Set + Write` to save your configuration file.
5. Make a copy of the folder. Delete unused configurations files, you only need:
   - `training_configuration.json`
   - The extracted datasets you will be using
6. Create a subfolder with the same name as the working directory.
> BACMMAN does not create this folder automatically (this step will likely be unnecessary in a future update).

Your folder should look like this:
```bash
training_dataset_folder/
├── training_dataset_folder/                 # Sub folder with the same name, will contain training loss logs
├── training_configuration.json              # Training configuration
├── extracted_dataset_1.h5                   # dataset extracted using BACMMAN
├── extracted_dataset_2.h5                   # There can be multiple datasets
```
7. Update the dataset paths in the `training_configuration.json`.  
	- BACMMAN prepends `/data0/` to the dataset paths. If your datasets are in the directory, simply remove the `/data0/`.  Otherwise just change the paths to the actual datasets location on the cluster.


# Recommended Directory Structure

- Whether you are working on a cluster or a local machine, this is the recommended folder structure:

```bash
project_root/
├── distnet2d_training_env/                  # Folder used to launch training
│   ├── dataset_folder_1/            #  BACMMAN training dataset folder
│   ├── dataset_folder_2/            #  You can have multiple datasets folder
│   ├── training_distnet2d.py      # Symlink to the training script
│   └── job_distnet2d.slurm                  # SLURM job file (see #Create a SLURM Script)
├── pixmclass_training_env/                  # Folder used to launch training
│   ├── dataset_folder_1/            #  BACMMAN training dataset folder
│   ├── dataset_folder_2/            #  You can have multiple datasets folder
│   ├── training_pixmclass.py      # Symlink to the training script
│   └── job_pixmclass.slurm                  # SLURM job file (see #Create a SLURM Script)
└── training_scripts/              # Cloned repository with training scripts (see #Get the training scripts)
    └── training_scripts/
        └── training_distnet2d.py  # Original training script for distnet2d
        └── training_pixmclass.py  # Original training script for pixmclass
```

> You can transfer the training dataset folder (e.g. `dataset_folder_1`) to the cluster using the tool of your choice (e.g. `scp`, `rsync` or a file transfer client).
> The steps to build such a folder structure are explained below. 

# Get the training scripts

- Clone the training scripts repository
```bash
git clone https://github.com/jeanollion/training_scripts.git
```
- You can then copy the training scripts to your training environment folder but it is advised to make a symbolic link so you can just update the scripts with `git pull`.
```bash
cd training_scripts/training_scripts/
ln -s training_distnet2d.py /path/to/distnet2d/training_env/
ln -s training_pixmclass.py /path/to/pixmclass/training_env/
```

# Create a SLURM script

- Add one of the following scripts to your training environment folder, depending on the model you are training.

**For DistNet2D**


```bash
#!/bin/bash
#SBATCH --job-name=distnet2d-training # nom du job
#SBATCH --output=logs/%x/%j/job-distnet2d-%j.out # output log
#SBATCH --error=logs/%x/%j/job-distnet2d-%j.err # error log 
#SBATCH --nodes=2 # change according to your needs
#SBATCH --ntasks-per-node=1 # change according to your needs
#SBATCH --gres=gpu:4 # change according to your needs
#SBATCH --cpus-per-task=40 # change according to your needs
#SBATCH --time=1:00:00 # maximum duration "(HH:MM:SS)"
#SBATCH --hint=nomultithread # desactiver l’hyperthreading


#Setup your environment here (just an example below)
conda deactivate
conda activate tensorflow_env

set -x 
# Command to launch distnet2d  training
srun python training_distnet2d.py --strategy="multiworker-slurm" $1

```

**For PixMClass**

```bash
#!/bin/bash
#SBATCH --job-name=distnet2d-training # nom du job
#SBATCH --output=logs/%x/%j/job-distnet2d-%j.out # output log
#SBATCH --error=logs/%x/%j/job-distnet2d-%j.err # error log 
#SBATCH --nodes=2 # change according to your needs
#SBATCH --ntasks-per-node=1 # change according to your needs
#SBATCH --gres=gpu:4 # change according to your needs
#SBATCH --cpus-per-task=40 # change according to your needs
#SBATCH --time=1:00:00 # maximum duration "(HH:MM:SS)"
#SBATCH --hint=nomultithread # desactiver l’hyperthreading


#Setup your environment here (just an example below)
conda deactivate
conda activate tensorflow_env

set -x 
# Command to launch pixmclass training
srun python training_pixmclass.py --strategy="multiworker-slurm" $1
```

> - Do not forget to add any cluster specific directives to the above slurm script (see your cluster's documentation)
> - Adjust the number of **nodes**, **tasks**, **GPUs**, and **CPUs** according to your resource requirements.
> - Adjust the maximum duration so that the training has enough time to be completed


# Launch training
> Before training make sure that your batch size is correct
> - `batch_size` in `training_configuration.json` is the  **global batch size**.  It must be a multiple of the total number of GPUs you will be using for the training.
## With SLURM
You can submit the job to SLURM using:

**For DistNet2D**
```bash
sbatch job_distnet2d.slurm /path/to/dataset/folder
```
**For PixMClass**
```bash
sbatch job_pixmclass.slurm /path/to/dataset/folder
```
> You can check on the progress of the job using SLURM commands like `squeue`.

> You can also check the progress of the training by checking the logs files in the `logs` folder

## Without SLURM
- You can also launch the training manually

```bash
python training_distnet2d.py --strategy="mirrored" /path/to/dataset/folder
```
> Set strategy to `mirrored` if you have multiple GPUs. 
> You can omit `--strategy` if you want to perform the training on a single GPU.


# Get the trained model

- After training finishes, you’ll find the trained model inside your dataset folder, as a subfolder named after the model name defined in `training_configuration.json`. 
