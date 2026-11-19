# Deep Learning Model Library

Like the [Configuration Library](Online-Configuration-Library), the DL Model library manages DL models stored in a [repository](Repositories): a GitHub account (gists), a GitLab account (snippets, on gitlab.com or a self-hosted server) or a local folder. Models can be public or private. Public models of a GitHub or GitLab account can be accessed without password, using only the username of the account.

Each model of the library contains:
- the link to the **model file**, i.e. the trained weights. Large files are split into several items, and are zipped if they are folders.
- **metadata** used to configure the module that uses the trained weights: input and output shapes, scaling, training configuration, etc.

Open the library with the menu command `Import/Export > DL Model Library`.

## Repository and model file account
In the `Repository` panel, choose the repository of the library and click `Connect` (or `Load` for a local folder). See the [Repositories](Repositories) page for credentials.

Model files are large. They can be stored in **another account** of the same server, for example to keep the library account light or to share files from a group account. To do so, set the `Model file account (optional)` panel under the repository panel:
- Enter the username of the account and its password. A token must have been stored for this account.
- If the username is empty, model files are stored in the repository of the library, along with the models.

This panel is not shown for local repositories. If it is set but the token can't be loaded or the connection fails, the action is canceled with an error message.

![](resources/repositories/dl_model_library.png)

_Public models of a GitHub account, with the model file account panel. `Store Model From Training` is enabled after `Export To Library` was clicked in the training tab._

## Actions
- `New`: store a new model. A form asks for the folder, name, description, metadata and model file. `Upload From Disk` uploads the file (or folder, zipped) to the repository where model files are stored.
- `Update`: modify the selected model. When a new model file is uploaded, the previous one is deleted, unless another model of the library uses it. If it can't be deleted, a warning with its URL is displayed in the log, so that it can be deleted manually.
- `Duplicate`: copy the selected model in the same repository. The copy links to the same model file.
- `Delete`: delete the selected model (or all models of the selected folder) **and its model file**.
  - The model file is kept if another model of the library uses it, for example a duplicated model. A warning is displayed in the log.
  - The model file is deleted from the account that holds it: the model file account, the library account or the account the file URL points to. If it can't be deleted from any of them, the model is kept and a warning with the file URL is displayed in the log. Set the model file account where the file is stored (with its password), or delete only the model (see below).
  - Right-click on `Delete` › `Delete Selected Models and keep associated Files` deletes the models but not their files.
- `Set Thumbnail`: set the active image as thumbnail of the selected model.
- `Configure Parameter`: available when the library was opened from a parameter (see below).

To copy models to another repository or account, use [Synchronize Libraries](Repositories#synchronize-libraries). Model files are copied with the models.

## Store a model from the training tab
After training a model in the training tab, click `Export To Library`:
1. The DL Model library opens, and its `Store Model From Training` button is enabled.
2. Set the repository of the library, and optionally the model file account.
3. Click `Store Model From Training`. BACMMAN connects to the repository if it is not connected yet (or connected to another account) and to the model file account, if set. Then the form of the new model opens, with the metadata of the training configuration, while the model file is uploaded in the background.

If a connection fails, an error is displayed and the button stays enabled: fix the username or password and click it again. Once the form of the new model is displayed, the button is disabled. If a model is selected in the library, BACMMAN first asks whether to update it instead of creating a new model.

## Configure a module from the library
In the configuration tree, right-click on a DL model file parameter and choose `Configure From Library`. Select a model and click `Configure Parameter`: the link to the model file and the metadata are set in the parameter. The model file is downloaded when needed, or with the right-click menu `Download Model`.

In a dataset, models are downloaded into the folder `DLModels` of the dataset by default. A model that is linked but not downloaded is downloaded there when it is needed.

The link to the model file is a URL (older configurations may contain bare GitHub ids, which are still read; see [Links between items](Repositories#links-between-items)). If the file is private, connect to an account of its server (for example in the DL Model library) before downloading it.
