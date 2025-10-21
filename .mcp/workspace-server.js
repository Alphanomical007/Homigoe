{
    "name": "homigo-functions",
    "version": "1.0.0",
    "description": "Firebase Cloud Functions for the Homigo platform.",
    "main": "lib/index.js",
    "scripts": {
        "build": "tsc",
        "serve": "npm run build && firebase emulators:start --only functions"
    },
    "engines": {
        "node": "22"
    },
    "dependencies": {
        "@modelcontextprotocol/sdk": "^0.5.0",
        "firebase-admin": "^12.1.0",
        "firebase-functions": "^4.9.0",
        "stripe": "^15.8.0"
    },
    "devDependencies": {
        "firebase-functions-test": "^3.2.0",
        "typescript": "^5.4.5"
    }
}           },
        });

        this.workspaceRoot = process.env.WORKSPACE_ROOT || process.cwd();
        this.allowedDirs = [
            'apps/customer_app',
            'apps/provider_app',
            'apps/homigoadmin',
            'firebase',
            'cloud_functions',
            'scripts',
        ];

        this.setupHandlers();
    }

    setupHandlers() {
        this.server.setRequestHandler(ListToolsRequestSchema, async() => ({
            tools: [{
                    name: 'read_workspace_file',
                    description: 'Read file from Homigo workspace',
                    inputSchema: {
                        type: 'object',
                        properties: {
                            relativePath: {
                                type: 'string',
                                description: 'Path relative to workspace root',
                            },
                        },
                        required: ['relativePath'],
                    },
                },
                {
                    name: 'list_workspace_directory',
                    description: 'List directory contents in workspace',
                    inputSchema: {
                        type: 'object',
                        properties: {
                            relativePath: {
                                type: 'string',
                                description: 'Path relative to workspace root',
                                default: '.',
                            },
                        },
                    },
                },
                {
                    name: 'write_workspace_file',
                    description: 'Write file to workspace (with safety checks)',
                    inputSchema: {
                        type: 'object',
                        properties: {
                            relativePath: { type: 'string' },
                            content: { type: 'string' },
                        },
                        required: ['relativePath', 'content'],
                    },
                },
                {
                    name: 'search_workspace',
                    description: 'Search for files in workspace',
                    inputSchema: {
                        type: 'object',
                        properties: {
                            pattern: { type: 'string', description: 'Glob pattern' },
                            directory: { type: 'string', default: '.' },
                        },
                        required: ['pattern'],
                    },
                },
            ],
        }));

        this.server.setRequestHandler(CallToolRequestSchema, async(request) => {
            const { name, arguments: args } = request.params;

            try {
                switch (name) {
                    case 'read_workspace_file':
                        return await this.handleReadFile(args);
                    case 'list_workspace_directory':
                        return await this.handleListDirectory(args);
                    case 'write_workspace_file':
                        return await this.handleWriteFile(args);
                    case 'search_workspace':
                        return await this.handleSearchWorkspace(args);
                    default:
                        throw new Error(`Unknown tool: ${name}`);
                }
            } catch (error) {
                return {
                    content: [{
                        type: 'text',
                        text: `Error: ${error.message}`,
                    }, ],
                    isError: true,
                };
            }
        });
    }

    validatePath(relativePath) {
        const fullPath = path.resolve(this.workspaceRoot, relativePath);
        if (!fullPath.startsWith(this.workspaceRoot)) {
            throw new Error('Access denied: Path outside workspace');
        }
        return fullPath;
    }

    async handleReadFile(args) {
        const fullPath = this.validatePath(args.relativePath);
        const content = await fs.readFile(fullPath, 'utf8');

        return {
            content: [{
                type: 'text',
                text: content,
            }, ],
        };
    }

    async handleListDirectory(args) {
        const relativePath = args.relativePath || '.';
        const fullPath = this.validatePath(relativePath);
        const entries = await fs.readdir(fullPath, { withFileTypes: true });

        const items = entries.map((entry) => ({
            name: entry.name,
            type: entry.isDirectory() ? 'directory' : 'file',
        }));

        return {
            content: [{
                type: 'text',
                text: JSON.stringify(items, null, 2),
            }, ],
        };
    }

    async handleWriteFile(args) {
        const fullPath = this.validatePath(args.relativePath);

        // Safety check: Don't overwrite critical files
        const criticalFiles = [
            'package.json',
            'firebase.json',
            '.env',
            'firestore.rules',
        ];
        const fileName = path.basename(fullPath);
        if (criticalFiles.includes(fileName)) {
            throw new Error(
                `Cannot overwrite critical file: ${fileName}. Please use version control.`
            );
        }

        await fs.writeFile(fullPath, args.content, 'utf8');

        return {
            content: [{
                type: 'text',
                text: `File written successfully: ${args.relativePath}`,
            }, ],
        };
    }

    async handleSearchWorkspace(args) {
        const { pattern, directory = '.' } = args;
        const fullPath = this.validatePath(directory);

        // Simple recursive search
        const results = [];
        const search = async(dir) => {
            const entries = await fs.readdir(dir, { withFileTypes: true });

            for (const entry of entries) {
                const entryPath = path.join(dir, entry.name);
                const relativePath = path.relative(this.workspaceRoot, entryPath);

                if (entry.isDirectory()) {
                    // Skip node_modules, .git, build directories
                    if (!['node_modules', '.git', 'build', '.next'].includes(entry.name)) {
                        await search(entryPath);
                    }
                } else if (entry.name.includes(pattern) || relativePath.includes(pattern)) {
                    results.push(relativePath);
                }
            }
        };

        await search(fullPath);

        return {
            content: [{
                type: 'text',
                text: JSON.stringify(results, null, 2),
            }, ],
        };
    }

    async run() {
        const transport = new StdioServerTransport();
        await this.server.connect(transport);
        console.error('Workspace MCP Server running');
    }
}

const server = new WorkspaceMCPServer();
server.run().catch(console.error);