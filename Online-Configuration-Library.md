BACMMAN can manage configurations in a library stored in a [repository](Repositories): a GitHub account (as [gists](https://docs.github.com/en/get-started/writing-on-github/editing-and-sharing-content-with-gists)), a GitLab account (as snippets, on gitlab.com or a self-hosted server) or a local folder. Configurations can be public or private. Public configurations of a GitHub or GitLab account can be accessed without password, using only the username of the account.

This feature is very useful to manage several configurations, share them. It also allows to copy part of a configuration (such as pre-processing, or the processing pipeline of an object class) into an existing configuration.
It is also possible to create a dataset directly from a configuration located in a library ([Create Dataset from the Library](Online-Configuration-Library#Create-Dataset-from-the-Library)).

# Access the library
Open the library from the menu command `Import/Export > Configuration Library`.

![](https://github.com/jeanollion/bacmman/wiki/resources/configuration_library/open.png)

The configuration library will be displayed in a new window.

![](https://github.com/jeanollion/bacmman/wiki/resources/configuration_library/main.png)

In the upper panel named `Repository`, choose the type of repository (GitHub, GitLab or Local) and set the account (username, and server for GitLab) or the folder where configurations are stored. A password is needed to access private configurations and to edit configurations (see section [Login to the library](Online-Configuration-Library#Login-to-the-library) and the [Repositories](Repositories) page).

## Mode
The `Mode` selector chooses what is displayed on each side:
- `Current Dataset vs Repository`: the configuration of the current dataset (left) and configurations of the repository (right).
- `Repository A vs Repository B`: configurations of two repositories (or of the same repository), each with its own `Repository` panel. Each side has its own `Save changes`, `Set Thumbnail`, `Duplicate` and `Delete` buttons.

![](resources/repositories/configuration_library_dataset.png)

_`Current Dataset vs Repository` mode: the configuration of the open dataset (left) is compared with a configuration of the public GitHub account `jeanollion` (right). Differences are displayed in blue; the pre-processing template is a block linked to a library configuration with auto update._

The `Scope` selector chooses the part of the configuration displayed on both sides (see [Manage configurations blocks](Online-Configuration-Library#manage-configurations-blocks)).

## Browse remote configurations
In the `Remote Configuration File` panel, all the configurations stored in the repository are displayed, grouped by folder.
Thumbnails are displayed on hover. When several thumbnails are present (e.g. associated to each object class) they are displayed as an animation.

![](https://github.com/jeanollion/bacmman/wiki/resources/configuration_library/main_thumb.png)

When selecting a configuration, it is displayed in the `Remote Configuration` panel:
![](https://github.com/jeanollion/bacmman/wiki/resources/configuration_library/main_select_remote.png)

## Compare configurations

When a dataset is open, its configuration is displayed in the `Local Configuration` panel and compared to the selected remote configuration: differences are displayed in blue (here, the configuration of `MotherMachine/dataset1` compared to the configuration `ExampleDatasets/dataset1` of the public account `jeanollion`).

![](https://github.com/jeanollion/bacmman/wiki/resources/configuration_library/main_diff.png)

## Edit a local configuration
It is possible either:
- To copy the remote configuration to the current configuration by clicking `◀ Copy to current dataset`
- To drag and drop elements from the remote configuration to the local configuration. Items of a list are added when dropped on a list of the same kind (e.g. object classes, transformations); other parameters replace the content of the compatible parameter they are dropped on.

## Save a configuration to the library
You need to be logged in to edit configurations in the library. See section [Login to the library](Online-Configuration-Library#Login-to-the-library).
- `Save to library (new) ▶` saves the configuration of the current dataset as a new configuration of the repository.
- `Copy to library ▶` replaces the selected configuration of the repository by the configuration of the current dataset (except positions and notes). The copy is only made in the tree: click `Save changes` to store it.
- Configurations of the repository can be edited directly in their tree (edition, drag and drop). Modified configurations are indicated in the title of their tree, and are stored with `Save changes`.
- `Duplicate` creates a copy of the displayed configuration (including unsaved modifications) in the same repository. `Delete` deletes the selected configuration, or all configurations of the selected folder.

## Transfer configurations between two repositories
In `Repository A vs Repository B` mode, the buttons in the middle transfer configurations between the two sides:
- `◀ Overwrite B to A` / `Overwrite A to B ▶`: replace the selected configuration of the other side by the displayed configuration. The copy is only made in the tree: click `Save changes` of that side to store it.
- `◀ Copy B to A` / `Copy A to B ▶`: create a new configuration in the other repository, copy of the displayed configuration (including unsaved modifications). If a folder is selected in the other repository, it is proposed as folder of the new configuration.

![](resources/repositories/configuration_library_AvsB.png)

_Repository A: public configurations of a GitHub account (read only, so the actions of A are disabled). Repository B: a local folder. Differences between the two configurations are displayed in blue._

Links to other configurations are converted so that they still designate the same configurations. To copy many configurations between repositories, use [Synchronize Libraries](Repositories#synchronize-libraries).


## Manage configurations blocks
It is also possible to compare only a part of a configuration. The `Scope` selector (in both modes) offers:
- `Whole Configuration`: allows to edit all the elements of the configuration. The whole experiment will be displayed in the `Local Configuration` and `Remote Configuration` panels. 
- `Pre-processing`: allows to edit pre-processing for each position and/or template. When selecting either the template or a position in the `Local Item` selector, its pre-processing pipeline will be displayed in the `Local Configuration` panel. Remote pre-processing pipelines will be displayed in the `Remote Configuration` panel. Pre-processing pipelines are visible either in `Configuration` or `Configuration Test` tabs. 
- `Processing`: allows to edit processing pipeline of a given object class. When selecting an object class in the `Local Object Class` selector, its processing pipeline will be displayed in the `Local Configuration` panel. Remote processing pipelines will be displayed in the `Remote Configuration` panel. Note that in this mode, the `Remote Configuration` panel will display both remote configuration that contain only one processing pipeline, and also each processing pipeline of remote configuration that contain full configuration, in this case the name will be: _\<configuration name> [\<object class name>]_ . Processing pipelines are visible either in `Configuration` or `Configuration Test` tabs. 
- `Measurements`: edit the measurement list. Measurement list is available in the `Configuration` tab. 

![](https://github.com/jeanollion/bacmman/wiki/resources/configuration_library/main_processing.png)

_`Processing` scope: the processing pipeline of the object class `Bacteria` of the current dataset (left) is compared to the processing pipeline of the object class `Bacteria` of the configuration `ExampleDatasets/dataset1` (right)._

Since version 3.8.2, a block imported from the library keeps track of it's ID in the library. This allows to easily update it when the remote version changes. 
Update is performed either: 
- manually: right-click menu on the block in the configuration tree and select `Update from configuration library`. 
- or when downloading a whole configuration from the library that has blocks that have their own independent entries in the library. Those blocks are updated if the variable `auto update` is true (available on right-click on the block in the configuration tree). 

The block can also be opened in the library with the right-click menu `Edit configuration in library`. The library must be connected to the repository (and account) that contains the linked configuration.

When a block linked with `auto update` is modified and the configuration is saved, BACMMAN proposes to save the modifications to the linked configuration or to unlink the block (otherwise the modifications would be replaced by the linked configuration when it is loaded).

Links are stored as URLs, or relative to the repository for links between configurations of the same GitLab or local repository (see [Links between items](Repositories#links-between-items)).

![](resources/configuration_library/block_id.png)

_Right-click menu of a linked block (here the pre-processing template, linked with auto update) in the `Configuration` tab_

# Create Dataset from the Library
Choose the menu command `Dataset>New dataset from Library`
![](https://github.com/jeanollion/bacmman/wiki/resources/configuration_library/createDSFromLib.png)

Choose the repository where configurations are stored (GitHub or GitLab account, or local folder), eventually with a password to access private configurations (see section [Login to the library](Online-Configuration-Library#Login-to-the-library)), select a configuration and click on OK.
![](https://github.com/jeanollion/bacmman/wiki/resources/configuration_library/createDSFromLib2.png)

A new dataset will be created with the selected configuration.

# Login to the library
Login to an account is necessary to access private configurations and to store/edit configurations on a GitHub or GitLab server (local repositories need no login).
To do so, an access token (a long password) is required. As it is impossible to remember, BACMMAN will encrypt and store the token on the machine, and associate it with a user-defined password that is much easier to remember. This password is required to decrypt the token and will never be stored on the machine. It will be _remembered_ until BACMMAN is closed.

- Open the library from the menu command `Import/Export > Configuration Library`.
- Choose the repository type (GitHub or GitLab, and the server for GitLab) and click on the `Generate Token` button. The window displays the steps for the selected type:

**GitHub**: BACMMAN is authorized on the account with a code generated by BACMMAN.

![](https://github.com/jeanollion/bacmman/wiki/resources/configuration_library/generate_token.png)

**GitLab**: a personal access token with the `api` scope is created on the server (the link opens the token creation page), then checked by BACMMAN with `Check Token`.

![](resources/configuration_library/generate_token_gitlab.png)

- If you already have a token, simply enter the username of the account, paste the token and enter a password of your choice, and click on `Store Token`
- If you do not have a token, follow the steps displayed in the window. Note that you will need to log in to the account on the server; for GitHub, enter the code that is generated by BACMMAN at point 2 (not the one displayed in this page).

Tokens are stored per repository type and, for GitLab, per server. See the [Repositories](Repositories#tokens-and-password) page.

_Note: This page describes the configuration library of BACMMAN version>3.3.0 that has been refactored. For earlier versions see [this page](Edit-and-manage-configuration-with-Github)_
