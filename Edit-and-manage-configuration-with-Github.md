**Page under construction**

Bacmman offers the possibility to manage a configuration library stored on [github.com](https://github.com/) as [gists](https://help.github.com/en/enterprise/2.13/user/articles/about-gists), that can be either public or private. Public configuration can be accessed without password, only using the username of the github account where configuration are stored. 

This feature is very useful to manage several configurations, share them. It also allows to copy part of a configuration (such as pre-processing, or the processing pipeline of an object class) into an existing configuration. 

# Access the library
Open a dataset, choose the menu command `Import>Import/Export configuration from github server`
It is also possible to create a dataset from a configuration located in a library: menu command `Dataset>New Dataset from github`

![](https://github.com/jeanollion/bacmman/wiki/resources/gui/Import_Export_Configuration_from_Github.png)

In the step panel select a Step:
- Whole Configuration: allows to edit all the elements of the configuration. The whole experiment will be displayed in the `local configuration` and `remote configuration` panels
- Pre-processing: allows to edit pre-processing for each position and/or template. When selecting either the template or a position, and its pre-processing pipeline will be displayed in the `local configuration` panel. Remote pre-processing pipelines will be displayed in the `remote configuration` panel
- Processing: allows to edit processing pipeline of a given object class. When selecting an object class, its processing pipeline will be displayed in the `local configuration` panel. Remote processing pipelines will be displayed in the `remote configuration` panel. 

In the remote configuration panel, choose a configuration file. 

Differences between remote and local configuration appear in blue. 

# Login to a user account
Login to an account is necessary to access private configurations and to store configuration to the github server. 

Create an access token with gist scope: following [these instructions](https://help.github.com/en/github/authenticating-to-github/creating-a-personal-access-token-for-the-command-line) except at step 7 where only gist should be selected. 
Copy the token and paste it into the `token` field, enter a password in the `password` field, and click `Save Token`. 
For further connection only the password will be required. It won't be stored locally, but remembered for the current session. 

# Edit a local configuration
It is possible either:
- to copy the remote configuration to the current configuration by clicking `copy to local`
- to drag and drop elements from the remote configuration to the local configuration. 

# Save a local configuration to the remote library
- the 'save to remote' button will save the currently diplayed configuration to a new configuration file
- the 'update remote' button will overwrite the currently displayed configuration to the selected remote configuration file
Changes made in the 'remote configuration' panel cannot be saved to the remote library. 

# Create a dataset using a configuration file stored in the library
In the `Dataset` menu choose `New Dataset from Github`, and select a configuration.