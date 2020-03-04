**Page under construction**

Bacmman offers the possibility to manage a configuration library stored on [github.com](https://github.com/) as [gists](https://help.github.com/en/enterprise/2.13/user/articles/about-gists), that can be either public or private. 

This feature is very useful to manage several configurations, share them. It also allows to copy part of a configuration (such as pre-processing, or the processing pipeline of an object class) into an existing configuration. 

# Access the library
Open a dataset, choose the menu command `Import>Import/Export configuration from github server`
It is also possible to create a dataset from a configuration located in a library: menu command `Dataset>New Dataset from github`

Select a Step and a remote configuration file. 

Differences between remote and local configuration appear in blue. 

# Login to a user account
Login to an account is necessary to access private configurations and to store configuration to the github server. 

Create an access token with gist scope: following [theses instructions](https://help.github.com/en/github/authenticating-to-github/creating-a-personal-access-token-for-the-command-line) except at step 7 where only gist should be selected. 
Copy the token and paste it into the appropriate field, enter a password, and click `Save Token`. For further connection only the password will be required. It won't be stored. 

# Edit a configuration
It is possible to drag and drop elements from the remove configuration to the local configuration. 

