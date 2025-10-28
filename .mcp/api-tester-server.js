#!/usr/bin/env node

/**
 * API Tester MCP Server v2.0.0
 * Provides API testing and validation tools
 */

const { Server } = require('@modelcontextprotocol/sdk/server/index.js');
const { StdioServerTransport } = require('@modelcontextprotocol/sdk/server/stdio.js');
const {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} = require('@modelcontextprotocol/sdk/types.js');

class APITesterServer {
  constructor() {
    this.server = new Server(
      { name: 'api-tester', version: '2.0.0' },
      { capabilities: { tools: {} } }
    );

    this.cache = new Map();
    this.cacheExpiry = 5000;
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
          name: 'test_api_endpoint',
          description: 'Test an API endpoint with method and payload',
          inputSchema: {
            type: 'object',
            properties: {
              url: {
                type: 'string',
                description: 'API endpoint URL',
              },
              method: {
                type: 'string',
                enum: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH'],
                description: 'HTTP method',
              },
              headers: {
                type: 'object',
                description: 'Request headers',
              },
              body: {
                type: 'object',
                description: 'Request body (for POST/PUT/PATCH)',
              },
            },
            required: ['url', 'method'],
          },
        },
        {
          name: 'generate_api_test',
          description: 'Generate test code for API endpoint',
          inputSchema: {
            type: 'object',
            properties: {
              endpoint: {
                type: 'string',
                description: 'API endpoint name',
              },
              testFramework: {
                type: 'string',
                enum: ['flutter_test', 'mockito', 'http_mock'],
                description: 'Test framework to use',
              },
            },
            required: ['endpoint', 'testFramework'],
          },
        },
      ],
    }));

    this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
      const { name, arguments: args } = request.params;
      try {
        switch (name) {
          case 'test_api_endpoint':
            return await this.testAPIEndpoint(args);
          case 'generate_api_test':
            return await this.generateAPITest(args);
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

  async testAPIEndpoint(args) {
    const { url, method, headers = {}, body = null } = args;

    try {
      const options = {
        method,
        headers: {
          'Content-Type': 'application/json',
          ...headers,
        },
      };

      if (body && ['POST', 'PUT', 'PATCH'].includes(method)) {
        options.body = JSON.stringify(body);
      }

      const response = await fetch(url, options);
      const data = await response.text();

      const result = `
## API Test Result

**URL**: ${url}
**Method**: ${method}
**Status**: ${response.status} ${response.statusText}

### Response Headers
\`\`\`
${Array.from(response.headers.entries()).map(([k, v]) => `${k}: ${v}`).join('\n')}
\`\`\`

### Response Body
\`\`\`json
${data}
\`\`\`
`;

      return {
        content: [{ type: 'text', text: result }],
      };
    } catch (error) {
      return {
        content: [{ type: 'text', text: `API Test Failed: ${error.message}` }],
        isError: true,
      };
    }
  }

  async generateAPITest(args) {
    const { endpoint, testFramework } = args;

    const code = `
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';

class MockClient extends Mock implements http.Client {}

void main() {
  group('${endpoint} API Tests', () {
    late MockClient mockClient;

    setUp(() {
      mockClient = MockClient();
    });

    test('should return 200 on successful request', () async {
      when(mockClient.get(Uri.parse('https://api.example.com/${endpoint}')))
          .thenAnswer((_) async => http.Response('{"status":"success"}', 200));

      final response = await mockClient.get(Uri.parse('https://api.example.com/${endpoint}'));

      expect(response.statusCode, 200);
      expect(response.body, contains('success'));
    });

    test('should handle error response', () async {
      when(mockClient.get(Uri.parse('https://api.example.com/${endpoint}')))
          .thenAnswer((_) async => http.Response('Error', 404));

      final response = await mockClient.get(Uri.parse('https://api.example.com/${endpoint}'));

      expect(response.statusCode, 404);
    });
  });
}
`;

    return {
      content: [{ type: 'text', text: code }],
    };
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error('API Tester MCP server running on stdio');
  }
}

const server = new APITesterServer();
server.run().catch(console.error);
