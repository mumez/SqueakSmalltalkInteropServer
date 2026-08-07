# SqueakSmalltalkInteropServer

A powerful web API server that bridges Squeak Smalltalk environments with external tools, enabling seamless integration with AI agents, editors, and other development tools. The server provides comprehensive introspection and manipulation capabilities for Smalltalk code.

Port of [PharoSmalltalkInteropServer](https://github.com/mumez/PharoSmalltalkInteropServer)

## Features

- **Code Evaluation**: Execute Smalltalk expressions and return results
- **Settings Management**: Dynamically configure server settings via API endpoints
- **Code Introspection**: Retrieve source code, comments, and metadata for classes and methods
- **Search & Discovery**: Find classes, traits, methods, references, and implementors
- **Package Management**: Export and import packages in Tonel format
- **Test Execution**: Run test suites at package or class level
- **Project Installation**: Install Smalltalk projects using Metacello
- **UI Debugging**: Capture screenshots and extract UI structure for World morphs, Spec presenters, and Roassal visualizations
- **MCP Protocol**: Designed as a Model Context Protocol server core for AI integration

## Use Cases

- **AI Code Assistants**: Enable AI agents to understand and manipulate Smalltalk code
- **IDE Integration**: Connect external editors with Smalltalk environments
- **Code Analysis Tools**: Build tools that analyze Smalltalk codebases
- **Remote Development**: Access Smalltalk environments from remote tools
- **Educational Platforms**: Create interactive Smalltalk learning environments

## Installation
- Squeak Smalltalk image (tested with Squeak 6+)

### Prerequisites

First, you need to add Tonel support to Squeak -  [squeak-tonel](https://github.com/squeak-smalltalk/squeak-tonel)

```Smalltalk
Installer ensureRecentMetacello.
(Smalltalk classNamed: #Metacello) new
   baseline: 'Tonel';
   repository: 'github://squeak-smalltalk/squeak-tonel:squeak';
   load.
```

### Install SqueakSmalltalkInteropServer

Then, you can load SqueakSmalltalkInteropServer.

```Smalltalk
Metacello new
  baseline: 'SqueakSmalltalkInteropServer';
  repository: 'github://mumez/SqueakSmalltalkInteropServer:main/src';
  load.
```

## License

See [LICENSE](LICENSE) file for details.
