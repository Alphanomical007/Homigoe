#!/usr/bin/env node

/**
 * GitHub Integration MCP Server v2.0.0
 * Provides GitHub workflow and CI/CD integration tools
 */

const { Server } = require('@modelcontextprotocol/sdk/server/index.js');
const { StdioServerTransport } = require('@modelcontextprotocol/sdk/server/stdio.js');
const {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} = require('@modelcontextprotocol/sdk/types.js');

class GitHubIntegrationServer {
  constructor() {
    this.server = new Server(
      { name: 'github-integration', version: '2.0.0' },
      { capabilities: { tools: {} } }
    );

    this.cache = new Map();
    this.cacheExpiry = 300000;
    this.setupToolHandlers();
    
    this.server.onerror = (error) => console.error('[MCP Error]', error);
    process.on('SIGINT', async () => {
      await this.server.close();
      process.exit(0);
    });
  }

  setupToolHandlers() {
    this.server.setRequestHandler(ListToolsRequestSchema, async () => ({
      tools: [
        {
          name: 'generate_github_workflow',
          description: 'Generate GitHub Actions workflow for Flutter/Firebase',
          inputSchema: {
            type: 'object',
            properties: {
              workflowType: {
                type: 'string',
                enum: ['ci', 'cd', 'test', 'deploy'],
                description: 'Type of workflow',
              },
              platform: {
                type: 'string',
                enum: ['android', 'ios', 'web', 'all'],
                description: 'Target platform',
              },
            },
            required: ['workflowType'],
          },
        },
        {
          name: 'generate_pr_template',
          description: 'Generate pull request template',
          inputSchema: {
            type: 'object',
            properties: {
              projectType: {
                type: 'string',
                enum: ['feature', 'bugfix', 'hotfix'],
                description: 'Type of PR template',
              },
            },
            required: ['projectType'],
          },
        },
      ],
    }));

    this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
      const { name, arguments: args } = request.params;
      try {
        switch (name) {
          case 'generate_github_workflow':
            return await this.generateGitHubWorkflow(args);
          case 'generate_pr_template':
            return await this.generatePRTemplate(args);
          default:
            throw new Error(`Unknown tool: ${name}`);
        }
      } catch (error) {
        return {
          content: [{ type: 'text', text: `Error: ${error.message}` }],
          isError: true,
        };
      }
    });
  }

  async generateGitHubWorkflow(args) {
    const { workflowType, platform = 'all' } = args;

    const workflow = `
name: Flutter CI

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main, develop ]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.24.0'
          channel: 'stable'
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Run tests
        run: flutter test
      
      - name: Analyze code
        run: flutter analyze

  build:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - uses: subosito/flutter-action@v2
      
      - name: Build APK
        run: flutter build apk --release
      
      - name: Upload artifacts
        uses: actions/upload-artifact@v3
        with:
          name: release-apk
          path: build/app/outputs/flutter-apk/app-release.apk
`;

    return {
      content: [{ type: 'text', text: workflow }],
    };
  }

  async generatePRTemplate(args) {
    const { projectType } = args;

    const template = `
## Description
<!-- Provide a brief description of the changes -->

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Testing
<!-- Describe the tests you ran -->
- [ ] Unit tests pass
- [ ] Widget tests pass
- [ ] Manual testing completed

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Comments added for complex code
- [ ] Documentation updated
- [ ] No new warnings generated

## Screenshots (if applicable)
<!-- Add screenshots here -->
`;

    return {
      content: [{ type: 'text', text: template }],
    };
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error('GitHub Integration MCP server running on stdio');
  }
}

const server = new GitHubIntegrationServer();
server.run().catch(console.error);
