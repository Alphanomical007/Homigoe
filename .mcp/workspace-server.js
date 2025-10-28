#!/usr/bin/env node

/**
 * Workspace Manager MCP Server
 * Provides workspace navigation, file operations, and project structure management
 */

const { Server } = require('@modelcontextprotocol/sdk/server/index.js');
const { StdioServerTransport } = require('@modelcontextprotocol/sdk/server/stdio.js');
const {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} = require('@modelcontextprotocol/sdk/types.js');
const fs = require('fs').promises;
const path = require('path');

class WorkspaceServer {
  constructor() {
    this.server = new Server(
      {
        name: 'workspace-manager',
        version: '2.0.0',
      },
      {
        capabilities: {
          tools: {},
        },
      }
    );

    this.workspaceRoot = process.env.WORKSPACE_ROOT || process.cwd();
    this.cache = new Map(); // Performance cache
    this.cacheExpiry = 5000; // 5 seconds
    this.setupToolHandlers();
    
    this.server.onerror = (error) => console.error('[MCP Error]', error);
    process.on('SIGINT', async () => {
      await this.server.close();
      process.exit(0);
    });
  }

  // Smart caching for better performance
  getCached(key) {
    const cached = this.cache.get(key);
    if (cached && Date.now() - cached.timestamp < this.cacheExpiry) {
      return cached.data;
    }
    return null;
  }

  setCache(key, data) {
    this.cache.set(key, { data, timestamp: Date.now() });
  }

  setupToolHandlers() {
    this.server.setRequestHandler(ListToolsRequestSchema, async () => ({
      tools: [
        {
          name: 'list_workspace_structure',
          description: 'List the workspace directory structure',
          inputSchema: {
            type: 'object',
            properties: {
              path: {
                type: 'string',
                description: 'Relative path from workspace root (default: root)',
              },
              maxDepth: {
                type: 'number',
                description: 'Maximum depth to traverse (default: 3)',
              },
            },
          },
        },
        {
          name: 'search_files',
          description: 'Search for files by name pattern',
          inputSchema: {
            type: 'object',
            properties: {
              pattern: {
                type: 'string',
                description: 'File name pattern (supports wildcards)',
              },
              directory: {
                type: 'string',
                description: 'Directory to search in (relative to workspace)',
              },
            },
            required: ['pattern'],
          },
        },
        {
          name: 'get_file_info',
          description: 'Get detailed information about a file',
          inputSchema: {
            type: 'object',
            properties: {
              filePath: {
                type: 'string',
                description: 'Path to the file (relative to workspace)',
              },
            },
            required: ['filePath'],
          },
        },
        {
          name: 'list_recent_files',
          description: 'List recently modified files in the workspace',
          inputSchema: {
            type: 'object',
            properties: {
              limit: {
                type: 'number',
                description: 'Number of files to return (default: 10)',
              },
              directory: {
                type: 'string',
                description: 'Directory to search in (relative to workspace)',
              },
            },
          },
        },
      ],
    }));

    this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
      const { name, arguments: args } = request.params;

      try {
        switch (name) {
          case 'list_workspace_structure':
            return await this.listWorkspaceStructure(args);
          case 'search_files':
            return await this.searchFiles(args);
          case 'get_file_info':
            return await this.getFileInfo(args);
          case 'list_recent_files':
            return await this.listRecentFiles(args);
          default:
            throw new Error(`Unknown tool: ${name}`);
        }
      } catch (error) {
        return {
          content: [
            {
              type: 'text',
              text: `Error: ${error.message}`,
            },
          ],
          isError: true,
        };
      }
    });
  }

  async listWorkspaceStructure(args) {
    const targetPath = path.join(
      this.workspaceRoot,
      args.path || ''
    );
    const maxDepth = args.maxDepth || 3;

    const structure = await this.buildDirectoryTree(targetPath, 0, maxDepth);

    return {
      content: [
        {
          type: 'text',
          text: JSON.stringify(structure, null, 2),
        },
      ],
    };
  }

  async buildDirectoryTree(dirPath, currentDepth, maxDepth) {
    if (currentDepth >= maxDepth) {
      return { truncated: true };
    }

    try {
      const entries = await fs.readdir(dirPath, { withFileTypes: true });
      const tree = {};

      for (const entry of entries) {
        // Skip node_modules, .git, build directories
        if (['node_modules', '.git', 'build', '.dart_tool', '.next'].includes(entry.name)) {
          continue;
        }

        const fullPath = path.join(dirPath, entry.name);
        
        if (entry.isDirectory()) {
          tree[entry.name] = await this.buildDirectoryTree(
            fullPath,
            currentDepth + 1,
            maxDepth
          );
        } else {
          tree[entry.name] = 'file';
        }
      }

      return tree;
    } catch (error) {
      return { error: error.message };
    }
  }

  async searchFiles(args) {
    const searchDir = path.join(
      this.workspaceRoot,
      args.directory || ''
    );
    const pattern = args.pattern;

    const results = await this.findFiles(searchDir, pattern);

    return {
      content: [
        {
          type: 'text',
          text: JSON.stringify({
            pattern,
            count: results.length,
            files: results.slice(0, 50), // Limit to 50 results
          }, null, 2),
        },
      ],
    };
  }

  async findFiles(dir, pattern, results = []) {
    try {
      const entries = await fs.readdir(dir, { withFileTypes: true });

      for (const entry of entries) {
        if (['node_modules', '.git', 'build', '.dart_tool', '.next'].includes(entry.name)) {
          continue;
        }

        const fullPath = path.join(dir, entry.name);
        
        if (entry.isDirectory()) {
          await this.findFiles(fullPath, pattern, results);
        } else if (this.matchPattern(entry.name, pattern)) {
          results.push(path.relative(this.workspaceRoot, fullPath));
        }
      }
    } catch (error) {
      // Skip directories we can't read
    }

    return results;
  }

  matchPattern(filename, pattern) {
    const regex = new RegExp(
      pattern.replace(/\*/g, '.*').replace(/\?/g, '.'),
      'i'
    );
    return regex.test(filename);
  }

  async getFileInfo(args) {
    const filePath = path.join(this.workspaceRoot, args.filePath);

    try {
      const stats = await fs.stat(filePath);
      const info = {
        path: args.filePath,
        size: stats.size,
        created: stats.birthtime,
        modified: stats.mtime,
        isDirectory: stats.isDirectory(),
        isFile: stats.isFile(),
      };

      if (stats.isFile()) {
        const ext = path.extname(filePath);
        info.extension = ext;
        info.basename = path.basename(filePath, ext);
      }

      return {
        content: [
          {
            type: 'text',
            text: JSON.stringify(info, null, 2),
          },
        ],
      };
    } catch (error) {
      throw new Error(`Failed to get file info: ${error.message}`);
    }
  }

  async listRecentFiles(args) {
    const searchDir = path.join(
      this.workspaceRoot,
      args.directory || ''
    );
    const limit = args.limit || 10;

    const files = await this.getRecentFiles(searchDir);
    const sorted = files
      .sort((a, b) => b.mtime - a.mtime)
      .slice(0, limit)
      .map(f => ({
        path: f.path,
        modified: f.mtime,
        size: f.size,
      }));

    return {
      content: [
        {
          type: 'text',
          text: JSON.stringify(sorted, null, 2),
        },
      ],
    };
  }

  async getRecentFiles(dir, files = []) {
    try {
      const entries = await fs.readdir(dir, { withFileTypes: true });

      for (const entry of entries) {
        if (['node_modules', '.git', 'build', '.dart_tool', '.next'].includes(entry.name)) {
          continue;
        }

        const fullPath = path.join(dir, entry.name);
        
        if (entry.isDirectory()) {
          await this.getRecentFiles(fullPath, files);
        } else {
          const stats = await fs.stat(fullPath);
          files.push({
            path: path.relative(this.workspaceRoot, fullPath),
            mtime: stats.mtime,
            size: stats.size,
          });
        }
      }
    } catch (error) {
      // Skip directories we can't read
    }

    return files;
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error('Workspace Manager MCP server running on stdio');
  }
}

const server = new WorkspaceServer();
server.run().catch(console.error);
