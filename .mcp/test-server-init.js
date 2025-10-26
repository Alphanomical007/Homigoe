#!/usr/bin/env node
 // Workspace MCP server - provides small tools to inspect and modify the workspace via MCP stdio transport.
const path = require('path');
const fs = require('fs').promises;

// Lazy-loaded SDK symbols (assigned inside run())
let ServerClass;
let StdioServerTransportClass;
let CallToolRequestSchema;
let ListToolsRequestSchema;

class WorkspaceMCPServer {
    constructor() {
        this.server = null;
        this.workspaceRoot = process.env.WORKSPACE_ROOT || process.cwd();
        this.allowedDirs = new Set([
            'apps/customer_app',
            'apps/provider_app',
            'apps/homigoadmin',
            'firebase',
            'cloud_functions',
            'scripts',
        ]);
    }

    setupHandlers() {
        this.server.setRequestHandler(ListToolsRequestSchema, async() => ({
            tools: [
                { name: 'read_workspace_file', description: 'Read file from Homigo workspace', inputSchema: { type: 'object', properties: { relativePath: { type: 'string' } }, required: ['relativePath'] } },
                { name: 'list_workspace_directory', description: 'List directory contents in workspace', inputSchema: { type: 'object', properties: { relativePath: { type: 'string', default: '.' } } } },
                { name: 'write_workspace_file', description: 'Write file to workspace (with safety checks)', inputSchema: { type: 'object', properties: { relativePath: { type: 'string' }, content: { type: 'string' } }, required: ['relativePath', 'content'] } },
                { name: 'search_workspace', description: 'Search for files in workspace', inputSchema: { type: 'object', properties: { pattern: { type: 'string' }, directory: { type: 'string', default: '.' } }, required: ['pattern'] } },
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
            } catch (err) {
                return { content: [{ type: 'text', text: `Error: ${err.message}` }], isError: true };
            }
        });
    }

    validatePath(relativePath) {
        if (!relativePath) throw new Error('relativePath is required');
        const fullPath = path.resolve(this.workspaceRoot, relativePath);
        if (!fullPath.startsWith(this.workspaceRoot)) throw new Error('Access denied: Path outside workspace');
        const rel = path.relative(this.workspaceRoot, fullPath).replace(/\\/g, '/');
        if (rel === '' || rel === '.') return fullPath;
        const topSegment = rel.split('/')[0];
        if (!this.allowedDirs.has(topSegment) && !this.allowedDirs.has(rel.split('/').slice(0, 2).join('/'))) {
            throw new Error(`Access denied: ${relativePath} is outside allowed workspace directories`);
        }
        return fullPath;
    }

    async handleReadFile(args) {
        const fullPath = this.validatePath(args.relativePath);
        const stat = await fs.stat(fullPath);
        if (stat.isDirectory()) throw new Error('Path is a directory');
        const content = await fs.readFile(fullPath, 'utf8');
        return { content: [{ type: 'text', text: content }] };
    }

    async handleListDirectory(args) {
        const relativePath = args.relativePath || '.';
        const fullPath = this.validatePath(relativePath);
        const entries = await fs.readdir(fullPath, { withFileTypes: true });
        const items = entries.map((e) => ({ name: e.name, type: e.isDirectory() ? 'directory' : 'file' }));
        return { content: [{ type: 'text', text: JSON.stringify(items, null, 2) }] };
    }

    async handleWriteFile(args) {
        const fullPath = this.validatePath(args.relativePath);
        const fileName = path.basename(fullPath);
        const criticalFiles = new Set(['package.json', 'firebase.json', '.env', 'firestore.rules']);
        if (criticalFiles.has(fileName)) throw new Error(`Cannot overwrite critical file: ${fileName}. Use version control.`);
        await fs.mkdir(path.dirname(fullPath), { recursive: true });
        await fs.writeFile(fullPath, args.content, 'utf8');
        return { content: [{ type: 'text', text: `File written successfully: ${args.relativePath}` }] };
    }

    async handleSearchWorkspace(args) {
        const { pattern, directory = '.' } = args;
        const fullPath = this.validatePath(directory);
        const results = [];
        const walk = async(dir) => {
            const entries = await fs.readdir(dir, { withFileTypes: true });
            for (const entry of entries) {
                const entryPath = path.join(dir, entry.name);
                const rel = path.relative(this.workspaceRoot, entryPath).replace(/\\/g, '/');
                if (entry.isDirectory()) {
                    if (['node_modules', '.git', 'build', '.next'].includes(entry.name)) continue;
                    await walk(entryPath);
                } else {
                    if (entry.name.includes(pattern) || rel.includes(pattern)) results.push(rel);
                }
            }
        };
        await walk(fullPath);
        return { content: [{ type: 'text', text: JSON.stringify(results, null, 2) }] };
    }

    async run() {
        try {
            // Use absolute file paths to import ESM MCP SDK modules
            const sdkPath = path.resolve(__dirname, 'node_modules/@modelcontextprotocol/sdk/dist');

            const sdkServer = await
            import ('file://' + path.resolve(sdkPath, 'server/index.js'));
            ServerClass = sdkServer.Server;
            const sdkTransport = await
            import ('file://' + path.resolve(sdkPath, 'server/stdio.js'));
            StdioServerTransportClass = sdkTransport.StdioServerTransport;
            const types = await
            import ('file://' + path.resolve(sdkPath, 'types.js'));
            CallToolRequestSchema = types.CallToolRequestSchema;
            ListToolsRequestSchema = types.ListToolsRequestSchema;
        } catch (err) {
            throw new Error('Missing or failed to load MCP SDK: ' + err.message);
        }

        this.server = new ServerClass({ name: 'homigo-workspace-mcp', version: '1.0.0' }, {});
        this.setupHandlers();
        const transport = new StdioServerTransportClass();
        await this.server.connect(transport);
        console.error('Workspace MCP Server running');
    }
}

if (require.main === module) {
    const server = new WorkspaceMCPServer();
    server.run().catch((err) => {
        console.error('Failed to start WorkspaceMCPServer:', err);
        process.exit(1);
    });
}

module.exports = WorkspaceMCPServer;