# create-vip

A Visual Prolog project from the IDE's own project templates, at one command:

```cmd
npx create-vip myTool --template console
npx create-vip myLib --template dll
npx create-vip myService --template service
```

`npm create vip myTool -- --template console` is the same. On a terminal, a template that is not named is asked for, and so is a name that is not given; without a terminal the name is required and the template is the console application.

What comes out is what the Visual Prolog IDE's project wizard makes: the templates are read from the installation at run time (`appData\ProjectTemplates`) and expanded the way the IDE expands them. Beside them, each project gets a `README.md` that says how it is built and run, and a `.gitignore` of what the builder puts there.

```text
myService — Windows Service, from the template 'windowsService' of Visual Prolog at C:\VIP\visual-prolog
  C:\work\myService
    myService.ico
    myService.version
    myService.vipprj
    myservice\myservice.cl
    myservice\myservice.pack
    myservice\myservice.ph
    myservice\myservice.pro
    main.cl
    main.manifest
    main.pack
    main.ph
    main.pro
    README.md
    .gitignore

Next:
  cd C:\work\myService
  C:\VIP\visual-prolog\bin64\vipBuilder.exe myService.vipprj /build
  exe64\myService.exe -install      :: as Administrator; -uninstall removes the service
```

## The templates

| `--template` | The IDE's template | What is built |
| --- | --- | --- |
| `console` | Console application | `exe64\<name>.exe` (Win32: `exe\`): a command line parser with `-help` and a place for the options |
| `dll` | DLL | `exe64\<name>.dll` and the import library `Lib64\<name>.lib`; what the DLL offers is declared in `export.cl` |
| `service` | Windows Service | `exe64\<name>.exe`, which takes `-install` and `-uninstall`; the service is the class in `<name>\<name>.cl` |

The short names, the registered names (`"Console application"`, `DLL`, `"Windows Service"`) and the folders (`windowsService`) all name a template. The other templates the installation registers can be named the same way — `--list` shows them; the three above are the ones this tool is tested with.

## Options

| Option | |
| --- | --- |
| `<name>` | The project; also the name of its folder and of its project file. It starts with a letter. |
| `-t`, `--template <name>` | `console`, `dll`, `service`, or any registered template. Default: ask; without a terminal, `console`. |
| `-d`, `--dir <dir>` | Where to create the folder. Default: the current directory. |
| `--description <text>` | Default: the name. |
| `--author <text>` | Default: git's `user.name`, else the Windows user. |
| `--company <text>` | Default: none. |
| `--copyright <text>` | Default: `Copyright (c) <year> <company or author>`. |
| `--prodir <dir>` | The Visual Prolog to take the templates from: its ProDir, or its `vipBuilder.exe`. |
| `--templates <dir>` | A `ProjectTemplates` folder of your own, with an `_order.dba`. |
| `-f`, `--force` | Write into a folder that is not empty and is no project. |
| `--list` | List the templates the installation registers. |
| `-h`, `--help` | The usage. |
| `-v`, `--version` | |

With `npx`, `--help` and `--version` right after the package name are npm's own flags; `npx create-vip -- --help` reaches the tool.

## Where a project is made

Not in the folder of a Visual Prolog project, and not in a folder below one — the folder named with `--dir` is looked at, and each folder above it: a project owns its folder and everything below it, and a project made there would be built into the other one's tree. The project file that is found is named, and nothing is written; `--force` does not change that.

```text
'C:\work\MyTool\plug-in' would be inside the folder of the Visual Prolog project 'C:\work\MyTool\MyTool.vipprj':
a new project is not made inside another project's folder.
```

## Where Visual Prolog is looked for

The same way the Visual Prolog extension for VS Code looks for it, so both find the same installation:

1. `--prodir`, or the environment variable `VIP_DIR`.
2. As the npm package `@pdc_vip/visual-prolog` in the current folder and its parents.
3. As that package anywhere below the current folder, three levels deep: a workspace can hold it in one of its branches.
4. On the `PATH`: `vipBuilder.exe`, or the shim of a globally installed package.
5. Where Windows associates `.vipprj` files with the IDE.
6. In `Program Files\Visual Prolog …` or `C:\VIP-…`.

## What is expanded

A template is a folder of files. In the files' names, and in the contents of text files, variables in `$$(…)` stand for the new project's values, matched without regard to case as the IDE's template expander matches them:

| Variable | Its value |
| --- | --- |
| `$$(Project.name)` | The name — the folder's and the project file's too |
| `$$(Project.name~c)` | The name as an identifier: what is not a letter, a digit or an underscore goes. `my-service` gives `myservice`; a name that is an identifier already stays. |
| `$$(Project.description)`, `$$(Project.author)`, `$$(Project.company)`, `$$(Project.copyright)` | The values of the options |
| `$$(Project.pattern)` | The registered name of the template |

A variable that is not known is left as it is and named when the project is made. In a `.vipprj`, `.version` or `.manifest` file the values are escaped as XML. A `.cl`, `.pro` or `.i` file gets the copyright as its first line, a `%` comment, as the IDE writes it. The byte order mark and the line endings of each template file are kept; a binary file, an icon, is copied as it is.

## Development

```cmd
npm test                      :: the registry, the expansion, a synthetic template, the real one, the command
VIP_BUILD_TEST=1 npm test     :: also builds a project of each kind with the installation's vipBuilder, Win32 and x64
npm pack                      :: the .tgz, to try with npm exec --package <tgz> -- create-vip …
```

Plain Node (18 or later), no dependencies, nothing to compile: `bin/create-vip.js` is the command, `lib/installation.js` finds Visual Prolog, `lib/templates.js` reads the registry and expands a template, `lib/extras.js` writes the README and the `.gitignore`. The tests on the installation's templates are skipped when it is not found.

Before publishing: `package.json` names no license (`UNLICENSED`); set one.
